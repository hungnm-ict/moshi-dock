import AppKit
import SwiftUI
import Observation

enum DockItem: Equatable, Identifiable {
    case workspace, app(String), sep(Int), widget(WidgetKind), folder(String), trash
    var id: String {
        switch self {
        case .workspace: "ws"; case .app(let p): "a:" + p; case .sep(let i): "s\(i)"
        case .widget(let k): "w:" + k.rawValue; case .folder(let p): "f:" + p; case .trash: "trash"
        }
    }
    var isIcon: Bool { switch self { case .app, .folder, .trash: true; default: false } }
}

struct Slot: Identifiable, Equatable { var item: DockItem; var x: Double; var w: Double; var icon: Double; var id: String { item.id } }

@Observable final class DockState {
    var slots: [Slot] = []
    var x0 = 0.0
    var total = 0.0
    @ObservationIgnored var rest0 = 0.0      // chỗ bắt đầu và bề dài của dock lúc không phóng to
    var restW = 0.0
    var run = false
    var under = false
    var touch = -1.0
    var pull = 0.0
    var height = 66.0
    var k = 1.0
    var reveal = 1.0
    var hovered: String?
    var peeking: String?
    var bare: String?
    var dropOn: String?
    var drag: (path: String, at: CGPoint, off: Bool)?
    var bounce: [String: Double] = [:]
    var slips: [String: Slip] = [:]     // ô đang trượt sang chỗ mới
    var ghost: Lifted?                   // biểu tượng đang cầm hoặc đang bay về chỗ
    var gone: [Gone] = []               // ô vừa bị bỏ, đang thu nhỏ
    var frame = 0
    @ObservationIgnored var wide = 0.0
    var primary = false    // dock chính, nơi thú ở
    var petHover: String?
    var aloft: String?
    var quiet = false       // đang mở bảng hoặc trình đơn, không hiện nhãn
    var isSpaceOpen = false
}

final class DockPanel: NSPanel {
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
    /// macOS có lúc tự đẩy cửa sổ vào vùng làm việc; dock phải ở đúng chỗ đã đặt.
    override func constrainFrameRect(_ r: NSRect, to s: NSScreen?) -> NSRect { r }
}

final class DockController: NSObject {
    static let windowH = 250.0, margin = 8.0
    let screen: NSScreen
    let state = DockState()
    let panel: DockPanel
    private var link: Beat?
    private var last = 0.0, drawn = 0.0
    private var amp = 0.0, mx = 0.0, mouse = CGPoint(x: -999, y: 999), prevMouseX = -999.0
    private var blocker = ""
    private var inside = false, covered = false, edgeReveal = false
    /// Dock cũ đang bị gọi lên (Mission Control, hoặc một app xin chú ý): Moshi Dock luôn hiện để che nó, nhưng không được xê dịch.
    var overview = false { didSet { if overview != oldValue { wake() } } }
    var menuOpen = false { didSet { sync() } }
    var forced: Bool { menuOpen || Popup.shared.owner === self || Peek.shared.holds(self) || (AppDelegate.shared.windowOpen && full == .no) || dropping || holding != nil || Arranger.shared.kind != nil }
    /// Đang xem toàn màn hình trên màn hình này. Lúc đó mọi chế độ ẩn hiện đều coi như ẩn.
    private(set) var full = Full.no { didSet { guard full != oldValue else { return }
        edgeAt = nil; edgeReveal = false; petUntil = 0; if full == .cover { hush() }
        if full == .space, !forced { state.reveal = 0; amp = 0; if state.primary { Pets.shared.rest() } }      // macOS chuyển cảnh ngay, dock trượt từ từ sẽ đè lên app
        wake() } }
    var fakeFull: Full?         // bài tự kiểm tra
    private var edgeAt: Double?, edgeSpent = false, moved = 0.0
    var holding: PetActor?
    private var float: PetFloat?
    private var dropping = false
    private var petUntil = 0.0
    private var launching: [String: Double] = [:]
    private var ringing: [String: Double] = [:]
    private(set) var pops: [BellPanel] = []
    private var cfg: Config { Store.shared.config }

    init(screen: NSScreen) {
        self.screen = screen
        panel = DockPanel(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        super.init()
        panel.isOpaque = false; panel.backgroundColor = .clear; panel.hasShadow = false
        panel.level = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.dockWindow)) + 1)   // trên Dock cũ khi Mission Control gọi nó lên
        // Lúc tự kiểm tra phải nằm trên dock thật, vì cửa sổ bị che kín thì macOS ngừng vẽ.
        if let k = ProcessInfo.processInfo.environment["DOCK_SELFTEST"] { panel.level = NSWindow.Level(rawValue: panel.level.rawValue + (k == "thu" ? 1 : 2)) }
        panel.collectionBehavior = Full.joins ? [.canJoinAllSpaces, .stationary, .ignoresCycle] : [.canJoinAllSpaces, .stationary, .ignoresCycle, .fullScreenNone]
        panel.hidesOnDeactivate = false; panel.isMovable = false; panel.acceptsMouseMovedEvents = true
        panel.ignoresMouseEvents = true; panel.animationBehavior = .none; panel.isReleasedWhenClosed = false
        panel.title = "Moshi Dock"
        NotificationCenter.default.addObserver(self, selector: #selector(seen), name: NSWindow.didChangeOcclusionStateNotification, object: panel)
        let v = DockContainer(controller: self); panel.contentView = v
        rebuild(); place()
        panel.orderFrontRegardless()
        link = Beat(v) { [weak self] in self?.step($0) }
        checkCover(); sync()
    }
    @objc private func seen() { tune(); if visible { wake() } }
    func tune() { let r = visible && state.reveal > 0.02 && cfg.motion && !Motion.reduced && !ProcessInfo.processInfo.isLowPowerModeEnabled; if r != state.run { state.run = r } }
    var visible: Bool { panel.occlusionState.contains(.visible) }
    func close() { NotificationCenter.default.removeObserver(self); link?.invalidate(); link = nil; hush(); float?.orderOut(nil); float?.close(); float = nil; panel.orderOut(nil); panel.close() }

    func place() { panel.setFrame(home, display: true) }

    /// Dock macOS đổi chế độ mà không báo thì vẫn về đúng mép.
    func settle() { if panel.frame != home { place(); wake() } }
    private var home: NSRect {
        let f = screen.frame, base = SystemDock.autohides ? 0 : max(0, screen.visibleFrame.minY - f.minY)
        // Khi Dock macOS đã ẩn, hệ thống vẫn chừa vài điểm ở mép; bỏ qua phần đó.
        let y = f.minY + (base < 8 ? 0 : base)
        return NSRect(x: f.minX, y: y, width: f.width, height: Self.windowH)
    }

    // MARK: Bố cục

    private var items: [DockItem] = []
    private var before: (ws: String, widgets: [WidgetKind], size: Double, zoom: Double, wide: Double)?
    func rebuild() {
        let ws = Store.shared.ws, was = state.slots, wasX0 = state.x0, wasR = state.x0 + state.total
        var out: [DockItem] = (cfg.showSpace ? [.workspace] : []) + ws.apps.map { .app($0) }
        if cfg.showOtherRunning {
            let extra = Apps.shared.running.map(\.path).filter { !ws.apps.contains($0) && $0 != Bundle.main.bundlePath }
            var seen = Set<String>(); let uniq = extra.filter { seen.insert($0).inserted }
            if !uniq.isEmpty { out.append(.sep(0)); out += uniq.map { .app($0) } }
        }
        if !ws.widgets.isEmpty { out.append(.sep(1)); out += ws.widgets.map { .widget($0) } }
        out.append(.sep(2)); out += ws.folders.map { .folder($0) }; out.append(.trash)
        var ids = Set<String>(); items = out.filter { ids.insert($0.id).inserted }
        let vL = edgeL.v, vR = edgeR.v; edgeL = Slip(); edgeR = Slip(); layout()
        let now = (ws: ws.id, widgets: ws.widgets, size: cfg.iconSize, zoom: cfg.magnifyOn ? cfg.magnify : 1, wide: Double(screen.frame.width)), ok = before.map { $0 == now } ?? false; before = now
        if ok, !Motion.reduced, state.reveal > 0.5 { edgeL.v = vL; edgeR.v = vR; slide(from: was, wasX0, wasR) } else { state.slips = [:]; state.gone = [] }
        wake()
    }
    private var edgeL = Slip(), edgeR = Slip()      // hai mép thanh dock cũng giãn ra, co lại theo
    /// Chỉ thứ tự hay số app thay đổi: cho từng ô trượt từ chỗ đang thấy tới chỗ mới.
    private func slide(from was: [Slot], _ l: Double, _ r: Double) {
        let old = Dictionary(uniqueKeysWithValues: was.map { ($0.id, $0) }), held = state.drag.map { "a:" + $0.path }, new = Set(state.slots.map(\.id))
        guard was.map(\.id) != state.slots.map(\.id) else { edgeL.x = l - state.x0; edgeR.x = r - state.x0 - state.total; if abs(edgeL.x) + abs(edgeR.x) > 0.3 { layout() }; return }
        for s in state.slots where s.id != held && s.id != state.ghost.map({ "a:" + $0.path }) {      // app đang cầm thì đi theo tay
            var q = state.slips[s.id] ?? Slip()
            if let o = old[s.id] { q.x += o.x - s.x; if abs(q.x) > 0.3 { state.slips[s.id] = q } } else { q.grow = 0.2; state.slips[s.id] = q }
        }
        state.slips = state.slips.filter { new.contains($0.key) }
        state.gone = state.gone.filter { !new.contains($0.id) } + was.filter { !new.contains($0.id) && $0.item.isIcon && $0.id != held && $0.id != state.ghost.map { "a:" + $0.path } }.map { Gone(slot: $0) }
        edgeL.x = l - state.x0; edgeR.x = r - state.x0 - state.total; layout()
    }
    /// Một nhịp của các chuyển động đổi chỗ. Trả về true khi còn đang chạy.
    @discardableResult func glide(_ time: Double) -> Bool {
        guard !state.slips.isEmpty || state.ghost != nil || !state.gone.isEmpty || !edgeL.resting || !edgeR.resting else { return false }
        let n = max(1, Int((min(0.05, time) * 240).rounded(.up))), dt = min(0.05, time) / Double(n)
        if !state.slips.isEmpty { var q = state.slips; for i in q.keys { for _ in 0..<n { q[i]!.step(dt) } }; state.slips = q.filter { !$0.value.resting } }
        if !state.gone.isEmpty { state.gone = state.gone.compactMap { var a = $0; a.u -= time / 0.2; return a.u > 0 ? a : nil } }
        if !edgeL.resting || !edgeR.resting { for _ in 0..<n { edgeL.step(dt); edgeR.step(dt) }; if edgeL.resting { edgeL = Slip() }; if edgeR.resting { edgeR = Slip() }; layout() }
        if var a = state.ghost {
            let s = slot(id: "a:" + a.path)
            switch a.mode {
            case .held: for _ in 0..<n { a.step(dt, to: state.drag?.at ?? CGPoint(x: a.x, y: a.y), size: (s?.icon ?? cfg.iconSize) * 1.2) }
            case .leaving: a.alpha -= time / 0.24; a.size *= exp(-time * 7); a.y += 90 * time
            case .landing:
                guard let s else { state.ghost = nil; break }
                let p = CGPoint(x: s.x + s.w / 2 + (state.slips[s.id]?.x ?? 0), y: Self.margin + 12 * state.k + s.icon / 2)
                for _ in 0..<n { a.step(dt, to: p, size: s.icon) }
                if hypot(a.x - p.x, a.y - p.y) < 1.6, hypot(a.vx, a.vy) < 260 { state.ghost = nil; land(s.id); return true }
            }
            state.ghost = a.alpha > 0.02 ? a : nil
        }
        return true
    }
    /// Đáp xuống thì lún một chút, hai app bên cạnh bị hích nhẹ.
    private func land(_ id: String) {
        guard let i = state.slots.firstIndex(where: { $0.id == id }) else { return }
        var q = state.slips[id] ?? Slip(); q.press = 0.13; state.slips[id] = q
        for (j, d) in [(i - 1, -1.0), (i + 1, 1)] where state.slots.indices.contains(j) && state.slots[j].item.isIcon { let n = state.slots[j].id; var q = state.slips[n] ?? Slip(); q.v += d * 95; state.slips[n] = q }
    }
    private func width(_ i: DockItem) -> Double {
        switch i {
        case .app, .folder, .trash: cfg.iconSize + 8
        case .workspace: cfg.iconSize * 0.8 + 12
        case .sep: 15
        case .widget(let w): WidgetKind.width(Store.shared.ws.span(w)) * (cfg.iconSize / 46) + 6
        }
    }
    private func layout() {
        let W = screen.frame.width, pad = 9.0, m = cfg.magnifyOn && !Motion.reduced ? cfg.magnify - 1 : 0
        state.wide = W
        let raw = items.reduce(0) { $0 + width($1) } + pad * 2
        let R0 = cfg.iconSize * 2.5
        let k = min(1, (W - 28) / (raw + m * R0)), R = R0 * k
        let restTotal = raw * k, start = (W - restTotal) / 2
        state.rest0 = start; if state.restW != restTotal { state.restW = restTotal }
        // Độ giãn tích luỹ quanh con trỏ; điểm nằm dưới con trỏ luôn đứng yên.
        let a = amp * m
        func E(_ t: Double) -> Double { abs(t) >= R ? a * R / 2 * (t < 0 ? -1 : 1) : a * (t / 2 + R / (2 * .pi) * sin(.pi * t / R)) }
        let c = mx.clamped(start, start + restTotal)
        var x = start + pad * k, left = 0.0, out: [Slot] = []
        for i in items {
            let w = width(i) * k
            if i.isIcon { left += E(min(x + w, c) - c) - E(min(x, c) - c) }
            x += w
        }
        let x0 = start - left
        x = start + pad * k; var px = x0 + pad * k
        for i in items {
            let w = width(i) * k
            let nw = i.isIcon ? w + E(x + w - c) - E(x - c) : w
            out.append(Slot(item: i, x: px, w: nw, icon: cfg.iconSize * k * nw / w))
            x += w; px += nw
        }
        if out != state.slots { state.slots = out }
        let left0 = x0 + edgeL.x, total = px + pad * k - x0 + edgeR.x - edgeL.x, h = (cfg.iconSize + 21) * k
        if left0 != state.x0 { state.x0 = left0 }; if total != state.total { state.total = total }
        if h != state.height { state.height = h }; if k != state.k { state.k = k }
    }
    static func above(icon: Double, k: Double) -> Double { margin + 12 * k + icon + 3 }
    func perch(_ i: DockItem) -> Double { i.isIcon ? Self.above(icon: tallIcon, k: state.k) : Self.margin + state.height + 12 }
    var restIcon: Double { cfg.iconSize * state.k }
    var tallIcon: Double { restIcon * (cfg.magnifyOn && !Motion.reduced ? cfg.magnify : 1) }
    func restCenter(_ id: String) -> Double? {
        var x = state.rest0 + 9 * state.k
        for i in items {
            let w = width(i) * state.k
            if i.id == id { return x + w / 2 }
            x += w
        }
        return nil
    }
    var dockRect: NSRect { NSRect(x: panel.frame.minX + state.x0, y: panel.frame.minY + Self.margin, width: state.total, height: state.height) }
    func screenPoint(_ p: CGPoint) -> NSPoint { NSPoint(x: p.x + panel.frame.minX, y: p.y + panel.frame.minY) }
    func slot(at x: Double) -> Slot? { state.slots.first { x >= $0.x && x < $0.x + $0.w } }
    func slot(id: String) -> Slot? { state.slots.first { $0.id == id } }

    // MARK: Con trỏ

    func pointer(_ s: NSPoint, dragging: Bool = false) {
        let p = CGPoint(x: s.x - panel.frame.minX, y: s.y - panel.frame.minY)
        let onScreen = NSMouseInRect(s, screen.frame.insetBy(dx: -1, dy: -1), false)
        let was = mouse; prevMouseX = mouse.x; mouse = p
        let xs = p.x >= state.x0 && p.x <= state.x0 + state.total
        var top = Self.margin + state.height
        if amp > 0.2, let sl = slot(at: p.x), sl.item.isIcon { top = max(top, Self.margin + 14 + sl.icon) }
        let shown = state.reveal > 0.5
        let now = onScreen && shown && xs && p.y >= -2 && p.y <= top
        if now != inside { inside = now }
        if abs(p.x - was.x) + abs(p.y - was.y) > 0.5 { moved = CACurrentMediaTime() }
        let edge = onScreen && xs && p.y >= -3 && p.y <= 3
        if !edge { edgeAt = nil; edgeSpent = false }
        if edge, full == .no { edgeReveal = true } else if edge, full == .space { nudge() }
        else if edgeReveal && !(onScreen && p.x > state.x0 - 40 && p.x < state.x0 + state.total + 40 && p.y < top + 36) { edgeReveal = false }
        if !state.primary, onScreen, shown, p.x > state.x0 - 30, p.x < state.x0 + state.total + 30, p.y < Self.margin + state.height + 90 * state.k { AppDelegate.shared.leadPets(self) }
        let pet = onScreen && shown && state.primary && !now ? Pets.shared.hit(p, state.k) : nil
        if pet?.id != state.petHover { state.petHover = pet?.id }
        let h = now ? slot(at: p.x)?.id : nil
        if h != state.hovered { state.hovered = h; Peek.shared.hover(self, h) }
        if state.drag == nil { let ig = !now && pet == nil && holding == nil; if panel.ignoresMouseEvents != ig { panel.ignoresMouseEvents = ig } }
        lastPointer = CACurrentMediaTime()
        if now || amp > 0.001 || edgeReveal || state.reveal < 1 { wake() }
    }

    /// Đang toàn màn hình: phải giữ chuột ở mép dưới một nhịp thì dock mới lên. Để chuột nằm yên ở đó (đang xem phim) thì dock lại ẩn, tới khi chuột rời mép.
    private func nudge() {
        guard !edgeSpent, !edgeReveal, NSEvent.pressedMouseButtons == 0 else { return }
        guard edgeAt == nil else { return }
        let t = CACurrentMediaTime(); edgeAt = t
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { [weak self] in guard let self, self.edgeAt == t, self.full == .space else { return }; self.moved = CACurrentMediaTime(); self.edgeReveal = true; self.wake() }
    }
    private func idle() {
        guard full == .space, edgeReveal, !forced, mouse.y <= 3, CACurrentMediaTime() - moved > 2.5 else { return }
        edgeReveal = false; edgeSpent = true; edgeAt = nil; wake()
    }

    private var lastPointer = 0.0
    /// macOS có lúc không báo chuột di chuyển (đang mở trình đơn, đổi màn hình, đổi app). Đọc lại vị trí để dock không bị giữ ở trạng thái hiện.
    func checkPointer() {
        idle()
        guard inside || edgeReveal || state.hovered != nil, CACurrentMediaTime() - lastPointer > 0.5, !AppDelegate.shared.fakeMouse, holding == nil, state.drag == nil, Arranger.shared.kind == nil else { return }
        pointer(NSEvent.mouseLocation)
    }
    /// Những gì đang giữ dock, để đọc khi thử.
    var why: String { "blocker [\(blocker)] dock \(dockRect) reveal \(state.reveal) menu \(menuOpen) popup \(Popup.shared.owner === self) window \(AppDelegate.shared.windowOpen) drop \(dropping) arrange \(Arranger.shared.kind != nil) overview \(overview) edge \(edgeReveal) full \(full.rawValue) covered \(covered) pet \(Pets.shared.busy) visible \(visible) link \(link?.isPaused == false)" }
    var hiddenNow: Bool { state.reveal < 0.01 }

    // MARK: Vòng vẽ

    private func wake() { guard let link, link.isPaused || link.preferredFrameRateRange.maximum < 120 else { return }
        link.preferredFrameRateRange = CAFrameRateRange(minimum: 60, maximum: 120, preferred: 120); if link.isPaused { last = 0; link.isPaused = false } }
    /// Bấm ra ngoài dock lúc thú đang chơi, ăn hay được vuốt ve: không muốn xem nữa thì ẩn luôn.
    func clickedAway(_ p: NSPoint) {
        guard state.primary, holding == nil, Pets.shared.busy || CACurrentMediaTime() < petUntil else { return }
        // Trốn tìm phải bấm vào thú: bấm trượt sát mép dock không tính là bỏ đi.
        if Pets.shared.game?.kind == .hide, dockRect.insetBy(dx: -20, dy: 0).union(dockRect.offsetBy(dx: 0, dy: 60 * state.k)).contains(p) { return }
        Pets.shared.unhold(); petUntil = 0; edgeReveal = false; wake()
    }
    func sync() { let q = menuOpen || Popup.shared.owner === self; if state.quiet != q { state.quiet = q }; let isOpen = Popup.shared.owner === self && Popup.shared.kind == .workspaces; if state.isSpaceOpen != isOpen { state.isSpaceOpen = isOpen }; tune(); wake() }
    func splash(_ id: String) { wake() }
    func launched(_ path: String) { launching["a:" + path] = CACurrentMediaTime(); splash("a:" + path) }

    /// App vừa có thông báo mới: nhảy trên dock, hoặc nhảy lên từ mép màn hình khi dock không ở trước mắt.
    func ring(_ path: String) {
        let id = "a:" + path; if ProcessInfo.processInfo.environment["DOCK_LOG"] != nil { print("NHAY?", path, slot(id: id) != nil, state.reveal, visible); fflush(stdout) }
        guard let s = slot(id: id), launching[id] == nil, state.drag == nil else { return }
        if full == .cover { return }        // đang xem phim hay chơi game thì không nhảy đè lên
        ringing[id] = CACurrentMediaTime(); wake()
        guard state.reveal < 0.3 || !visible else { return }
        pops.filter { $0.path == path }.forEach(drop)
        let i = Apps.shared.icon(path)
        pops.append(BellPanel(path: path, icon: i, badge: Apps.shared.badges[path], size: s.icon, x: panel.frame.minX + s.x + s.w / 2, floor: screen.frame.minY, scale: screen.backingScaleFactor) { [weak self] in self?.drop($0) })
    }
    private func drop(_ p: BellPanel) { p.orderOut(nil); p.close(); pops.removeAll { $0 === p } }
    /// App đã được mở lên thì thôi nhảy.
    func calm(_ path: String) { ringing["a:" + path] = nil; if state.bounce["a:" + path] != nil { state.bounce["a:" + path] = nil }; pops.filter { $0.path == path }.forEach(drop) }
    private func hush() { ringing = [:]; pops.forEach(drop) }

    private func follow(_ dt: Double) -> Bool {
        guard Touch.ids.contains(cfg.theme) else { return false }
        let isNear = inside && !Motion.reduced && state.drag == nil, goal = isNear ? 1.0 : 0, isFish = cfg.theme == .beca
        if state.touch < 0 { state.touch = state.x0 + state.total / 2 }
        var isMoving = false
        if isNear, abs(mouse.x - state.touch) > 0.4 { state.touch += (mouse.x - state.touch) * (1 - exp(-dt * (isFish ? 4 : 14))); isMoving = true }
        if abs(state.pull - goal) > 0.004 { state.pull += (goal - state.pull) * (1 - exp(-dt * (isFish ? 2.2 : 8))); isMoving = true } else if state.pull != goal { state.pull = goal; isMoving = true }
        return isMoving
    }
    private var petPlace = -1.0
    var frames = 0, worst = 0.0, slow = 0          // để đo khi thử
    private func step(_ l: Beat) {
        defer { tune() }
        frames += 1
        let t = l.timestamp, dt = last == 0 ? 1 / 60 : min(0.4, t - last); last = t
        if frames > 1 { worst = max(worst, dt); if dt > 0.025 { slow += 1 } }
        var busy = false
        let isOverIcon = slot(at: mouse.x).map { slot in if case .sep = slot.item { return true }; return slot.item.isIcon } ?? true
        let aT = cfg.magnifyOn && !Motion.reduced && inside && isOverIcon && state.drag == nil && Arranger.shared.kind == nil && !menuOpen ? 1.0 : 0.0
        if amp < 0.02 && aT > 0 { mx = mouse.x }
        var moved = false
        if abs(amp - aT) > 0.002 { amp += (aT - amp) * (1 - exp(-dt * 15)); moved = true } else if amp != aT { amp = aT; moved = true }
        if amp > 0 && inside && abs(mx - mouse.x) > 0.1 { mx += (mouse.x - mx) * (1 - exp(-dt * 34)); moved = true }
        if glide(dt) { busy = true }
        if follow(dt) { busy = true }
        if moved { layout(); busy = true
            if inside, let h = slot(at: mouse.x)?.id, h != state.hovered { state.hovered = h; Peek.shared.hover(self, h) } }

        // Đang chơi, cho ăn hay vuốt ve thú thì dock chờ xong, thêm một nhịp rồi mới ẩn.
        if state.primary, Pets.shared.busy { petUntil = t + 1.4 }
        let show = forced || edgeReveal || (full == .no && (t < petUntil || overview || cfg.hideMode == .always || (cfg.hideMode == .dodge && !covered)))
        let rT = show ? 1.0 : 0.0
        if !show { Peek.shared.leave(self) }
        if abs(state.reveal - rT) > 0.003 { state.reveal += (rT - state.reveal) * (1 - exp(-dt * 13)); busy = true } else if state.reveal != rT { state.reveal = rT; if rT == 0, state.primary { Pets.shared.rest() } }

        if !pops.isEmpty, state.reveal > 0.3, rT == 1, visible { pops.forEach(drop) }      // dock đã hiện thì nhảy tiếp trên dock
        if !ringing.isEmpty { ringing = ringing.filter { t - $0.value < Bell.length } }
        let hop = !ringing.isEmpty && state.reveal > 0.02 && visible
        if !launching.isEmpty || hop || !state.bounce.isEmpty {
            var b: [String: Double] = [:]
            if hop, !Motion.reduced { for (id, s) in ringing { b[id] = Bell.lift(t - s) * 26 * state.k } }
            for (id, s) in launching {
                let e = t - s, path = String(id.dropFirst(2))
                let ready = Apps.shared.app(path)?.isFinishedLaunching ?? false
                let phase = e.truncatingRemainder(dividingBy: 0.62) / 0.62
                if (ready && e > 0.6 && phase < 0.12) || e > 9 { launching[id] = nil; splash(id) } else { b[id] = 4 * phase * (1 - phase) * 20 * state.k }
            }
            if b != state.bounce { state.bounce = b }; if !b.isEmpty || !launching.isEmpty || hop { busy = true }
        }

        let still = Motion.reduced
        if !visible && !busy && t >= petUntil { l.isPaused = true; return }      // đang ở sau app toàn màn hình
        let pets = state.primary && state.reveal > 0.02 && !Pets.shared.actors.isEmpty && !Pets.shared.hidden, isCalm = pets && Pets.shared.isCalm, isAsleep = isCalm && Pets.shared.isAsleep
        if pets { Pets.shared.step(still && !Pets.shared.busy ? 0.0001 : dt, state, mouse: mouse, inside: inside); floatPet(); if !still || busy, t - drawn > (isAsleep ? 0.14 : isCalm ? 0.07 : 0.8 / Double(pace)) { drawn = t; let place = Pets.shared.actors.reduce(0) { $0 + $1.x + $1.ground * 7 + $1.y }; if !isCalm || place != petPlace { petPlace = place; state.frame &+= 1; for other in AppDelegate.shared.docks where other !== self && other.showsPets { other.state.frame &+= 1 } }; Pets.shared.tick(t) } } else if float != nil { floatPet() }
        if busy || inside { l.preferredFrameRateRange = CAFrameRateRange(minimum: 60, maximum: 120, preferred: 120) }
        else if pets && !still || t < petUntil {
            l.preferredFrameRateRange = isAsleep ? CAFrameRateRange(minimum: 5, maximum: 8, preferred: 6) : isCalm ? CAFrameRateRange(minimum: 10, maximum: 15, preferred: 12) : CAFrameRateRange(minimum: pace, maximum: pace, preferred: pace)
        }
        else { l.isPaused = true }
    }
    var pace: Float { let top = Float(max(30, screen.maximumFramesPerSecond)); return top / (top / cfg.smooth.rate).rounded(.up) }
    func minuteTick() { state.frame &+= 1; for actor in Pets.shared.actors { actor.beat.count &+= 1 } }

    /// Có cửa sổ nào nằm đè lên chỗ của dock không. Chỉ đọc khung cửa sổ nên không cần cấp quyền.
    var ownOnly = false     // bài tự kiểm tra chỉ xét cửa sổ của chính nó
    func checkCover() {
        guard let main = NSScreen.screens.first else { return }
        let inSpace = fakeFull.map { $0 == .space } ?? Full.space(screen)
        if inSpace { full = .space; return }
        let list = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]] ?? []
        do {
            let s = screen.frame, h = main.frame.maxY, d = dockRect
            let c = Full.covers(list, CGRect(x: s.minX, y: h - s.maxY, width: s.width, height: s.height), CGRect(x: d.minX, y: h - d.maxY, width: d.width, height: d.height), own: ownOnly)
            full = fakeFull ?? (c ? .cover : .no)
        }
        let isScene = Store.shared.theme.scene, sky = isScene && cfg.rise == .auto ? (Room.skyline[cfg.theme] ?? 0) * state.k : 0
        let hit = sky > 0 && touches(list, dockRect.maxY + 1, sky - 2, main.frame.maxY)
        if hit != state.under { state.under = hit }
        guard cfg.hideMode == .dodge else { return }
        let c = touches(list, dockRect.minY + 2, dockRect.height - 4 + (isScene && cfg.rise == .tall ? 30 * state.k : 0), main.frame.maxY)
        if c != covered { covered = c; wake() }
    }
    private func touches(_ list: [[String: Any]], _ low: Double, _ tall: Double, _ flip: Double) -> Bool {
        let r = CGRect(x: dockRect.minX, y: flip - low - tall, width: dockRect.width, height: tall)
        let hit = list.first { w in
            guard (w[kCGWindowLayer as String] as? Int) == 0, !ownOnly || (w[kCGWindowOwnerPID as String] as? Int32) == getpid(), (w[kCGWindowAlpha as String] as? Double ?? 1) > 0.05,
                  let b = w[kCGWindowBounds as String] as? NSDictionary, let f = CGRect(dictionaryRepresentation: b) else { return false }
            return f.height > 40 && f.width > 40 && f.intersects(r)
        }
        blocker = hit.map { "\($0[kCGWindowOwnerName as String] ?? "") \($0[kCGWindowName as String] ?? "") \($0[kCGWindowBounds as String] ?? "")".replacingOccurrences(of: "\n", with: "") } ?? ""
        return hit != nil
    }

    // MARK: Hành động

    func click(_ s: Slot, _ p: CGPoint, option: Bool = false) {
        switch s.item {
        case .app(let path):
            Popup.shared.close(); Peek.shared.hide(now: true)
            if Apps.shared.info(path) == nil { launched(path) } else { splash(s.id) }
            Apps.shared.press(path)
        case .widget(let k) where k.press(Store.shared.ws.span(k), fromRight: (s.x + s.w - p.x) / (state.k * cfg.iconSize / 46)) != nil:
            if k != .music { Popup.shared.close() }
            k.press(Store.shared.ws.span(k), fromRight: (s.x + s.w - p.x) / (state.k * cfg.iconSize / 46))?()
        case .widget(let k): splash(s.id); Popup.shared.toggle(.widget(k), self, s)
        case .folder(let f): Popup.shared.toggle(.folder(f), self, s)
        case .workspace: Popup.shared.toggle(.workspaces, self, s)
        case .trash: NSWorkspace.shared.open(Trash.url)
        case .sep: break
        }
    }

    /// Menu của từng app, xếp như Dock của macOS: cửa sổ, lệnh của app, tuỳ chọn, ẩn và thoát.
    private func appMenu(_ m: NSMenu, _ path: String) {
        let st = Store.shared, line = { if let l = m.items.last, !l.isSeparatorItem { m.addItem(.separator()) } }
        let options = {
            let o = NSMenuItem(title: tr("Tuỳ chọn", "Options"), action: nil, keyEquivalent: ""), os = NSMenu(); os.autoenablesItems = false
            if st.ws.apps.contains(path) { os.act(tr("Bỏ khỏi Dock", "Remove from Dock"), "pin.slash") { st.ws.apps.removeAll { $0 == path } } } else { os.act(tr("Giữ trong Dock", "Keep in Dock"), "pin") { st.ws.apps.append(path) } }
            os.act(tr("Hiện trong Finder", "Show in Finder"), "folder") { NSWorkspace.shared.activateFileViewerSelecting([URL(fileURLWithPath: path)]) }
            if path != Store.finder { os.addItem(.separator()); os.act(tr("Thoát khi đóng cửa sổ cuối", "Quit when the last window closes"), nil) { st.setLeaver(path, !st.config.leavers.contains(path)) }.state = st.config.leavers.contains(path) ? .on : .off }
            o.submenu = os; m.addItem(o)
        }
        guard let r = Apps.shared.info(path) else { m.act(tr("Mở", "Open"), nil) { self.launched(path); Apps.shared.open(path) }; line(); options(); return }
        for (t, w) in Apps.shared.windows(r.pid).prefix(12) { m.act(t.count > 48 ? String(t.prefix(47)) + "…" : t, "macwindow") {
            AXUIElementSetAttributeValue(w, kAXMinimizedAttribute as CFString, kCFBooleanFalse); AXUIElementPerformAction(w, kAXRaiseAction as CFString)
            Apps.shared.app(path)?.bring() } }
        let u = Music.shared
        if u.hasTrack, u.source?.id == Apps.shared.app(path)?.bundleIdentifier {
            line(); m.act(u.playing ? tr("Tạm dừng", "Pause") : tr("Phát", "Play"), u.playing ? "pause.fill" : "play.fill") { u.command("playpause") }
            if u.canSkip { m.act(tr("Bài tiếp", "Next track"), "forward.end.fill") { u.command("next track") } }; if u.canGoBack { m.act(tr("Bài trước", "Previous track"), "backward.end.fill") { u.command("previous track") } }
        }
        let tops = AppMenu.tops(r.pid)
        if tops.count > 1 { line(); for c in AppMenu.quick(AppMenu.items(tops[1].menu)) { AppMenu.add(c, to: m, path) } }
        if !tops.isEmpty {
            line(); let i = NSMenuItem(title: tr("Tất cả lệnh", "All commands"), action: nil, keyEquivalent: ""), all = NSMenu(); all.autoenablesItems = false
            for t in tops { let x = NSMenuItem(title: t.title, action: nil, keyEquivalent: ""); x.submenu = LazyMenu { AppMenu.fill($0, t.menu, path) }; all.addItem(x) }
            i.submenu = all; m.addItem(i)
            if let c = AppMenu.items(tops[0].menu).first(where: AppMenu.isSettings) { AppMenu.add(c, to: m, path) }
        } else if !AXIsProcessTrusted() { line(); m.act(tr("Cho phép đọc menu của app…", "Allow reading the app's menus…"), nil) { openPrivacy("Accessibility") } }
        line(); options()
        if path != Store.finder {
            line(); m.act(r.hidden ? tr("Hiện lại", "Show") : tr("Ẩn", "Hide"), nil) { let a = Apps.shared.app(path); _ = r.hidden ? a?.unhide() : a?.hide() }
            m.act(tr("Thoát", "Quit"), nil) { Apps.shared.app(path)?.terminate() }
            let f = m.act(tr("Buộc thoát", "Force Quit"), nil) { Apps.shared.app(path)?.forceTerminate() }
            f.isAlternate = true; f.keyEquivalentModifierMask = .option
        }
    }

    private func addMenu(_ m: NSMenu, after: WidgetKind? = nil) {
        let st = Store.shared, w = NSMenuItem(title: tr("Thêm tiện ích", "Add widget"), action: nil, keyEquivalent: ""), sub = NSMenu()
        for k in WidgetKind.allCases where !st.ws.widgets.contains(k) {
            sub.act(k.title, k.symbol) { let i = after.flatMap { st.ws.widgets.firstIndex(of: $0) }; st.ws.widgets.insert(k, at: i.map { $0 + 1 } ?? st.ws.widgets.count) }
        }
        w.submenu = sub; w.image = NSImage(systemSymbolName: "plus.square", accessibilityDescription: nil); w.isEnabled = !sub.items.isEmpty; m.addItem(w)
    }

    func menu(_ s: Slot?) -> NSMenu {
        let m = NSMenu(); m.autoenablesItems = false
        let st = Store.shared
        switch s?.item {
        case .app(let path): appMenu(m, path); return m
        case .folder(let p):
            m.act(tr("Mở trong Finder", "Open in Finder"), "folder") { NSWorkspace.shared.open(URL(fileURLWithPath: p)) }
            m.act(tr("Bỏ khỏi Dock", "Remove from Dock"), "pin.slash") { st.ws.folders.removeAll { $0 == p } }
        case .trash:
            m.act(tr("Mở Thùng rác", "Open Trash"), "trash") { NSWorkspace.shared.open(Trash.url) }
            m.act(tr("Dọn Thùng rác…", "Empty Trash…"), "trash.slash") { Trash.shared.emptyAll() }
        case .widget(let k):
            if k == .music, Music.shared.canSkip { m.act(tr("Bài trước", "Previous track"), "backward.end") { Music.shared.command("previous track") }; m.act(tr("Bài tiếp", "Next track"), "forward.end") { Music.shared.command("next track") }; m.addItem(.separator()) }
            if k == .capture {
                if Capture.shared.on { m.act(tr("Dừng quay", "Stop recording"), "stop.circle") { Capture.shared.stop() } }
                else { m.act(tr("Chụp vùng", "Capture area"), "rectangle.dashed") { Capture.shared.shot(.region) }; m.act(tr("Chụp cả màn hình", "Capture full screen"), "display") { Capture.shared.shot(.full) }; m.act(tr("Quay vùng", "Record area"), "rectangle.dashed.badge.record") { Capture.shared.record(.region) }; m.act(tr("Quay cả màn hình", "Record full screen"), "record.circle") { Capture.shared.record(.full) } }
                m.addItem(.separator())
            }
            if k == .pet, !Pets.shared.list.isEmpty { m.act(Pets.shared.hidden ? tr("Hiện thú", "Show pets") : tr("Ẩn thú", "Hide pets"), Pets.shared.hidden ? "eye" : "eye.slash") { Pets.shared.hidden.toggle() }; m.addItem(.separator()) }
            if k == .voice { m.act(Voice.shared.on ? tr("Dừng ghi âm", "Stop voice recording") : tr("Bắt đầu ghi âm", "Start voice recording"), "mic") { Voice.shared.toggle() }; m.addItem(.separator()) }
            if let i = st.ws.widgets.firstIndex(of: k) {
                if i > 0 { m.act(tr("Dời sang trái", "Move left"), "arrow.left") { st.ws.widgets.swapAt(i, i - 1) } }
                if i < st.ws.widgets.count - 1 { m.act(tr("Dời sang phải", "Move right"), "arrow.right") { st.ws.widgets.swapAt(i, i + 1) } }
            }
            let z = NSMenuItem(title: tr("Cỡ", "Size"), action: nil, keyEquivalent: ""), zs = NSMenu()
            for n in k.sizes { zs.act("\(n)×1, \(k.note(n).prefix(1).lowercased() + k.note(n).dropFirst())", nil) { st.ws.setSpan(k, n) }.state = st.ws.span(k) == n ? .on : .off }
            z.submenu = zs; z.image = NSImage(systemSymbolName: "square.grid.3x1.below.line.grid.1x2", accessibilityDescription: nil) ?? NSImage(systemSymbolName: "square.grid.2x2", accessibilityDescription: nil); m.addItem(z)
            m.act(tr("Bỏ tiện ích", "Remove widget"), "minus.circle") { st.ws.widgets.removeAll { $0 == k } }
            m.addItem(.separator()); addMenu(m, after: k)
            m.act(tr("Sắp xếp tiện ích…", "Arrange widgets…"), "square.grid.2x2") { AppDelegate.shared.openSettings(.widgets) }
        default:
            let p = NSMenuItem(title: tr("Không gian: \(st.ws.name)", "Space: \(st.ws.name)"), action: nil, keyEquivalent: ""), ps = NSMenu()
            for w in st.config.workspaces { ps.act(w.name, w.symbol) { st.config.current = w.id }.state = w.id == st.config.current ? .on : .off }
            ps.addItem(.separator()); ps.act(tr("Sửa không gian…", "Edit spaces…"), "slider.horizontal.3") { AppDelegate.shared.openSettings(.workspaces) }
            p.submenu = ps; p.image = NSImage(systemSymbolName: "square.stack", accessibilityDescription: nil); m.addItem(p); m.addItem(.separator())
            m.act(tr("Sắp xếp tiện ích…", "Arrange widgets…"), "square.grid.2x2") { AppDelegate.shared.openSettings(.widgets) }
            addMenu(m)
            if !Pets.shared.list.isEmpty { m.act(Pets.shared.hidden ? tr("Hiện thú", "Show pets") : tr("Ẩn thú", "Hide pets"), Pets.shared.hidden ? "eye" : "eye.slash") { Pets.shared.hidden.toggle() } }
            let h = NSMenuItem(title: tr("Khi có cửa sổ che", "When a window covers it"), action: nil, keyEquivalent: ""); let hs = NSMenu()
            for x in HideMode.allCases { hs.act(x.title, nil) { st.config.hideMode = x }.state = st.config.hideMode == x ? .on : .off }
            h.submenu = hs; h.image = NSImage(systemSymbolName: "macwindow.on.rectangle", accessibilityDescription: nil); m.addItem(h)
        }
        if s == nil || s?.item == .workspace || { if case .sep = s?.item { return true }; return false }() {
            let g = NSMenuItem(title: tr("Giao diện", "Look"), action: nil, keyEquivalent: ""); let gs = NSMenu()
            for x in ThemeGroup.allCases {
                if x == .nen { gs.addItem(.separator()) }
                let i = NSMenuItem(title: x.title, action: nil, keyEquivalent: ""), sub = NSMenu(); gs.addItem(i); i.submenu = sub
                i.state = x.ids.contains(st.config.theme) ? .on : .off
                for t in x.ids { sub.act(Theme.all[t]!.name, nil) { st.config.theme = t }.state = st.config.theme == t ? .on : .off }
            }
            g.submenu = gs; g.image = NSImage(systemSymbolName: "paintpalette", accessibilityDescription: nil); m.addItem(g)
            if AXIsProcessTrusted() { m.act(NSScreen.screens.count > 1 ? tr("Gom mọi cửa sổ về màn hình này", "Gather all windows on this display") : tr("Kéo cửa sổ lạc về màn hình", "Bring stray windows back"), "macwindow.and.cursorarrow") { [weak self] in
                guard let self, let main = NSScreen.screens.first else { return }
                Place.gather(onto: Place.home(Place.turned(self.screen.frame, main.frame.maxY), Place.desks()))
            } }
        }
        m.addItem(.separator())
        m.act(tr("Cài đặt Moshi Dock…", "Moshi Dock Settings…"), "gearshape") { AppDelegate.shared.openSettings() }
        return m
    }

    // MARK: Thú nuôi

    func petMenu(_ a: PetActor) -> NSMenu {
        let m = NSMenu(), p = Pets.shared, d = p.data(a.id); m.autoenablesItems = false
        m.act(tr("Cho \(d?.name ?? "") ăn \(a.kind.food)", "Feed \(d?.name ?? "") some \(a.kind.food)"), "fork.knife") { p.feed(a.id) }; let g = NSMenuItem(title: tr("Chơi", "Play"), action: nil, keyEquivalent: ""), gs = NSMenu(); for q in PlayKind.menu { gs.act(q.title, q.symbol) { p.play(a.id, q) } }; g.submenu = gs; g.image = NSImage(systemSymbolName: PlayKind.ball.symbol, accessibilityDescription: nil); m.addItem(g); m.act(tr("Vuốt ve", "Stroke"), "hand.raised") { p.stroke(a.id) }
        m.act(a.act == .sleep ? tr("Gọi dậy", "Wake up") : tr("Cho ngủ", "Put to sleep"), "moon") { p.nap(a.id) }; m.addItem(.separator())
        m.act(tr("Xem \(d?.name ?? "")…", "Show \(d?.name ?? "")…"), "pawprint") { p.selected = a.id; AppDelegate.shared.show(.pet, key: true) }
        m.act(tr("Ẩn thú", "Hide pets"), "eye.slash") { p.hidden = true }
        return m
    }
    func hold(_ a: PetActor, _ q: CGPoint) {
        if holding == nil { if Pets.shared.game?.lead == a.id { Pets.shared.endGame(cheer: false) }; holding = a; a.cared = true; a.roll = 0; a.sink = 0; a.sinkTo = 0; Pets.shared.set(a, .held, 999); state.petHover = nil }
        let g = Pets.shared.ground(state); if abs(q.x - a.x) > 2 { a.face(q.x > a.x ? 1 : -1, 0.25) }; a.x = q.x; a.ground = g; a.y = max(0, q.y - g - 34 * Pets.shared.scale(a, state.k)); floatPet(); wake()
    }
    var showsPets: Bool { state.reveal > 0.02 && visible }
    func lead(_ isLead: Bool) { state.primary = isLead; state.petHover = nil; petUntil = 0; floatPet(); state.frame &+= 1; sync() }
    private func floatPet() {
        let high = state.primary && !Pets.shared.hidden ? Pets.shared.actors.first { PetFloat.isNeeded($0, state.k) } : nil
        if float?.pet !== high { float?.orderOut(nil); float?.close(); float = high.map { PetFloat($0, state, over: panel) }; state.aloft = high?.id }
        float?.follow(panel.frame)
    }
    func letGo() { guard let a = holding else { return }; holding = nil; a.vy = 0; Pets.shared.set(a, .fall, 9); pointer(NSEvent.mouseLocation); wake() }

    // MARK: Kéo thả

    /// Vị trí chèn trong hàng tiện ích, không tính thẻ đang cầm.
    func widgetIndex(_ x: Double, without k: WidgetKind) -> Int {
        state.slots.filter { if case .widget(let w) = $0.item { return w != k && $0.x + $0.w / 2 < x }; return false }.count
    }

    func pinIndex(_ x: Double) -> Int {
        state.slots.filter { if case .app(let p) = $0.item { return Store.shared.ws.apps.contains(p) && $0.x + $0.w / 2 < x }; return false }.count
    }
    func dragApp(_ path: String, _ p: CGPoint) {
        let up = p.y > Self.margin + state.height + 60
        if state.ghost?.path != path || state.ghost?.mode != .held, !Motion.reduced {       // nhấc biểu tượng khỏi chỗ của nó
            if let g = state.ghost, g.path == path, g.mode == .landing { state.ghost?.mode = .held } else { let s = slot(id: "a:" + path); state.ghost = Lifted(path: path, x: s.map { $0.x + $0.w / 2 } ?? p.x, y: s.map { Self.margin + 12 * state.k + $0.icon / 2 } ?? p.y, size: s?.icon ?? cfg.iconSize) }
        }
        state.drag = (path, p, up); wake()
        guard !up else { return }
        var apps = Store.shared.ws.apps, i = pinIndex(p.x)
        let first = state.slots.first { $0.item == .sep(0) || $0.item == .sep(1) || $0.item == .sep(2) }
        let old = apps.firstIndex(of: path)
        if old == nil && p.x > (first?.x ?? 0) { return }
        if let o = old { apps.remove(at: o); if o < i { i -= 1 } }
        apps.insert(path, at: min(max(0, i), apps.count))
        if apps != Store.shared.ws.apps { Store.shared.ws.apps = apps }
    }
    func endDrag() {
        if let d = state.drag { state.ghost?.mode = d.off ? .leaving : .landing; if d.off { Store.shared.ws.apps.removeAll { $0 == d.path } } }
        state.drag = nil; pointer(NSEvent.mouseLocation); wake()
    }
    func dropHover(_ p: CGPoint?, _ urls: [URL]) -> NSDragOperation {
        dropping = p != nil; wake()
        defer { Peek.shared.offer(self, state.dropOn) }
        guard let p, let s = slot(at: p.x) else { state.dropOn = nil; return p == nil ? [] : .link }
        let apps = urls.allSatisfy { $0.pathExtension == "app" }
        switch s.item {
        case .trash: state.dropOn = s.id; return .delete
        case .app where !apps: state.dropOn = s.id; return .generic
        case .folder where !apps: state.dropOn = nil; return urls.contains { $0.hasDirectoryPath } ? .link : []
        default: state.dropOn = nil; return apps || urls.contains { $0.hasDirectoryPath } ? .link : []
        }
    }
    func drop(_ p: CGPoint, _ urls: [URL]) -> Bool {
        defer { state.dropOn = nil; dropping = false; wake() }
        let s = slot(at: p.x), apps = urls.filter { $0.pathExtension == "app" }
        if s?.item == .trash { Trash.shared.put(urls); return true }
        if apps.count == urls.count {
            var l = Store.shared.ws.apps; var i = pinIndex(p.x)
            for a in apps.map(\.path) { if let o = l.firstIndex(of: a) { l.remove(at: o); if o < i { i -= 1 } }; l.insert(a, at: min(i, l.count)); i += 1 }
            Store.shared.ws.apps = l; return true
        }
        if case .app(let path) = s?.item { Peek.shared.hide(now: true); splash(s!.id); Apps.shared.open(path, files: urls); return true }
        let dirs = urls.filter(\.hasDirectoryPath).map(\.path).filter { !Store.shared.ws.folders.contains($0) }
        Store.shared.ws.folders += dirs
        return !dirs.isEmpty
    }
}

final class ActionItem: NSMenuItem {
    private var run: () -> Void = {}
    convenience init(_ t: String, _ sym: String?, _ r: @escaping () -> Void) {
        self.init(title: t, action: #selector(fire), keyEquivalent: ""); target = self; run = r
        if let sym { image = NSImage(systemSymbolName: sym, accessibilityDescription: nil) }
    }
    @objc private func fire() { run() }
}
extension NSMenu {
    @discardableResult func act(_ t: String, _ sym: String?, _ r: @escaping () -> Void) -> NSMenuItem { let i = ActionItem(t, sym, r); addItem(i); return i }
    static let lip = 5.0
    var shownHeight: Double {
        let spare = items.enumerated().filter { $0.element.isAlternate }
        spare.forEach { removeItem($0.element) }
        defer { spare.forEach { insertItem($0.element, at: $0.offset) } }
        return size.height
    }
}

/// Nhận mọi thao tác chuột rồi chuyển cho bộ điều khiển; SwiftUI bên trong chỉ để vẽ.
final class DockContainer: NSView {
    weak var c: DockController!
    private var down: (slot: Slot?, at: CGPoint)?
    private var scroll = 0.0, moving = false
    private var scrolled: DockItem?
    private var pet: (a: PetActor, at: CGPoint)?
    private func petAt(_ p: CGPoint) -> PetActor? { c.state.primary && p.y > DockController.margin + c.state.height - 4 && c.state.hovered == nil ? Pets.shared.hit(p, c.state.k) : nil }
    init(controller: DockController) {
        c = controller; super.init(frame: .zero)
        func host(_ v: some View) { let h = NSHostingView(rootView: v); h.autoresizingMask = [.width, .height]; h.frame = bounds; h.loose(); addSubview(h) }
        host(DockBack(state: controller.state)); host(DockLive(state: controller.state)); host(DockView(state: controller.state)); registerForDraggedTypes([.fileURL])
    }
    required init?(coder: NSCoder) { fatalError() }
    override func hitTest(_ p: NSPoint) -> NSView? { self }
    override func acceptsFirstMouse(for e: NSEvent?) -> Bool { true }
    private func pt(_ e: NSEvent) -> CGPoint { e.locationInWindow }

    override func mouseDown(with e: NSEvent) {
        guard let c else { return }
        if e.modifierFlags.contains(.control) { rightMouseDown(with: e); return }
        if let a = petAt(pt(e)) { pet = (a, pt(e)); return }
        down = (c.slot(at: pt(e).x), pt(e))
    }
    override func mouseDragged(with e: NSEvent) {
        guard let c else { return }
        if let q = pet { if c.holding != nil || hypot(pt(e).x - q.at.x, pt(e).y - q.at.y) > 5 { c.hold(q.a, pt(e)) }; return }
        guard let d = down else { return }; let p = pt(e)
        if c.state.drag == nil, hypot(p.x - d.at.x, p.y - d.at.y) < 7 { return }
        if case .app(let path) = d.slot?.item { c.dragApp(path, p) }
        if case .widget(let k) = d.slot?.item { let q = c.screenPoint(p); if !moving { moving = true; Arranger.shared.begin(k, q, fromDock: true) }; Arranger.shared.move(q) }
    }
    override func mouseUp(with e: NSEvent) {
        guard let c else { if moving { moving = false; Arranger.shared.cancel() }; return }
        if let q = pet { pet = nil; c.holding != nil ? c.letGo() : Pets.shared.stroke(q.a.id); return }
        defer { down = nil }
        if moving { moving = false; Arranger.shared.end(c.screenPoint(pt(e))); c.pointer(NSEvent.mouseLocation); return }
        if c.state.drag != nil { c.endDrag(); return }
        if let s = down?.slot, c.slot(at: pt(e).x)?.id == s.id {
            // Đang sắp xếp thì bấm vào thẻ để đổi cỡ, bấm dấu trừ để bỏ.
            if Arranger.shared.editing, case .widget(let k) = s.item {
                if pt(e).x < s.x + 22, pt(e).y > DockController.margin + c.state.height - 26 { Store.shared.ws.widgets.removeAll { $0 == k } } else { rightMouseDown(with: e) }
                return
            }
            c.click(c.slot(id: s.id) ?? s, pt(e))
        }
    }
    override func rightMouseDown(with e: NSEvent) {
        guard let c else { return }
        Popup.shared.close(); Peek.shared.hide(now: true)
        let a = petAt(pt(e)), s = a == nil ? c.slot(at: pt(e).x) : nil, m = a.map { c.petMenu($0) } ?? c.menu(s)
        m.update()
        c.menuOpen = true
        let x = (s.flatMap { c.restCenter($0.id) } ?? pt(e).x) - m.size.width / 2
        let floor = a.map { $0.ground + $0.y + 56 * Pets.shared.scale($0, c.state.k) + 5 } ?? DockController.above(icon: c.restIcon, k: c.state.k)
        m.popUp(positioning: nil, at: NSPoint(x: x, y: floor + m.shownHeight - NSMenu.lip), in: self)
        c.menuOpen = false; if AppDelegate.shared.docks.contains(where: { $0 === c }) { c.pointer(NSEvent.mouseLocation) }      // đổi màn hình lúc menu đang mở thì dock này đã bỏ
    }
    override func scrollWheel(with e: NSEvent) {
        guard let c else { return }
        guard let item = c.slot(at: pt(e).x)?.item, e.momentumPhase == [] else { return }
        if item != scrolled || e.phase == .began { scrolled = item; scroll = 0 }
        let step = scroll + e.scrollingDeltaY + e.scrollingDeltaX, isFine = e.hasPreciseScrollingDeltas
        switch item {
        case .workspace: scroll = step; if abs(step) > (isFine ? 30 : 0.5) { Store.shared.nextWorkspace(step > 0 ? -1 : 1); scroll = 0 }
        case .app(let path): scroll = step; if abs(step) > (isFine ? 40 : 0.5) { Panes.shared.turn(path, step > 0 ? -1 : 1); scroll = 0 }
        default: break
        }
    }
    private func urls(_ i: NSDraggingInfo) -> [URL] { i.draggingPasteboard.readObjects(forClasses: [NSURL.self], options: [.urlReadingFileURLsOnly: true]) as? [URL] ?? [] }
    override func draggingEntered(_ i: NSDraggingInfo) -> NSDragOperation { draggingUpdated(i) }
    override func draggingUpdated(_ i: NSDraggingInfo) -> NSDragOperation { c?.dropHover(i.draggingLocation, urls(i)) ?? [] }
    override func draggingExited(_ i: NSDraggingInfo?) { _ = c?.dropHover(nil, []) }
    override func draggingEnded(_ i: NSDraggingInfo) { _ = c?.dropHover(nil, []) }
    override func performDragOperation(_ i: NSDraggingInfo) -> Bool { c?.drop(i.draggingLocation, urls(i)) ?? false }
}
