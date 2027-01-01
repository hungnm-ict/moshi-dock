import AppKit
import ScreenCaptureKit
import SwiftUI

struct Pane: Identifiable {
    var id: CGWindowID
    var title: String
    var isResting = false
    var image: NSImage?
    var el: AXUIElement?
}

struct PaneSet { var path = ""; var pid: pid_t = 0; var list: [Pane] = []; var canSee = true }

struct Glass { var id: CGWindowID; var name = ""; var size: CGSize; var isOn: Bool; var homes: Int }

@Observable final class Panes {
    static let shared = Panes()
    static let most = 15
    var now = PaneSet()
    @ObservationIgnored private var kept: [(id: CGWindowID, image: NSImage)] = []
    private static let queue = DispatchQueue(label: "moshidock.glass")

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
        return (known + rest.map { Pane(id: $0.id, title: $0.name) }).map { p in
            var p = p; if p.title.isEmpty { p.title = app }; return p
        }
    }

    func load(_ path: String, _ done: @escaping (PaneSet) -> Void) {
        guard let i = Apps.shared.info(path) else { done(PaneSet()); return }
        let name = Apps.shared.name(path), canSee = ScreenAccess.shared.granted
        Self.queue.async {
            var set = PaneSet(path: path, pid: i.pid, list: Self.pick(Self.known(i.pid), Self.glass(i.pid), app: name, isTrusted: AXIsProcessTrusted()), canSee: canSee)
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
    func take(_ set: PaneSet) { now = set }
    private func keep(_ id: CGWindowID, _ image: NSImage) { kept = kept.filter { $0.id != id }.suffix(11) + [(id, image)] }

    private static func known(_ pid: pid_t) -> [Pane] {
        guard AXIsProcessTrusted(), let windowID else { return [] }
        let el = AXUIElementCreateApplication(pid); AXUIElementSetMessagingTimeout(el, 0.25)
        return ((Apps.ax(el, kAXWindowsAttribute) as [AXUIElement]?) ?? []).compactMap { w in
            var id: CGWindowID = 0
            guard windowID(w, &id) == 0, id != 0 else { return nil }
            let title: String = Apps.ax(w, kAXTitleAttribute) ?? "", role: String = Apps.ax(w, kAXSubroleAttribute) ?? ""
            guard !title.isEmpty || role == kAXStandardWindowSubrole || role == kAXDialogSubrole else { return nil }
            return Pane(id: id, title: title, isResting: (Apps.ax(w, kAXMinimizedAttribute) as Bool?) ?? false, el: w)
        }
    }
    private static func glass(_ pid: pid_t) -> [Glass] {
        let all = CGWindowListCopyWindowInfo([.optionAll, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]] ?? []
        return all.compactMap { w in
            guard (w[kCGWindowOwnerPID as String] as? Int32) == pid, (w[kCGWindowLayer as String] as? Int) == 0, (w[kCGWindowAlpha as String] as? Double ?? 1) > 0.05,
                  let id = w[kCGWindowNumber as String] as? CGWindowID, let b = w[kCGWindowBounds as String] as? NSDictionary, let f = CGRect(dictionaryRepresentation: b) else { return nil }
            let spaces = conn.flatMap { c in homes?(c(), 7, [id] as CFArray)?.takeRetainedValue() as? [Int] } ?? []
            return Glass(id: id, name: w[kCGWindowName as String] as? String ?? "", size: f.size, isOn: w[kCGWindowIsOnscreen as String] as? Bool ?? false, homes: spaces.count)
        }
    }

    @MainActor private static func shoot(_ ids: [CGWindowID], _ box: CGSize, _ got: @escaping @MainActor (CGWindowID, NSImage) -> Void) async {
        guard let all = try? await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: false) else { return }
        await withTaskGroup(of: (CGWindowID, CGImage?).self) { g in
            for w in all.windows where ids.contains(w.windowID) && w.frame.width > 1 && w.frame.height > 1 {
                let z = min(box.width * 2 / w.frame.width, box.height * 2 / w.frame.height, 2), c = SCStreamConfiguration()
                c.width = Int(w.frame.width * z); c.height = Int(w.frame.height * z); c.showsCursor = false; c.ignoreShadowsSingleWindow = true
                g.addTask { (w.windowID, try? await SCScreenshotManager.captureImage(contentFilter: SCContentFilter(desktopIndependentWindow: w), configuration: c)) }
            }
            for await (id, image) in g { if let image, !isBlank(image) { got(id, NSImage(cgImage: image, size: NSSize(width: Double(image.width) / 2, height: Double(image.height) / 2))) } }
        }
    }
    static func isBlank(_ i: CGImage) -> Bool {
        var px = [UInt8](repeating: 0, count: 16 * 16 * 4)
        px.withUnsafeMutableBytes { b in
            let c = CGContext(data: b.baseAddress, width: 16, height: 16, bitsPerComponent: 8, bytesPerRow: 64, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
            c?.draw(i, in: CGRect(x: 0, y: 0, width: 16, height: 16))
        }
        return stride(from: 3, to: px.count, by: 4).allSatisfy { px[$0] < 8 }
    }

    func open(_ p: Pane) {
        let set = now; Peek.shared.hide(now: true)
        Self.queue.async {
            if let el = p.el {
                AXUIElementSetAttributeValue(el, kAXMinimizedAttribute as CFString, kCFBooleanFalse)
                AXUIElementSetAttributeValue(el, kAXMainAttribute as CFString, kCFBooleanTrue)
                AXUIElementPerformAction(el, kAXRaiseAction as CFString)
            }
            DispatchQueue.main.async {
                Apps.shared.app(set.path)?.bring()
                guard p.el == nil, let serial = Self.serial, let front = Self.front else { return }
                var n = ProcessSerialNumber()
                if serial(set.pid, &n) == 0 { _ = front(&n, p.id, 0x200) }
            }
        }
    }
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
}

struct PaneCard: Seen {
    static func columns(_ n: Int) -> Int { n <= 4 ? max(1, n) : n <= 8 ? 4 : 5 }
    static func box(_ n: Int) -> CGSize {
        switch n { case ...1: CGSize(width: 296, height: 186); case 2: CGSize(width: 248, height: 156); case 3: CGSize(width: 212, height: 134); case 4: CGSize(width: 196, height: 124); default: CGSize(width: 172, height: 108) }
    }
    var lit: CGWindowID?
    var seen: some View {
        let set = Panes.shared.now, shown = Array(set.list.prefix(Panes.most)), n = Self.columns(shown.count)
        VStack(alignment: .leading, spacing: 2) {
            if set.canSee {
                ForEach(Array(stride(from: 0, to: shown.count, by: n)), id: \.self) { at in
                    HStack(alignment: .top, spacing: 2) { ForEach(shown[at..<min(at + n, shown.count)]) { PaneTile(pane: $0, path: set.path, box: Self.box(shown.count), lit: lit == $0.id) } }
                }
            } else {
                ForEach(shown) { PaneRow(pane: $0, path: set.path, lit: lit == $0.id) }
            }
            if set.list.count > shown.count { Text(tr("và \(set.list.count - shown.count) cửa sổ nữa", "and \(set.list.count - shown.count) more")).font(.system(size: 12)).foregroundStyle(Theme.dim).padding(.horizontal, 10).padding(.vertical, 4) }
            if !set.canSee {
                Divider().padding(.horizontal, 8).padding(.vertical, 4)
                HStack(spacing: 10) {
                    Text(tr("Cần quyền Ghi màn hình để hiện ảnh cửa sổ.", "Window pictures need the Screen Recording permission.")).font(.system(size: 12)).foregroundStyle(Theme.dim).fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    Button(tr("Bật", "Turn on")) { Peek.shared.hide(now: true); if !ScreenAccess.shared.ask(nil) { ScreenAccess.shared.open() } }.controlSize(.small)
                }.padding(.horizontal, 10).padding(.bottom, 6).frame(width: 300)
            }
        }.padding(6)
    }
}

struct PaneTile: Seen {
    var pane: Pane; var path: String; var box: CGSize; var lit = false
    @State private var over = false
    var seen: some View {
        let isLit = over || lit, icon = Image(nsImage: Apps.shared.icon(path)).resizable().interpolation(.high)
        VStack(alignment: .leading, spacing: 7) {
            HStack(spacing: 6) {
                icon.frame(width: 17, height: 17)
                Text(pane.title).font(.system(size: 12.5, weight: .medium)).lineLimit(1).truncationMode(.tail)
                Spacer(minLength: 0)
                PaneClose(pane: pane, isShown: isLit)
            }.frame(height: 20)
            ZStack {
                if let i = pane.image {
                    Image(nsImage: i).resizable().interpolation(.high).scaledToFit()
                        .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                        .overlay { RoundedRectangle(cornerRadius: 7, style: .continuous).strokeBorder(.primary.opacity(0.14), lineWidth: 0.5) }
                        .shadow(color: .black.opacity(0.18), radius: 4, y: 2)
                } else {
                    RoundedRectangle(cornerRadius: 7, style: .continuous).fill(.primary.opacity(0.06))
                    icon.frame(width: 46, height: 46).offset(y: pane.isResting ? -10 : 0)
                }
                if pane.isResting {
                    Text(tr("Đang thu nhỏ", "Minimized")).font(.system(size: 11, weight: .medium)).foregroundStyle(.white).padding(.horizontal, 8).padding(.vertical, 3)
                        .background(.black.opacity(0.58), in: Capsule()).frame(maxHeight: .infinity, alignment: .bottom).padding(.bottom, 7)
                }
            }.frame(width: box.width, height: box.height)
        }
        .frame(width: box.width).padding(8)
        .background(.primary.opacity(isLit ? 0.1 : 0), in: RoundedRectangle(cornerRadius: 11, style: .continuous))
        .contentShape(Rectangle()).onHover { over = $0 }.onTapGesture { Panes.shared.open(pane) }
        .accessibilityElement(children: .contain).accessibilityLabel(pane.title).accessibilityAddTraits(.isButton)
    }
}

struct PaneRow: Seen {
    var pane: Pane; var path: String; var lit = false
    @State private var over = false
    var seen: some View {
        HStack(spacing: 8) {
            Image(nsImage: Apps.shared.icon(path)).resizable().interpolation(.high).frame(width: 18, height: 18)
            Text(pane.title).font(.system(size: 13)).lineLimit(1).opacity(pane.isResting ? 0.6 : 1)
            Spacer(minLength: 0)
            PaneClose(pane: pane, isShown: over || lit)
        }
        .padding(.horizontal, 10).frame(width: 300, height: 32)
        .background(.primary.opacity(over || lit ? 0.1 : 0), in: RoundedRectangle(cornerRadius: 9, style: .continuous))
        .contentShape(Rectangle()).onHover { over = $0 }.onTapGesture { Panes.shared.open(pane) }
        .accessibilityLabel(pane.title).accessibilityAddTraits(.isButton)
    }
}

struct PaneClose: Seen {
    var pane: Pane; var isShown: Bool
    @State private var over = false
    var seen: some View {
        Button { Panes.shared.close(pane) } label: {
            Image(systemName: "xmark").font(.system(size: 9.5, weight: .bold)).foregroundStyle(over ? .white : .primary.opacity(0.7)).frame(width: 20, height: 20)
                .background(over ? Color(hex: 0xD9453D) : .primary.opacity(0.1), in: Circle())
        }
        .buttonStyle(.plain).onHover { over = $0 }.opacity(isShown && pane.el != nil ? 1 : 0).allowsHitTesting(isShown && pane.el != nil)
        .help(tr("Đóng cửa sổ", "Close window")).accessibilityLabel(tr("Đóng cửa sổ", "Close window"))
    }
}
