import AppKit

/// Ẩn Dock của macOS bằng chế độ tự ẩn với độ trễ rất dài, và trả lại đúng như cũ khi thoát.
enum SystemDock {
    private static let env = ProcessInfo.processInfo.environment
    private static let domain = (env["DOCK_SYSTEM_DOMAIN"] ?? "com.apple.dock") as CFString
    private static var backup: URL { Store.dir.appendingPathComponent("dock-goc.plist") }
    static var isHidden: Bool { FileManager.default.fileExists(atPath: backup.path) }

    private static func get(_ k: String) -> Any? { CFPreferencesCopyAppValue(k as CFString, domain) }
    /// Dock macOS đang tự ẩn. Đọc thẳng thiết lập, vì `visibleFrame` có thể còn chừa chỗ cho Dock cả phút sau khi nó đã ẩn.
    static var autohides: Bool { CFPreferencesAppSynchronize(domain); return get("autohide") as? Bool ?? false }
    private static func set(_ k: String, _ v: Any?) { CFPreferencesSetAppValue(k as CFString, v as CFPropertyList?, domain) }
    private static func apply() {
        CFPreferencesAppSynchronize(domain)
        guard env["DOCK_SYSTEM_DOMAIN"] == nil else { return }
        let p = Process(); p.executableURL = URL(fileURLWithPath: "/usr/bin/killall"); p.arguments = ["Dock"]
        try? p.run()        // không đợi: lệnh này mà tắc thì cả app đứng theo
    }

    /// Mission Control luôn gọi Dock cũ lên dù đã ẩn. Thu nó còn vài chục điểm để nằm gọn sau Moshi Dock.
    private static let changes: [(String, Any)] = [("autohide", true), ("autohide-delay", 1000.0), ("tilesize", 1), ("magnification", false)]
    private static func saved() -> [String: Any]? {
        (try? Data(contentsOf: backup)).flatMap { try? PropertyListSerialization.propertyList(from: $0, format: nil) as? [String: Any] }
    }

    private static var owner: URL { Store.dir.appendingPathComponent("dock-chu.txt") }
    /// App và tiến trình canh cùng sửa Dock, nên mỗi lúc chỉ một bên được làm.
    private static func locked<T>(_ f: () -> T) -> T {
        let fd = open(Store.dir.appendingPathComponent("dock.lock").path, O_CREAT | O_RDWR | O_CLOEXEC, 0o600)
        // Bên kia giữ khoá quá hai giây thì cứ làm, còn hơn đứng chờ mãi.
        if fd >= 0 { for _ in 0..<40 where flock(fd, LOCK_EX | LOCK_NB) != 0 { usleep(50_000) } }
        defer { if fd >= 0 { flock(fd, LOCK_UN); close(fd) } }
        CFPreferencesAppSynchronize(domain)
        return f()
    }
    @discardableResult static func hide() -> Bool { locked { try? "\(getpid())".write(to: owner, atomically: true, encoding: .utf8); return hideNow() } }
    static func restore() { locked { restoreNow() } }
    private static func hideNow() -> Bool {
        if isHidden && saved() == nil { return false }      // bản gốc hỏng thì không ghi đè
        var o = saved() ?? [:]
        // "keys" ghi những mục đã lưu; bản trước chỉ lưu hai mục đầu.
        var keys = o["keys"] as? [String] ?? (isHidden ? ["autohide", "autohide-delay"] : [])
        let new = changes.filter { !keys.contains($0.0) }
        if !new.isEmpty {
            for (k, _) in new { if let v = get(k) { o[k] = v }; keys.append(k) }
            o["keys"] = keys
            // Chưa ghi được bản gốc thì không đụng vào Dock.
            guard let data = try? PropertyListSerialization.data(fromPropertyList: o, format: .xml, options: 0),
                  (try? data.write(to: backup, options: .atomic)) != nil else { return false }
        }
        // Mục nào chưa đúng thì đặt lại, kể cả khi bản Moshi Dock cũ đã đặt giá trị khác.
        let wrong = changes.filter { (get($0.0) as? NSNumber) != ($0.1 as? NSNumber) }
        if !wrong.isEmpty { for (k, v) in wrong { set(k, v) }; apply() }
        startGuard()
        return true
    }
    private static func restoreNow() {
        guard let o = saved() else { return }
        for k in o["keys"] as? [String] ?? ["autohide", "autohide-delay"] { set(k, o[k]) }
        apply(); try? FileManager.default.removeItem(at: backup)
    }

    private static var barID: CGWindowID = 0
    /// Tìm cửa sổ của thanh Dock cũ. Mã đổi mỗi khi Dock khởi động lại.
    static func findBar() {
        guard isHidden, let pid = NSRunningApplication.runningApplications(withBundleIdentifier: "com.apple.dock").first?.processIdentifier else { barID = 0; return }
        let l = CGWindowListCopyWindowInfo([.optionAll], kCGNullWindowID) as? [[String: Any]] ?? []
        barID = l.first { ($0[kCGWindowOwnerPID as String] as? Int32) == pid && ($0[kCGWindowLayer as String] as? Int) == Int(CGWindowLevelForKey(.dockWindow)) }?[kCGWindowNumber as String] as? CGWindowID ?? 0
    }
    /// Dock cũ đang bị gọi lên, tức là Mission Control hoặc App Exposé đang mở.
    static var barShowing: Bool {
        guard barID != 0 else { return false }
        var id: UnsafeRawPointer? = UnsafeRawPointer(bitPattern: UInt(barID))
        guard let a = CFArrayCreate(nil, &id, 1, nil), let d = (CGWindowListCreateDescriptionFromArray(a) as? [[String: Any]])?.first else { return false }
        return d[kCGWindowIsOnscreen as String] as? Bool ?? false
    }
    static var isOverviewOpen: Bool {
        let windows = CGWindowListCopyWindowInfo([.optionOnScreenOnly], kCGNullWindowID) as? [[String: Any]] ?? []
        return hasOverview(in: windows, besides: barID, screens: NSScreen.screens.map(\.frame.size))
    }
    static func hasOverview(in windows: [[String: Any]], besides bar: CGWindowID, screens: [CGSize]) -> Bool {
        for window in windows {
            let owner = window[kCGWindowOwnerName as String] as? String ?? "", layer = window[kCGWindowLayer as String] as? Int ?? 0
            let number = (window[kCGWindowNumber as String] as? NSNumber)?.uint32Value ?? 0
            guard ["Dock", "WindowManager"].contains(owner), layer >= 1, layer <= 20, number != bar else { continue }
            guard let bounds = window[kCGWindowBounds as String] as? NSDictionary, let area = CGRect(dictionaryRepresentation: bounds) else { continue }
            if screens.contains(where: { abs(area.width - $0.width) < 2 && area.height > $0.height * 0.8 }) { return true }
        }
        return false
    }

    private static var guardian: Process?
    /// Tiến trình canh: nếu Moshi Dock bị tắt đột ngột thì nó trả Dock lại.
    private static func startGuard() {
        guard guardian?.isRunning != true, let exe = Bundle.main.executableURL else { return }
        let p = Process(); p.executableURL = exe; p.arguments = ["--guard", "\(getpid())"]
        try? p.run(); guardian = p
    }
    static func runGuard(_ pid: pid_t) -> Never {
        signal(SIGTERM, SIG_IGN); signal(SIGINT, SIG_IGN); signal(SIGHUP, SIG_IGN)
        while kill(pid, 0) == 0 { sleep(1) }
        sleep(2)
        locked {
            // Moshi Dock đã mở lại và nhận việc thì để yên.
            let o = (try? String(contentsOf: owner, encoding: .utf8)).flatMap { pid_t($0) } ?? pid
            if o == pid || kill(o, 0) != 0 { restoreNow() }
        }
        exit(0)
    }

    static var loginStatus: LoginItem.State { LoginItem.state }
    /// Trả về false khi macOS từ chối. Đang chờ duyệt thì không tính là lỗi.
    @discardableResult static func setLogin(_ on: Bool) -> Bool {
        do { try LoginItem.set(on); return true } catch { return on ? loginStatus != .off : loginStatus != .on }
    }
    static func openLoginItems() { LoginItem.open() }
}
