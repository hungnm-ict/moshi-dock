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
    static let queue = DispatchQueue(label: "moshidock.glass")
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

    static func pick(_ known: [Pane], _ glass: [Glass], app: String, isTrusted: Bool) -> [Pane] {
        let have = Set(known.map(\.id))
        let rest = glass.filter { g in
            !have.contains(g.id) && g.homes > 0 && g.size.width >= 160 && g.size.height >= 130 && (!isTrusted || !g.isOn)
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
            let isTrusted = AXIsProcessTrusted()
            var set = PaneSet(path: path, pid: i.pid, list: Self.pick(Self.known(i.pid) ?? [], Self.glass([i.pid]), app: name, isTrusted: isTrusted), canSee: canSee, canMove: isTrusted)
            if isTrusted { set.pairs = Self.partners(i.pid, desks) }
            DispatchQueue.main.async {
                for n in set.list.indices { set.list[n].image = self.kept.first { $0.id == set.list[n].id }?.image }
                guard canSee, !set.list.isEmpty else { done(set); return }
                var isSent = false
                let send = { if !isSent { isSent = true; done(set) } }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.25, execute: send)
                let box = PaneCard.box(set.list.count)
                Task { @MainActor in
                    await Self.shoot(set.list.prefix(Self.most).map(\.id), box) { id, image in
                        self.keep(id, image)
                        if let n = set.list.firstIndex(where: { $0.id == id }) { set.list[n].image = image }
                        if isSent, self.now.pid == set.pid, let n = self.now.list.firstIndex(where: { $0.id == id }) { self.now.list[n].image = image }
                    }
                    send()
                }
            }
        }
    }
    func take(_ set: PaneSet) { now = set; mark = nil }
    private func keep(_ id: CGWindowID, _ image: NSImage) { kept = kept.filter { $0.id != id }.suffix(11) + [(id, image)] }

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
        windows(pid).map { $0.count + pick([], glass([pid]), app: "", isTrusted: true).count }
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
        guard let all = try? await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: false) else { return }
        await withTaskGroup(of: (CGWindowID, CGImage?).self) { g in
            for w in all.windows where ids.contains(w.windowID) && w.frame.width > 1 && w.frame.height > 1 {
                let c = plan(w, min(box.width * 2 / w.frame.width, box.height * 2 / w.frame.height, 2))
                g.addTask { (w.windowID, try? await SCScreenshotManager.captureImage(contentFilter: SCContentFilter(desktopIndependentWindow: w), configuration: c)) }
            }
            for await (id, image) in g { if let image, !isBlank(image) { got(id, NSImage(cgImage: image, size: NSSize(width: Double(image.width) / 2, height: Double(image.height) / 2))) } }
        }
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
        guard let el = p.el else { return }
        let path = now.path
        Self.queue.async {
            guard let b: AXUIElement = Apps.ax(el, kAXCloseButtonAttribute) else { return }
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
