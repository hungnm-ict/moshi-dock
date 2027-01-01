import AppKit
import ScreenCaptureKit
import SwiftUI

struct Pane: Identifiable {
    var id: CGWindowID
    var title: String
    var isResting = false
    var image: NSImage?
    var el: AXUIElement?
    var frame = CGRect.zero
}

struct PaneSet { var path = ""; var pid: pid_t = 0; var list: [Pane] = []; var canSee = true; var canMove = true; var pairs: [Pair] = [] }

struct Glass { var id: CGWindowID; var name = ""; var size: CGSize; var isOn: Bool; var homes: Int; var at = CGPoint.zero }

@Observable final class Panes {
    static let shared = Panes()
    static let most = 15
    var now = PaneSet()
    var mark: CGWindowID?
    @ObservationIgnored var over: Pane?
    @ObservationIgnored private var isTurning = false
    @ObservationIgnored private var kept: [(id: CGWindowID, image: NSImage)] = []
    static let queue = DispatchQueue(label: "moshidock.glass", qos: .userInteractive)
    private static var pairs: [Pair] = []

    private typealias WindowID = @convention(c) (AXUIElement, UnsafeMutablePointer<CGWindowID>) -> Int32
    private typealias Conn = @convention(c) () -> Int32
    private typealias Homes = @convention(c) (Int32, Int32, CFArray) -> Unmanaged<CFArray>?
    private typealias Serial = @convention(c) (pid_t, UnsafeMutablePointer<ProcessSerialNumber>) -> Int32
    private typealias Front = @convention(c) (UnsafeMutablePointer<ProcessSerialNumber>, CGWindowID, UInt32) -> Int32
    private static let sky = dlopen("/System/Library/PrivateFrameworks/SkyLight.framework/SkyLight", RTLD_NOW)
    private static func find<T>(_ name: String, _ kind: T.Type) -> T? { (dlsym(dlopen(nil, RTLD_NOW), name) ?? dlsym(sky, name)).map { unsafeBitCast($0, to: kind) } }
    private static let windowID = find("_AXUIElementGetWindow", WindowID.self)
    private static let conn = find("CGSMainConnectionID", Conn.self)
    private static let homes = find("CGSCopySpacesForWindows", Homes.self)
    private static let serial = find("GetProcessForPID", Serial.self)
    private static let front = find("_SLPSSetFrontProcessWithOptions", Front.self)
    private typealias Token = @convention(c) (CFData) -> Unmanaged<AXUIElement>?
    private typealias Grab = @convention(c) (Int32, UnsafePointer<CGWindowID>, UInt32, UInt32) -> Unmanaged<CFArray>?
    private static let token = find("_AXUIElementCreateWithRemoteToken", Token.self)
    private static let grab = find("SLSHWCaptureWindowList", Grab.self)

    static func pick(_ known: [Pane], _ glass: [Glass], app: String, isTrusted: Bool, canName: Bool = false) -> [Pane] {
        let have = Set(known.map(\.id))
        let rest = glass.filter { g in
            !have.contains(g.id) && g.homes > 0 && g.size.width >= 160 && g.size.height >= 130 && (!isTrusted || !g.isOn) && !(canName && g.name.isEmpty)
        }
        return (known + rest.map { Pane(id: $0.id, title: $0.name, frame: CGRect(origin: $0.at, size: $0.size)) }).map { p in
            var p = p; if p.title.isEmpty { p.title = app }; return p
        }
    }
    static func next(_ ids: [CGWindowID], after now: CGWindowID?, _ step: Int, isFront: Bool) -> CGWindowID? {
        guard !ids.isEmpty else { return nil }
        let at = now.flatMap { ids.firstIndex(of: $0) }
        guard isFront else { return at.map { ids[$0] } ?? ids[0] }
        guard let at else { return ids[0] }
        return ids.count < 2 ? nil : ids[((at + step) % ids.count + ids.count) % ids.count]
    }

    func load(_ path: String, _ done: @escaping (PaneSet) -> Void) {
        guard let i = Apps.shared.info(path) else { done(PaneSet()); return }
        let name = Apps.shared.name(path), canSee = ScreenAccess.shared.granted, desks = Place.desks()
        Self.queue.async {
            let isTrusted = AXIsProcessTrusted(), known = Self.known(i.pid), glass = Self.glass([i.pid])
            var set = PaneSet(path: path, pid: i.pid, list: Self.pick(known ?? [], glass, app: name, isTrusted: known != nil, canName: canSee), canSee: canSee, canMove: isTrusted)
            if isTrusted { set.pairs = Self.partners(i.pid, desks) }
            Peek.log.notice("list known \(known?.count ?? -1), glass \(glass.filter { $0.homes > 0 }.count), shown \(set.list.count)")
            DispatchQueue.main.async {
                done(set)
                guard canSee, !set.list.isEmpty else { return }
                let box = PaneCard.box(set.list.count), start = CACurrentMediaTime()
                Task { @MainActor in
                    await Self.shoot(set.list.prefix(Self.most).map(\.id), box) { id, image in
                        self.keep(id, image)
                        if let n = self.now.list.firstIndex(where: { $0.id == id }) { self.now.list[n].image = image }
                    }
                    Peek.log.notice("pictures \(Int((CACurrentMediaTime() - start) * 1000)) ms")
                }
            }
        }
    }
    func take(_ set: PaneSet) {
        var set = set
        for n in set.list.indices { if let k = kept.first(where: { $0.id == set.list[n].id }) { set.list[n].image = k.image } }
        now = set; mark = nil
    }
    private func keep(_ id: CGWindowID, _ image: NSImage) { kept = kept.filter { $0.id != id }.suffix(23) + [(id, image)] }

    private static func windows(_ pid: pid_t) -> [AXUIElement]? {
        guard AXIsProcessTrusted() else { return nil }
        let el = AXUIElementCreateApplication(pid); AXUIElementSetMessagingTimeout(el, 0.25)
        var v: CFTypeRef?
        switch AXUIElementCopyAttributeValue(el, kAXWindowsAttribute as CFString, &v) {
        case .success: return v as? [AXUIElement] ?? []
        case .noValue: return []
        default: return nil
        }
    }
    static func known(_ pid: pid_t) -> [Pane]? {
        guard let windowID, let all = windows(pid) else { return nil }
        return all.compactMap { w in
            var id: CGWindowID = 0
            guard windowID(w, &id) == 0, id != 0 else { return nil }
            let title: String = Apps.ax(w, kAXTitleAttribute) ?? "", role: String = Apps.ax(w, kAXSubroleAttribute) ?? ""
            guard !title.isEmpty || role == kAXStandardWindowSubrole || role == kAXDialogSubrole else { return nil }
            return Pane(id: id, title: title, isResting: (Apps.ax(w, kAXMinimizedAttribute) as Bool?) ?? false, el: w, frame: Room.frame(w) ?? .zero)
        }
    }
    static func standing(_ pid: pid_t) -> Int? {
        windows(pid).map { $0.count + pick([], glass([pid]), app: "", isTrusted: true, canName: CGPreflightScreenCaptureAccess()).count }
    }
    private static func far(_ id: CGWindowID, _ pid: pid_t) -> AXUIElement? {
        guard let token, let windowID else { return nil }
        let end = CACurrentMediaTime() + 0.4
        var d = Data(count: 20)
        d.replaceSubrange(0..<4, with: withUnsafeBytes(of: pid) { Data($0) })
        d.replaceSubrange(8..<12, with: withUnsafeBytes(of: UInt32(0x636F636F)) { Data($0) })
        for n in UInt64(0)..<3000 {
            guard CACurrentMediaTime() < end else { return nil }
            d.replaceSubrange(12..<20, with: withUnsafeBytes(of: n) { Data($0) })
            var at: CGWindowID = 0
            guard let el = token(d as CFData)?.takeRetainedValue(), windowID(el, &at) == 0, at == id, (Apps.ax(el, kAXRoleAttribute) as String?) == kAXWindowRole else { continue }
            return el
        }
        return nil
    }
    private static func glass(_ pids: Set<pid_t>) -> [Glass] {
        let all = CGWindowListCopyWindowInfo([.optionAll, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]] ?? []
        return all.compactMap { w in
            guard let pid = w[kCGWindowOwnerPID as String] as? Int32, pids.contains(pid), (w[kCGWindowLayer as String] as? Int) == 0, (w[kCGWindowAlpha as String] as? Double ?? 1) > 0.05,
                  let id = w[kCGWindowNumber as String] as? CGWindowID, let b = w[kCGWindowBounds as String] as? NSDictionary, let f = CGRect(dictionaryRepresentation: b) else { return nil }
            let spaces = conn.flatMap { c in homes?(c(), 7, [id] as CFArray)?.takeRetainedValue() as? [Int] } ?? []
            return Glass(id: id, name: w[kCGWindowName as String] as? String ?? "", size: f.size, isOn: w[kCGWindowIsOnscreen as String] as? Bool ?? false, homes: spaces.count, at: f.origin)
        }
    }

    @MainActor private static func shoot(_ ids: [CGWindowID], _ box: CGSize, _ got: @escaping @MainActor (CGWindowID, NSImage) -> Void) async {
        let all = (try? await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: false))?.windows ?? []
        var left = Set(ids)
        await withTaskGroup(of: (CGWindowID, CGImage?).self) { g in
            for w in all where ids.contains(w.windowID) && w.frame.width > 1 && w.frame.height > 1 {
                let c = plan(w, min(box.width * 2 / w.frame.width, box.height * 2 / w.frame.height, 2))
                g.addTask { (w.windowID, try? await SCScreenshotManager.captureImage(contentFilter: SCContentFilter(desktopIndependentWindow: w), configuration: c)) }
            }
            for await (id, image) in g { if let image, !isBlank(image) { left.remove(id); got(id, NSImage(cgImage: image, size: NSSize(width: Double(image.width) / 2, height: Double(image.height) / 2))) } }
        }
        for id in ids where left.contains(id) {
            let image = await Task.detached { copy(id, box) }.value
            Peek.log.notice("second try, listed \(all.contains { $0.windowID == id }), got \(image != nil)")
            if let image { got(id, image) }
        }
    }
    private static func copy(_ id: CGWindowID, _ box: CGSize) -> NSImage? {
        guard let conn, let grab, let all = withUnsafePointer(to: id, { grab(conn(), $0, 1, 1 << 11 | 1 << 9) })?.takeRetainedValue() as? [CGImage], let i = all.first, i.width > 1, i.height > 1, !isBlank(i) else { return nil }
        let z = min(box.width * 2 / Double(i.width), box.height * 2 / Double(i.height), 1), size = CGSize(width: (Double(i.width) * z).rounded(), height: (Double(i.height) * z).rounded())
        guard let c = CGContext(data: nil, width: Int(size.width), height: Int(size.height), bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        c.interpolationQuality = .high; c.draw(i, in: CGRect(origin: .zero, size: size))
        return c.makeImage().map { NSImage(cgImage: $0, size: NSSize(width: size.width / 2, height: size.height / 2)) }
    }
    private static func plan(_ w: SCWindow, _ z: Double) -> SCStreamConfiguration {
        let c = SCStreamConfiguration()
        c.width = Int(w.frame.width * z); c.height = Int(w.frame.height * z); c.showsCursor = false; c.ignoreShadowsSingleWindow = true
        return c
    }
    @MainActor static func whole(_ id: CGWindowID) async -> (image: NSImage, frame: CGRect)? {
        guard ScreenAccess.shared.granted, let all = try? await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: false),
              let w = all.windows.first(where: { $0.windowID == id }), w.frame.width > 1, w.frame.height > 1 else { return nil }
        let filter = SCContentFilter(desktopIndependentWindow: w)
        guard let i = try? await SCScreenshotManager.captureImage(contentFilter: filter, configuration: plan(w, Double(max(1, filter.pointPixelScale)))), !isBlank(i) else { return nil }
        return (NSImage(cgImage: i, size: w.frame.size), w.frame)
    }
    static func onScreen(_ pid: pid_t) -> [CGWindowID] {
        let all = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]] ?? []
        return all.compactMap { w in
            guard w[kCGWindowOwnerPID as String] as? Int32 == pid, w[kCGWindowLayer as String] as? Int == 0, let b = w[kCGWindowBounds as String] as? NSDictionary,
                  let f = CGRect(dictionaryRepresentation: b), f.width >= 400, f.height >= 300 else { return nil }
            return w[kCGWindowNumber as String] as? CGWindowID
        }
    }
    @MainActor static func frame(_ id: CGWindowID) async -> CGImage? {
        let all = (try? await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: true))?.windows ?? []
        if let w = all.first(where: { $0.windowID == id }), w.frame.width > 1,
           let i = try? await SCScreenshotManager.captureImage(contentFilter: SCContentFilter(desktopIndependentWindow: w), configuration: plan(w, min(2, 1280 / w.frame.width))), !isBlank(i) { return i }
        return await Task.detached { copy(id, CGSize(width: 640, height: 640)) }.value?.cgImage(forProposedRect: nil, context: nil, hints: nil)
    }
    static func isBlank(_ i: CGImage) -> Bool {
        var px = [UInt8](repeating: 0, count: 16 * 16 * 4)
        px.withUnsafeMutableBytes { b in
            let c = CGContext(data: b.baseAddress, width: 16, height: 16, bitsPerComponent: 8, bytesPerRow: 64, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
            c?.draw(i, in: CGRect(x: 0, y: 0, width: 16, height: 16))
        }
        return stride(from: 3, to: px.count, by: 4).allSatisfy { px[$0] < 8 }
    }

    func open(_ p: Pane, then: (() -> Void)? = nil) {
        let pid = now.pid; Peek.shared.hide(now: true)
        Self.queue.async {
            Self.raise(p.el, p.id, pid)
            if let then { DispatchQueue.main.asyncAfter(deadline: .now() + 0.3, execute: then) }
        }
    }
    func give(_ p: Pane, _ files: [URL]) {
        let path = now.path
        open(p) { Apps.shared.open(path, files: files) }
    }
    private static func raise(_ el: AXUIElement?, _ id: CGWindowID, _ pid: pid_t, alone: Bool = false) {
        if let el {
            AXUIElementSetAttributeValue(el, kAXMinimizedAttribute as CFString, kCFBooleanFalse)
            AXUIElementSetAttributeValue(el, kAXMainAttribute as CFString, kCFBooleanTrue)
            AXUIElementPerformAction(el, kAXRaiseAction as CFString)
        }
        DispatchQueue.main.async {
            if !alone { NSRunningApplication(processIdentifier: pid)?.bring() }
            guard el == nil || alone, let serial, let front else { return }
            var n = ProcessSerialNumber()
            if serial(pid, &n) == 0 { _ = front(&n, id, 0x200) }
        }
    }
    private static func reach(_ id: CGWindowID, _ pid: pid_t) -> AXUIElement? {
        if let el = known(pid)?.first(where: { $0.id == id })?.el { return el }
        raise(nil, id, pid)
        for _ in 0..<8 {
            Thread.sleep(forTimeInterval: 0.15)
            if let el = known(pid)?.first(where: { $0.id == id })?.el { return el }
        }
        return nil
    }

    private func move(_ p: Pane, _ goal: @escaping (CGRect) -> (to: CGRect, room: CGRect)?) {
        let pid = now.pid; Peek.shared.hide(now: true)
        Self.queue.async {
            guard let el = p.el ?? Self.reach(p.id, pid), let f = Room.frame(el), let g = goal(f) else { return }
            Place.put(el, g.to, in: g.room); Self.raise(el, p.id, pid)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { self.notice() }
        }
    }
    func stand(_ p: Pane, _ s: Stand) {
        let desks = Place.desks()
        move(p) { f in Place.home(f, desks).map { (Place.frame(s, f, in: $0.room), $0.room) } }
    }
    func send(_ p: Pane, to desk: Desk? = nil) {
        let desks = Place.desks()
        move(p) { f in
            guard let at = Place.home(f, desks).flatMap({ desks.firstIndex(of: $0) }) else { return nil }
            let d = desk ?? desks[(at + 1) % desks.count]
            return (d.room, d.room)
        }
    }
    func drop(_ p: Pane, _ goal: CGRect, in room: CGRect) { move(p) { _ in (goal, room) } }

    func close(_ p: Pane) {
        let path = now.path, pid = now.pid
        Self.queue.async {
            guard let el = p.el ?? Self.far(p.id, pid) ?? Self.reach(p.id, pid), let b: AXUIElement = Apps.ax(el, kAXCloseButtonAttribute) else { return }
            AXUIElementPerformAction(b, kAXPressAction as CFString)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                self.load(path) { set in
                    guard self.now.path == path else { return }
                    if set.list.isEmpty { Peek.shared.hide() } else { self.take(set) }
                }
            }
        }
    }

    func turn(_ path: String, _ step: Int) {
        guard !isTurning, let i = Apps.shared.info(path) else { return }
        let isFront = i.pid == NSWorkspace.shared.frontmostApplication?.processIdentifier && !i.hidden
        isTurning = true
        Self.queue.async {
            let list = (Self.known(i.pid) ?? []).filter { !$0.isResting }.sorted { $0.id < $1.id }
            var at: CGWindowID = 0
            if let main: AXUIElement = Apps.ax(AXUIElementCreateApplication(i.pid), kAXMainWindowAttribute) { _ = Self.windowID?(main, &at) }
            let next = Self.next(list.map(\.id), after: at, step, isFront: isFront)
            if let p = list.first(where: { $0.id == next }) { Self.raise(p.el, p.id, i.pid) }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) { self.isTurning = false; if self.now.path == path { self.mark = next ?? at } }
        }
    }

    func notice() {
        guard Store.shared.config.showPanes, AXIsProcessTrusted() else { return }
        let desks = Place.desks()
        Self.queue.async { _ = Self.spot(desks) }
    }
    private static func spot(_ desks: [Desk]) -> [Pair] {
        let all = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]] ?? []
        let front = all.compactMap { w -> Half? in
            guard (w[kCGWindowLayer as String] as? Int) == 0, (w[kCGWindowAlpha as String] as? Double ?? 1) > 0.05, let pid = w[kCGWindowOwnerPID as String] as? Int32, pid != getpid(),
                  let id = w[kCGWindowNumber as String] as? CGWindowID, let b = w[kCGWindowBounds as String] as? NSDictionary, let f = CGRect(dictionaryRepresentation: b), f.width >= 160, f.height >= 130 else { return nil }
            return Half(id: id, pid: pid, frame: f)
        }
        let found = Pair.find(front, desks)
        pairs = Pair.remember(found, in: pairs)
        return found
    }
    private static func partners(_ pid: pid_t, _ desks: [Desk]) -> [Pair] {
        let seen = spot(desks), mine = pairs.filter { [$0.left.pid, $0.right.pid].contains(pid) && !seen.contains($0) }
        guard !mine.isEmpty else { return [] }
        let alive = Set(glass(Set(mine.flatMap { [$0.left.pid, $0.right.pid] })).filter { $0.homes > 0 }.map(\.id))
        pairs.removeAll { p in mine.contains(p) && !alive.isSuperset(of: [p.left.id, p.right.id]) }
        return mine.filter { pairs.contains($0) }
    }
    func bring(_ pair: Pair) {
        let desks = Place.desks(); Peek.shared.hide(now: true)
        Self.queue.async {
            for h in [pair.right, pair.left] {
                guard let el = Self.reach(h.id, h.pid) else { continue }
                Place.put(el, h.frame, in: Place.home(h.frame, desks)?.room)
                Self.raise(el, h.id, h.pid, alone: true); Thread.sleep(forTimeInterval: 0.15)
            }
        }
    }
}
