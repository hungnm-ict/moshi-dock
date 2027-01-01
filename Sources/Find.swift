import SwiftUI

struct Finding: Identifiable {
    var id: String
    var tab: Tab
    var names: (String, String)
    var words = ""
    var title: String { tr(names.0, names.1) }

    static func plain(_ text: String) -> String {
        return text.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: nil).replacingOccurrences(of: "đ", with: "d")
    }

    func matches(_ query: String) -> Bool {
        let parts = Self.plain(names.0 + " " + names.1 + " " + words).split { !$0.isLetter && !$0.isNumber }
        return Self.plain(query).split(separator: " ").allSatisfy { word in parts.contains { $0.hasPrefix(word) } }
    }

    static func search(_ query: String) -> [Finding] {
        return all.filter { $0.matches(query) }
    }

    static var all: [Finding] {
        let always = Store.shared.config.hideMode == .always
        var found = [
            Finding(id: "replace", tab: .general, names: ("Thay Dock của macOS", "Replace the macOS Dock"), words: "dock cũ old ẩn hide"),
            Finding(id: "login", tab: .general, names: ("Mở Moshi Dock cùng máy", "Open Moshi Dock at login"), words: "khởi động startup start"),
            Finding(id: "language", tab: .general, names: ("Ngôn ngữ", "Language"), words: "tiếng việt anh english vietnamese"),
            Finding(id: "badges", tab: .general, names: ("Số thông báo và danh sách cửa sổ", "Notification counts and window lists"), words: "badge zalo slack whatsapp trợ năng accessibility quyền permission"),
            Finding(id: "ring", tab: .general, names: ("Nhảy khi có thông báo mới", "Bounce on a new notification"), words: "bell chuông"),
            Finding(id: "privacy", tab: .general, names: ("Dữ liệu ra ngoài máy", "Data that leaves this Mac"), words: "riêng tư privacy mạng network youtube spotify"),
            Finding(id: "iconSize", tab: .look, names: ("Cỡ biểu tượng", "Icon size"), words: "to nhỏ big small kích thước"),
            Finding(id: "magnify", tab: .look, names: ("Phóng to khi rê chuột", "Magnify on hover"), words: "zoom"),
            Finding(id: "pets", tab: .look, names: ("Hiện thú nuôi trên dock", "Show pets on the dock"), words: "chó mèo bạch tuộc cat dog octopus"),
            Finding(id: "petPace", tab: .look, names: ("Mức quậy của thú", "How lively the pets are"), words: "yên vừa náo nhiệt quiet lively phiền"),
            Finding(id: "petSize", tab: .look, names: ("Cỡ thú", "Pet size"), words: "to nhỏ big small"),
            Finding(id: "petStyle", tab: .look, names: ("Nét vẽ của thú", "Pet art style"), words: "sticker pixel riso mực bút chì giấy cắt phong cách ink pencil paper"),
            Finding(id: "labels", tab: .look, names: ("Hiện tên khi rê chuột", "Show names on hover"), words: "nhãn label"),
            Finding(id: "hide", tab: .dock, names: ("Ẩn hiện", "Visibility"), words: "tự ẩn auto hide luôn hiện always né avoid"),
            Finding(id: "rise", tab: .dock, names: ("Cảnh nhô lên trên dock", "Scene above the dock"), words: "cao thấp tall theme che"),
            Finding(id: "motion", tab: .dock, names: ("Cảnh chuyển động", "Moving scenes"), words: "animation cpu pin battery"),
            Finding(id: "realTime", tab: .dock, names: ("Thành phố theo giờ thật", "Cities in real time"), words: "thời tiết weather mưa rain đêm night ngày day giờ hour tokyo london"),
            Finding(id: "smooth", tab: .dock, names: ("Độ mượt của cảnh và thú", "Smoothness of scenes and pets"), words: "fps cpu pin battery"),
            Finding(id: "screens", tab: .dock, names: ("Hiện trên mọi màn hình", "Show on all displays"), words: "monitor phụ external"),
            Finding(id: "running", tab: .dock, names: ("Hiện ứng dụng đang mở chưa ghim", "Show running apps that are not pinned"), words: "app"),
            Finding(id: "tuck", tab: .dock, names: ("Bấm lần nữa để thu nhỏ", "Click again to minimize"), words: "minimize thu nhỏ ẩn hide click bấm icon"),
            Finding(id: "panes", tab: .dock, names: ("Xem trước cửa sổ khi rê chuột", "Preview windows on hover"), words: "preview windows hover cửa sổ ảnh thu nhỏ thumbnail"),
            Finding(id: "glimpse", tab: .dock, names: ("Nhìn thử cửa sổ cỡ thật", "Peek at the real window"), words: "peek aero preview xem trước to"),
            Finding(id: "cards", tab: .dock, names: ("Thẻ thông tin khi rê chuột", "Info cards on hover"), words: "preview hover widget tiện ích thư mục thùng rác trash folder app"),
            Finding(id: "leavers", tab: .dock, names: ("Thoát khi đóng cửa sổ cuối", "Quit when the last window closes"), words: "quit close tắt app đóng thoát windows ram"),
            Finding(id: "spaceTile", tab: .dock, names: ("Hiện nút Không gian trên dock", "Show the Space button on the dock"), words: "workspace space biểu tượng đầu first icon"),
            Finding(id: "space", tab: .workspaces, names: ("Thêm hoặc xoá không gian", "Add or delete a space"), words: "workspace"),
            Finding(id: "shortcuts", tab: .workspaces, names: ("Phím tắt", "Keyboard shortcuts"), words: "bàn phím hotkey chụp quay ghi capture record clipboard bảng nhớ tạm"),
            Finding(id: "apps", tab: .workspaces, names: ("Ứng dụng trên dock", "Apps on the dock"), words: "ghim pin thêm add"),
            Finding(id: "folders", tab: .workspaces, names: ("Thư mục trên dock", "Folders on the dock"), words: "downloads tải về thêm add"),
        ]
        if always {
            found.append(Finding(id: "room", tab: .dock, names: ("Cửa sổ dừng ở đâu", "Where windows stop"), words: "zoom phóng to"))
        }
        found += Theme.list.map { Finding(id: "theme." + $0.id.rawValue, tab: .look, names: $0.names, words: "theme giao diện look " + $0.notes.0 + " " + $0.notes.1) }
        found += WidgetKind.allCases.map { Finding(id: "widget." + $0.rawValue, tab: .widgets, names: ($0.title, $0.title), words: "tiện ích widget " + $0.rawValue) }
        return found
    }
}

struct Spot: Equatable {
    var id: String
    var count: Int
}

@Observable final class SettingsNav {
    var tab: Tab? = .general
    var query = ""
    var spot: Spot?

    func go(_ finding: Finding) {
        tab = finding.tab
        spot = Spot(id: finding.id, count: (spot?.count ?? 0) + 1)
    }
}

struct Mark: ViewModifier {
    var id: String
    @Environment(SettingsNav.self) private var nav: SettingsNav?
    @State private var isLit = false

    func body(content: Content) -> some View {
        content.id(id)
            .background { RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Color.accentColor.opacity(isLit ? 0.22 : 0)).padding(-7) }
            .task(id: nav?.spot) {
                guard nav?.spot?.id == id else {
                    isLit = false
                    return
                }
                withAnimation(.easeOut(duration: 0.2)) { isLit = true }
                try? await Task.sleep(for: .seconds(1.8))
                withAnimation(.easeOut(duration: 0.6)) { isLit = false }
            }
    }
}

extension View {
    func mark(_ id: String) -> some View {
        return modifier(Mark(id: id))
    }
}

struct Seeker<Content: View>: Seen {
    var nav: SettingsNav
    @ViewBuilder var content: Content
    var seen: some View {
        ScrollViewReader { reader in
            content.task(id: nav.spot) {
                guard let spot = nav.spot else { return }
                try? await Task.sleep(for: .milliseconds(120))
                withAnimation(.easeInOut(duration: 0.25)) { reader.scrollTo(spot.id, anchor: .center) }
            }
        }
    }
}
