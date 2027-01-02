import AppKit
import SQLite3
import SwiftUI

struct Jump: Identifiable, Equatable {
    enum Act: Equatable { case launch([String]), open(URL), reveal(URL) }
    var title: String
    var detail = ""
    var symbol = "folder"
    var face: Data?
    var act: Act
    var id: String { "\(act)" }
}

struct JumpSet: Equatable {
    var path = ""
    var buttons: [Jump] = []
    var places: [Jump] = []
    var title = ""
    var rows: [Jump] = []
    var isBlank: Bool { buttons.isEmpty && places.isEmpty && rows.isEmpty }
}

@Observable final class Jumps {
    enum Source: Equatable { case browser(String, String), shell, xcode, finder }
    static let shared = Jumps()
    var now = JumpSet()
    @ObservationIgnored private var asked = ""
    @ObservationIgnored private var sources: [String: Source?] = [:]
    @ObservationIgnored private let queue = DispatchQueue(label: "moshidock.jumps", qos: .userInitiated)
    private static let most = 5

    static func source(_ bundleID: String) -> Source? {
        switch bundleID {
        case "com.google.Chrome": .browser("Google/Chrome", "--incognito")
        case "com.brave.Browser": .browser("BraveSoftware/Brave-Browser", "--incognito")
        case "com.microsoft.edgemac": .browser("Microsoft Edge", "--inprivate")
        case "com.mitchellh.ghostty", "com.apple.Terminal", "com.googlecode.iterm2", "dev.warp.Warp-Stable": .shell
        case "com.apple.dt.Xcode": .xcode
        case "com.apple.finder": .finder
        default: nil
        }
    }
    func source(of path: String) -> Source? {
        if let s = sources[path] { return s }
        let s = Bundle(path: path)?.bundleIdentifier.flatMap(Self.source); sources[path] = .some(s); return s
    }
    func load(_ path: String, then: @escaping (JumpSet) -> Void) {
        asked = path
        guard let s = source(of: path) else { then(JumpSet(path: path)); return }
        queue.async { [weak self] in
            let set = Self.read(path, s)
            DispatchQueue.main.async { guard let self, self.asked == path else { return }; then(set) }
        }
    }
    func take(_ s: JumpSet) { if now != s { now = s } }

    static func read(_ path: String, _ s: Source) -> JumpSet {
        let home = URL(fileURLWithPath: NSHomeDirectory(), isDirectory: true), library = home.appendingPathComponent("Library")
        var out = JumpSet(path: path)
        switch s {
        case .browser(let dir, let hidden):
            let base = library.appendingPathComponent("Application Support/" + dir), me = profile(base), who = ["--profile-directory=" + me]
            out.buttons = [Jump(title: tr("Cửa sổ mới", "New window"), symbol: "plus", act: .launch(who + ["--new-window"])), Jump(title: tr("Ẩn danh", "Private"), symbol: "eyeglasses", act: .launch(who + [hidden]))]
            out.title = tr("Dấu trang", "Bookmarks"); out.rows = bookmarks(base.appendingPathComponent(me))
        case .shell:
            out.buttons = [Jump(title: tr("Cửa sổ mới", "New window"), symbol: "plus", act: .open(home))]
            out.title = tr("Dự án gần đây", "Recent projects"); out.rows = repos(home)
        case .xcode:
            out.title = tr("Dự án gần đây", "Recent projects"); out.rows = projects(library.appendingPathComponent("Developer/Xcode/DerivedData"))
        case .finder:
            let usual = [(tr("Tải về", "Downloads"), "Downloads", "arrow.down.circle"), (tr("Màn hình nền", "Desktop"), "Desktop", "menubar.dock.rectangle"), (tr("Tài liệu", "Documents"), "Documents", "doc")]
            out.places = usual.map { Jump(title: $0.0, symbol: $0.2, act: .reveal(home.appendingPathComponent($0.1, isDirectory: true))) }
            let kept = CFPreferencesCopyAppValue("FXRecentFolders" as CFString, "com.apple.finder" as CFString) as? [[String: Any]] ?? []
            out.title = tr("Thư mục vừa dùng", "Recent folders")
            out.rows = folders(kept.compactMap { $0["file-bookmark"] as? Data }.compactMap { URL.resourceValues(forKeys: [.pathKey], fromBookmarkData: $0)?.path }, home)
        }
        return out
    }

    private static func json(_ u: URL) -> [String: Any]? { (try? Data(contentsOf: u)).flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] } }
    static func profile(_ base: URL) -> String { (json(base.appendingPathComponent("Local State"))?["profile"] as? [String: Any])?["last_used"] as? String ?? "Default" }

    static func bookmarks(_ profile: URL) -> [Jump] {
        var found: [(String, URL)] = []
        for file in ["AccountBookmarks", "Bookmarks"] {
            let roots = json(profile.appendingPathComponent(file))?["roots"] as? [String: Any], bar = (roots?["bookmark_bar"] as? [String: Any])?["children"] as? [[String: Any]] ?? []
            let inner = bar.flatMap { $0["children"] as? [[String: Any]] ?? [] }
            for x in bar + inner {
                guard let s = x["url"] as? String, let u = URL(string: s), ["http", "https"].contains(u.scheme ?? ""), !found.contains(where: { $0.1 == u }) else { continue }
                let n = (x["name"] as? String ?? "").trimmingCharacters(in: .whitespaces); found.append((n.isEmpty ? u.host() ?? s : n, u))
            }
        }
        let top = Array(found.prefix(most)), faces = icons(profile.appendingPathComponent("Favicons"), top.map { $0.1.absoluteString })
        return top.map { Jump(title: $0.0, symbol: "globe", face: faces[$0.1.absoluteString], act: .open($0.1)) }
    }
    private static func icons(_ file: URL, _ pages: [String]) -> [String: Data] {
        var db: OpaquePointer?, out: [String: Data] = [:]
        defer { sqlite3_close(db) }
        guard !pages.isEmpty, sqlite3_open_v2(file.absoluteString + "?immutable=1", &db, SQLITE_OPEN_READONLY | SQLITE_OPEN_URI, nil) == SQLITE_OK else { return out }
        for p in pages {
            var q: OpaquePointer?
            defer { sqlite3_finalize(q) }
            guard sqlite3_prepare_v2(db, "select b.image_data from icon_mapping m join favicon_bitmaps b on b.icon_id = m.icon_id where m.page_url = ? and b.image_data is not null order by abs(b.width - 32) limit 1", -1, &q, nil) == SQLITE_OK else { return out }
            sqlite3_bind_text(q, 1, p, -1, unsafeBitCast(-1, to: sqlite3_destructor_type.self))
            if sqlite3_step(q) == SQLITE_ROW, let b = sqlite3_column_blob(q, 0) { out[p] = Data(bytes: b, count: Int(sqlite3_column_bytes(q, 0))) }
        }
        return out
    }

    private static func date(_ u: URL) -> Date? { (try? FileManager.default.attributesOfItem(atPath: u.path))?[.modificationDate] as? Date }
    static func touched(_ repo: URL) -> Date? {
        var git = repo.appendingPathComponent(".git")
        if let s = try? String(contentsOf: git, encoding: .utf8), s.hasPrefix("gitdir:") { git = URL(fileURLWithPath: s.dropFirst(7).trimmingCharacters(in: .whitespacesAndNewlines), relativeTo: repo) }
        return ["index", "HEAD", "logs/HEAD"].compactMap { date(git.appendingPathComponent($0)) }.max()
    }
    static func repos(_ home: URL) -> [Jump] {
        let fm = FileManager.default, names: Set = ["code", "projects", "developer", "dev", "src", "repos", "git", "github", "work", "sites"]
        let list = { (u: URL) in ((try? fm.contentsOfDirectory(at: u, includingPropertiesForKeys: [.isDirectoryKey], options: .skipsHiddenFiles)) ?? []).filter { (try? $0.resourceValues(forKeys: [.isDirectoryKey]))?.isDirectory == true } }
        var found: [(URL, Date)] = [], layer = list(home).filter { names.contains($0.lastPathComponent.lowercased()) }, seen = 0
        for _ in 0..<5 {
            var next: [URL] = []
            for u in layer where seen < 800 {
                seen += 1
                if fm.fileExists(atPath: u.appendingPathComponent(".git").path) { if let d = touched(u) { found.append((u, d)) } } else { next += list(u) }
            }
            layer = next
        }
        return found.sorted { $0.1 > $1.1 }.prefix(most).map { Jump(title: $0.0.lastPathComponent, detail: $0.0.deletingLastPathComponent().lastPathComponent, act: .open($0.0)) }
    }
    static func root(_ u: URL) -> URL? {
        var at = u.deletingLastPathComponent()
        while at.path.count > 1 { if FileManager.default.fileExists(atPath: at.appendingPathComponent(".git").path) { return at }; at.deleteLastPathComponent() }
        return nil
    }
    static func projects(_ derived: URL) -> [Jump] {
        let fm = FileManager.default; var last: [String: Date] = [:]
        for d in (try? fm.contentsOfDirectory(at: derived, includingPropertiesForKeys: nil)) ?? [] {
            guard let i = NSDictionary(contentsOf: d.appendingPathComponent("info.plist")), let p = i["WorkspacePath"] as? String, let t = i["LastAccessedDate"] as? Date, fm.fileExists(atPath: p) else { continue }
            last[p] = max(last[p] ?? .distantPast, t)
        }
        return last.sorted { $0.value > $1.value }.prefix(most).map { p, _ in
            let u = URL(fileURLWithPath: p), name = u.deletingPathExtension().lastPathComponent, top = root(u)?.lastPathComponent ?? name
            return Jump(title: top, detail: top == name ? "" : name, symbol: "hammer", act: .open(u))
        }
    }
    static func folders(_ paths: [String], _ home: URL) -> [Jump] {
        let usual = ["Downloads", "Desktop", "Documents"].map { home.appendingPathComponent($0).path }, skip = Set(usual + [home.path, "/"])
        var out: [Jump] = []
        for p in paths where !skip.contains(p) && !p.hasSuffix("Search") && out.count < 4 {
            guard usual.contains(where: { p.hasPrefix($0 + "/") }) || FileManager.default.fileExists(atPath: p) else { continue }
            let u = URL(fileURLWithPath: p, isDirectory: true), j = Jump(title: u.lastPathComponent, detail: [home.path, "/"].contains(u.deletingLastPathComponent().path) ? "" : u.deletingLastPathComponent().lastPathComponent, act: .reveal(u))
            if !out.contains(j) { out.append(j) }
        }
        return out
    }

    func go(_ j: Jump, _ path: String) {
        Peek.shared.hide(now: true)
        switch j.act {
        case .launch(let a): Apps.shared.open(path, newInstance: true, arguments: a)
        case .open(let u): Apps.shared.open(path, files: [u])
        case .reveal(let u): NSWorkspace.shared.open(u)
        }
    }
}

struct JumpCard: Seen {
    var path: String
    var seen: some View {
        let s = Jumps.shared.now, isLive = s.path == path
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(nsImage: Apps.shared.icon(path)).resizable().interpolation(.high).frame(width: 22, height: 22)
                Text(Apps.shared.name(path)).font(.system(size: 13, weight: .semibold)).lineLimit(1)
                Spacer(minLength: 0)
                if let n = Apps.shared.news(path) { Text(n).font(.system(size: 11.5)).foregroundStyle(Theme.dim) }
            }.padding(.horizontal, 6)
            if isLive, !s.buttons.isEmpty {
                HStack(spacing: 6) { ForEach(s.buttons) { j in Button { Jumps.shared.go(j, path) } label: { Label(j.title, systemImage: j.symbol).font(.system(size: 12, weight: .medium)).frame(maxWidth: .infinity) }.buttonStyle(Chip()) } }.padding(.horizontal, 4)
            }
            if isLive, !s.places.isEmpty { VStack(spacing: 0) { ForEach(s.places) { row($0) } } }
            if isLive, !s.rows.isEmpty {
                VStack(alignment: .leading, spacing: 2) {
                    Text(s.title).font(.system(size: 11, weight: .medium)).foregroundStyle(Theme.dim).padding(.horizontal, 6).padding(.top, 2)
                    ForEach(s.rows) { row($0) }
                }
            }
        }.frame(width: 272)
    }
    private func row(_ j: Jump) -> some View {
        Button { Jumps.shared.go(j, path) } label: {
            HStack(spacing: 8) {
                Group {
                    if let i = j.face.flatMap(NSImage.init(data:)) { Image(nsImage: i).resizable().interpolation(.high).clipShape(RoundedRectangle(cornerRadius: 3)) } else { Image(systemName: j.symbol).font(.system(size: 12)).foregroundStyle(Theme.dim) }
                }.frame(width: 16, height: 16)
                Text(j.title).font(.system(size: 12.5)).lineLimit(1).truncationMode(.middle)
                Spacer(minLength: 6)
                Text(j.detail).font(.system(size: 11)).foregroundStyle(Theme.dim).lineLimit(1).truncationMode(.middle).layoutPriority(-1)
            }
        }.buttonStyle(Ghost(pad: 6))
    }
}

struct Chip: ButtonStyle {
    @State private var over = false
    func makeBody(configuration c: Configuration) -> some View {
        c.label.padding(.vertical, 5).contentShape(Rectangle())
            .background(.primary.opacity(c.isPressed ? 0.2 : over ? 0.13 : 0.07), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            .onHover { over = $0 }
    }
}
