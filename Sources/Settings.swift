import AppKit
import SwiftUI

enum Tab: String, CaseIterable, Identifiable { case general, look, dock, widgets, workspaces
    var id: String { rawValue }
    var title: String { switch self { case .look: tr("Giao diện", "Look"); case .dock: "Dock"; case .widgets: tr("Tiện ích", "Widgets"); case .workspaces: tr("Không gian", "Spaces"); case .general: tr("Chung", "General") } }
    var symbol: String { switch self { case .look: "paintpalette"; case .dock: "dock.rectangle"; case .widgets: "square.grid.2x2"; case .workspaces: "square.stack"; case .general: "gearshape" } }
}

struct SettingsView: Seen {
    @Bindable var nav: SettingsNav
    @FocusState private var isSearching: Bool
    var seen: some View {
        NavigationSplitView {
            sidebar.navigationSplitViewColumnWidth(210)
                .searchable(text: $nav.query, placement: .sidebar, prompt: Text(tr("Tìm cài đặt", "Search settings")))
                .searchFocused($isSearching)
                .onSubmit(of: .search) {
                    if let first = Finding.search(nav.query).first {
                        nav.go(first)
                    }
                }
        } detail: {
            Seeker(nav: nav) {
                Group { switch nav.tab ?? .general { case .general: GeneralTab(); case .look: LookTab(); case .dock: DockTab(); case .widgets: WidgetTab(); case .workspaces: WorkspaceTab() } }
                    .formStyle(.grouped).navigationTitle((nav.tab ?? .general).title)
            }
        }
        .frame(minWidth: 760, minHeight: 520).environment(nav)
        .background { Button("") { isSearching = true }.keyboardShortcut("f").opacity(0).accessibilityHidden(true) }
    }

    @ViewBuilder private var sidebar: some View {
        if nav.query.trimmingCharacters(in: .whitespaces).isEmpty {
            List(Tab.allCases, selection: $nav.tab) { Label($0.title, systemImage: $0.symbol).tag($0) }
        } else {
            let found = Finding.search(nav.query)
            List {
                ForEach(found) { finding in
                    Button { nav.go(finding) } label: {
                        Label {
                            VStack(alignment: .leading, spacing: 1) {
                                Text(finding.title).lineLimit(2)
                                Text(finding.tab.title).font(.system(size: 11)).foregroundStyle(.secondary)
                            }
                        } icon: { Image(systemName: finding.tab.symbol) }.frame(maxWidth: .infinity, alignment: .leading).contentShape(Rectangle())
                    }.buttonStyle(.plain).padding(.vertical, 2)
                }
                if found.isEmpty { Text(tr("Không có mục nào khớp. Thử một từ ngắn hơn.", "Nothing matches. Try a shorter word.")).font(.callout).foregroundStyle(.secondary) }
            }
        }
    }
}

struct ThemeSwatch: Seen {
    var id: ThemeID; var selected: Bool
    var seen: some View {
        let t = Theme.all[id]!, k = 0.86, W = 212.0, H = 56.0
        VStack(alignment: .leading, spacing: 8) {
            ZStack {
                LinearGradient(colors: [Color(hex: 0xC3D0D6), Color(hex: 0x8FA3AD)], startPoint: .top, endPoint: .bottom)
                ZStack(alignment: .bottomLeading) {
                    DockStrip(id: id, W: W, H: H, k: k)
                    HStack(spacing: 7) {
                        ForEach(Array(Store.shared.ws.apps.prefix(3)), id: \.self) { p in
                            let i = Apps.shared.icon(p)
                            Image(nsImage: i).resizable().interpolation(.high).frame(width: 32, height: 32)
                        }
                        let l = t.look(.clock)
                        Text(VN.time(Date())).font(.system(size: 15, weight: .semibold)).foregroundStyle(id == .kinh ? .black : l.ink)
                            .frame(width: 64, height: 40).background { TileBack(theme: t, look: l, kind: .clock, k: 0.8, hovered: false) }
                    }.frame(width: W, height: H)
                }.padding(.top, [.kinh, .kinhtrong, .suong].contains(id) ? 35 : -20)
            }.frame(height: 118).clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(selected ? Color.accentColor : .primary.opacity(0.1), lineWidth: selected ? 3 : 1))
            VStack(alignment: .leading, spacing: 1) { Text(t.name).font(.system(size: 13, weight: .semibold)); Text(t.note).font(.system(size: 11.5)).foregroundStyle(.secondary).lineLimit(2) }
        }.contentShape(Rectangle())
    }
}
struct ThemeGrid: Seen {
    var ids: [ThemeID]
    var columns = 2
    var seen: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 14, alignment: .top), count: columns), spacing: 16) {
            ForEach(ids) { t in
                Button { Store.shared.config.theme = t } label: { ThemeSwatch(id: t, selected: Store.shared.config.theme == t) }.buttonStyle(.plain).mark("theme." + t.rawValue)
                    .accessibilityLabel(Theme.all[t]!.name).accessibilityAddTraits(Store.shared.config.theme == t ? .isSelected : [])
            }
        }
    }
}

struct LookTab: Seen {
    @Bindable var s = Store.shared
    var seen: some View {
        Form {
            Section {
                LabeledContent(tr("Cỡ biểu tượng", "Icon size")) { HStack { Slider(value: $s.config.iconSize, in: 32...72); Text("\(Int(s.config.iconSize)) pt").monospacedDigit().frame(width: 48, alignment: .trailing) } }.mark("iconSize")
                Toggle(tr("Phóng to khi rê chuột", "Magnify on hover"), isOn: $s.config.magnifyOn).mark("magnify")
                if s.config.magnifyOn { LabeledContent(tr("Mức phóng to", "Magnification")) { HStack { Slider(value: $s.config.magnify, in: 1.1...2); Text("\(Int(s.config.magnify * 100))%").monospacedDigit().frame(width: 48, alignment: .trailing) } } }
                Toggle(tr("Hiện tên khi rê chuột", "Show names on hover"), isOn: $s.config.showLabels).mark("labels")
            } footer: { Text(tr("Nếu dock dài hơn màn hình, Moshi Dock tự thu nhỏ biểu tượng cho vừa.", "If the dock is wider than the screen, Moshi Dock shrinks the icons to fit.")) }
            Section(tr("Thú nuôi", "Pets")) {
                Toggle(tr("Hiện thú nuôi trên dock", "Show pets on the dock"), isOn: Binding(get: { !Pets.shared.hidden }, set: { Pets.shared.hidden = !$0 })).mark("pets")
                Picker(tr("Mức quậy", "Liveliness"), selection: $s.config.home.pace) { ForEach(PetPace.allCases) { Text($0.title).tag($0) } }.pickerStyle(.segmented).mark("petPace")
                LabeledContent(tr("Cỡ thú", "Pet size")) { HStack { Slider(value: $s.config.petSize, in: 0.7...1.5); Text("\(Int(s.config.petSize * 100))%").monospacedDigit().frame(width: 48, alignment: .trailing) } }.mark("petSize")
                VStack(alignment: .leading, spacing: 8) { Text(tr("Nét vẽ", "Art style")); StylePicker(kind: Pets.shared.current?.kind ?? .tabby, columns: 6, size: 52) }.mark("petStyle")
            }
            ForEach(ThemeGroup.allCases) { g in Section(g.title) { ThemeGrid(ids: g.ids).padding(.vertical, 6) } }
        }
    }
}

struct ReplaceToggle: Seen {
    @Bindable var s = Store.shared
    var seen: some View {
        Toggle(isOn: Binding(get: { s.config.replaceDock }, set: { AppDelegate.shared.setReplace($0) })) {
            Text(tr("Thay Dock của macOS", "Replace the macOS Dock")); Text(tr("Dock cũ ẩn đi và Moshi Dock mở cùng máy. Tắt mục này hoặc thoát Moshi Dock thì Dock cũ trở lại như trước.", "The old Dock hides and Moshi Dock opens with your Mac. Turn this off or quit Moshi Dock and the old Dock comes back as it was."))
        }.fixedSize(horizontal: false, vertical: true)
    }
}

/// Chừa chỗ cho dock khi luôn hiện.
struct RoomRow: Seen {
    @Bindable var s = Store.shared
    var seen: some View {
        Picker(selection: Binding(get: { s.config.room }, set: { s.config.room = $0; if $0 != .none, !AXIsProcessTrusted() { ask() } })) { ForEach(RoomMode.allCases, id: \.self) { Text($0.title).tag($0) } } label: { Text(tr("Cửa sổ dừng ở đâu", "Where windows stop")); Text(tr("Áp dụng cho cửa sổ phóng to hoặc xếp chạm đáy màn hình. Cửa sổ bạn tự kéo xuống thấp thì để yên.", "For windows zoomed or tiled to the bottom of the screen. Windows you drag low yourself are left alone.")) }
        if s.config.room != .none { TimelineView(.periodic(from: .now, by: 2)) { _ in
            if !AXIsProcessTrusted() { HStack { Text(tr("Cần quyền Trợ năng để co cửa sổ lại. Chưa cho phép thì cửa sổ vẫn nằm dưới dock.", "Resizing windows needs the Accessibility permission. Without it, windows stay under the dock.")).font(.callout).foregroundStyle(.secondary); Spacer(); Button(tr("Mở phần Trợ năng", "Open Accessibility")) { ask(); openPrivacy("Accessibility") } } }
        } }
    }
    private func ask() { AXIsProcessTrustedWithOptions([kAXTrustedCheckOptionPrompt.takeUnretainedValue(): true] as CFDictionary) }
}

struct DockTab: Seen {
    @Bindable var s = Store.shared
    var seen: some View {
        Form {
            Section {
                Picker(selection: $s.config.hideMode) { ForEach(HideMode.allCases, id: \.self) { Text($0.title).tag($0) } } label: { Text(tr("Ẩn hiện", "Visibility")); Text(s.config.hideMode.detail) }.mark("hide")
                if s.config.hideMode == .always { RoomRow().mark("room") }
                Picker(selection: $s.config.rise) { ForEach(Rise.allCases, id: \.self) { Text($0.title).tag($0) } } label: { Text(tr("Cảnh nhô lên trên dock", "Scene above the dock")); Text(tr("Cây, tháp, núi vẽ cao hơn thanh dock. Có cửa sổ ở dưới thì cảnh tự hạ xuống để không che chỗ bạn đang làm.", "Trees, towers and hills rise above the bar. When a window is underneath, the scene lowers so it does not cover your work.")) }.disabled(!s.theme.scene).mark("rise")
                Toggle(isOn: $s.config.motion) { Text(tr("Cảnh chuyển động", "Moving scenes")); Text(tr("Tàu chạy, sương trôi, hoa rơi. Tắt thì cảnh đứng yên như tranh. Cảnh tự nghỉ khi máy bật Low Power Mode hoặc dock bị che kín.", "Trains run, mist drifts, petals fall. Off keeps the scene still like a painting. Scenes rest by themselves in Low Power Mode or when the dock is covered.")) }.mark("motion")
                Toggle(isOn: $s.config.realTime) { Text(tr("Thành phố theo giờ thật", "Cities in real time")); Text(tr("Bên đó đang tối thì cảnh tối, đang mưa thì cảnh mưa. Nửa giờ hỏi open-meteo.com một lần, chỉ gửi toạ độ của thành phố đang chọn.", "When it is night there the scene is dark, when it rains there it rains here. Asks open-meteo.com every half hour and sends only the coordinates of the chosen city.")) }.mark("realTime")
                Picker(selection: $s.config.smooth) { ForEach(Smooth.allCases, id: \.self) { Text($0.title).tag($0) } } label: { Text(tr("Độ mượt của cảnh và thú", "Smoothness of scenes and pets")) }.disabled(!s.config.motion && s.config.petsHidden).mark("smooth")
                Toggle(tr("Hiện trên mọi màn hình", "Show on all displays"), isOn: $s.config.allScreens).mark("screens")
                Toggle(tr("Hiện ứng dụng đang mở chưa ghim", "Show running apps that are not pinned"), isOn: $s.config.showOtherRunning).mark("running")
                Toggle(isOn: $s.config.showSpace) { Text(tr("Hiện nút Không gian trên dock", "Show the Space button on the dock")); Text(tr("Nút đầu tiên của dock, bấm để đổi không gian. Khi tắt vẫn đổi được bằng chuột phải vào chỗ trống trên dock.", "The first button of the dock, click it to change space. When off, right-click an empty part of the dock to change space.")) }.mark("spaceTile")
                Toggle(isOn: $s.config.tuckOnPress) { Text(tr("Bấm lần nữa để thu nhỏ", "Click again to minimize")); Text(tr("App đang ở trước thì bấm vào biểu tượng để thu nhỏ các cửa sổ của nó, bấm tiếp thì hiện lại. Cần quyền Trợ năng, chưa có thì app được ẩn đi.", "Clicking the icon of the app in front minimizes its windows, and clicking again brings them back. Needs Accessibility; without it the app is hidden instead.")) }.mark("tuck")
                Toggle(isOn: $s.config.showPanes) { Text(tr("Xem trước cửa sổ khi rê chuột", "Preview windows on hover")); Text(tr("Rê vào app đang mở để thấy các cửa sổ của nó, bấm vào ảnh để mở đúng cửa sổ đó. Ảnh chỉ chụp lúc rê vào và không lưu lại. Cần quyền Ghi màn hình, chưa có thì hiện tên cửa sổ.", "Hover an open app to see its windows and click one to bring it up. Pictures are taken only while hovering and are never saved. Needs Screen Recording; without it you see the window names.")) }.mark("panes")
                Toggle(isOn: $s.config.showGlimpse) { Text(tr("Nhìn thử cửa sổ cỡ thật", "Peek at the real window")); Text(tr("Dừng chuột trên ảnh một chút thì cửa sổ hiện đúng cỡ, đúng chỗ. Rời chuột là mất, không đổi gì.", "Rest on a picture and the window shows at its real size and place. Move away and it is gone; nothing changes.")) }.disabled(!s.config.showPanes).mark("glimpse")
                Toggle(isOn: $s.config.showCards) { Text(tr("Thẻ thông tin khi rê chuột", "Info cards on hover")); Text(tr("Rê vào tiện ích, thư mục hay Thùng rác để xem nhanh, rồi đưa chuột lên thẻ để bấm. Trình duyệt, terminal, Xcode và Finder chưa có cửa sổ thì hiện dấu trang, dự án và thư mục gần đây.", "Hover a widget, a folder or the Trash for a quick look, then move onto the card to use it. A browser, a terminal, Xcode or Finder without windows shows bookmarks, recent projects and folders.")) }.mark("cards")
            }
            Section { LeaverRows(s: s) } header: { Text(tr("Thoát khi đóng cửa sổ cuối", "Quit when the last window closes")) } footer: {
                Text(tr("App được tick sẽ thoát hẳn khi bạn đóng cửa sổ cuối, giống Windows. App còn file chưa lưu vẫn hỏi trước. App chat thoát rồi thì có thể không báo tin nhắn. Cần quyền Trợ năng.", "Ticked apps quit for good when you close their last window, like on Windows. Apps with unsaved files still ask first. A chat app that has quit may not notify you. Needs Accessibility.")).font(.callout).foregroundStyle(.secondary)
            }.mark("leavers")
        }
    }
}

struct LeaverRows: Seen {
    @Bindable var s: Store
    var seen: some View {
        let open = Apps.shared.running.map(\.path), mine = s.ws.apps + s.config.leavers
        let paths = Array(Set(mine + open)).filter { $0 != Store.finder && $0 != Bundle.main.bundlePath }.sorted { Apps.shared.name($0).localizedCompare(Apps.shared.name($1)) == .orderedAscending }
        ForEach(paths, id: \.self) { p in
            Toggle(isOn: Binding(get: { s.config.leavers.contains(p) }, set: { s.setLeaver(p, $0) })) {
                HStack(spacing: 8) { Image(nsImage: Apps.shared.icon(p)).resizable().interpolation(.high).frame(width: 20, height: 20); Text(Apps.shared.name(p)) }
            }
        }
    }
}

struct WorkspaceTab: Seen {
    @Bindable var s = Store.shared
    static let symbols = ["sun.max", "paintbrush.pointed", "chevron.left.forwardslash.chevron.right", "briefcase", "book", "music.note", "gamecontroller", "house", "camera", "film", "graduationcap", "moon", "leaf", "bolt", "heart", "star"]
    var seen: some View {
        Form {
            Section {
                Picker(tr("Đang sửa", "Editing"), selection: $s.config.current) { ForEach(s.config.workspaces) { Label($0.name, systemImage: $0.symbol).tag($0.id) } }
                HStack {
                    Button(tr("Thêm không gian", "Add space")) { let w = Workspace(name: tr("Không gian \(s.config.workspaces.count + 1)", "Space \(s.config.workspaces.count + 1)"), symbol: "star", apps: [Store.finder], folders: [], widgets: [.music, .clock]); s.config.workspaces.append(w); s.config.current = w.id }.mark("space")
                    Button(tr("Xoá không gian này", "Delete this space"), role: .destructive) { let i = s.wsIndex; let next = s.config.workspaces[i == 0 ? 1 : i - 1].id; let id = s.config.current; s.config.current = next; s.config.workspaces.removeAll { $0.id == id } }.disabled(s.config.workspaces.count < 2)
                }
            } footer: { Text(tr("⌃⌥1 đến ⌃⌥9 chuyển thẳng, ⌃⌥W sang không gian kế tiếp. Chuột phải vào chỗ trống trên dock cũng đổi được. ⌃⌥S chụp vùng, ⌃⌥R quay hoặc dừng quay, ⌃⌥M ghi âm, ⌃⌥V mở bảng nhớ tạm.", "⌃⌥1 to ⌃⌥9 jump straight to a space, ⌃⌥W goes to the next one. Right-clicking an empty part of the dock works too. ⌃⌥S captures an area, ⌃⌥R starts or stops recording, ⌃⌥M records voice, ⌃⌥V opens the clipboard.")).mark("shortcuts") }
            Section {
                TextField(tr("Tên", "Name"), text: Binding(get: { s.ws.name }, set: { s.ws.name = $0 }))
                LabeledContent(tr("Biểu tượng", "Icon")) { LazyVGrid(columns: Array(repeating: GridItem(.fixed(32), spacing: 4), count: 8), spacing: 4) { ForEach(Self.symbols, id: \.self) { x in
                    Button { s.ws.symbol = x } label: { Image(systemName: x).frame(width: 32, height: 28).background(s.ws.symbol == x ? Color.accentColor.opacity(0.25) : .clear, in: RoundedRectangle(cornerRadius: 7)).contentShape(Rectangle()) }.buttonStyle(.plain) } } }
            }
            Section(tr("Tiện ích", "Widgets")) {
                LabeledContent(s.ws.widgets.isEmpty ? tr("Chưa có tiện ích nào", "No widgets yet") : s.ws.widgets.map(\.title).joined(separator: ", ")) { Button(tr("Sắp xếp…", "Arrange…")) { AppDelegate.shared.openSettings(.widgets) } }
            }
            Section(tr("Ứng dụng", "Apps")) {
                List { ForEach(s.ws.apps, id: \.self) { p in
                    HStack { Image(nsImage: Apps.shared.icon(p)).resizable().frame(width: 24, height: 24); Text(Apps.shared.name(p)); Spacer(); Button { s.ws.apps.removeAll { $0 == p } } label: { Image(systemName: "minus.circle") }.buttonStyle(.borderless).accessibilityLabel(tr("Bỏ \(Apps.shared.name(p))", "Remove \(Apps.shared.name(p))")) }
                }.onMove { s.ws.apps.move(fromOffsets: $0, toOffset: $1) } }
                HStack {
                    Button(tr("Thêm ứng dụng…", "Add app…")) { pick(apps: true) }.mark("apps")
                    Button(tr("Lấy từ Dock macOS", "Import from the macOS Dock")) { let d = Store.systemDock().apps; s.ws.apps += d.filter { !s.ws.apps.contains($0) } }
                }
            }
            Section(tr("Thư mục", "Folders")) {
                ForEach(s.ws.folders, id: \.self) { p in HStack { Image(nsImage: Apps.shared.icon(p)).resizable().frame(width: 24, height: 24); Text(Apps.shared.name(p)); Spacer(); Button { s.ws.folders.removeAll { $0 == p } } label: { Image(systemName: "minus.circle") }.buttonStyle(.borderless).accessibilityLabel(tr("Bỏ \(Apps.shared.name(p))", "Remove \(Apps.shared.name(p))")) } }
                Button(tr("Thêm thư mục…", "Add folder…")) { pick(apps: false) }.mark("folders")
            }
        }
    }
    private func pick(apps: Bool) {
        let o = NSOpenPanel(); o.allowsMultipleSelection = true; o.canChooseDirectories = !apps; o.canChooseFiles = apps; o.prompt = tr("Thêm", "Add")
        if apps { o.allowedContentTypes = [.application]; o.directoryURL = URL(fileURLWithPath: "/Applications") }
        guard o.runModal() == .OK else { return }
        for u in o.urls.map(\.path) { if apps { if !s.ws.apps.contains(u) { s.ws.apps.append(u) } } else if !s.ws.folders.contains(u) { s.ws.folders.append(u) } }
    }
}

struct LoginToggle: Seen {
    @State private var status = SystemDock.loginStatus
    @State private var hasFailed = false
    var seen: some View {
        Toggle(isOn: Binding(get: { status != .off }, set: { hasFailed = !SystemDock.setLogin($0); status = SystemDock.loginStatus })) {
            Text(tr("Mở Moshi Dock cùng máy", "Open Moshi Dock at login")); Text(tr("Moshi Dock tự mở mỗi khi bạn đăng nhập vào máy.", "Moshi Dock opens each time you log in."))
        }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in status = SystemDock.loginStatus }
        if status == .waiting || hasFailed {
            HStack { Text(hasFailed ? tr("macOS chưa nhận. Bạn thêm Moshi Dock trong mục Login Items giúp.", "macOS did not accept it. Please add Moshi Dock under Login Items.") : tr("macOS đang chờ bạn cho phép trong mục Login Items.", "macOS is waiting for you to allow it under Login Items.")).font(.callout).foregroundStyle(.secondary); Spacer(); Button(tr("Mở Login Items", "Open Login Items")) { SystemDock.openLoginItems() } }
        }
    }
}

struct NoticeSection: Seen {
    @Bindable var s = Store.shared
    var seen: some View {
        Section {
            Toggle(isOn: Binding(get: { s.config.badges }, set: { v in
                s.config.badges = v
                if v && !AXIsProcessTrusted() { AXIsProcessTrustedWithOptions([kAXTrustedCheckOptionPrompt.takeUnretainedValue(): true] as CFDictionary) }
                Apps.shared.setBadges(v)
            })) { Text(tr("Số thông báo và danh sách cửa sổ", "Notification counts and window lists")); Text(tr("Cần quyền Trợ năng. Số lấy từ Dock macOS, danh sách cửa sổ nằm trong trình đơn chuột phải.", "Needs the Accessibility permission. Counts come from the macOS Dock, window lists are in the right-click menu.")) }.mark("badges")
            if s.config.badges { TimelineView(.periodic(from: .now, by: 2)) { _ in
                if !AXIsProcessTrusted() { HStack { Text(tr("macOS chưa cho phép. Nếu Moshi Dock đã có trong danh sách, xoá bằng nút trừ rồi thêm lại.", "macOS has not allowed it. If Moshi Dock is already listed, remove it with the minus button and add it again.")).font(.callout).foregroundStyle(.secondary); Spacer(); Button(tr("Mở phần Trợ năng", "Open Accessibility")) { openPrivacy("Accessibility") } } }
                else { Label(tr("Đã được phép", "Allowed"), systemImage: "checkmark.circle").foregroundStyle(.secondary) }
            }
                Toggle(isOn: $s.config.ring) { Text(tr("Nhảy khi có thông báo mới", "Bounce on a new notification")); Text(tr("Dock đang ẩn thì riêng biểu tượng nhảy lên từ mép dưới. Bấm vào để mở app.", "When the dock is hidden, only that icon jumps up from the bottom edge. Click it to open the app.")) }.mark("ring")
            }
        }
    }
}

struct GeneralTab: Seen {
    var seen: some View {
        Form {
            Section { LanguagePicker().pickerStyle(.segmented).mark("language"); ReplaceToggle().mark("replace"); LoginToggle().mark("login") }
            NoticeSection()
            Section(tr("Dữ liệu ra ngoài máy", "Data that leaves this Mac")) {
                LabeledContent(tr("Thời tiết", "Weather"), value: tr("Gửi toạ độ thành phố tới Open-Meteo", "Sends the city's coordinates to Open-Meteo")).mark("privacy")
                LabeledContent(tr("Lời bài hát", "Lyrics"), value: tr("Gửi tên bài và ca sĩ tới LRCLIB khi bạn mở lời", "Sends the song and artist to LRCLIB when you open the lyrics"))
                LabeledContent(tr("Bài trên trình duyệt", "Songs in the browser"), value: tr("Hỏi YouTube, SoundCloud tên kênh và ảnh bìa", "Asks YouTube and SoundCloud for the channel name and cover"))
                LabeledContent(tr("Bìa đĩa Spotify", "Spotify covers"), value: tr("Tải từ máy chủ ảnh của Spotify", "Loaded from Spotify's image server"))
            }
            Section { Button(tr("Thoát Moshi Dock", "Quit Moshi Dock")) { NSApp.terminate(nil) } }
        }
    }
}
