import AppKit
import CoreAudio

/// Nguồn phát ngoài Spotify và Apple Music: trang nhạc, video trong trình duyệt và các trình phát khác.
/// Cách làm: hỏi CoreAudio app nào đang phát ra tiếng, rồi mới đọc tên tab hoặc tên cửa sổ của đúng app đó.
enum Player {
    enum Kind { case script, chromium, safari, vlc, quicktime, window }
    static let chromium = ["com.google.Chrome", "com.microsoft.edgemac", "com.brave.Browser", "company.thebrowser.Browser", "com.vivaldi.Vivaldi", "com.operasoftware.Opera"]
    static let gecko = ["org.mozilla.firefox", "app.zen-browser.zen"]
    static func kind(_ id: String) -> Kind? {
        switch id {
        case Music.Source.spotify.id, Music.Source.apple.id: .script
        case "com.apple.Safari": .safari
        case "org.videolan.vlc": .vlc
        case "com.apple.QuickTimePlayerX": .quicktime
        default: chromium.contains(id) ? .chromium : gecko.contains(id) || isPlayer(id) ? .window : nil }
    }
    /// App tự khai với macOS là app nhạc hoặc video: IINA, TIDAL, Deezer…
    nonisolated(unsafe) private static var known: [String: Bool] = [:]
    private static func isPlayer(_ id: String) -> Bool {
        if let k = known[id] { return k }
        let u = url(id), c = u.flatMap(Bundle.init(url:))?.infoDictionary?["LSApplicationCategoryType"] as? String
        let r = c == "public.app-category.music" || c == "public.app-category.video"; known[id] = r; return r
    }

    /// Hỏi app đang chạy trước, vì app để ngoài thư mục Applications có thể chưa có trong danh mục của macOS.
    static func url(_ id: String) -> URL? { NSRunningApplication.runningApplications(withBundleIdentifier: id).first?.bundleURL ?? NSWorkspace.shared.urlForApplication(withBundleIdentifier: id) }

    // MARK: Ai đang phát ra tiếng

    static var isSilent: Bool {
        var a = AudioObjectPropertyAddress(mSelector: kAudioHardwarePropertyDevices, mScope: kAudioObjectPropertyScopeGlobal, mElement: kAudioObjectPropertyElementMain), n: UInt32 = 0
        let sys = AudioObjectID(kAudioObjectSystemObject)
        guard AudioObjectGetPropertyDataSize(sys, &a, 0, nil, &n) == 0, n > 0 else { return false }
        var ids = [AudioObjectID](repeating: 0, count: Int(n) / 4)
        guard AudioObjectGetPropertyData(sys, &a, 0, nil, &n, &ids) == 0 else { return false }
        a.mSelector = kAudioDevicePropertyDeviceIsRunningSomewhere
        for i in ids.prefix(Int(n) / 4) {
            var on: UInt32 = 0, m: UInt32 = 4
            if AudioObjectGetPropertyData(i, &a, 0, nil, &m, &on) != 0 || on != 0 { return false }
        }
        return true
    }
    static func audible() -> Set<String> {
        if isSilent { return [] }
        var a = AudioObjectPropertyAddress(mSelector: kAudioHardwarePropertyProcessObjectList, mScope: kAudioObjectPropertyScopeGlobal, mElement: kAudioObjectPropertyElementMain), n: UInt32 = 0
        let sys = AudioObjectID(kAudioObjectSystemObject)
        guard AudioObjectGetPropertyDataSize(sys, &a, 0, nil, &n) == 0, n > 0 else { return [] }
        var ids = [AudioObjectID](repeating: 0, count: Int(n) / 4)
        guard AudioObjectGetPropertyData(sys, &a, 0, nil, &n, &ids) == 0 else { return [] }
        var out = Set<String>()
        for i in ids.prefix(Int(n) / 4) {
            var on: UInt32 = 0, m: UInt32 = 4; a.mSelector = kAudioProcessPropertyIsRunningOutput
            guard AudioObjectGetPropertyData(i, &a, 0, nil, &m, &on) == 0, on != 0 else { continue }
            var s: Unmanaged<CFString>?; m = UInt32(MemoryLayout<Unmanaged<CFString>?>.size); a.mSelector = kAudioProcessPropertyBundleID
            if AudioObjectGetPropertyData(i, &a, 0, nil, &m, &s) == 0, let b = s?.takeRetainedValue() as String?, !b.isEmpty { out.insert(b) }
        }
        return out
    }
    /// Tiến trình phụ của trình duyệt phát tiếng thay cho app chính.
    static func owner(_ b: String, running: Set<String>) -> String? {
        if b == "com.apple.WebKit.GPU" { return running.contains("com.apple.Safari") ? "com.apple.Safari" : nil }
        // macOS liệt kê cả tiến trình phụ (com.google.Chrome.helper) như một app, nên chỉ nhận app mà mình biết cách đọc.
        return running.filter { (b == $0 || b.hasPrefix($0 + ".")) && kind($0) != nil }.max { $0.count < $1.count }
    }

    // MARK: Đọc trang

    struct Page: Equatable { var site: String; var title: String; var artist = ""; var lookup: String? = nil }
    static let sites: [(host: String, name: String)] = [("music.youtube.com", "YouTube Music"), ("youtube.com", "YouTube"), ("soundcloud.com", "SoundCloud"), ("open.spotify.com", "Spotify"), ("music.apple.com", "Apple Music"),
        ("zingmp3.vn", "Zing MP3"), ("nhaccuatui.com", "NhacCuaTui"), ("tidal.com", "TIDAL"), ("deezer.com", "Deezer"), ("bandcamp.com", "Bandcamp"), ("mixcloud.com", "Mixcloud"),
        ("vimeo.com", "Vimeo"), ("twitch.tv", "Twitch"), ("netflix.com", "Netflix"), ("dailymotion.com", "Dailymotion"), ("bilibili.com", "Bilibili"), ("tiktok.com", "TikTok")]
    static func site(_ url: String) -> String? {
        guard let h = URLComponents(string: url)?.host?.lowercased() else { return nil }
        return sites.first { h == $0.host || h.hasSuffix("." + $0.host) }?.name
    }
    /// Đọc ra bài từ địa chỉ và tên tab. Trả về nil khi không phải trang nhạc, video.
    static func page(_ url: String, _ raw: String) -> Page? {
        guard let s = site(url), let c = URLComponents(string: url) else { return nil }
        var p = Page(site: s, title: clean(raw, s)); let parts = c.path.split(separator: "/").map(String.init)
        switch s {
        case "YouTube", "YouTube Music":
            let id = c.path == "/watch" ? c.queryItems?.first { $0.name == "v" }?.value : ["shorts", "live"].contains(parts.first) && parts.count > 1 ? parts[1] : nil
            if let id, id.count == 11, id.allSatisfy({ $0.isASCII && ($0.isLetter || $0.isNumber || $0 == "-" || $0 == "_") }) { p.lookup = "https://www.youtube.com/oembed?format=json&url=https://www.youtube.com/watch?v=\(id)" }
        case "SoundCloud":
            if let r = p.title.range(of: " by ", options: .backwards) { p.artist = String(p.title[r.upperBound...]); p.title = String(p.title[..<r.lowerBound]) }
            if parts.count == 2, !["you", "discover", "search", "charts"].contains(parts[0]) { var u = URLComponents(string: "https://soundcloud.com/oembed")!; u.queryItems = [.init(name: "format", value: "json"), .init(name: "url", value: "https://soundcloud.com/\(parts[0])/\(parts[1])")]; p.lookup = u.string }
        case "Spotify": if let r = p.title.range(of: " • ") { p.artist = String(p.title[r.upperBound...]); p.title = String(p.title[..<r.lowerBound]) }
        default: break }
        if p.title.isEmpty || p.title == s { p.title = tr("Đang phát trên \(s)", "Playing on \(s)") }
        return p
    }
    static func clean(_ raw: String, _ site: String) -> String {
        var t = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if t.hasPrefix("("), let e = t.firstIndex(of: ")"), Int(t[t.index(after: t.startIndex)..<e].replacingOccurrences(of: "+", with: "")) != nil { t = String(t[t.index(after: e)...]).trimmingCharacters(in: .whitespaces) }
        while let f = t.first, "▶►⏵♫♪".contains(f) || f == "\u{FE0E}" || f == "\u{FE0F}" { t = String(t.dropFirst()).trimmingCharacters(in: .whitespaces) }
        if site == "SoundCloud" {
            if let r = t.range(of: " | Listen online") { t = String(t[..<r.lowerBound]) }
            if t.hasPrefix("Stream ") { t = String(t.dropFirst(7)) }
        }
        for x in [" - ", " | ", " – ", " — ", " on "] where t.hasSuffix(x + site) { t = String(t.dropLast((x + site).count)) }
        return t.trimmingCharacters(in: .whitespaces)
    }
    /// Firefox và Zen không cho đọc tab, chỉ biết tên cửa sổ đang mở.
    static func gecko(_ window: String) -> Page? {
        if window.localizedCaseInsensitiveContains("private") || window.localizedCaseInsensitiveContains("riêng tư") { return nil }
        let t = window.components(separatedBy: " — ").first ?? window
        guard let s = sites.first(where: { t.hasSuffix(" - " + $0.name) || t.hasSuffix(" | " + $0.name) || $0.name == "SoundCloud" && t.contains("SoundCloud") }) else { return nil }
        return page("https://\(s.host)/", t)
    }

    static func tabScript(_ id: String, safari: Bool) -> String {
        let name = safari ? "name" : "title", active = safari ? "current tab" : "active tab"
        // Trong Chrome và Safari, "tab" là tab trình duyệt chứ không phải ký tự ngăn cột, nên phải đặt ký tự ở ngoài.
        return """
        set sep to character id 9
        tell application id "\(id)"
          set out to ""
          repeat with w in windows
            try
              set m to ""
              \(safari ? "" : "try\nset m to (mode of w) as text\nend try\ntry\nif incognito of w then set m to \"incognito\"\nend try")
              if m is not "incognito" then
                set a to \(name) of \(active) of w
                set us to URL of tabs of w
                set ts to \(name) of tabs of w
                repeat with i from 1 to count us
                  set u to item i of us
                  if u is not missing value then
                    repeat with h in {\(sites.map { "\"\($0.host)\"" }.joined(separator: ", "))}
                      if u contains h then
                        set out to out & ((item i of ts) is a) & sep & u & sep & (item i of ts) & linefeed
                        exit repeat
                      end if
                    end repeat
                  end if
                end repeat
              end if
            end try
          end repeat
          return out
        end tell
        """
    }
    static func pick(_ out: String, last: String, seen: Set<String> = [], loud: [String] = []) -> (url: String, page: Page)? {
        var rows = out.split(separator: "\n").compactMap { l -> (isActive: Bool, url: String, page: Page, raw: String)? in
            let c = l.split(separator: "\t", maxSplits: 2, omittingEmptySubsequences: false).map(String.init)
            guard c.count == 3, let p = page(c[1], c[2]) else { return nil }
            return (c[0] == "true", c[1], p, c[2])
        }
        let heard = rows.filter { row in !row.raw.isEmpty && loud.contains { $0.hasPrefix(row.raw) } }
        if !heard.isEmpty { rows = heard }
        func score(_ index: Int) -> Int {
            let row = rows[index], hasTrack = row.page.lookup != nil || !row.page.artist.isEmpty, isNew = hasTrack && !seen.contains(row.url)
            var total = (row.url == last ? 8 : 0) + (hasTrack ? 4 : 0) + (row.isActive ? 2 : 0)
            if row.isActive, isNew || !heard.isEmpty { total += 16 } else if isNew, !seen.isEmpty { total += 6 }
            return total
        }
        guard let best = rows.indices.max(by: { score($0) == score($1) ? $0 > $1 : score($0) < score($1) }) else { return nil }
        return (rows[best].url, rows[best].page)
    }
    static func urls(_ out: String) -> Set<String> {
        return Set(out.split(separator: "\n").compactMap { line in let c = line.split(separator: "\t", maxSplits: 2, omittingEmptySubsequences: false); return c.count == 3 ? String(c[1]) : nil })
    }
    static func loudTabs(_ pid: pid_t) -> [String] {
        guard AXIsProcessTrusted() else { return [] }
        func read<T>(_ e: AXUIElement, _ key: String) -> T? { var v: CFTypeRef?; return AXUIElementCopyAttributeValue(e, key as CFString, &v) == .success ? v as? T : nil }
        let app = AXUIElementCreateApplication(pid); AXUIElementSetMessagingTimeout(app, 0.25)
        var queue = ((read(app, kAXWindowsAttribute) as [AXUIElement]?) ?? []).map { ($0, 0) }, next = 0, found: [String] = []
        while next < queue.count, next < 500 {
            let (e, depth) = queue[next]; next += 1; let role: String = read(e, kAXRoleAttribute) ?? ""
            if role == "AXWebArea" { continue }
            if role == kAXRadioButtonRole as String {
                for key in [kAXTitleAttribute, kAXDescriptionAttribute] {
                    if let label: String = read(e, key), ["audio playing", "phát âm thanh", "playing audio"].contains(where: { label.localizedCaseInsensitiveContains($0) }) { found.append(label); break }
                }
                continue
            }
            if depth < 12 { queue += ((read(e, kAXChildrenAttribute) as [AXUIElement]?) ?? []).map { ($0, depth + 1) } }
        }
        return found
    }

    // MARK: Phím phát nhạc của bàn phím

    static func key(_ c: String) {
        let k = c == "next track" ? 17 : c == "previous track" ? 18 : 16
        for down in [true, false] {
            NSEvent.otherEvent(with: .systemDefined, location: .zero, modifierFlags: .init(rawValue: down ? 0xA00 : 0xB00), timestamp: 0, windowNumber: 0, context: nil, subtype: 8, data1: k << 16 | (down ? 0xA : 0xB) << 8, data2: -1)?.cgEvent?.post(tap: .cghidEventTap)
        }
    }
    static func windowTitle(_ pid: pid_t) -> String? {
        guard AXIsProcessTrusted() else { return nil }
        let el = AXUIElementCreateApplication(pid); AXUIElementSetMessagingTimeout(el, 0.25); var v: CFTypeRef?
        for k in [kAXMainWindowAttribute, kAXFocusedWindowAttribute] where AXUIElementCopyAttributeValue(el, k as CFString, &v) == .success {
            var t: CFTypeRef?; if let v, AXUIElementCopyAttributeValue(v as! AXUIElement, kAXTitleAttribute as CFString, &t) == .success, let s = t as? String, !s.isEmpty { return s }
        }
        return nil
    }
}
