import ScreenCaptureKit
import AppKit
import SwiftUI

/// Kéo tiện ích từ bảng chọn vào dock, đổi chỗ trên dock, kéo ra ngoài để bỏ.
@Observable final class Arranger {
    static let shared = Arranger()
    var editing = false { didSet { if editing != oldValue { AppDelegate.shared.syncDocks() } } }   // bảng chọn đang mở
    var kind: WidgetKind?
    var over = false
    private(set) var fromDock = false
    @ObservationIgnored private var before: [WidgetKind] = []
    @ObservationIgnored private var ghost: NSPanel?
    @ObservationIgnored private var keys: Any?
    private static let box = NSSize(width: 340, height: 150)

    func begin(_ k: WidgetKind, _ p: NSPoint, fromDock d: Bool) {
        guard kind == nil else { return }
        Popup.shared.close()
        kind = k; before = Store.shared.ws.widgets; fromDock = d || before.contains(k); over = d
        let g = NSPanel(contentRect: NSRect(origin: .zero, size: Self.box), styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        g.isOpaque = false; g.backgroundColor = .clear; g.hasShadow = false; g.level = .popUpMenu; g.ignoresMouseEvents = true; g.isReleasedWhenClosed = false
        g.collectionBehavior = [.canJoinAllSpaces, .ignoresCycle]; g.hidesOnDeactivate = false; g.animationBehavior = .none; g.title = tr("Kéo tiện ích", "Drag a widget")
        g.contentView = NSHostingView(rootView: GhostTile(kind: k)); ghost = g
        keys = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] e in if e.keyCode == 53 { self?.cancel(); return nil }; return e }
        AppDelegate.shared.syncDocks(); move(p); g.orderFrontRegardless()
    }
    func move(_ p: NSPoint) {
        guard let k = kind else { return }
        ghost?.setFrameOrigin(NSPoint(x: p.x - Self.box.width / 2, y: p.y - Self.box.height / 2))
        let c = AppDelegate.shared.dock(at: p), st = Store.shared
        let o = c != nil
        if o != over { over = o }
        var l = st.ws.widgets
        l.removeAll { $0 == k }
        if let c { l.insert(k, at: min(l.count, c.widgetIndex(p.x - c.panel.frame.minX, without: k))) }
        if l != st.ws.widgets { st.ws.widgets = l }
    }
    func end(_ p: NSPoint) { guard kind != nil else { return }; move(p); finish() }
    func cancel() { guard kind != nil else { return }; Store.shared.ws.widgets = before; finish() }
    private func finish() {
        kind = nil; over = false; ghost?.orderOut(nil); ghost?.close(); ghost = nil
        if let keys { NSEvent.removeMonitor(keys) }; keys = nil
        AppDelegate.shared.syncDocks()
    }
}

struct GhostTile: Seen {
    var kind: WidgetKind
    var seen: some View {
        let a = Arranger.shared, th = Store.shared.theme, k = AppDelegate.shared.tileScale, n = Store.shared.ws.span(kind)
        VStack(spacing: 8) {
            Label1(text: a.over ? kind.title : a.fromDock ? tr("Thả để bỏ khỏi Dock", "Drop to remove from Dock") : tr("Kéo xuống Dock để thêm", "Drag down to the Dock to add")).fixedSize()
            WidgetTile(kind: kind, theme: th, k: k, span: n).frame(width: WidgetKind.width(n) * k, height: WidgetKind.tall * k)
                .background(th.panel ?? Color(white: th.scheme == .dark ? 0.16 : 0.93), in: RoundedRectangle(cornerRadius: th.tileRadius * k, style: .continuous))
                .shadow(color: .black.opacity(0.35), radius: 12, y: 7).scaleEffect(1.06).opacity(!a.over && a.fromDock ? 0.6 : 1)
        }.padding(.bottom, 27).frame(maxWidth: .infinity, maxHeight: .infinity)
            .environment(\.colorScheme, th.scheme ?? (NSApp.effectiveAppearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua ? .dark : .light))
    }
}

/// Phủ lên thẻ trong bảng chọn để bắt thao tác kéo, kể cả khi chuột đã ra khỏi cửa sổ.
struct DragSource: NSViewRepresentable {
    var kind: WidgetKind
    func makeNSView(context: Context) -> Handle { let v = Handle(); v.kind = kind; return v }
    func updateNSView(_ v: Handle, context: Context) { v.kind = kind }
    final class Handle: NSView {
        var kind = WidgetKind.music
        private var start: NSPoint?
        override var mouseDownCanMoveWindow: Bool { false }
        override func acceptsFirstMouse(for e: NSEvent?) -> Bool { true }
        override func resetCursorRects() { addCursorRect(bounds, cursor: .openHand) }
        private func at(_ e: NSEvent) -> NSPoint { window?.convertPoint(toScreen: e.locationInWindow) ?? NSEvent.mouseLocation }
        override func mouseDown(with e: NSEvent) { start = at(e) }
        override func mouseDragged(with e: NSEvent) {
            let p = at(e)
            if let s = start { guard hypot(p.x - s.x, p.y - s.y) > 4 else { return }; start = nil; Arranger.shared.begin(kind, p, fromDock: false) }
            Arranger.shared.move(p)
        }
        override func mouseUp(with e: NSEvent) { start = nil; Arranger.shared.end(at(e)) }
    }
}

// MARK: - Bảng chọn

/// Một đoạn dock theo theme, làm nền xem trước.
struct DockStrip: Seen {
    var id: ThemeID; var W: Double; var H: Double; var k: Double
    var seen: some View {
        switch id {
        case .kinh: RoundedRectangle(cornerRadius: 22, style: .continuous).fill(.white.opacity(0.45)).overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(.white.opacity(0.7))).frame(width: W, height: H)
        case .suong: RoundedRectangle(cornerRadius: 22, style: .continuous).fill(Color(hex: 0xF1F6F8, 0.9)).frame(width: W, height: H)
        case .kinhtrong: RoundedRectangle(cornerRadius: 22, style: .continuous).fill(.white.opacity(0.14)).overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(.white.opacity(0.6))).frame(width: W, height: H)
        default: Scene(theme: Theme.all[id]!, w: W, h: H, k: k, t: id == .tau ? 56 : 62, cars: 2)
        }
    }
}

struct SizePicker: Seen {
    var kind: WidgetKind
    var seen: some View {
        let n = Store.shared.ws.span(kind)
        HStack(spacing: 5) { ForEach(Array(kind.sizes), id: \.self) { i in
            Button { Store.shared.ws.setSpan(kind, i) } label: {
                VStack(spacing: 4) {
                    HStack(spacing: 2) { ForEach(0..<i, id: \.self) { _ in RoundedRectangle(cornerRadius: 2).fill(n == i ? Color.accentColor : .secondary.opacity(0.55)).frame(width: 9, height: 9) } }
                    Text("\(i)×1").font(.system(size: 11, weight: n == i ? .semibold : .regular)).monospacedDigit().foregroundStyle(n == i ? .primary : .secondary)
                }.padding(.horizontal, 7).frame(minWidth: 38, minHeight: 36)
                    .background(n == i ? Color.accentColor.opacity(0.14) : .primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 8, style: .continuous)).contentShape(Rectangle())
            }.buttonStyle(.plain).accessibilityLabel(tr("\(kind.title) cỡ \(i)×1, \(kind.note(i))", "\(kind.title) size \(i)×1, \(kind.note(i))")).accessibilityAddTraits(n == i ? .isSelected : []).help(kind.note(i))
        } }
    }
}

struct WidgetCard: Seen {
    var kind: WidgetKind
    var seen: some View {
        let s = Store.shared, th = s.theme, n = s.ws.span(kind), on = s.ws.widgets.contains(kind), k = 0.98
        VStack(alignment: .leading, spacing: 10) {
            GeometryReader { g in
                ZStack(alignment: .bottom) {
                    LinearGradient(colors: [Color(hex: 0xC3D0D6), Color(hex: 0x8FA3AD)], startPoint: .top, endPoint: .bottom)
                    ZStack(alignment: .bottom) {
                        DockStrip(id: th.id, W: g.size.width - 16, H: 66, k: k).frame(width: g.size.width - 16, alignment: .leading)
                        WidgetTile(kind: kind, theme: th, k: k, span: n).frame(width: WidgetKind.width(n) * k, height: WidgetKind.tall * k).padding(.bottom, 12)
                            .environment(\.colorScheme, th.scheme ?? .light).animation(.snappy(duration: 0.25), value: n)
                    }.padding(.bottom, 10)
                }.frame(width: g.size.width, height: g.size.height, alignment: .bottom).overlay(DragSource(kind: kind))
            }.frame(height: 128).clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(alignment: .topTrailing) { if on { Label(tr("Đang dùng", "In use"), systemImage: "checkmark.circle.fill").font(.system(size: 11, weight: .medium)).foregroundStyle(.white).padding(.horizontal, 8).padding(.vertical, 4).background(Color(hex: 0x17181B, 0.88), in: Capsule()).padding(8).allowsHitTesting(false) } }
                .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(.primary.opacity(0.1)).allowsHitTesting(false))
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 1) { Label(kind.title, systemImage: kind.symbol).font(.system(size: 13, weight: .semibold)); Text(kind.note(n)).font(.system(size: 11.5)).foregroundStyle(.secondary) }.lineLimit(1)
                Spacer(minLength: 4)
                Button(on ? tr("Bỏ", "Remove") : tr("Thêm", "Add")) { if on { s.ws.widgets.removeAll { $0 == kind } } else { s.ws.widgets.append(kind) } }.controlSize(.small).accessibilityLabel(tr("\(on ? "Bỏ" : "Thêm") \(kind.title)", "\(on ? "Remove" : "Add") \(kind.title)"))
            }
            SizePicker(kind: kind)
        }
    }
}

struct WidgetTab: Seen {
    @Bindable var s = Store.shared
    var seen: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack(alignment: .top, spacing: 16) {
                    Text(tr("Kéo một thẻ xuống dock để thêm. Trên dock, kéo sang hai bên để đổi chỗ, kéo ra ngoài để bỏ, bấm vào thẻ để đổi cỡ.", "Drag a tile down to the dock to add it. On the dock, drag sideways to move, drag out to remove, click a tile to change its size.")).font(.system(size: 13)).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true).frame(maxWidth: .infinity, alignment: .leading)
                    if s.config.workspaces.count > 1 { SwiftUI.Picker(tr("Không gian", "Spaces"), selection: $s.config.current) { ForEach(s.config.workspaces) { Label($0.name, systemImage: $0.symbol).tag($0.id) } }.labelsHidden().fixedSize() }
                }
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 254), spacing: 18, alignment: .top)], alignment: .leading, spacing: 24) { ForEach(WidgetKind.allCases) { WidgetCard(kind: $0).mark("widget." + $0.rawValue) } }
            }.padding(20)
        }
        .onAppear { Arranger.shared.editing = true }.onDisappear { Arranger.shared.editing = false }
    }
}

/// Tờ xem thử mọi tiện ích ở mọi cỡ: --tile-sheet out.png theme
private final class FarWindow: NSWindow {
    override func constrainFrameRect(_ frameRect: NSRect, to screen: NSScreen?) -> NSRect { return frameRect }
}

@MainActor enum TileSheet {
    private static func fill() {
        let w = Weather.shared, st = SystemStats.shared
        w.temp = 19.4; w.code = 3; w.hours = (0..<6).map { .init(id: $0, label: "\(14 + $0)h", temp: 20 - Double($0), code: [3, 2, 0, 61, 3, 0][$0], night: $0 > 3) }; w.days = [.init(id: 0, label: "", lo: 14, hi: 22, code: 3, rain: 0)]
        st.cpu = 0.33; st.memUsed = st.memTotal * 0.88; st.diskFree = 40; st.diskTotal = 100; st.history = (0..<40).map { 0.3 + 0.2 * sin(Double($0) * 0.5) + 0.1 * MoshiDock.hash($0) }
        Music.shared.title = "Chuyện đôi ta"; Music.shared.artist = "Emcee L, Muộii"; Music.shared.playing = true; Clipboard.shared.clips = [.init(text: tr("Gửi báo giá cho khách trước 5 giờ chiều thứ sáu nhé", "Send the quote to the client before 5 pm on Friday"))]
    }
    static func dock(_ path: String, _ dark: Bool) {
        let s = Store.shared, kinds: [WidgetKind] = [.music, .calendar, .weather, .clock, .pet, .system], q = 58.0 / 46, H = 79.0
        let apps = ["/System/Library/CoreServices/Finder.app", "/Applications/Google Chrome.app", "/System/Applications/Calendar.app", "/System/Applications/Notes.app"]
        fill(); let v = VStack(spacing: 10) { ForEach(ThemeID.allCases, id: \.self) { id in
            let t = Theme.all[id]!, W = 116 + 66 * 4 + kinds.reduce(0) { $0 + WidgetKind.width($1.natural) * q + 6 } + 18
            ZStack(alignment: .bottomLeading) {
                DockStrip(id: id, W: W, H: H, k: 1).frame(width: W, alignment: .leading)
                HStack(alignment: .bottom, spacing: 0) {
                    ForEach([false, true], id: \.self) { SpaceMark(symbol: "chevron.left.forwardslash.chevron.right", theme: t, side: 46.4, isLit: $0).padding(.horizontal, 5.8).padding(.bottom, 5.8) }
                    ForEach(apps, id: \.self) { Image(nsImage: Apps.shared.icon($0)).resizable().frame(width: 58, height: 58).padding(.horizontal, 4) }
                    ForEach(kinds, id: \.self) { k in WidgetTile(kind: k, theme: t, k: q, span: k.natural).frame(width: WidgetKind.width(k.natural) * q, height: WidgetKind.tall * q).padding(.horizontal, 3).padding(.bottom, 2 * q) }
                }.padding(.leading, 9).padding(.bottom, 12)
            }.environment(\.colorScheme, t.scheme ?? (dark ? .dark : .light))
        } }.padding(16).background(Color(hex: dark ? 0x2B333A : 0x8FA3AD))
        _ = s; let r = Snap(v, 1.6); if let c = r.cgImage { try? NSBitmapImageRep(cgImage: c).representation(using: .png, properties: [:])?.write(to: URL(fileURLWithPath: path)) }
    }
    static func window(_ path: String, _ what: String, _ dark: Bool) {
        let app = NSApplication.shared; app.setActivationPolicy(.accessory); app.appearance = NSAppearance(named: dark ? .darkAqua : .aqua); fill()
        let env = ProcessInfo.processInfo.environment, nav = SettingsNav(); nav.tab = env["DOCK_TAB"].flatMap(Tab.init) ?? .general; nav.query = env["DOCK_FIND"] ?? ""
        var size = NSSize(width: 820, height: 640); let view: AnyView
        switch what {
        case "welcome": size = NSSize(width: 740, height: 580); view = AnyView(WelcomeView {})
        case "pet": size = NSSize(width: 336, height: 560); if Pets.shared.list.isEmpty { for kind in PetKind.allCases.prefix(3) { Pets.shared.adopt(kind) } }; view = AnyView(PetPanel().padding(16).frame(maxHeight: .infinity, alignment: .top))
        default: view = AnyView(SettingsView(nav: nav))
        }
        let w: NSWindow, under = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.desktopWindow)) - 1)
        if what == "spaces" || what.hasPrefix("panel-") {
            let kind = WidgetKind(rawValue: String(what.dropFirst(6))).map { PopKind.widget($0) } ?? .workspaces, made = Popup.make(kind) { if $0.width > 10 { size = $0 } }
            w = made.0; w.level = under; w.setFrameOrigin(NSPoint(x: 200, y: 200)); w.setContentSize(size); w.orderBack(nil)
            RunLoop.main.run(until: Date().addingTimeInterval(0.4)); w.setContentSize(size)
        } else {
            w = FarWindow(contentRect: NSRect(origin: .zero, size: size), styleMask: [.titled, .fullSizeContentView], backing: .buffered, defer: false)
            w.contentViewController = NSHostingController(rootView: view.background(Color(nsColor: .windowBackgroundColor))); w.setContentSize(size)
        }
        w.setFrameOrigin(NSPoint(x: 200, y: 200)); w.level = under; w.ignoresMouseEvents = true; w.orderBack(nil); RunLoop.main.run(until: Date().addingTimeInterval(1.2)); if w is KeyPanel { w.setContentSize(size) }
        var isDone = false
        Task { @MainActor in
            defer { isDone = true }
            guard let me = try? await SCShareableContent.currentProcess, let target = me.windows.first(where: { Int($0.windowID) == w.windowNumber }) else { print("no window"); return }
            let c = SCStreamConfiguration(); c.width = Int(size.width * 2); c.height = Int(size.height * 2); c.showsCursor = false; c.ignoreShadowsSingleWindow = true
            do {
                let shot = try await SCScreenshotManager.captureImage(contentFilter: SCContentFilter(desktopIndependentWindow: target), configuration: c)
                try NSBitmapImageRep(cgImage: shot).representation(using: .png, properties: [:])?.write(to: URL(fileURLWithPath: path))
            } catch { print("no shot", error) }
        }
        let end = Date().addingTimeInterval(8); while !isDone, Date() < end { RunLoop.main.run(until: Date().addingTimeInterval(0.05)) }
    }
    static func write(_ path: String, _ id: ThemeID) {
        Store.shared.config.theme = id; fill(); let t = Theme.all[id]!
        let v = VStack(alignment: .leading, spacing: 8) { ForEach(WidgetKind.allCases) { k in HStack(spacing: 6) { ForEach(Array(k.sizes), id: \.self) { n in WidgetTile(kind: k, theme: t, k: 1, span: n).frame(width: WidgetKind.width(n), height: WidgetKind.tall) } } } }
            .padding(16).background(t.panel ?? (t.scheme == .light ? Color(white: 0.9) : Color(hex: 0x55626A))).environment(\.colorScheme, t.scheme ?? .light)
        let r = Snap(v, 2); if let c = r.cgImage { try? NSBitmapImageRep(cgImage: c).representation(using: .png, properties: [:])?.write(to: URL(fileURLWithPath: path)) }
    }
}
