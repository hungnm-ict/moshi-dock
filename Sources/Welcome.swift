import SwiftUI

struct WelcomeView: Seen {
    var done: () -> Void
    @State var step = ProcessInfo.processInfo.environment["DOCK_STEP"].flatMap(Int.init) ?? 0
    private let count = 3

    var seen: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(tr("Bước \(step + 1) trên \(count)", "Step \(step + 1) of \(count)")).font(.system(size: 13)).foregroundStyle(.secondary)
                Spacer()
                LanguagePicker().labelsHidden().pickerStyle(.segmented).fixedSize()
            }.padding(.bottom, 14)
            Text(title).font(.system(size: 24, weight: .semibold))
            Text(detail).font(.system(size: 14)).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true).padding(.top, 5).padding(.bottom, 20)
            Group {
                switch step {
                case 0: ThemeGrid(ids: Theme.featured, columns: 3)
                case 1: ReplaceChoice()
                default: LastStep()
                }
            }.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            HStack {
                if step == 0 { Text(tr("Còn \(Theme.list.count - Theme.featured.count) giao diện nữa trong Cài đặt.", "\(Theme.list.count - Theme.featured.count) more looks in Settings.")).font(.system(size: 13)).foregroundStyle(.secondary) }
                Spacer()
                if step > 0 { Button(tr("Quay lại", "Back")) { step -= 1 }.controlSize(.large) }
                Button(step < count - 1 ? tr("Tiếp tục", "Continue") : tr("Bắt đầu dùng", "Get started")) {
                    if step < count - 1 {
                        step += 1
                    } else {
                        done()
                    }
                }.buttonStyle(.borderedProminent).controlSize(.large).keyboardShortcut(.defaultAction)
            }.padding(.top, 16)
        }.padding(28).frame(width: 740, height: 580)
    }

    private var title: String {
        switch step {
        case 0: return tr("Chọn giao diện cho dock", "Pick a look for your dock")
        case 1: return tr("Dock cũ của macOS thì sao?", "What about the macOS Dock?")
        default: return tr("Sắp xong", "Almost done")
        }
    }

    private var detail: String {
        switch step {
        case 0: return tr("Bấm vào một giao diện, dock ở dưới màn hình đổi theo ngay. Các app trong Dock cũ đã có sẵn ở đây.", "Click a look and the dock at the bottom of the screen changes right away. The apps from your old Dock are already here.")
        case 1: return tr("Bạn đổi lại lúc nào cũng được trong Cài đặt, mục Chung.", "You can change this any time in Settings, under General.")
        default: return tr("Một quyền không bắt buộc, và ba thao tác hay dùng.", "One optional permission, and three things worth knowing.")
        }
    }
}

struct ReplaceChoice: Seen {
    @Bindable var s = Store.shared
    var seen: some View {
        VStack(spacing: 12) {
            row(true, "dock.rectangle", tr("Dùng Moshi Dock thay Dock cũ", "Use Moshi Dock instead of the old Dock"), tr("Dock cũ ẩn đi, Moshi Dock tự mở khi bạn đăng nhập. Thoát Moshi Dock là Dock cũ trở lại y như trước.", "The old Dock hides and Moshi Dock opens when you log in. Quit Moshi Dock and the old Dock comes back as it was."))
            row(false, "square.stack", tr("Giữ cả hai để dùng thử", "Keep both while I try it"), tr("Dock cũ ở nguyên chỗ. Hai dock có thể chồng lên nhau ở mép dưới màn hình.", "The old Dock stays where it is. The two may overlap at the bottom of the screen."))
        }
    }

    private func row(_ isReplacing: Bool, _ symbol: String, _ title: String, _ detail: String) -> some View {
        let isPicked = s.config.replaceDock == isReplacing
        return Button {
            if !isPicked {
                AppDelegate.shared.setReplace(isReplacing)
            }
        } label: {
            HStack(spacing: 16) {
                Image(systemName: symbol).font(.system(size: 24)).foregroundStyle(isPicked ? AnyShapeStyle(.tint) : AnyShapeStyle(.secondary)).frame(width: 36)
                VStack(alignment: .leading, spacing: 4) {
                    Text(title).font(.system(size: 15, weight: .semibold))
                    Text(detail).font(.system(size: 13)).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 8)
                Image(systemName: isPicked ? "checkmark.circle.fill" : "circle").font(.system(size: 20)).foregroundStyle(isPicked ? AnyShapeStyle(.tint) : AnyShapeStyle(.tertiary))
            }
            .multilineTextAlignment(.leading).padding(18)
            .background(.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay { RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(isPicked ? AnyShapeStyle(.tint) : AnyShapeStyle(.clear), lineWidth: 2) }
            .contentShape(Rectangle())
        }.buttonStyle(.plain).accessibilityAddTraits(isPicked ? .isSelected : [])
    }
}

struct LastStep: Seen {
    var seen: some View {
        VStack(alignment: .leading, spacing: 22) {
            TimelineView(.periodic(from: .now, by: 2)) { _ in
                let isAllowed = AXIsProcessTrusted()
                HStack(spacing: 16) {
                    Image(systemName: "app.badge").font(.system(size: 24)).foregroundStyle(.tint).frame(width: 36)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(tr("Hiện số tin chưa đọc trên biểu tượng app", "Show unread counts on app icons")).font(.system(size: 15, weight: .semibold))
                        Text(isAllowed ? tr("Đã bật cho Zalo, Slack, WhatsApp và các app khác.", "On for Zalo, Slack, WhatsApp and other apps.") : tr("macOS cần bạn bật Moshi Dock trong mục Trợ năng. Bỏ qua thì dock vẫn chạy bình thường, chỉ thiếu số.", "macOS needs you to turn on Moshi Dock under Accessibility. Skip it and the dock works as usual, just without counts.")).font(.system(size: 13)).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 8)
                    if isAllowed {
                        Image(systemName: "checkmark.circle.fill").font(.system(size: 20)).foregroundStyle(.green).accessibilityLabel(tr("Đã được phép", "Allowed"))
                    } else {
                        Button(tr("Bật", "Turn on")) {
                            AXIsProcessTrustedWithOptions([kAXTrustedCheckOptionPrompt.takeUnretainedValue(): true] as CFDictionary)
                            openPrivacy("Accessibility")
                        }.controlSize(.large)
                    }
                }.padding(18).background(.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            VStack(alignment: .leading, spacing: 16) {
                tip("cursorarrow.click.2", tr("Bấm chuột phải vào dock để mở Cài đặt", "Right-click the dock to open Settings"), tr("Đổi giao diện, cỡ biểu tượng và thêm tiện ích ở đó.", "Change the look, the icon size and add widgets there."))
                tip("arrow.left.and.right", tr("Kéo biểu tượng để đổi chỗ", "Drag an icon to move it"), tr("Kéo hẳn ra ngoài dock để bỏ.", "Drag it off the dock to remove it."))
                tip("arrow.down.to.line", tr("Dock ẩn thì chạm mép dưới màn hình", "If the dock hides, touch the bottom edge"), tr("Dock tự né khi có cửa sổ nằm đè lên chỗ của nó.", "The dock steps aside when a window covers its place."))
            }.padding(.leading, 18)
        }
    }

    private func tip(_ symbol: String, _ title: String, _ detail: String) -> some View {
        return HStack(spacing: 16) {
            Image(systemName: symbol).font(.system(size: 18)).foregroundStyle(.secondary).frame(width: 36)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.system(size: 14, weight: .medium))
                Text(detail).font(.system(size: 13)).foregroundStyle(.secondary)
            }
        }
    }
}
