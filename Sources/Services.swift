import AppKit
import SwiftUI
import EventKit
import IOKit.ps
import Carbon.HIToolbox
import ApplicationServices
import Observation

// MARK: - Ứng dụng

@Observable final class Apps {
    static let shared = Apps()
    struct Info: Equatable { var path: String; var name: String; var bundleID: String?; var pid: pid_t; var hidden: Bool }
    var running: [Info] = []
    var frontPID: pid_t = 0
    var badges: [String: String] = [:]
    @ObservationIgnored private var icons: [String: NSImage] = [:]
    @ObservationIgnored private var names: [String: String] = [:]
    @ObservationIgnored private var badgeTimer: Timer?
    /// Gọi khi một app có thêm thông báo, và khi một app được đưa lên trước.
    @ObservationIgnored var onRing: ((String) -> Void)?
    @ObservationIgnored var onFront: ((String) -> Void)?
    @ObservationIgnored private var known: [String: String] = [:]
    @ObservationIgnored private var calmUntil = Date.distantPast
    @ObservationIgnored private var dockPID: pid_t = 0
    private static let log = ProcessInfo.processInfo.environment["DOCK_LOG"] != nil

    init() {
        let c = NSWorkspace.shared.notificationCenter
        for n in [NSWorkspace.didLaunchApplicationNotification, NSWorkspace.didTerminateApplicationNotification, NSWorkspace.didActivateApplicationNotification,
                  NSWorkspace.didHideApplicationNotification, NSWorkspace.didUnhideApplicationNotification] {
            c.addObserver(forName: n, object: nil, queue: .main) { [weak self] _ in self?.refresh() }
        }
        refresh()
    }
    func refresh() {
        let list = NSWorkspace.shared.runningApplications.filter { $0.activationPolicy == .regular && $0.bundleURL != nil && !$0.isTerminated }
            .map { Info(path: $0.bundleURL!.path, name: $0.localizedName ?? "", bundleID: $0.bundleIdentifier, pid: $0.processIdentifier, hidden: $0.isHidden) }
        if list != running { running = list }
        let f = NSWorkspace.shared.frontmostApplication?.processIdentifier ?? 0
        if f != frontPID { frontPID = f; if let p = list.first(where: { $0.pid == f })?.path { onFront?(p) } }
    }
    func info(_ path: String) -> Info? { running.first { $0.path == path } }

    @ObservationIgnored private var pixels: [ObjectIdentifier: NSImage] = [:]
    func icon(_ path: String) -> NSImage {
        if let i = icons[path] { return i }
        let img = Self.bitmap(NSWorkspace.shared.icon(forFile: path)); icons[path] = img
        return img
    }
    /// Vẽ sẵn một bitmap 256 px để phóng to thu nhỏ không phải giải mã lại.
    static func bitmap(_ src: NSImage) -> NSImage {
        guard let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 256, pixelsHigh: 256, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0) else { return src }
        rep.size = NSSize(width: 128, height: 128)
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep); NSGraphicsContext.current?.imageInterpolation = .high
        src.draw(in: NSRect(x: 0, y: 0, width: 128, height: 128))
        NSGraphicsContext.restoreGraphicsState()
        let out = NSImage(size: rep.size); out.addRepresentation(rep); return out
    }
    func name(_ path: String) -> String {
        if let n = names[path] { return n }
        var n = FileManager.default.displayName(atPath: path)
        if n.hasSuffix(".app") { n.removeLast(4) }
        names[path] = n; return n
    }
    func open(_ path: String, files: [URL] = [], newInstance: Bool = false) {
        let cfg = NSWorkspace.OpenConfiguration(); cfg.activates = true; cfg.createsNewApplicationInstance = newInstance
        let u = URL(fileURLWithPath: path)
        let done: (NSRunningApplication?, Error?) -> Void = { _, e in if e != nil { DispatchQueue.main.async { NSSound.beep() } } }
        if files.isEmpty { NSWorkspace.shared.openApplication(at: u, configuration: cfg, completionHandler: done) }
        else { NSWorkspace.shared.open(files, withApplicationAt: u, configuration: cfg, completionHandler: done) }
    }
    enum Press { case open, tuck, untuck, hide }
    @ObservationIgnored private var tucked: [pid_t: [AXUIElement]] = [:]
    @ObservationIgnored private var opened: (path: String, at: Date) = ("", .distantPast)
    private static let panes = DispatchQueue(label: "moshidock.panes")

    static func answer(isFront: Bool, isTrusted: Bool, hasGlass: Bool, standing: Int, resting: Int) -> Press {
        guard isTrusted else { return isFront && hasGlass ? .hide : .open }
        if standing > 0 { return isFront ? .tuck : .open }
        return resting > 0 ? .untuck : .open
    }
    func press(_ path: String) {
        let now = Date()
        guard Store.shared.config.tuckOnPress, let i = info(path) else { opened = (path, now); open(path); return }
        let isFront = i.pid == NSWorkspace.shared.frontmostApplication?.processIdentifier && !i.hidden, kept = tucked[i.pid] ?? []
        if Self.log { print("BAM", i.name, "| phía trước:", isFront, "| dock nhớ:", i.pid == frontPID, "| đã thu:", kept.count); fflush(stdout) }
        if isFront, opened.path == path, now.timeIntervalSince(opened.at) < NSEvent.doubleClickInterval { return }
        if !isFront, kept.isEmpty || i.hidden { opened = (path, now); open(path); return }
        Self.panes.async {
            let el = AXUIElementCreateApplication(i.pid); AXUIElementSetMessagingTimeout(el, 0.4)
            let isTrusted = AXIsProcessTrusted(), all = (Self.ax(el, kAXWindowsAttribute) as [AXUIElement]?) ?? []
            let standing = all.filter { (Self.ax($0, kAXMinimizedAttribute) as Bool?) == false && (Self.ax($0, "AXFullScreen") as Bool?) != true }
            let resting = kept.filter { (Self.ax($0, kAXMinimizedAttribute) as Bool?) == true }
            let step = Self.answer(isFront: isFront, isTrusted: isTrusted, hasGlass: isTrusted || Self.hasGlass(i.pid), standing: standing.count, resting: resting.count)
            if Self.log { print("CUA SO", all.count, "| đang hiện:", standing.count, "| đang thu:", resting.count, "|", step); fflush(stdout) }
            switch step {
            case .tuck:
                let done = standing.filter { AXUIElementSetAttributeValue($0, kAXMinimizedAttribute as CFString, kCFBooleanTrue) == .success }
                DispatchQueue.main.async { if done.isEmpty { self.app(path)?.hide() } else { self.tucked[i.pid] = done } }
            case .untuck:
                for w in resting.reversed() { AXUIElementSetAttributeValue(w, kAXMinimizedAttribute as CFString, kCFBooleanFalse) }
                if let first = resting.first { AXUIElementPerformAction(first, kAXRaiseAction as CFString) }
                AXUIElementSetAttributeValue(el, kAXFrontmostAttribute as CFString, kCFBooleanTrue)
                DispatchQueue.main.async { self.tucked[i.pid] = nil }
            case .hide: DispatchQueue.main.async { self.app(path)?.hide() }
            case .open: DispatchQueue.main.async { self.tucked[i.pid] = nil; self.opened = (path, now); self.open(path) }
            }
        }
    }
    private static func hasGlass(_ pid: pid_t) -> Bool {
        let list = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]] ?? []
        return list.contains { ($0[kCGWindowOwnerPID as String] as? Int32) == pid && ($0[kCGWindowLayer as String] as? Int) == 0 }
    }
    func app(_ path: String) -> NSRunningApplication? { info(path).flatMap { NSRunningApplication(processIdentifier: $0.pid) } }

    // Trợ năng: số thông báo và danh sách cửa sổ.
    static func ax<T>(_ e: AXUIElement, _ k: String) -> T? {
        var v: CFTypeRef?; guard AXUIElementCopyAttributeValue(e, k as CFString, &v) == .success else { return nil }
        return v as? T
    }
    func setBadges(_ on: Bool) {
        badgeTimer?.invalidate(); badgeTimer = nil
        guard on else { badges = [:]; known = [:]; dockPID = 0; return }
        badgeTimer = .scheduledTimer(withTimeInterval: 1.5, repeats: true) { [weak self] _ in self?.readBadges() }
        badgeTimer?.tolerance = 0.3; readBadges()
    }
    /// Chẩn đoán: quyền Trợ năng và các số mà Dock macOS đang báo.
    static func badgeReport() -> String {
        var o = "trusted \(AXIsProcessTrusted())\n"
        guard let dock = NSRunningApplication.runningApplications(withBundleIdentifier: "com.apple.dock").first else { return o + "no dock" }
        let el = AXUIElementCreateApplication(dock.processIdentifier); var v: CFTypeRef?
        o += "children err \(AXUIElementCopyAttributeValue(el, kAXChildrenAttribute as CFString, &v).rawValue)\n"
        for l in (v as? [AXUIElement]) ?? [] { for i in (ax(l, kAXChildrenAttribute) as [AXUIElement]?) ?? [] {
            var s: CFTypeRef?; let e = AXUIElementCopyAttributeValue(i, "AXStatusLabel" as CFString, &s).rawValue
            o += "\((ax(i, kAXTitleAttribute) as String?) ?? "-") | \(e) \(s.map { "\($0)" } ?? "nil") | \((ax(i, kAXURLAttribute) as URL?)?.path ?? "nil")\n" } }
        return o
    }
    @ObservationIgnored private var reading = false
    /// Hỏi Dock macOS ở luồng khác: nếu nó trả lời chậm thì hoạt cảnh vẫn mượt.
    func readBadges() {
        guard !reading else { return }; reading = true
        DispatchQueue.global(qos: .utility).async { let r = Self.fetchBadges(); DispatchQueue.main.async { self.reading = false; if self.badgeTimer != nil, let r { self.took(r.0, r.1) } } }
    }
    /// Nhận số mới. Lần đọc đầu, lúc Dock macOS vừa khởi động lại hoặc app vừa mở thì chỉ ghi nhớ, không cho nhảy.
    func took(_ now: [String: String], _ pid: pid_t, at t: Date = Date()) {
        if pid != dockPID { dockPID = pid; calmUntil = t.addingTimeInterval(10) }
        if now != badges { badges = now }
        if t < calmUntil { known.merge(now) { $1 }; return }
        let new = Bell.fresh(known, now) { p in
            guard let i = self.info(p) else { return false }
            return i.pid == self.frontPID || (NSRunningApplication(processIdentifier: i.pid)?.launchDate).map { t.timeIntervalSince($0) < 15 } ?? false
        }
        if Self.log, now != known { for (p, v) in now where known[p] != v { print("SO", p, known[p] ?? "-", "->", v, "| đang mở:", info(p) != nil, "| phía trước:", info(p)?.pid == frontPID, "| nhảy:", new.contains(p)); fflush(stdout) } }
        known = now
        if Store.shared.config.ring { new.forEach { onRing?($0) } }
    }
    private static func fetchBadges() -> ([String: String], pid_t)? {
        guard AXIsProcessTrusted(), let dock = NSRunningApplication.runningApplications(withBundleIdentifier: "com.apple.dock").first else { return nil }
        let el = AXUIElementCreateApplication(dock.processIdentifier); AXUIElementSetMessagingTimeout(el, 0.3)
        var out: [String: String] = [:], seen = 0
        for list in (Self.ax(el, kAXChildrenAttribute) as [AXUIElement]?) ?? [] {
            for item in (Self.ax(list, kAXChildrenAttribute) as [AXUIElement]?) ?? [] {
                seen += 1; if let s: String = Self.ax(item, "AXStatusLabel"), !s.isEmpty, let u: URL = Self.ax(item, kAXURLAttribute) { out[u.path] = s }
            }
        }
        return seen == 0 ? nil : (out, dock.processIdentifier)      // Dock đang khởi động thì chưa có mục nào
    }
    func windows(_ pid: pid_t) -> [(String, AXUIElement)] {
        guard AXIsProcessTrusted() else { return [] }
        let el = AXUIElementCreateApplication(pid); AXUIElementSetMessagingTimeout(el, 0.25)
        return ((Self.ax(el, kAXWindowsAttribute) as [AXUIElement]?) ?? []).compactMap { w in
            guard let t: String = Self.ax(w, kAXTitleAttribute), !t.isEmpty else { return nil }; return (t, w)
        }
    }
}

// MARK: - AppleScript

enum Script {
    static let queue = DispatchQueue(label: "moshidock.script")
    static let log = ProcessInfo.processInfo.environment["DOCK_LOG"] != nil
    static func run(_ src: String, _ done: ((NSAppleEventDescriptor?) -> Void)? = nil) {
        queue.async {
            var err: NSDictionary?
            let r = NSAppleScript(source: src)?.executeAndReturnError(&err)
            if log, let err { print("LOI SCRIPT", err[NSAppleScript.errorNumber] ?? "", err[NSAppleScript.errorMessage] ?? ""); fflush(stdout) }
            DispatchQueue.main.async { done?(err == nil ? r : nil) }
        }
    }
    /// 0 là đã cho phép, -1744 là chưa hỏi, -1743 là bị từ chối.
    static func permission(_ bundleID: String, ask: Bool, _ done: @escaping (OSStatus) -> Void) {
        queue.async {
            let t = NSAppleEventDescriptor(bundleIdentifier: bundleID)
            let s = AEDeterminePermissionToAutomateTarget(t.aeDesc, typeWildCard, typeWildCard, ask)
            DispatchQueue.main.async { done(s) }
        }
    }
}

// MARK: - Nhạc

@Observable final class Music {
    static let shared = Music()
    struct Source: Equatable {
        var id: String; var site = ""
        static let spotify = Source(id: "com.spotify.client"), apple = Source(id: "com.apple.Music")
        var kind: Player.Kind { Player.kind(id) ?? .window }
        var app: String { self == .spotify ? "Spotify" : self == .apple ? tr("Nhạc", "Music") : Player.url(id)?.deletingPathExtension().lastPathComponent ?? tr("trình phát", "the player") }
        var name: String { site.isEmpty ? app : tr("\(site), trong \(app)", "\(site) in \(app)") }
    }
    struct Line: Identifiable { var id: Int; var t: Double; var text: String }

    var title = ""
    var artist = ""
    var album = ""
    var duration = 0.0
    var position = 0.0
    var stamp = Date()
    var playing = false
    var source: Source?
    var art: NSImage?
    var allowed = false
    var lyrics: [Line] = []
    var lyricState = ""
    var mood: NSImage?
    var hue: Color?
    var rate = 1.0
    var can: Set<Int> = []
    private(set) var isFed = false
    var canSkip: Bool { !isFed || can.contains(NowFeed.Order.next.rawValue) }
    var canGoBack: Bool { !isFed || can.contains(NowFeed.Order.previous.rawValue) }
    var canSeek: Bool { duration > 0 && (!isFed || can.contains(NowFeed.Order.seek.rawValue)) }
    @ObservationIgnored private var coverTitle = ""
    @ObservationIgnored private var artKey = ""
    @ObservationIgnored private var kept: [(of: String, image: NSImage, isStill: Bool)] = []
    @ObservationIgnored private var isStill = false
    @ObservationIgnored private var watching: Task<Void, Never>?
    @ObservationIgnored private var watched = ""
    @ObservationIgnored private var tab = ""
    @ObservationIgnored private var seen: Set<String> = []
    @ObservationIgnored private var ears = ("", 0)
    @ObservationIgnored private var reading = false

    var now: Double { max(0, min(duration > 0 ? duration : .infinity, position + (playing ? Date().timeIntervalSince(stamp) * rate : 0))) }
    var hasTrack: Bool { !title.isEmpty }
    var under: String { !artist.isEmpty ? artist : duration > 0 ? VN.left(duration - now) : source?.app ?? "" }

    func take(_ item: NowItem?) {
        guard let n = item, !n.title.isEmpty else { lost(); return }
        isFed = true; allowed = true; tab = ""; raw = ""
        let from = Source(id: n.app), name = Player.site("https://" + n.artist).map { Player.clean(n.title, $0) } ?? (n.artist.isEmpty ? Still.name(n.title) : nil) ?? n.title
        if source != from { source = from }
        if name != title || n.artist != artist || n.album != album { setTrack(name, n.artist, n.album) }
        if coverTitle != n.title { coverTitle = n.title; artKey = "fed"; let old = kept.first { $0.of == coverTitle + "\n" + artist }; paint(old?.image); isStill = old?.isStill ?? false }
        duration = n.duration; can = Set(n.can); rate = n.rate > 0 ? n.rate : 1
        position = n.elapsed; stamp = n.at > 0 ? Date(timeIntervalSince1970: n.at) : Date()
        if playing != n.playing { playing = n.playing }
        watch()
    }
    private func watch() {
        guard isFed, playing, art == nil, let id = source?.id, Player.chromium.contains(id) || Player.gecko.contains(id) || id == "com.apple.Safari" else { watching?.cancel(); watching = nil; return }
        guard watching == nil || watched != coverTitle else { return }
        watching?.cancel(); watched = coverTitle
        let name = coverTitle
        watching = Task { @MainActor [weak self] in
            for wait in [4.0, 4, 6, 10, 15, 30, 60, 60, 120, 120] {
                try? await Task.sleep(for: .seconds(wait))
                guard !Task.isCancelled else { return }
                let got = await Still.take(id)
                guard !Task.isCancelled, let self else { return }
                Peek.log.notice("still: taken \(got != nil)")
                if let got { self.still(got, of: name); return }
            }
        }
    }
    func still(_ image: NSImage, of name: String) {
        guard isFed, name == coverTitle, art == nil else { return }
        keep(image, isStill: true)
    }
    private func keep(_ image: NSImage, isStill: Bool) {
        paint(image); self.isStill = isStill
        let key = coverTitle + "\n" + artist
        kept = kept.filter { $0.of != key }.suffix(5) + [(key, image, isStill)]
    }
    private func isBadge(_ image: NSImage) -> Bool {
        guard let id = source?.id, Player.kind(id) == .chromium, let i = image.cgImage(forProposedRect: nil, context: nil, hints: nil), i.width == 256, i.height == 256 else { return false }
        let b = NSBitmapImageRep(cgImage: i)
        return [(2, 2), (253, 2), (2, 253), (253, 253)].allSatisfy { x, y in
            guard let c = b.colorAt(x: x, y: y)?.usingColorSpace(.sRGB) else { return false }
            return c.alphaComponent < 0.1 || min(c.redComponent, c.greenComponent, c.blueComponent) > 0.95
        }
    }
    func cover(_ image: NSImage, of name: String) {
        guard isFed, name == coverTitle, !isBadge(image) else { return }
        func wide(_ i: NSImage) -> Int { i.representations.map(\.pixelsWide).max() ?? 0 }
        if let old = art, !isStill, wide(old) >= wide(image) { return }
        keep(image, isStill: false); watch()
    }
    private func paint(_ image: NSImage?) {
        art = image
        let look = image.flatMap(CoverLook.init)
        mood = look?.mood; hue = look?.hue
    }
    func lost() { guard isFed else { return }; isFed = false; can = []; rate = 1; coverTitle = ""; clear(); watch() }

    init() {
        let c = DistributedNotificationCenter.default()
        c.addObserver(forName: .init("com.spotify.client.PlaybackStateChanged"), object: nil, queue: .main) { [weak self] n in self?.note(n.userInfo, .spotify) }
        c.addObserver(forName: .init("com.apple.Music.playerInfo"), object: nil, queue: .main) { [weak self] n in self?.note(n.userInfo, .apple) }
        NSWorkspace.shared.notificationCenter.addObserver(forName: NSWorkspace.didTerminateApplicationNotification, object: nil, queue: .main) { [weak self] n in
            guard let self, let a = n.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication, a.bundleIdentifier == self.source?.id else { return }
            self.clear()
        }
        for s in [Source.spotify, .apple] where isRunning(s) { refresh(s) }
    }
    private func isRunning(_ s: Source) -> Bool { !NSRunningApplication.runningApplications(withBundleIdentifier: s.id).isEmpty }

    private func note(_ i: [AnyHashable: Any]?, _ s: Source) {
        guard let i, !isFed else { return }
        let play = (i["Player State"] as? String) == "Playing"
        if !play && playing && source != s { return }
        source = s
        setTrack(i["Name"] as? String ?? "", i["Artist"] as? String ?? "", i["Album"] as? String ?? "")
        if let d = (i["Duration"] ?? i["Total Time"]) as? NSNumber { duration = d.doubleValue / 1000 }
        if let p = i["Playback Position"] as? NSNumber { position = p.doubleValue }
        playing = play; stamp = Date()
        refresh(s)
    }
    private func setTrack(_ t: String, _ a: String, _ al: String) {
        if t != title || a != artist { lyrics = []; lyricState = ""; position = 0; stamp = Date() }
        title = t; artist = a; album = al
    }
    func reveal() {
        guard let s = source, let app = Player.url(s.id) else { return }
        let isSafari = s.kind == .safari
        if isFed, isSafari || s.kind == .chromium, let word = title.replacingOccurrences(of: #" \((19|20)\d\d\)$"#, with: "", options: .regularExpression).components(separatedBy: CharacterSet(charactersIn: "\"\\\n\r")).max(by: { $0.count < $1.count }), word.count > 3 {
            Script.run("""
            tell application id "\(s.id)"
              repeat with w in windows
                set ts to \(isSafari ? "name" : "title") of tabs of w
                repeat with i from 1 to count ts
                  if (item i of ts) contains "\(word)" then
                    \(isSafari ? "set current tab of w to tab i of w" : "set active tab index of w to i")
                    set index of w to 1
                    return
                  end if
                end repeat
              end repeat
            end tell
            """) { _ in Apps.shared.open(app.path) }
            return
        }
        guard isSafari || s.kind == .chromium, allowed, !tab.isEmpty, !tab.contains("\""), !tab.contains("\\") else { Apps.shared.open(app.path); return }
        Script.run("""
        tell application id "\(s.id)"
          repeat with w in windows
            set us to URL of tabs of w
            repeat with i from 1 to count us
              if (item i of us) is "\(tab)" then
                \(isSafari ? "set current tab of w to tab i of w" : "set active tab index of w to i")
                set index of w to 1
                return
              end if
            end repeat
          end repeat
        end tell
        """) { _ in Apps.shared.open(app.path) }
    }
    private func clear() { playing = false; title = ""; artist = ""; album = ""; duration = 0; position = 0; paint(nil); artKey = ""; lyrics = []; tab = "" }

    // MARK: Trình duyệt và trình phát khác

    /// Chỉ Spotify và Nhạc có lời khớp theo giây.
    var hasLyrics: Bool { source == .spotify || source == .apple }
    var isDue: Bool { !playing || CACurrentMediaTime() - heardAt > 1.5 }
    @ObservationIgnored private var heardAt = 0.0
    /// Phải nghe thấy tiếng hai lần liền mới tính, để tiếng thông báo không bị nhầm là đang phát.
    func listen() {
        guard !asking, !isFed else { return }; asking = true; heardAt = CACurrentMediaTime()
        // Hỏi CoreAudio mất vài chục mili giây, làm ở luồng riêng để hoạt cảnh không khựng.
        Self.ear.async {
            let a = Player.audible(), run = a.isEmpty ? [] : Set(NSWorkspace.shared.runningApplications.compactMap(\.bundleIdentifier)), on = Set(a.compactMap { Player.owner($0, running: run) })
            DispatchQueue.main.async { self.asking = false; self.heard(on) }
        }
    }
    private static let ear = DispatchQueue(label: "moshidock.ear", qos: .utility)
    @ObservationIgnored private var asking = false
    private func heard(_ on: Set<String>) {
        if isFed { return }
        if playing, let s = source, s.kind == .script { ears = ("", 0); return }
        let cur = source?.kind == .script ? nil : source?.id
        guard let id = cur.flatMap({ on.contains($0) ? $0 : nil }) ?? on.sorted().first(where: { Player.kind($0).map { $0 != .script } ?? false }) else {
            ears = ("", 0); if playing, let s = source { playing = false; read(s.id, on: false) }; return
        }
        ears = (id, ears.0 == id ? ears.1 + 1 : 1)
        guard ears.1 >= 2 else { DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { self.listen() }; return }
        read(id, on: true)
    }
    private func read(_ id: String, on: Bool) {
        guard !reading, let kind = Player.kind(id), let app = NSRunningApplication.runningApplications(withBundleIdentifier: id).first else { return }
        if kind == .window {
            reading = true; let pid = app.processIdentifier
            Self.ear.async {
                let w = Player.windowTitle(pid)
                DispatchQueue.main.async { self.reading = false; let s = Source(id: id)
                    if Player.gecko.contains(id) { if let p = w.flatMap(Player.gecko) { self.show(p, s, on, "") } }
                    else { self.show(.init(site: "", title: w.flatMap { $0 == s.app ? nil : $0 } ?? tr("Đang phát", "Playing")), s, on, "") } }
            }
            return
        }
        reading = true
        Script.permission(id, ask: false) { st in
            if Script.log { print("QUYEN", id, st); fflush(stdout) }
            guard st == 0 else {
                self.reading = false
                // Chưa hỏi quyền thì chỉ báo là có tiếng, để người dùng bấm cho phép trong bảng.
                if st == -1744, on, !self.playing || self.source?.id == id { self.show(.init(site: "", title: tr("Đang phát", "Playing")), Source(id: id), on, ""); self.allowed = false }
                return
            }
            let src = kind == .vlc ? """
                tell application id "\(id)" to return (playing as text) & linefeed & (name of current item) & linefeed & (current time) & linefeed & (duration of current item)
                """ : kind == .quicktime ? """
                tell application id "\(id)" to tell document 1 to return (playing as text) & linefeed & name & linefeed & (current time) & linefeed & duration
                """ : Player.tabScript(id, safari: kind == .safari)
            Script.run(src) { d in
                let out = d?.stringValue ?? ""
                if Script.log { print("DOC", id, "có trả lời:", d != nil, "số tab nhạc:", out.split(separator: "\n").count, Player.pick(out, last: "")?.page.site ?? "không chọn được"); fflush(stdout) }
                if kind == .vlc || kind == .quicktime {
                    self.reading = false
                    let p = out.components(separatedBy: "\n"); guard p.count >= 4 else { if !on, self.source?.id == id { self.clear() }; return }
                    func num(_ x: String) -> Double { max(0, Double(x.replacingOccurrences(of: ",", with: ".")) ?? 0) }
                    self.show(.init(site: "", title: p[1]), Source(id: id), p[0] == "true", ""); self.position = num(p[2]); self.duration = num(p[3]); self.stamp = Date()
                    return
                }
                Self.ear.async {
                    let loud = kind == .chromium && on && Player.urls(out).count > 1 ? Player.loudTabs(app.processIdentifier) : []
                    DispatchQueue.main.async {
                        self.reading = false
                        if let t = Player.pick(out, last: self.tab, seen: self.seen, loud: loud) { self.show(t.page, Source(id: id, site: t.page.site), on, t.url) }
                        else if self.source?.id == id { self.clear(); for s in [Source.spotify, .apple] where self.isRunning(s) { self.refresh(s) } }
                        self.seen = Player.urls(out)
                    }
                }
            }
        }
    }
    private func show(_ p: Player.Page, _ s: Source, _ on: Bool, _ url: String) {
        if isFed { return }
        if playing, let c = source, c.kind == .script { return }       // Spotify vừa phát xen vào
        if s != source || p.title != raw || url != tab {
            source = s; tab = url; raw = p.title; setTrack(p.title, p.artist.isEmpty ? s.site.isEmpty ? s.app : s.site : p.artist, ""); duration = 0; paint(nil); artKey = p.title + url
            if let l = p.lookup { lookup(l, artKey, fill: p.artist.isEmpty) }
        }
        allowed = true; if playing != on { playing = on }
    }
    /// Thử giao diện mà không cần mở trình duyệt: DOCK_MEDIA="true⇥địa chỉ⇥tên tab".
    func demo(_ rows: String) { if let t = Player.pick(rows, last: "") { show(t.page, Source(id: "com.google.Chrome", site: t.page.site), true, t.url) } }
    @ObservationIgnored private var raw = ""
    /// Hỏi đúng trang đang phát về tên bài, tên kênh và ảnh bìa.
    private func lookup(_ l: String, _ key: String, fill: Bool) {
        guard let u = URL(string: l) else { return }
        URLSession.shared.dataTask(with: u) { d, _, _ in
            guard let d, let j = try? JSONSerialization.jsonObject(with: d) as? [String: Any] else { return }
            let t = j["title"] as? String ?? "", by = (j["author_name"] as? String ?? "").replacingOccurrences(of: " - Topic", with: "")
            DispatchQueue.main.async {
                // SoundCloud phát tiếp bài khác khi vẫn ở trang cũ: tên không khớp thì bỏ.
                guard self.artKey == key, fill || t.hasPrefix(self.title) else { return }
                if fill, !by.isEmpty { self.artist = by; if !t.isEmpty { self.title = t } }
                guard let a = (j["thumbnail_url"] as? String).flatMap(URL.init(string:)), a.scheme == "https", let h = a.host, ["ytimg.com", "sndcdn.com"].contains(where: { h.hasSuffix("." + $0) }) else { return }
                URLSession.shared.dataTask(with: a) { d, _, _ in let i = d.flatMap(NSImage.init(data:)); DispatchQueue.main.async { if self.artKey == key { self.paint(i) } } }.resume()
            }
        }.resume()
    }

    func refresh(_ s: Source? = nil, ask: Bool = false) {
        guard !isFed, let s = s ?? source, isRunning(s) else { return }
        guard s.kind == .script else { read(s.id, on: playing); return }
        Script.permission(s.id, ask: ask) { st in
            if s == self.source || self.source == nil { self.allowed = st == 0 }
            guard st == 0 else { return }
            let extra = s == .spotify ? "(artwork url of t) & linefeed & ((duration of t) / 1000)" : "\"\" & linefeed & (duration of t)"
            Script.run("""
            tell application id "\(s.id)"
              if player state is stopped then return ""
              set t to current track
              return (player state as text) & linefeed & (name of t) & linefeed & (artist of t) & linefeed & (album of t) & linefeed & player position & linefeed & \(extra)
            end tell
            """) { d in
                guard !self.isFed, let p = d?.stringValue?.components(separatedBy: "\n"), p.count >= 7 else { return }
                let play = p[0] == "playing"
                if self.source != nil, self.source != s, self.playing, !play { return }
                self.source = s; self.allowed = true
                self.setTrack(p[1], p[2], p[3])
                func num(_ x: String) -> Double { Double(x.replacingOccurrences(of: ",", with: ".")) ?? 0 }
                self.position = num(p[4]); self.duration = num(p[6]); self.stamp = Date(); self.playing = play
                self.loadArt(s, p[5])
            }
        }
    }
    private func loadArt(_ s: Source, _ url: String) {
        let key = title + artist + album
        guard key != artKey else { return }
        artKey = key; paint(nil)
        if s == .spotify, let u = URL(string: url), u.scheme == "https" {
            URLSession.shared.dataTask(with: u) { d, _, _ in
                let img = d.flatMap(NSImage.init(data:))
                DispatchQueue.main.async { if self.artKey == key { self.paint(img) } }
            }.resume()
        } else if s == .apple {
            Script.run("tell application id \"com.apple.Music\" to return raw data of artwork 1 of current track") { d in
                if self.artKey == key, let d { self.paint(NSImage(data: d.data)) }
            }
        }
    }
    func command(_ c: String) {
        if isFed {
            switch c {
            case "playpause": position = now; stamp = Date(); playing.toggle(); NowFeed.shared.order(.toggle)
            case "next track": NowFeed.shared.order(.next)
            default: NowFeed.shared.order(.previous)
            }
            return
        }
        if let s = source, hasTrack, isRunning(s), s.kind != .script { other(s, c); return }
        let s = source ?? (isRunning(.apple) && !isRunning(.spotify) ? .apple : .spotify)
        guard isRunning(s) else {
            if let u = NSWorkspace.shared.urlForApplication(withBundleIdentifier: s.id) { Apps.shared.open(u.path) }; return
        }
        source = s
        Script.permission(s.id, ask: true) { st in
            self.allowed = st == 0
            guard st == 0 else { return }
            Script.run("tell application id \"\(s.id)\" to \(c)") { _ in
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { self.refresh(s) }
            }
        }
    }
    private func other(_ s: Source, _ c: String) {
        let again = { DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { self.refresh(s) } }
        guard s.kind == .vlc || s.kind == .quicktime else {
            guard AXIsProcessTrusted() else { openPrivacy("Accessibility"); return }
            Player.key(c); if c == "playpause" { playing.toggle(); ears = ("", 0) } else { DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { self.refresh(s) } }
            return
        }
        let seek = c.hasPrefix("set player position to "), at = c.split(separator: " ").last ?? ""
        let v: String = if s.kind == .vlc { seek ? "set current time to \(at)" : c == "playpause" ? "play" : c == "next track" ? "next" : "previous" }
            else { seek ? "set current time of document 1 to \(at)" : c == "playpause" ? "\n" : c == "next track" ? "tell document 1 to set current time to duration" : "tell document 1 to set current time to 0" }
        Script.permission(s.id, ask: true) { st in
            self.allowed = st == 0; guard st == 0 else { return }
            Script.run(v.contains("\n") ? "tell application id \"\(s.id)\"\ntell document 1\nif playing then\npause\nelse\nplay\nend if\nend tell\nend tell" : "tell application id \"\(s.id)\" to \(v)") { _ in if c == "playpause" { self.playing.toggle() }; again() }
        }
    }
    func seek(_ t: Double) {
        let goal = t.clamped(0, max(0, duration - 0.5)); position = goal; stamp = Date()
        if isFed { NowFeed.shared.order(.seek, goal) } else { command("set player position to \(Int(goal))") }
    }

    func loadLyrics() {
        guard hasTrack, lyrics.isEmpty, lyricState != tr("Đang tìm lời…", "Looking for lyrics…") else { return }
        lyricState = tr("Đang tìm lời…", "Looking for lyrics…")
        let key = title + artist
        var c = URLComponents(string: "https://lrclib.net/api/get")!
        c.queryItems = [.init(name: "track_name", value: title), .init(name: "artist_name", value: artist), .init(name: "album_name", value: album)]
        if duration > 0 { c.queryItems?.append(.init(name: "duration", value: "\(Int(duration.rounded()))")) }
        c.percentEncodedQuery = c.percentEncodedQuery?.replacingOccurrences(of: "+", with: "%2B")
        URLSession.shared.dataTask(with: c.url!) { d, _, err in
            var out: [Line] = []
            if let d, let j = try? JSONSerialization.jsonObject(with: d) as? [String: Any], let s = j["syncedLyrics"] as? String {
                for l in s.split(separator: "\n") {
                    guard l.hasPrefix("["), let e = l.firstIndex(of: "]") else { continue }
                    let t = l[l.index(after: l.startIndex)..<e].split(separator: ":")
                    guard t.count == 2, let m = Double(t[0]), let sec = Double(t[1]) else { continue }
                    let text = l[l.index(after: e)...].trimmingCharacters(in: .whitespaces)
                    out.append(Line(id: out.count, t: m * 60 + sec, text: text.isEmpty ? "♪" : text))
                }
            }
            DispatchQueue.main.async {
                guard self.title + self.artist == key else { return }
                self.lyrics = out
                self.lyricState = err != nil ? tr("Không kết nối được tới kho lời bài hát.", "Could not reach the lyrics service.") : out.isEmpty ? tr("Chưa có lời đồng bộ cho bài này.", "No synced lyrics for this song.") : ""
            }
        }.resume()
    }
}

// MARK: - Lịch

@Observable final class Agenda {
    static let shared = Agenda()
    struct Item: Identifiable { var id: String; var title: String; var start: Date; var end: Date; var allDay: Bool; var color: Color }
    var items: [Item] = []
    var status = EKEventStore.authorizationStatus(for: .event)
    /// Từ macOS 14 gọi là fullAccess, trước đó là authorized; cùng một số.
    var granted: Bool { status.rawValue == 3 }
    @ObservationIgnored private let store = EKEventStore()

    init() {
        NotificationCenter.default.addObserver(forName: .EKEventStoreChanged, object: store, queue: .main) { [weak self] _ in self?.reload() }
        reload()
    }
    func ask() {
        if status == .notDetermined {
            let done: (Bool, Error?) -> Void = { _, _ in DispatchQueue.main.async { self.status = EKEventStore.authorizationStatus(for: .event); self.reload() } }
            store.requestFullAccessToEvents(completion: done)
        } else { openPrivacy("Calendars") }
    }
    func reload() {
        guard granted else { return }
        let now = Date(), end = Calendar.current.date(byAdding: .day, value: 14, to: now)!
        items = Array(between(now, end).prefix(30))
    }
    func between(_ from: Date, _ to: Date) -> [Item] {
        guard granted else { return [] }
        return store.events(matching: store.predicateForEvents(withStart: from, end: to, calendars: nil))
            .filter { $0.endDate > from }.sorted { $0.startDate < $1.startDate }
            .map { Item(id: ($0.eventIdentifier ?? "") + "\($0.startDate.timeIntervalSince1970)", title: $0.title ?? tr("Không tên", "Untitled"), start: $0.startDate, end: $0.endDate, allDay: $0.isAllDay, color: Color(nsColor: $0.calendar.color)) }
    }
    var next: Item? { let n = Date(); return items.first { !$0.allDay && $0.end > n } ?? items.first { $0.end > n } }

    private static let solar: Calendar = { var c = Calendar(identifier: .gregorian); c.timeZone = TimeZone(identifier: "Asia/Ho_Chi_Minh")!; return c }()
    static func lunarDay(_ d: Date) -> (day: Int, month: Int, leap: Bool) {
        let c = solar.dateComponents([.day, .month, .year], from: d)
        return Lunar.of(day: c.day!, month: c.month!, year: c.year!)
    }
    static func lunarNote(_ d: Date) -> String? {
        let l = lunarDay(d)
        guard !l.leap else { return l.day == 1 ? tr("Mùng 1", "First of the month") : l.day == 15 ? tr("Rằm", "Full moon") : nil }
        switch (l.day, l.month) {
        case (1...3, 1): return tr("Mùng \(l.day) Tết", "Tết, day \(l.day)")
        case (15, 1): return tr("Rằm tháng Giêng", "First full moon")
        case (10, 3): return tr("Giỗ Tổ", "Hùng Kings Day")
        case (5, 5): return tr("Tết Đoan Ngọ", "Đoan Ngọ")
        case (15, 7): return tr("Lễ Vu Lan", "Vu Lan")
        case (15, 8): return tr("Trung thu", "Mid-Autumn")
        case (23, 12): return tr("Ông Công Ông Táo", "Kitchen Gods Day")
        case (1, _): return tr("Mùng 1", "First of the month")
        case (15, _): return tr("Rằm", "Full moon")
        default: return isEve(d) ? tr("Giao thừa", "Tết Eve") : nil
        }
    }
    private static func isEve(_ d: Date) -> Bool { let l = lunarDay(d.addingTimeInterval(86400)); return l.day == 1 && l.month == 1 && !l.leap }
    static func lunarShort(_ d: Date) -> String { let l = lunarDay(d); return tr("âm \(l.day)/\(l.month)", "lunar \(l.day)/\(l.month)") }
}

func openPrivacy(_ pane: String) {
    NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_\(pane)")!)
}

// MARK: - Thời tiết

@Observable final class Weather {
    static let shared = Weather()
    struct Hour: Identifiable { var id: Int; var label: String; var temp: Double; var code: Int; var night: Bool; var rain = 0 }
    struct Day: Identifiable { var id: Int; var label: String; var lo: Double; var hi: Double; var code: Int; var rain: Int }
    var temp: Double?
    var feels = 0.0
    var humidity = 0
    var wind = 0.0
    var code = 0
    var night = false
    var hours: [Hour] = []
    var days: [Day] = []
    var sunrise = ""
    var sunset = ""
    var failed = false
    @ObservationIgnored private var city: City?
    @ObservationIgnored private var last = Date.distantPast

    func tick() {
        let c = Store.shared.config.city
        guard c != city || Date().timeIntervalSince(last) > (failed ? 120 : 1200) else { return }
        if c != city { temp = nil }
        city = c; last = Date()
        let u = "https://api.open-meteo.com/v1/forecast?latitude=\(c.lat)&longitude=\(c.lon)&current=temperature_2m,apparent_temperature,relative_humidity_2m,wind_speed_10m,weather_code,is_day&hourly=temperature_2m,weather_code,is_day,precipitation_probability&daily=weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max,sunrise,sunset&forecast_days=6&timezone=auto"
        URLSession.shared.dataTask(with: URL(string: u)!) { d, _, _ in
            let j = d.flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] }
            DispatchQueue.main.async { if self.city == c { self.parse(j) } }
        }.resume()
    }
    private func parse(_ j: [String: Any]?) {
        guard let cur = j?["current"] as? [String: Any], let hr = j?["hourly"] as? [String: Any], let dy = j?["daily"] as? [String: Any],
              let t = cur["temperature_2m"] as? Double, let nowS = cur["time"] as? String else { failed = true; return }
        func dbl(_ a: Any?) -> [Double] { (a as? [Any])?.map { ($0 as? NSNumber)?.doubleValue ?? 0 } ?? [] }
        failed = false; temp = t
        feels = (cur["apparent_temperature"] as? NSNumber)?.doubleValue ?? t
        humidity = (cur["relative_humidity_2m"] as? NSNumber)?.intValue ?? 0
        wind = (cur["wind_speed_10m"] as? NSNumber)?.doubleValue ?? 0
        code = (cur["weather_code"] as? NSNumber)?.intValue ?? 0
        night = (cur["is_day"] as? NSNumber)?.intValue == 0
        let times = hr["time"] as? [String] ?? [], ht = dbl(hr["temperature_2m"]), hc = dbl(hr["weather_code"]), hd = dbl(hr["is_day"]), hp = dbl(hr["precipitation_probability"])
        let from = times.firstIndex { $0 > nowS } ?? 0
        hours = (from..<max(from, min(from + 24, times.count, ht.count, hc.count, hd.count))).map { Hour(id: $0, label: "\(Int(times[$0].suffix(5).prefix(2)) ?? 0)h", temp: ht[$0], code: Int(hc[$0]), night: hd[$0] == 0, rain: $0 < hp.count ? Int(hp[$0]) : 0) }
        func clock(_ k: String) -> String { (dy[k] as? [String])?.first.map { String($0.suffix(5)) } ?? "" }
        sunrise = clock("sunrise"); sunset = clock("sunset")
        let dt = dy["time"] as? [String] ?? [], hi = dbl(dy["temperature_2m_max"]), lo = dbl(dy["temperature_2m_min"]), dc = dbl(dy["weather_code"]), r = dbl(dy["precipitation_probability_max"])
        let f = DateFormatter(); f.dateFormat = "yyyy-MM-dd"
        days = (0..<min(dt.count, hi.count, lo.count, dc.count, r.count)).map { i in
            let wd = f.date(from: dt[i]).map { Calendar.current.component(.weekday, from: $0) } ?? 1
            return Day(id: i, label: i == 0 ? tr("Hôm nay", "Today") : VN.weekday(wd), lo: lo[i], hi: hi[i], code: Int(dc[i]), rain: Int(r[i]))
        }
    }
    static func symbol(_ c: Int, _ night: Bool) -> String {
        switch c {
        case 0: night ? "moon.stars.fill" : "sun.max.fill"
        case 1, 2: night ? "cloud.moon.fill" : "cloud.sun.fill"
        case 3: "cloud.fill"; case 45, 48: "cloud.fog.fill"; case 51...57: "cloud.drizzle.fill"
        case 61...67, 80...82: "cloud.rain.fill"; case 71...77, 85, 86: "cloud.snow.fill"; case 95...99: "cloud.bolt.rain.fill"
        default: "cloud.fill" }
    }
    static func text(_ c: Int) -> String {
        switch c {
        case 0: tr("Trời quang", "Clear"); case 1, 2: tr("Ít mây", "Partly cloudy"); case 3: tr("Nhiều mây", "Cloudy"); case 45, 48: tr("Sương mù", "Fog"); case 51...57: tr("Mưa phùn", "Drizzle")
        case 61...67, 80...82: tr("Có mưa", "Rain"); case 71...77, 85, 86: tr("Có tuyết", "Snow"); case 95...99: tr("Mưa dông", "Thunderstorm"); default: tr("Có mây", "Clouds") }
    }
    static func search(_ q: String, _ done: @escaping ([City]) -> Void) {
        var c = URLComponents(string: "https://geocoding-api.open-meteo.com/v1/search")!
        c.queryItems = [.init(name: "name", value: q), .init(name: "count", value: "6"), .init(name: "language", value: "vi")]
        URLSession.shared.dataTask(with: c.url!) { d, _, _ in
            let j = d.flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] }
            let r = (j?["results"] as? [[String: Any]] ?? []).compactMap { x -> City? in
                guard let n = x["name"] as? String, let la = x["latitude"] as? Double, let lo = x["longitude"] as? Double else { return nil }
                return City(name: [n, x["country"] as? String].compactMap { $0 }.joined(separator: ", "), lat: la, lon: lo)
            }
            DispatchQueue.main.async { done(r) }
        }.resume()
    }
}

enum VN {
    static func weekday(_ w: Int) -> String { tr(w == 1 ? "CN" : "T\(w)", ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"][w - 1]) }
    static func monthLong(_ m: Int) -> String { ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"][m - 1] }
    static func weekdayLong(_ w: Int) -> String { [tr("Chủ nhật", "Sunday"), tr("Thứ hai", "Monday"), tr("Thứ ba", "Tuesday"), tr("Thứ tư", "Wednesday"), tr("Thứ năm", "Thursday"), tr("Thứ sáu", "Friday"), tr("Thứ bảy", "Saturday")][w - 1] }
    static func time(_ d: Date) -> String { let c = Calendar.current.dateComponents([.hour, .minute], from: d); return String(format: "%d:%02d", c.hour!, c.minute!) }
    static func when(_ i: Agenda.Item) -> String {
        let cal = Calendar.current, now = Date()
        let day = i.start <= now || cal.isDateInToday(i.start) ? "" : cal.isDateInTomorrow(i.start) ? tr("Mai", "Tomorrow") : "\(weekday(cal.component(.weekday, from: i.start))) \(cal.component(.day, from: i.start))/\(cal.component(.month, from: i.start))"
        if i.allDay { return day.isEmpty ? tr("Cả ngày", "All day") : day + tr(", cả ngày", ", all day") }
        if i.start <= now { return tr("Đang diễn ra, tới \(time(i.end))", "Now, until \(time(i.end))") }
        let m = Int(i.start.timeIntervalSince(now) / 60)
        if m < 60 { return tr("\(time(i.start)), còn \(max(1, m)) phút", "\(time(i.start)), in \(max(1, m)) min") }
        return day.isEmpty ? time(i.start) : "\(day), \(time(i.start))"
    }
    static func clock(_ s: Double) -> String { let t = max(0, Int(s)); return t >= 3600 ? String(format: "%d:%02d:%02d", t / 3600, t / 60 % 60, t % 60) : String(format: "%d:%02d", t / 60, t % 60) }
    static func left(_ s: Double) -> String {
        let m = max(1, Int((s / 60).rounded(.up))), h = m / 60
        return h == 0 ? tr("Còn \(m) phút", "\(m) min left") : m % 60 == 0 ? tr("Còn \(h) giờ", "\(h) h left") : tr("Còn \(h) giờ \(m % 60) phút", "\(h) h \(m % 60) min left")
    }
    static func ago(_ d: Date, now: Date = Date()) -> String {
        let cal = Calendar.current, days = cal.dateComponents([.day], from: cal.startOfDay(for: d), to: cal.startOfDay(for: now)).day ?? 0
        if days <= 0 { return tr("Hôm nay, \(time(d))", "Today, \(time(d))") }
        if days == 1 { return tr("Hôm qua, \(time(d))", "Yesterday, \(time(d))") }
        if days < 7 { return tr("\(days) ngày trước", "\(days) days ago") }
        let c = cal.dateComponents([.day, .month, .year], from: d)
        return tr("\(c.day!)/\(c.month!)/\(c.year!)", "\(c.day!) \(monthLong(c.month!).prefix(3)) \(c.year!)")
    }
}

// MARK: - Hệ thống

@Observable final class SystemStats {
    static let shared = SystemStats()
    var cpu = 0.0
    var history = [Double](repeating: 0, count: 40)
    var memUsed = 0.0
    var memTotal = Double(ProcessInfo.processInfo.physicalMemory)
    var battery: Int?
    var charging = false
    var diskFree = 0.0
    var diskTotal = 1.0
    var down = 0.0
    var up = 0.0
    @ObservationIgnored private var prev: (busy: Double, total: Double)?
    @ObservationIgnored private var diskAt = Date.distantPast
    @ObservationIgnored private var net: (Double, Double, Date)?

    func tick() {
        var n: mach_msg_type_number_t = 0, cnt: natural_t = 0, arr: processor_info_array_t?
        if host_processor_info(mach_host_self(), PROCESSOR_CPU_LOAD_INFO, &cnt, &arr, &n) == KERN_SUCCESS, let arr {
            var busy = 0.0, total = 0.0
            for i in 0..<Int(cnt) { let b = i * Int(CPU_STATE_MAX)
                func v(_ s: Int32) -> Double { Double(UInt32(bitPattern: arr[b + Int(s)])) }
                let u = v(CPU_STATE_USER) + v(CPU_STATE_SYSTEM) + v(CPU_STATE_NICE); busy += u; total += u + v(CPU_STATE_IDLE) }
            vm_deallocate(mach_task_self_, vm_address_t(bitPattern: arr), vm_size_t(n) * vm_size_t(MemoryLayout<integer_t>.stride))
            if let p = prev, total > p.total { cpu = ((busy - p.busy) / (total - p.total)).clamped(0, 1); history = history.dropFirst() + [cpu] }
            prev = (busy, total)
        }
        var vm = vm_statistics64(), c = mach_msg_type_number_t(MemoryLayout<vm_statistics64>.size / MemoryLayout<integer_t>.size)
        let r = withUnsafeMutablePointer(to: &vm) { $0.withMemoryRebound(to: integer_t.self, capacity: Int(c)) { host_statistics64(mach_host_self(), HOST_VM_INFO64, $0, &c) } }
        if r == KERN_SUCCESS {
            let pages = Double(vm.internal_page_count) - Double(vm.purgeable_count) + Double(vm.wire_count) + Double(vm.compressor_page_count)
            memUsed = max(0, pages) * Double(getpagesize())
        }
        if let blob = IOPSCopyPowerSourcesInfo()?.takeRetainedValue(), let l = IOPSCopyPowerSourcesList(blob)?.takeRetainedValue() as? [CFTypeRef] {
            battery = nil
            for s in l { if let d = IOPSGetPowerSourceDescription(blob, s)?.takeUnretainedValue() as? [String: Any], d[kIOPSTypeKey] as? String == kIOPSInternalBatteryType {
                battery = d[kIOPSCurrentCapacityKey] as? Int; charging = d[kIOPSPowerSourceStateKey] as? String == kIOPSACPowerValue } }
        }
        // Hỏi dung lượng ổ đĩa mất vài chục mili giây, nên làm ở luồng khác và mỗi phút một lần.
        if Date().timeIntervalSince(diskAt) > 60 {
            diskAt = Date()
            DispatchQueue.global(qos: .utility).async {
                guard let v = try? URL(fileURLWithPath: "/").resourceValues(forKeys: [.volumeAvailableCapacityForImportantUsageKey, .volumeTotalCapacityKey]) else { return }
                DispatchQueue.main.async { self.diskFree = Double(v.volumeAvailableCapacityForImportantUsage ?? 0); self.diskTotal = Double(v.volumeTotalCapacity ?? 1) }
            }
        }
        var ifa: UnsafeMutablePointer<ifaddrs>?
        if getifaddrs(&ifa) == 0 {
            var i = 0.0, o = 0.0, p = ifa
            while let x = p { if x.pointee.ifa_addr?.pointee.sa_family == UInt8(AF_LINK), String(cString: x.pointee.ifa_name).hasPrefix("en"), let d = x.pointee.ifa_data?.assumingMemoryBound(to: if_data.self) {
                i += Double(d.pointee.ifi_ibytes); o += Double(d.pointee.ifi_obytes) }; p = x.pointee.ifa_next }
            freeifaddrs(ifa)
            if let q = net { let dt = Date().timeIntervalSince(q.2); if dt > 0.2 { down = max(0, i - q.0) / dt; up = max(0, o - q.1) / dt } }
            net = (i, o, Date())
        }
    }
    static func bytes(_ b: Double) -> String {
        let u = ["B", "KB", "MB", "GB", "TB"]; var x = b, i = 0
        while x >= 1000 && i < 4 { x /= 1000; i += 1 }
        return (x < 10 && i > 1 ? String(format: "%.1f", x).replacingOccurrences(of: ".", with: tr(",", ".")) : "\(Int(x.rounded()))") + " " + u[i]
    }
}

// MARK: - Tập trung

@Observable final class Focus {
    static let shared = Focus()
    var end: Date?
    var paused: Double?
    var total = 1500.0
    var done = false
    @ObservationIgnored private var timer: Timer?
    @ObservationIgnored var onFinish: (() -> Void)?
    var active: Bool { end != nil || paused != nil }
    var left: Double { paused ?? end.map { max(0, $0.timeIntervalSinceNow) } ?? Double(Store.shared.config.focusMinutes * 60) }
    var progress: Double { active ? 1 - left / total : 0 }
    func start() { total = Double(Store.shared.config.focusMinutes * 60); run(total) }
    private func run(_ s: Double) {
        end = Date().addingTimeInterval(s); paused = nil; done = false; timer?.invalidate()
        timer = .scheduledTimer(withTimeInterval: s, repeats: false) { [weak self] _ in
            self?.end = nil; self?.done = true; NSSound(named: "Glass")?.play(); self?.onFinish?()
        }
    }
    func toggle() { if let p = paused { run(p) } else if end != nil { paused = left; end = nil; timer?.invalidate() } else { start() } }
    func stop() { end = nil; paused = nil; done = false; timer?.invalidate() }
}

// MARK: - Thùng rác

@Observable final class Trash {
    static let shared = Trash()
    var full = false
    var files: [URL] = []
    var count = 0
    var isBarred = false
    @ObservationIgnored let empty = Apps.bitmap(NSImage(named: NSImage.trashEmptyName) ?? NSImage())
    @ObservationIgnored let filled = Apps.bitmap(NSImage(named: NSImage.trashFullName) ?? NSImage())
    static let url = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(".Trash")
    func tick() {
        Script.permission("com.apple.finder", ask: false) { s in
            guard s == 0 else { return }
            Script.run("tell application id \"com.apple.finder\" to return (count of items of trash)") { d in if let d { self.full = d.int32Value > 0 } }
        }
    }
    func list(_ done: @escaping () -> Void) {
        Script.queue.async {
            let keys: [URLResourceKey] = [.addedToDirectoryDateKey]
            let own = try? FileManager.default.contentsOfDirectory(at: Self.url, includingPropertiesForKeys: keys, options: .skipsHiddenFiles)
            let sorted = own?.map { ($0, (try? $0.resourceValues(forKeys: Set(keys)))?.addedToDirectoryDate ?? .distantPast) }.sorted { $0.1 > $1.1 }.map(\.0)
            DispatchQueue.main.async {
                if let sorted { self.hold(sorted.count, Array(sorted.prefix(12))); done(); return }
                Script.permission("com.apple.finder", ask: false) { s in
                    guard s == 0 else { self.isBarred = true; done(); return }
                    Script.run("""
                    tell application id "com.apple.finder"
                        set n to count of items of trash
                        if n is 0 then return {0}
                        set m to n
                        if m > 12 then set m to 12
                        set found to {n}
                        repeat with i from 1 to m
                            set end of found to URL of item i of trash
                        end repeat
                        return found
                    end tell
                    """) { d in
                        guard let d, d.numberOfItems > 0 else { self.isBarred = true; done(); return }
                        let found = d.numberOfItems > 1 ? (2...d.numberOfItems).compactMap { d.atIndex($0)?.stringValue.flatMap { URL(string: $0) } } : []
                        self.hold(Int(d.atIndex(1)?.int32Value ?? 0), found); done()
                    }
                }
            }
        }
    }
    private func hold(_ n: Int, _ list: [URL]) { isBarred = false; count = n; files = list; if full != (n > 0) { full = n > 0 } }
    func put(_ urls: [URL]) { NSWorkspace.shared.recycle(urls) { done, err in DispatchQueue.main.async { if !done.isEmpty { self.full = true }; if err != nil { NSSound.beep() } } } }
    func emptyAll() {
        let a = NSAlert(); a.messageText = tr("Xoá vĩnh viễn mọi thứ trong Thùng rác?", "Permanently erase everything in the Trash?"); a.informativeText = tr("Việc này không hoàn tác được.", "This cannot be undone."); a.alertStyle = .warning
        a.addButton(withTitle: tr("Dọn Thùng rác", "Empty Trash")).hasDestructiveAction = true; a.addButton(withTitle: tr("Huỷ", "Cancel"))
        front()
        guard a.runModal() == .alertFirstButtonReturn else { return }
        Script.permission("com.apple.finder", ask: true) { s in
            guard s == 0 else { openPrivacy("Automation"); return }
            Script.run("tell application id \"com.apple.finder\" to empty trash") { _ in self.tick() }
        }
    }
}

// MARK: - Phím tắt

enum HotKeys {
    static var onNumber: ((Int) -> Void)?
    static var onNext: (() -> Void)?
    static var onAction: ((Int) -> Void)?
    private static var refs: [EventHotKeyRef?] = []
    static func install() {
        var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        InstallEventHandler(GetApplicationEventTarget(), { _, e, _ in
            var id = EventHotKeyID()
            GetEventParameter(e, EventParamName(kEventParamDirectObject), EventParamType(typeEventHotKeyID), nil, MemoryLayout<EventHotKeyID>.size, nil, &id)
            let n = Int(id.id)
            DispatchQueue.main.async { if n == 0 { HotKeys.onNext?() } else if n > 9 { HotKeys.onAction?(n - 10) } else { HotKeys.onNumber?(n - 1) } }
            return noErr
        }, 1, &spec, nil, nil)
        let keys = [kVK_ANSI_W, kVK_ANSI_1, kVK_ANSI_2, kVK_ANSI_3, kVK_ANSI_4, kVK_ANSI_5, kVK_ANSI_6, kVK_ANSI_7, kVK_ANSI_8, kVK_ANSI_9, kVK_ANSI_S, kVK_ANSI_R, kVK_ANSI_M, kVK_ANSI_V]
        for (i, k) in keys.enumerated() {
            var r: EventHotKeyRef?
            RegisterEventHotKey(UInt32(k), UInt32(controlKey | optionKey), EventHotKeyID(signature: 0x42454E44, id: UInt32(i)), GetApplicationEventTarget(), 0, &r)
            refs.append(r)
        }
    }
}

/// Nhớ sẵn tuỳ chọn Giảm chuyển động, vì vòng vẽ cần đọc ở mọi khung hình.
enum Motion {
    static private(set) var reduced = NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
    static let watch: Void = { NSWorkspace.shared.notificationCenter.addObserver(forName: NSWorkspace.accessibilityDisplayOptionsDidChangeNotification, object: nil, queue: .main) { _ in reduced = NSWorkspace.shared.accessibilityDisplayShouldReduceMotion } }()
}
