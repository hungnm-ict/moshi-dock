import AppKit
import CoreServices
import SwiftUI
import UniformTypeIdentifiers

struct AppFacts: Equatable {
    var path = ""
    var version = ""
    var site = ""
    var used: Date?
    var times = 0
    var size = 0.0
    var memory = 0.0
    var isBlank: Bool { memory == 0 && version.isEmpty && site.isEmpty }

    static func read(_ path: String, _ pid: pid_t?) -> AppFacts {
        var f = AppFacts(path: path)
        let info = Bundle(path: path)?.infoDictionary ?? [:]
        f.site = [info["CrAppModeShortcutURL"] as? String, (info["Manifest"] as? [String: Any])?["start_url"] as? String].compactMap { $0 }.compactMap { URL(string: $0)?.host() }.first ?? ""
        if f.site.isEmpty { f.version = info["CFBundleShortVersionString"] as? String ?? "" }
        if let item = MDItemCreate(nil, path as CFString) {
            f.used = MDItemCopyAttribute(item, kMDItemLastUsedDate) as? Date
            f.times = (MDItemCopyAttribute(item, "kMDItemUseCount" as CFString) as? NSNumber)?.intValue ?? 0
            f.size = ["kMDItemPhysicalSize", "kMDItemFSSize"].compactMap { (MDItemCopyAttribute(item, $0 as CFString) as? NSNumber)?.doubleValue }.first ?? 0
        }
        if let pid, f.site.isEmpty { f.memory = weigh(pid) }
        return f
    }

    private static let boss: (@convention(c) (pid_t) -> pid_t)? = dlsym(UnsafeMutableRawPointer(bitPattern: -2), "responsibility_get_pid_responsible_for_pid").map { unsafeBitCast($0, to: (@convention(c) (pid_t) -> pid_t).self) }

    static func weigh(_ pid: pid_t) -> Double {
        var all = [pid_t](repeating: 0, count: Int(max(0, proc_listallpids(nil, 0))) + 64)
        let n = Int(proc_listallpids(&all, Int32(all.count * MemoryLayout<pid_t>.size)))
        return all.prefix(max(0, n)).filter { $0 == pid || $0 > 0 && boss?($0) == pid }.reduce(0) { $0 + own($1) }
    }
    private static func own(_ pid: pid_t) -> Double {
        var r = rusage_info_v4()
        let ok = withUnsafeMutablePointer(to: &r) { p in p.withMemoryRebound(to: rusage_info_t?.self, capacity: 1) { proc_pid_rusage(pid, RUSAGE_INFO_V4, $0) } }
        return ok == 0 ? Double(r.ri_phys_footprint) : 0
    }
}

@Observable final class Facts {
    static let shared = Facts()
    var now = AppFacts()
    @ObservationIgnored private var asked = ""
    @ObservationIgnored private let queue = DispatchQueue(label: "moshidock.facts", qos: .userInitiated)

    func load(_ path: String) {
        asked = path; let pid = Apps.shared.info(path)?.pid
        queue.async { [weak self] in
            let f = AppFacts.read(path, pid)
            DispatchQueue.main.async { guard let self, self.asked == path, self.now != f else { return }; self.now = f }
        }
    }
    func of(_ path: String) -> AppFacts { now.path == path ? now : AppFacts(path: path) }
}

struct AppLine: Seen {
    var path: String
    var seen: some View {
        let f = Facts.shared.of(path)
        HStack(spacing: 8) {
            Text(f.memory > 0 ? tr("Đang dùng \(SystemStats.bytes(f.memory)) bộ nhớ", "Using \(SystemStats.bytes(f.memory)) of memory") : " ")
            Spacer(minLength: 0)
            Text(f.site.isEmpty ? f.version.isEmpty ? "" : tr("Bản \(f.version)", "Version \(f.version)") : f.site)
        }.font(.system(size: 11)).monospacedDigit().foregroundStyle(Theme.dim).lineLimit(1)
    }
}

struct AppCard: Seen {
    var path: String
    var seen: some View {
        let f = Facts.shared.of(path), isOpen = Apps.shared.info(path) != nil, badge = Apps.shared.badges[path] ?? ""
        VStack(alignment: .leading, spacing: 13) {
            HStack(spacing: 11) {
                Image(nsImage: Apps.shared.icon(path)).resizable().interpolation(.high).frame(width: 42, height: 42)
                VStack(alignment: .leading, spacing: 2) {
                    Text(Apps.shared.name(path)).font(.system(size: 14.5, weight: .semibold)).lineLimit(1)
                    Text(badge.isEmpty ? isOpen ? tr("Đang chạy, chưa mở cửa sổ nào", "Running, no open windows") : tr("Chưa mở", "Not open") : isOpen || Int(badge) == nil ? tr("Có thông báo mới", "New notifications") : tr("\(badge) thông báo", "\(badge) notifications"))
                        .font(.system(size: 12)).foregroundStyle(Theme.dim).lineLimit(1)
                }
                Spacer(minLength: 0)
            }
            VStack(spacing: 7) {
                if !f.site.isEmpty { row(tr("Trang web", "Website"), f.site) }
                if let d = f.used { row(tr("Mở lần cuối", "Last opened"), VN.ago(d)) }
                if f.times > 0 { row(tr("Đã mở", "Opened"), tr("\(f.times) lần", f.times == 1 ? "once" : "\(f.times) times")) }
                if f.memory > 0 { row(tr("Bộ nhớ đang dùng", "Memory in use"), SystemStats.bytes(f.memory)) }
                if f.size > 0 { row(tr("Dung lượng", "Size on disk"), SystemStats.bytes(f.size)) }
                if !f.version.isEmpty { row(tr("Phiên bản", "Version"), f.version) }
            }
            HStack(spacing: 8) {
                Button(tr("Mở", "Open")) { Peek.shared.hide(now: true); Apps.shared.open(path) }
                Button(tr("Hiện trong Finder", "Show in Finder")) { Peek.shared.hide(now: true); NSWorkspace.shared.activateFileViewerSelecting([URL(fileURLWithPath: path)]) }
            }
        }.frame(width: 244)
    }
    private func row(_ name: String, _ value: String) -> some View {
        HStack(spacing: 10) { Text(name).foregroundStyle(Theme.dim); Spacer(minLength: 0); Text(value).monospacedDigit().truncationMode(.middle) }.font(.system(size: 12.5)).lineLimit(1)
    }
}

struct TrashPanel: Seen {
    var seen: some View {
        let t = Trash.shared
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(tr("Thùng rác", "Trash")).font(.system(size: 13, weight: .semibold))
                if t.count > 0 { Text(tr("\(t.count) mục", t.count == 1 ? "1 item" : "\(t.count) items")).font(.system(size: 12)).foregroundStyle(Theme.dim) }
                Spacer()
                if t.count > 0 { Button(tr("Dọn…", "Empty…")) { Peek.shared.hide(now: true); t.emptyAll() }.buttonStyle(Ghost(pad: 4)).font(.system(size: 12)) }
                Button(tr("Mở Finder", "Open Finder")) { Peek.shared.hide(now: true); NSWorkspace.shared.open(Trash.url) }.buttonStyle(Ghost(pad: 4)).font(.system(size: 12))
            }
            if t.isBarred {
                Text(tr("Moshi Dock cần quyền điều khiển Finder để xem trong Thùng rác có gì.", "Moshi Dock needs permission to control Finder to see what is in the Trash.")).font(.system(size: 13)).foregroundStyle(Theme.dim).fixedSize(horizontal: false, vertical: true)
                Button(tr("Cho phép", "Allow")) { Peek.shared.hide(now: true); Script.permission("com.apple.finder", ask: true) { s in if s != 0 { openPrivacy("Automation") } } }
            } else if t.count == 0 {
                Text(tr("Thùng rác đang trống.", "The Trash is empty.")).font(.system(size: 13)).foregroundStyle(Theme.dim)
            } else {
                FileGrid(files: t.files) { _ in Peek.shared.hide(now: true); NSWorkspace.shared.open(Trash.url) }
            }
        }.frame(width: 346)
    }
}

struct FileGrid: Seen {
    var files: [URL]
    var open: (URL) -> Void
    var seen: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.fixed(82), spacing: 6), count: 4), alignment: .leading, spacing: 6) {
            ForEach(files, id: \.self) { f in
                Button { open(f) } label: {
                    VStack(spacing: 4) {
                        FileThumb(url: f).frame(width: 52, height: 52)
                        Text(f.pathExtension == "app" ? f.deletingPathExtension().lastPathComponent : f.lastPathComponent).font(.system(size: 11)).lineLimit(2).multilineTextAlignment(.center).truncationMode(.middle).frame(width: 74, height: 28, alignment: .top)
                    }
                }.buttonStyle(Ghost(pad: 4)).help(f.lastPathComponent)
                    .onDrag { NSItemProvider(object: f as NSURL) }
            }
        }
    }
}

extension NSWorkspace {
    func face(_ url: URL) -> NSImage {
        if FileManager.default.fileExists(atPath: url.path) { return icon(forFile: url.path) }
        return icon(for: url.hasDirectoryPath && url.pathExtension.isEmpty ? .folder : UTType(filenameExtension: url.pathExtension) ?? .data)
    }
}
