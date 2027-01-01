import SwiftUI
import Observation

enum WidgetKind: String, Codable, CaseIterable, Identifiable {
    case music, calendar, clock, weather, system, focus, clipboard, voice, capture, pet, quota
    var id: String { rawValue }
    var title: String {
        switch self {
        case .music: tr("Nhạc", "Music"); case .calendar: tr("Lịch", "Calendar"); case .clock: tr("Đồng hồ", "Clock"); case .weather: tr("Thời tiết", "Weather")
        case .system: tr("Hệ thống", "System"); case .focus: tr("Tập trung", "Focus"); case .clipboard: tr("Bảng nhớ tạm", "Clipboard")
        case .voice: tr("Ghi âm", "Voice"); case .capture: tr("Chụp và quay màn hình", "Screenshot and recording"); case .pet: tr("Thú nuôi", "Pet")
        case .quota: tr("Hạn mức AI", "AI limits")
        }
    }
    var detail: String {
        switch self {
        case .music: tr("Spotify, Apple Music, YouTube, SoundCloud, VLC… Có lời bài hát với Spotify và Apple Music", "Spotify, Apple Music, YouTube, SoundCloud, VLC… With lyrics for Spotify and Apple Music")
        case .calendar: tr("Sự kiện kế tiếp, lịch tháng kèm âm lịch", "Next event, month view with lunar dates")
        case .clock: tr("Giờ hiện tại và giờ các thành phố khác", "The time here and in other cities")
        case .weather: tr("Nhiệt độ, 24 giờ tới và 5 ngày tới", "Temperature, the next 24 hours and 5 days")
        case .system: tr("CPU, bộ nhớ, pin, ổ đĩa, mạng", "CPU, memory, battery, disk, network")
        case .focus: tr("Hẹn giờ tập trung", "Focus timer")
        case .clipboard: tr("Chữ, ảnh, video và file đã chép, bấm để dán vào app đang dùng", "Text, pictures, videos and files you copied, click to paste into the app in use")
        case .voice: tr("Ghi micro hoặc tiếng của máy, nghe lại ngay trên dock", "Record the microphone or system audio and play it back on the dock")
        case .quota: tr("Claude và Codex đã dùng bao nhiêu, bao giờ làm mới", "How much of Claude and Codex is used, and when it resets")
        case .pet: tr("Cho ăn, chơi bóng, vuốt ve bạn nhỏ trên dock", "Feed, play ball with and pet the little friend on your dock")
        case .capture: tr("Ảnh và video theo vùng, cửa sổ hoặc cả màn hình", "Images and videos of an area, a window or the full screen")
        }
    }
    var symbol: String {
        switch self {
        case .music: "music.note"; case .calendar: "calendar"; case .clock: "clock"; case .weather: "cloud.sun"
        case .system: "cpu"; case .focus: "timer"; case .clipboard: "doc.on.clipboard"
        case .voice: "mic"; case .capture: "camera.viewfinder"; case .pet: "pawprint"
        case .quota: "gauge.medium"
        }
    }
}

enum HideMode: String, Codable, CaseIterable { case always, dodge, auto
    var title: String { switch self { case .always: tr("Luôn hiện", "Always shown"); case .dodge: tr("Né cửa sổ", "Avoid windows"); case .auto: tr("Tự ẩn", "Auto-hide") } }
    var detail: String { switch self {
        case .always: tr("Dock ở yên trên màn hình, cửa sổ phóng to dừng lại phía trên dock.", "The dock stays on screen and zoomed windows stop above it.")
        case .dodge: tr("Dock lặn xuống khi có cửa sổ che chỗ của nó. Chạm mép dưới màn hình để gọi lên.", "The dock slides away when a window covers its place. Touch the bottom edge to bring it back.")
        case .auto: tr("Dock chỉ nổi lên khi bạn chạm mép dưới màn hình.", "The dock appears only when you touch the bottom edge.") } }
}

enum Rise: String, Codable, CaseIterable { case auto, tall, bar
    var title: String { switch self { case .auto: tr("Tự hạ khi có cửa sổ", "Lower under windows"); case .tall: tr("Luôn nhô lên", "Always above"); case .bar: tr("Không có cảnh, chỉ thanh dock", "No scene, just the bar") } }
}

struct City: Codable, Equatable { var name: String; var lat: Double; var lon: Double }

struct Workspace: Codable, Identifiable, Equatable {
    var id = UUID().uuidString
    var name: String
    var symbol: String
    var apps: [String]
    var folders: [String]
    var widgets: [WidgetKind]
    var spans: [String: Int]? = nil      // cỡ thẻ theo ô; để trống thì dùng cỡ mặc định
}

struct Config: Codable {
    var theme = ThemeID.hanoi
    var iconSize = 58.0
    var magnifyOn = true
    var magnify = 1.35
    var hideMode = HideMode.always
    var room = RoomMode.full    // chừa chỗ cho dock khi luôn hiện
    var allScreens = false
    var showLabels = true
    var smooth = Smooth.calm
    var motion = true
    var realTime = true
    var rise = Rise.auto
    var language = Language.vi
    var showOtherRunning = true
    var showSpace = false
    var tuckOnPress = true
    var showPanes = true
    var showCards = true
    var showGlimpse = true
    var leavers: [String] = []
    var badges = true
    var ring = true            // nhảy khi có thông báo mới
    var replaceDock = false
    var welcomed = false
    var workspaces: [Workspace] = []
    var current = ""
    var city = City(name: "Hà Nội", lat: 21.028, lon: 105.834)
    var worldClocks = ["Asia/Tokyo", "Europe/London", "America/New_York"]
    var focusMinutes = 25
    var shotCopy = true
    var shotDelay = 0
    var recSystemAudio = true
    var recMic = false
    var micID = ""             // để trống là micro mặc định của macOS
    var voiceMic = true
    var voiceSystem = false
    var voiceMemos = true      // đưa bản ghi vào app Ghi âm của macOS
    var recCursor = true
    var addedCapture = false
    var pets: [PetData] = []
    var petSize = 1.0
    var petsHidden = false
    var addedPet = false
    var home = PetHome()
}

@Observable final class Store {
    static let shared = Store()
    static let dir: URL = {
        let base = ProcessInfo.processInfo.environment["DOCK_HOME"].map { URL(fileURLWithPath: $0) }
            ?? FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent("Moshi Dock")
        try? FileManager.default.createDirectory(at: base, withIntermediateDirectories: true)
        return base
    }()
    private static var file: URL { dir.appendingPathComponent("config.json") }

    var config: Config { didSet { if config.language != oldValue.language { Lang.shared.current = config.language }; scheduleSave(); onChange?() } }
    @ObservationIgnored var onChange: (() -> Void)?
    @ObservationIgnored private var pending: DispatchWorkItem?

    init() {
        config = Self.load(); Lang.shared.current = config.language
        if config.workspaces.isEmpty {
            config.workspaces = Self.seed()
            if let size = CFPreferencesCopyAppValue("tilesize" as CFString, "com.apple.dock" as CFString) as? Double, size >= 32 { config.iconSize = min(size, 72) }
        }
        if !config.addedCapture { // bản đầu có hai tiện ích này: đặt sẵn vào không gian đang dùng
            let i = config.workspaces.firstIndex { $0.id == config.current } ?? 0
            for k in [WidgetKind.capture, .voice] where !config.workspaces[i].widgets.contains(k) { config.workspaces[i].widgets.append(k) }
            config.addedCapture = true
        }
        if !config.addedPet { // tặng sẵn một chú mèo mướp
            let i = config.workspaces.firstIndex { $0.id == config.current } ?? 0
            if !config.workspaces[i].widgets.contains(.pet) { config.workspaces[i].widgets.append(.pet) }
            if config.pets.isEmpty { config.pets = [PetData(kind: .tabby, name: PetKind.tabby.defaultName)] }
            config.addedPet = true
        }
        if !config.workspaces.contains(where: { $0.id == config.current }) { config.current = config.workspaces[0].id }
    }

    /// Khóa mới thêm ở bản sau lấy giá trị mặc định, không làm mất cấu hình cũ.
    private static func load() -> Config {
        guard let data = try? Data(contentsOf: file) else { return Config() }
        if let saved = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
           let defData = try? JSONEncoder().encode(Config()),
           let def = try? JSONSerialization.jsonObject(with: defData) as? [String: Any],
           let merged = try? JSONSerialization.data(withJSONObject: def.merging(saved) { $1 }),
           let c = try? JSONDecoder().decode(Config.self, from: merged) { return c }
        // Không đọc được thì giữ lại bản cũ để còn cứu.
        try? data.write(to: dir.appendingPathComponent("config-hong.json"))
        return Config()
    }

    private func scheduleSave() {
        pending?.cancel()
        let w = DispatchWorkItem { [weak self] in self?.saveNow() }
        pending = w
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4, execute: w)
    }
    func saveNow() {
        let e = JSONEncoder(); e.outputFormatting = [.prettyPrinted, .withoutEscapingSlashes]
        if let d = try? e.encode(config) { try? d.write(to: Self.file, options: .atomic) }
    }

    var wsIndex: Int { config.workspaces.firstIndex { $0.id == config.current } ?? 0 }
    var ws: Workspace {
        get { config.workspaces[wsIndex] }
        set { config.workspaces[wsIndex] = newValue }
    }
    var theme: Theme { Theme.all[config.theme]! }

    func setLeaver(_ path: String, _ on: Bool) { config.leavers = config.leavers.filter { $0 != path } + (on ? [path] : []) }
    func nextWorkspace(_ step: Int = 1) {
        let n = config.workspaces.count
        config.current = config.workspaces[(wsIndex + step + n) % n].id
    }

    static func systemDock() -> (apps: [String], folders: [String]) {
        func paths(_ key: String) -> [String] {
            let arr = CFPreferencesCopyAppValue(key as CFString, "com.apple.dock" as CFString) as? [[String: Any]] ?? []
            return arr.compactMap { t in
                guard let td = t["tile-data"] as? [String: Any], let fd = td["file-data"] as? [String: Any],
                      let s = fd["_CFURLString"] as? String, let u = URL(string: s) else { return nil }
                return u.isFileURL ? u.path : s
            }.filter { FileManager.default.fileExists(atPath: $0) }
        }
        return (paths("persistent-apps"), paths("persistent-others"))
    }

    static let finder = "/System/Library/CoreServices/Finder.app"

    private static func seed() -> [Workspace] {
        let d = systemDock()
        let downloads = FileManager.default.urls(for: .downloadsDirectory, in: .userDomainMask)[0].path
        func have(_ names: [String]) -> [String] {
            [finder] + names.flatMap { ["/Applications/\($0).app", "/System/Applications/\($0).app", "/System/Applications/Utilities/\($0).app", "/System/Volumes/Preboot/Cryptexes/App/System/Applications/\($0).app"] }
                .filter { FileManager.default.fileExists(atPath: $0) }
        }
        var list = [Workspace(name: "Hằng ngày", symbol: "sun.max", apps: [finder] + d.apps.filter { $0 != finder },
                              folders: d.folders.isEmpty ? [downloads] : d.folders, widgets: [.music, .calendar, .clock, .weather])]
        let design = have(["Figma Beta", "Figma", "Spline", "Blender", "SF Symbols beta", "Google Chrome", "Preview"])
        if design.count > 3 { list.append(Workspace(name: "Thiết kế", symbol: "paintbrush.pointed", apps: design, folders: [downloads], widgets: [.music, .focus, .clipboard, .clock])) }
        let code = have(["Claude", "Xcode", "Visual Studio Code", "Terminal", "Google Chrome", "Notion"])
        if code.count > 3 { list.append(Workspace(name: "Lập trình", symbol: "chevron.left.forwardslash.chevron.right", apps: code, folders: [downloads], widgets: [.music, .system, .focus, .clock])) }
        return list
    }
}
