import AppKit
import QuartzCore

/// Biểu tượng nhảy khi app có thông báo mới. Dock đang hiện thì nhảy ngay trên dock (DockController.step),
/// đang ẩn hoặc bị app toàn màn hình che thì chỉ riêng biểu tượng nhảy lên từ mép dưới, như Dock macOS.
enum Bell {
    static let hops = 5, period = 0.68
    static var length: Double { Double(hops) * period }

    /// App nào vừa có thêm thông báo. `known` là số lần trước của từng app.
    static func fresh(_ known: [String: String], _ now: [String: String], skip: (String) -> Bool) -> [String] {
        now.filter { p, s in
            let old = known[p]
            guard old != s, !skip(p) else { return false }
            guard let old, let a = number(old) else { return old == nil || number(s) != nil }   // chấm tròn đổi thành số cũng là mới
            guard let b = number(s) else { return false }
            return b > a
        }.map(\.key).sorted()
    }
    /// "1.234", "1,234" hay "99+" đều đọc ra số.
    static func number(_ s: String) -> Int? { let d = s.filter { $0.isASCII && $0.isNumber }; return d.isEmpty ? nil : Int(d) }
    /// Độ cao 0...1 sau `e` giây.
    static func lift(_ e: Double) -> Double { guard e >= 0, e < length else { return 0 }; let p = e.truncatingRemainder(dividingBy: period) / period; return 4 * p * (1 - p) }
}

/// Cửa sổ nhỏ chứa một biểu tượng đang nhảy. Chuyển động do Core Animation chạy nên không cần dock vẽ lại.
final class BellPanel: NSPanel {
    let path: String
    private let art = CALayer()
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }

    init(path: String, icon: NSImage, badge: String?, size: Double, x: Double, floor: Double, scale: Double, done: @escaping (BellPanel) -> Void) {
        self.path = path
        let pad = 14.0, w = size + pad * 2, rise = size + 16, h = rise + size * 0.35 + pad
        super.init(contentRect: NSRect(x: x - w / 2, y: floor, width: w, height: h), styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        isOpaque = false; backgroundColor = .clear; hasShadow = false; hidesOnDeactivate = false; isMovable = false; isReleasedWhenClosed = false; animationBehavior = .none
        level = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.dockWindow)) + 2)
        collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle, .fullScreenAuxiliary]
        title = "Moshi Dock"
        let v = BellView(frame: NSRect(x: 0, y: 0, width: w, height: h)); v.tap = { [weak self] in guard let self else { return }; Apps.shared.open(self.path); done(self) }
        v.wantsLayer = true; contentView = v
        v.setAccessibilityElement(true); v.setAccessibilityRole(.button); v.setAccessibilityLabel(tr("\(Apps.shared.name(path)) có thông báo mới", "\(Apps.shared.name(path)) has a new notification"))
        art.frame = CGRect(x: pad, y: -size - 6, width: size, height: size); art.contentsScale = scale
        art.contents = icon.cgImage(forProposedRect: nil, context: nil, hints: nil)
        art.minificationFilter = .trilinear; v.layer?.addSublayer(art)
        if let badge { Self.addBadge(badge, to: art, size: size, scale: scale) }
        let a = CAKeyframeAnimation(keyPath: "transform.translation.y")
        if Motion.reduced { a.values = [0, rise, rise, 0]; a.keyTimes = [0, 0.1, 0.9, 1]; a.duration = Bell.length }
        else { let n = 24; a.values = (0...n).map { rise * Bell.lift(Double($0) / Double(n) * Bell.period * 0.99999) }; a.values?[n] = 0; a.duration = Bell.period; a.repeatCount = Float(Bell.hops) }
        a.isRemovedOnCompletion = false; art.add(a, forKey: "nhay")
        orderFrontRegardless()
        DispatchQueue.main.asyncAfter(deadline: .now() + Bell.length) { [weak self] in if let self { done(self) } }
    }
    private static func addBadge(_ s: String, to l: CALayer, size: Double, scale: Double) {
        let f = NSFont.systemFont(ofSize: size * 0.24, weight: .bold), t = NSAttributedString(string: s, attributes: [.font: f, .foregroundColor: NSColor.white]), z = t.size()
        let h = max(z.height + 2, size * 0.39), w = max(h, z.width + size * 0.22)
        let b = CALayer(); b.frame = CGRect(x: size + 3 - w, y: size + 2 - h, width: w, height: h); b.cornerRadius = h / 2; b.backgroundColor = NSColor(srgbRed: 0.898, green: 0.216, blue: 0.169, alpha: 1).cgColor
        let x = CATextLayer(); x.string = t; x.contentsScale = scale; x.alignmentMode = .center; x.frame = CGRect(x: 0, y: (h - z.height) / 2, width: w, height: z.height); b.addSublayer(x); l.addSublayer(b)
    }
}
private final class BellView: NSView {
    var tap: () -> Void = {}
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
    override func mouseDown(with event: NSEvent) { tap() }
    override func accessibilityPerformPress() -> Bool { tap(); return true }
}
