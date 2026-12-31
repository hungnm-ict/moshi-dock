import AppKit

/// Menu chuột phải theo từng app: lấy lệnh từ thanh menu của chính app đó qua quyền Trợ năng, bấm vào thì app tự làm.
/// Menu riêng mà app gửi cho Dock của Apple thì macOS không cho app khác đọc.
enum AppMenu {
    struct Cmd { var title: String; var key: String; var enabled: Bool; var marked: Bool; var sub: AXUIElement?; var el: AXUIElement
        var line: Bool { title.isEmpty } }

    private static func kids(_ e: AXUIElement) -> [AXUIElement] { Apps.ax(e, kAXChildrenAttribute) ?? [] }
    /// Các menu trên thanh menu, bỏ menu Apple. Mục đầu là menu mang tên app.
    static func tops(_ pid: pid_t) -> [(title: String, menu: AXUIElement)] {
        guard AXIsProcessTrusted() else { return [] }
        let a = AXUIElementCreateApplication(pid); AXUIElementSetMessagingTimeout(a, 0.25)
        guard let bar: AXUIElement = Apps.ax(a, kAXMenuBarAttribute) else { return [] }
        return kids(bar).dropFirst().compactMap { i in guard let t: String = Apps.ax(i, kAXTitleAttribute), !t.isEmpty, let m = kids(i).first else { return nil }; return (t, m) }
    }
    static func items(_ menu: AXUIElement) -> [Cmd] {
        let want = [kAXTitleAttribute, kAXMenuItemCmdCharAttribute, kAXEnabledAttribute, kAXMenuItemMarkCharAttribute, kAXChildrenAttribute] as CFArray
        return kids(menu).prefix(120).compactMap { i in
            var v: CFArray?; guard AXUIElementCopyMultipleAttributeValues(i, want, [], &v) == .success, let a = v as? [Any], a.count == 5 else { return nil }
            return Cmd(title: a[0] as? String ?? "", key: a[1] as? String ?? "", enabled: a[2] as? Bool ?? true, marked: (a[3] as? String).map { !$0.isEmpty } ?? false, sub: (a[4] as? [AXUIElement])?.first, el: i)
        }
    }
    /// Lệnh hay dùng: tạo mới, cửa sổ mới, tab mới và danh sách mở gần đây.
    static func quick(_ items: [Cmd]) -> [Cmd] {
        func low(_ c: Cmd) -> String { c.title.lowercased() }
        let new = items.filter { c in !c.line && c.enabled && (["N", "T"].contains(c.key.uppercased()) || ["new ", tr("mới", "new"), tr("tạo ", "create"), tr("cửa sổ mới", "new window"), tr("tab mới", "new tab")].contains { low(c).hasPrefix($0) }) }
        let recent = items.filter { c in c.sub != nil && ["recent", tr("gần đây", "recent")].contains { low(c).contains($0) } }
        return Array(new.prefix(5)) + recent.prefix(1)
    }
    static func isSettings(_ c: Cmd) -> Bool { c.key == "," && c.sub == nil && c.enabled }

    static func press(_ path: String, _ e: AXUIElement) {
        let a = Apps.shared.app(path); if a?.isHidden == true { a?.unhide() }; a?.bring()
        // Nhiều app chỉ cho bấm lệnh khi đã lên phía trước.
        func go(_ left: Int) {
            DispatchQueue.global(qos: .userInitiated).asyncAfter(deadline: .now() + 0.2) { if AXUIElementPerformAction(e, kAXPressAction as CFString) != .success, left > 0 { go(left - 1) } }
        }
        go(2)
    }
    static func add(_ c: Cmd, to m: NSMenu, _ path: String) {
        if c.line { if let l = m.items.last, !l.isSeparatorItem { m.addItem(.separator()) }; return }
        let t = c.title.count > 60 ? String(c.title.prefix(59)) + "…" : c.title
        if let s = c.sub { let i = NSMenuItem(title: t, action: nil, keyEquivalent: ""); i.submenu = LazyMenu { fill($0, s, path) }; m.addItem(i); return }
        let i = m.act(t, nil) { press(path, c.el) }; i.isEnabled = c.enabled; i.state = c.marked ? .on : .off
    }
    static func fill(_ m: NSMenu, _ menu: AXUIElement, _ path: String) {
        for c in items(menu) { add(c, to: m, path) }
        if m.items.last?.isSeparatorItem == true { m.removeItem(at: m.items.count - 1) }
        if m.items.isEmpty { m.act(tr("Không có mục nào", "Nothing here"), nil) {}.isEnabled = false }
    }
}

/// Chỉ đọc menu con khi người dùng mở tới.
final class LazyMenu: NSMenu, NSMenuDelegate {
    private var load: ((NSMenu) -> Void)?
    convenience init(_ f: @escaping (NSMenu) -> Void) { self.init(title: ""); load = f; delegate = self; autoenablesItems = false }
    func menuNeedsUpdate(_ m: NSMenu) { load?(m); load = nil }
}
