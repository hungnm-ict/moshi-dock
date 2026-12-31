import AppKit
import SwiftUI

// Hình chi tiết (tàu, nhà, người, thuyền...) vẽ một lần bằng nét vector ở độ phân giải màn hình rồi giữ lại,
// nhờ vậy cảnh nhiều chi tiết vẫn chạy 60 hình mỗi giây.

struct Ink {
    let c: CGContext
    private func cg(_ h: UInt32, _ a: Double) -> CGColor { CGColor(srgbRed: Double(h >> 16 & 255) / 255, green: Double(h >> 8 & 255) / 255, blue: Double(h & 255) / 255, alpha: a) }
    func f(_ p: Path, _ h: UInt32, _ a: Double = 1) { c.addPath(p.cgPath); c.setFillColor(cg(h, a)); c.fillPath() }
    func f(_ s: String, _ h: UInt32, _ a: Double = 1) { f(SVG.path(s), h, a) }
    func s(_ p: Path, _ h: UInt32, _ w: Double, _ a: Double = 1) { c.addPath(p.cgPath); c.setStrokeColor(cg(h, a)); c.setLineWidth(w); c.setLineCap(.round); c.setLineJoin(.round); c.strokePath() }
    func s(_ q: String, _ h: UInt32, _ w: Double, _ a: Double = 1) { s(SVG.path(q), h, w, a) }
    func l(_ x: Double, _ y: Double, _ x2: Double, _ y2: Double, _ h: UInt32, _ w: Double, _ a: Double = 1) { s(Path { $0.move(to: pt(x, y)); $0.addLine(to: pt(x2, y2)) }, h, w, a) }
    func clip(_ p: Path, _ f: () -> Void) { c.saveGState(); c.addPath(p.cgPath); c.clip(); f(); c.restoreGState() }
    func at(_ x: Double, _ y: Double, _ z: Double = 1, _ zy: Double? = nil, rot: Double = 0, _ f: () -> Void) { c.saveGState(); c.translateBy(x: x, y: y); c.rotate(by: rot); c.scaleBy(x: z, y: zy ?? z); f(); c.restoreGState() }
    /// Chuyển màu dọc (hoặc ngang) theo khung của hình.
    func v(_ p: Path, _ h: [UInt32], _ a: [Double] = [], across: Bool = false) {
        let b = p.boundingRect, g = CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB)!, colors: h.enumerated().map { cg($1, a.isEmpty ? 1 : a[$0]) } as CFArray, locations: nil)!
        clip(p) { c.drawLinearGradient(g, start: b.origin, end: across ? pt(b.maxX, b.minY) : pt(b.minX, b.maxY), options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]) }
    }
    func v(_ s: String, _ h: [UInt32], across: Bool = false) { v(SVG.path(s), h, across: across) }
    func glow(_ x: Double, _ y: Double, _ r: Double, _ h: UInt32, _ a: Double) {
        let g = CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB)!, colors: [cg(h, a), cg(h, 0)] as CFArray, locations: nil)!
        c.drawRadialGradient(g, startCenter: pt(x, y), startRadius: 0, endCenter: pt(x, y), endRadius: r, options: [])
    }
    func text(_ t: String, _ x: Double, _ y: Double, _ size: Double, _ h: UInt32, _ weight: NSFont.Weight = .bold, center: Bool = true) {
        let a = NSAttributedString(string: t, attributes: [.font: NSFont.systemFont(ofSize: size, weight: weight), .foregroundColor: NSColor(cgColor: cg(h, 1))!]), z = a.size()
        let old = NSGraphicsContext.current; NSGraphicsContext.current = NSGraphicsContext(cgContext: c, flipped: true); a.draw(at: pt(center ? x - z.width / 2 : x, y - z.height / 2)); NSGraphicsContext.current = old
    }
    func r(_ x: Double, _ y: Double, _ w: Double, _ h: Double, _ q: Double = 0) -> Path { q == 0 ? box(x, y, w, h) : Path(roundedRect: CGRect(x: x, y: y, width: w, height: h), cornerRadius: q) }
}

enum Art {
    private static var cache: [String: CGImage] = [:]
    static func purge() { cache = [:] }
    static func put(_ g: GraphicsContext, _ key: String, _ frame: CGRect, _ x: Double, _ y: Double, _ z: Double, flip: Bool = false, alpha: Double = 1, rot: Double = 0, _ paint: (Ink) -> Void) {
        let img = Image(decorative: sprite(key, frame, z, paint), scale: 1)
        g.scoped { l in l.opacity = alpha; l.translateBy(x: x, y: y); if rot != 0 { l.rotate(by: .radians(rot)) }; l.scaleBy(x: flip ? -z : z, y: z); l.draw(img, in: frame) }
    }
    static func sprite(_ key: String, _ frame: CGRect, _ z: Double, _ paint: (Ink) -> Void) -> CGImage {
        let id = "\(key)|\(Int(z * 200))"
        if let i = cache[id] { return i }
        let i = render(frame, z * 2, paint); cache[id] = i; return i
    }
    static func once(_ f: CGRect, _ scale: Double, _ paint: (Ink) -> Void) -> CGImage { render(f, scale, paint) }
    private static func render(_ f: CGRect, _ scale: Double, _ paint: (Ink) -> Void) -> CGImage {
        let W = max(1, Int((f.width * scale).rounded(.up))), H = max(1, Int((f.height * scale).rounded(.up)))
        let c = CGContext(data: nil, width: W, height: H, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        c.translateBy(x: 0, y: Double(H)); c.scaleBy(x: Double(W) / f.width, y: -Double(H) / f.height); c.translateBy(x: -f.minX, y: -f.minY)
        paint(Ink(c: c)); return c.makeImage()!
    }

    // MARK: Tàu hoả

    private static func bogie(_ i: Ink, _ xs: [Double], _ r: Double) {
        i.f(i.r(xs[0] - r - 1, -r - 2.6, xs.last! - xs[0] + r * 2 + 2, 2.6, 0.8), 0x2A2C30); i.l(xs[0] - 1, -r - 0.4, xs.last! + 1, -r - 0.4, 0x4B4F56, 0.9)
        for x in xs { i.f(oval(x, -r, r, r), 0x1A1B1E); i.f(oval(x, -r, r * 0.74, r * 0.74), 0x5D636B); i.f(oval(x, -r, r * 0.5, r * 0.5), 0x34383E); i.f(oval(x - r * 0.2, -r - r * 0.2, r * 0.2, r * 0.2), 0xC4CAD1) }
    }
    static let locoFrame = CGRect(x: -4, y: -34, width: 88, height: 36)
    /// Đầu máy D19E, sơn xanh dương phía trên, mận phía dưới, sọc trắng cam.
    static func loco(_ i: Ink) {
        bogie(i, [10, 17, 24], 3); bogie(i, [51, 58, 65], 3)
        i.v(i.r(29, -6.4, 17, 4.6, 1.4), [0x4A4E55, 0x24262A]); i.l(31, -5.4, 44, -5.4, 0x7B828B, 0.5)
        i.f(i.r(-3, -6.6, 5, 1.6, 0.5), 0x2A2C30); i.f(i.r(75, -6.6, 4.6, 1.6, 0.5), 0x2A2C30)
        let b = SVG.path("M1 -6 L1 -24 C1 -26 2.2 -27 4 -27 L57 -27 C64 -27 67.6 -24.4 70.4 -19 L75 -14 C76.8 -11.8 77.2 -9 77 -6 Z")
        i.v(b, [0x2F6CC4, 0x1E4F9E, 0x173C7C])
        i.clip(b) {
            i.v(i.r(0, -12.4, 80, 7), [0x8E2348, 0x65152F]); i.f(i.r(0, -14.6, 80, 1.3), 0xFFFFFF); i.f(i.r(0, -13.2, 80, 1.1), 0xF39A2B)
            i.f("M70 -20 L80 -20 L80 -5 L73 -5 C75 -10 73.4 -14 68 -14.6 Z", 0xF39A2B); i.f("M72.6 -17 L80 -17 L80 -5 L76 -5 C77 -10 76 -13.6 71.6 -14.6 Z", 0x8E2348)
            i.v(i.r(0, -27, 80, 2.4), [0xC9D6E6, 0x5C86C0]); i.f(i.r(0, -7.2, 80, 1.4), 0x2B0D18, 0.5)
            // Lưới tản nhiệt và cửa hông
            for (x, w) in [(5.0, 11.0), (18, 11), (31, 14)] { i.f(i.r(x, -23, w, 7, 0.5), 0x0F2C5C); for j in 0..<6 { i.l(x + 0.6, -22.2 + Double(j) * 1.1, x + w - 0.6, -22.2 + Double(j) * 1.1, 0x6E98D4, 0.36, 0.85) } }
            for x in [16.8, 29.8, 46.4] { i.l(x, -24, x, -7, 0x0E2A58, 0.4, 0.7) }
            i.s(i.r(47.6, -23.6, 4.6, 16.4, 0.5), 0x0E2A58, 0.5); i.f(i.r(48.4, -22.6, 3, 4.2, 0.5), 0xAFD4E8); i.l(51.4, -15, 51.4, -13, 0xE9EEF3, 0.5)
        }
        i.v(i.r(54, -23.2, 6, 6.6, 0.8), [0xD7EEF7, 0x4E7E99]); i.s(i.r(54, -23.2, 6, 6.6, 0.8), 0x0B1E3D, 0.6); i.f(oval(57, -17.8, 1.5, 1.7), 0x1E2A38); i.f(oval(57, -20, 1.05, 1.15), 0xD9A67E); i.f("M55.8 -20.4 C56 -21.6 58 -21.6 58.2 -20.4 Z", 0x1B2F55)
        i.v("M62.4 -24.6 C65.4 -24 67.4 -21.8 69 -18.2 L62.4 -18.2 Z", [0xE4F5FB, 0x3F6A84]); i.s("M62.4 -24.6 C65.4 -24 67.4 -21.8 69 -18.2 L62.4 -18.2 Z", 0x0B1E3D, 0.6); i.l(63.4, -19, 65.6, -23, 0xFFFFFF, 0.5, 0.7)
        i.text("ĐƯỜNG SẮT VIỆT NAM", 30, -10.2, 3.1, 0xFFFFFF); i.text("D19E", 64, -10.4, 3, 0xFFFFFF)
        // Nóc: quạt, còi, đèn
        i.f(i.r(8, -28.6, 9, 1.8, 0.7), 0x3E434B); i.f(i.r(20, -28.6, 9, 1.8, 0.7), 0x3E434B); i.f(i.r(35, -29.2, 6, 2.4, 0.6), 0x2A2D33); i.l(56, -27, 56, -29.4, 0x2A2D33, 0.7); i.f("M55 -30.6 L60 -31.2 L60 -28.6 L55 -29.2 Z", 0xE5C66A)
        i.f(oval(74.2, -11.4, 1.5, 1.3), 0xFFF9DC); i.s(oval(74.2, -11.4, 1.5, 1.3), 0x2B0D18, 0.4); i.f(oval(71.2, -18.6, 0.9, 0.8), 0xFFF3C0)
        i.f("M70 -5.6 L78.4 -5.6 L76.6 -1.4 L70 -1.4 Z", 0x3A3D43); for j in 0..<4 { i.l(71 + Double(j) * 1.7, -5, 71 + Double(j) * 1.6, -1.8, 0xF2C230, 0.7) }
        i.s(b, 0x0A1730, 0.5, 0.7)
    }
    static let coachFrame = CGRect(x: -3, y: -32, width: 78, height: 34)
    static func coach(_ i: Ink, _ n: Int) {
        bogie(i, [9, 16.5], 2.9); bogie(i, [54.5, 62], 2.9); i.f(i.r(25, -6, 20, 3.6, 0.6), 0x33363B); for j in 0..<3 { i.f(i.r(26 + Double(j) * 6.4, -5.4, 5, 2.4, 0.3), 0x4B5058) }
        i.f(i.r(-2.6, -22, 3.4, 15.4), 0x24262A); for j in 0..<4 { i.l(-2.2 + Double(j) * 0.9, -21.6, -2.2 + Double(j) * 0.9, -7, 0x474B52, 0.35) }
        i.f(i.r(70, -6.4, 4, 1.4), 0x2A2C30)
        let b = SVG.path("M0.6 -5.6 L0.6 -23 C0.8 -25.4 3 -26 6 -26.2 L65 -26.2 C68 -26 70.2 -25.4 70.4 -23 L70.4 -5.6 Z")
        i.v(b, [0x2F6CC4, 0x1E4F9E, 0x1A4386])
        i.clip(b) {
            i.v(i.r(0, -27, 72, 3.2), [0xE3E8EC, 0x98A5B2]); i.f(i.r(0, -13.6, 72, 1.2), 0xFFFFFF); i.f(i.r(0, -12.3, 72, 1), 0xF39A2B); i.v(i.r(0, -11.3, 72, 6), [0x8E2348, 0x5E132B])
            for x in [5.0, 62] { i.f(i.r(x, -22.4, 4.4, 16, 0.5), 0x173C7C); i.s(i.r(x, -22.4, 4.4, 16, 0.5), 0x0B1E3D, 0.4); i.f(i.r(x + 0.8, -21.4, 2.8, 4.8, 0.6), 0xF7E2A2) }
            for j in 0..<8 { let x = 11.8 + Double(j) * 6.15, w = i.r(x, -22, 4.8, 6.6, 0.9)
                i.v(w, [0xFFF1BE, 0xF4C66A]); let q = hash(j, n * 7 + 1)
                i.clip(w) {
                    if q < 0.68 { let skin: UInt32 = [0xE0AC82, 0xCB9066, 0xEBC19C][Int(hash(j, n) * 2.99)], sh: UInt32 = [0xD8474A, 0x2F8F83, 0xF1F1EC, 0x7E5BB8, 0x3E6FB0][Int(hash(j, n + 40) * 4.99)], o = x + 1.6 + 1.6 * hash(j, n + 9); i.f(oval(o, -15.2, 1.7, 1.9), sh); i.f(oval(o, -18.2, 1.05, 1.2), skin); i.f(oval(o - 0.1, -18.8, 1.15, 0.85), 0x2A1B14); if hash(j, n + 77) < 0.25 { i.f("M\(o - 2) -18.6 L\(o) -20.4 L\(o + 2) -18.6 Z", 0xE8CF94) } }
                    if q > 0.55 { i.f(i.r(x, -22, 1.5, 7), 0xD96C5C, 0.9); i.f(i.r(x + 3.5, -22, 1.4, 7), 0xD96C5C, 0.9) }
                    i.l(x, -20.4, x + 5, -20.4, 0x6B4A20, 0.4, 0.8) }
                i.s(w, 0x0B1E3D, 0.55) }
            i.f(i.r(0, -24, 72, 0.7), 0x0B1E3D, 0.35); i.f(i.r(0, -6.6, 72, 1.2), 0x1E0610, 0.5) }
        for x in [14.0, 30, 46] { i.f(i.r(x, -28, 10, 2, 0.7), 0xAEB8C2); for j in 0..<5 { i.l(x + 1.2 + Double(j) * 1.9, -27.4, x + 1.2 + Double(j) * 1.9, -26.6, 0x5E6A76, 0.4) } }
        i.text(["TOA NẰM", "TOA NGỒI", "THỐNG NHẤT", "TOA ĂN"][n % 4], 36, -9, 2.8, 0xFFFFFF); i.s(b, 0x0A1730, 0.45, 0.7)
    }
    static func ballast(_ i: Ink) {
        i.v(i.r(0, -4.4, 160, 6), [0xA59A8A, 0x6E6458]); for j in 0..<340 { let z = 0.5 + 0.7 * hash(j, 3); i.f(oval(hash(j, 1) * 160, -4 + 5.4 * hash(j, 2), z * 1.2, z), [0xC9BEAC, 0x857A6C, 0x5F564B, 0xDDD3C2][j % 4], 0.9) }
        for j in 0..<20 { let x = 2 + Double(j) * 8; i.v(i.r(x, -5.2, 4, 2, 0.3), [0xB9B1A4, 0x7D746A]); i.f(i.r(x + 1.2, -6, 1.6, 0.9), 0x5A3A2A) }
        i.v(i.r(0, -7, 160, 1.2), [0xF2F5F7, 0x7C6A5E])
    }

    // MARK: Cây cối, nhà quê

    static func palm(_ i: Ink, _ H: Double, _ lean: Double) {
        i.v(ribbon([(pt(0, 1), 1.3), (pt(lean * 0.25, -H * 0.45), 0.9), (pt(lean, -H), 0.75)]), [0x9A7A55, 0x5F452D]); for j in 0..<9 { let u = Double(j + 1) / 10; i.l(lean * u * u - 0.9, -H * u, lean * u * u + 0.9, -H * u - 0.3, 0x3F2C1B, 0.35, 0.7) }
        let T = pt(lean, -H)
        for (j, a) in [2.95, 2.5, 2.0, 1.45, 0.95, 0.5, 0.1, 3.35, -0.25].enumerated() { let L = 9.5 + 2 * hash(j, 4), m = T + dir(a) * (L * 0.55) + pt(0, -1.6), e = T + dir(a) * L + pt(0, 3.4 + 2 * abs(cos(a))); var q = Path(); q.move(to: T); q.addQuadCurve(to: e, control: m); i.s(q, 0x3E7A34, 0.7)
            for n in 1...9 { let u = Double(n) / 9, p = lerp(lerp(T, m, u), lerp(m, e, u), u), w = 3.2 * sin(u * 2.6 + 0.3); for d in [-1.0, 1] { i.l(p.x, p.y, p.x + cos(a) * 1.4, p.y + w * (d > 0 ? 1 : -0.45), d > 0 ? 0x4F9440 : 0x7CBB55, 0.55) } } }
        for d in [-1.2, 0.2, 1.5] { i.f(oval(T.x + d, T.y + 1.1, 1.05, 1.2), 0xC7A33C); i.f(oval(T.x + d - 0.3, T.y + 0.8, 0.35, 0.4), 0xF0D883) }
    }
    static func bush(_ i: Ink, _ x: Double, _ y: Double, _ r: Double, _ s: Int, _ cs: [UInt32] = [0x2F6B34, 0x43883F, 0x6BAF4F]) {
        for j in 0..<26 { let a = hash(j, s) * 2 * .pi, d = r * sqrt(hash(j, s + 1)), px = x + cos(a) * d, py = y - r * 0.62 + sin(a) * d * 0.72; i.f(oval(px, py, r * 0.36, r * 0.32), cs[py > y - r * 0.5 ? 0 : 1]) }
        for j in 0..<30 { let a = -hash(j, s + 5) * .pi, d = r * (0.3 + 0.6 * hash(j, s + 6)); i.f(oval(x + cos(a) * d - r * 0.1, y - r * 0.72 + sin(a) * d * 0.62, r * 0.14, r * 0.11), cs[2], 0.85) }
    }
    static func tree(_ i: Ink, _ x: Double, _ H: Double, _ s: Int, _ cs: [UInt32] = [0x2F6B34, 0x43883F, 0x6BAF4F]) {
        i.v(ribbon([(pt(x, 1), H * 0.07), (pt(x + 0.6, -H * 0.5), H * 0.045), (pt(x, -H * 0.8), H * 0.025)]), [0x7A5A3C, 0x4A3322]); i.l(x + 0.4, -H * 0.42, x + H * 0.2, -H * 0.62, 0x5A4029, H * 0.035); i.l(x + 0.2, -H * 0.36, x - H * 0.2, -H * 0.56, 0x5A4029, H * 0.035)
        bush(i, x - H * 0.2, -H * 0.42, H * 0.24, s, cs); bush(i, x + H * 0.22, -H * 0.46, H * 0.24, s + 20, cs); bush(i, x, -H * 0.52, H * 0.34, s + 40, cs)
    }
    static func bamboo(_ i: Ink, _ x: Double, _ H: Double, _ s: Int) {
        for j in 0..<7 { let b = (Double(j) - 3) * 1.3, e = pt(x + b * 3 + 3 * hash(j, s), -H * (0.75 + 0.25 * hash(j, s + 1))), m = pt(x + b * 1.3, e.y * 0.6); var q = Path(); q.move(to: pt(x + b * 0.6, 1)); q.addQuadCurve(to: e, control: m); i.s(q, j % 2 == 0 ? 0x6E9A3C : 0x8DB54C, 0.75)
            for n in 0..<9 { let u = 0.35 + 0.65 * Double(n) / 9, p = lerp(lerp(pt(x + b * 0.6, 1), m, u), lerp(m, e, u), u), a = hash(n, j + s) * 2 - 0.5; i.f(ribbon([(p, 0.15), (p + pt(cos(a) * 1.8, sin(a) * 1.4 + 0.6), 0.55), (p + pt(cos(a) * 3.6, sin(a) * 2.6 + 1.8), 0.1)]), n % 2 == 0 ? 0x5C8F38 : 0x9CC65A) } }
    }
    /// Đồi thấp có rặng cây và mái nhà, hai đầu thoải về mặt đất.
    static let hillFrame = CGRect(x: -170, y: -50, width: 340, height: 52)
    static func hill(_ i: Ink, _ s: Int) {
        func ridge(_ amp: Double, _ o: Double, _ W: Double) -> Path { var p = Path(); p.move(to: pt(-W, 1)); var x = -W; while x <= W { let e = pow(cos(x / W * .pi / 2), 0.9); p.addLine(to: pt(x, 1 - amp * e * (0.72 + 0.2 * sin(x * 0.045 + o) + 0.12 * sin(x * 0.11 + o * 2)))); x += 2 }; p.closeSubpath(); return p }
        let far = ridge(42, Double(s) * 2.1, 168); i.v(far, [0x7FA7B8, 0xA9C9C4]); i.clip(far) { for j in 0..<30 { let x = -160 + 320 * hash(j, s), y = -4 - 34 * hash(j, s + 1); i.s(Path { $0.move(to: pt(x, y)); $0.addQuadCurve(to: pt(x + 9, y + 9), control: pt(x + 3, y + 6)) }, 0x5C8798, 0.7, 0.35) } }
        let mid = ridge(26, Double(s) * 1.3 + 2, 150); i.v(mid, [0x5E9A72, 0x86B77C]); i.clip(mid) { for j in 0..<160 { let x = -150 + 300 * hash(j, s + 3), y = -24 * hash(j, s + 4); i.f(oval(x, y, 1.8, 1.4), hash(j, s + 5) < 0.5 ? 0x4C8662 : 0x7DB47A, 0.8) } }
        for j in 0..<11 { let x = -118 + 236 * (Double(j) + hash(j, s + 8) * 0.8) / 11; bush(i, x, 1, 4 + 4 * hash(j, s + 9), s * 31 + j) }
    }
    /// Nhà ba gian mái ngói, có sân, chum nước và cây cau.
    static let farmFrame = CGRect(x: -46, y: -40, width: 92, height: 42)
    static func farm(_ i: Ink) {
        at2(i, 34, 0) { palm(i, 32, 2) }; at2(i, 41, 0) { palm(i, 24, -2) }; bamboo(i, -36, 30, 3)
        i.f(i.r(-24, -13, 48, 14), 0xF0DDB0); i.v(i.r(-24, -13, 48, 3), [0x8A6A3E, 0xF0DDB0]); i.f(i.r(-24, -1.4, 48, 2.4), 0xB86B4A)
        for j in 0..<4 { let x = -22.6 + Double(j) * 14.4; i.v(i.r(x, -13, 1.6, 12), [0x8A5530, 0x5F371C]) }
        for j in 0..<3 { let x = -20 + Double(j) * 14.4; i.f(i.r(x, -10.6, 11, 9.4), 0x3A2415); for n in 0..<4 { i.v(i.r(x + 0.3 + Double(n) * 2.7, -10.4, 2.3, 9), [0xA2683C, 0x7A4826]); i.s(i.r(x + 0.7 + Double(n) * 2.7, -9.4, 1.5, 3.4), 0x4A2A15, 0.3) } }
        i.f(i.r(-5.6, -10.4, 3, 9), 0x20130A)
        let roof = SVG.path("M-29 -12 C-26 -14 -21 -20 -19 -24 L19 -24 C21 -20 26 -14 29 -12 Z"); i.v(roof, [0xC4633C, 0x8E3F26])
        i.clip(roof) { for r in 0..<7 { let y = -23 + Double(r) * 1.7; for n in 0..<34 { let x = -30 + Double(n) * 1.8 + (r % 2 == 0 ? 0 : 0.9); i.s(Path { $0.addArc(center: pt(x, y), radius: 0.9, startAngle: .degrees(0), endAngle: .degrees(180), clockwise: false) }, hash(n, r) < 0.3 ? 0x6E2D1A : 0xE08A5E, 0.35, 0.75) } } }
        i.f(i.r(-20, -25.2, 40, 1.8, 0.8), 0xD98A62); i.f("M-20 -25 L-23 -27 L-19 -26.4 Z", 0xD98A62); i.f("M20 -25 L23 -27 L19 -26.4 Z", 0xD98A62)
        i.v("M26 1 C24 -2 24.4 -6 27 -6.6 L31 -6.6 C33.6 -6 34 -2 32 1 Z", [0xA8623A, 0x6B371C]); i.f(oval(29, -6.6, 2.6, 0.7), 0x7FB7CC)
    }
    private static func at2(_ i: Ink, _ x: Double, _ y: Double, _ f: () -> Void) { i.at(x, y, 1) { f() } }
    static let stationFrame = CGRect(x: -48, y: -36, width: 96, height: 38)
    static func station(_ i: Ink) {
        i.v(i.r(-44, -3, 88, 4, 0.6), [0xD9CDB8, 0x9C8E78]); for j in 0..<22 { i.f(i.r(-43.4 + Double(j) * 4, -3, 2, 0.8), j % 2 == 0 ? 0xF2C230 : 0x2B2B2B) }
        i.v(i.r(-27, -19, 54, 16), [0xF6D98A, 0xE4B95C]); i.f(i.r(-27, -5.4, 54, 2.4), 0x8E5A34)
        for j in 0..<5 { let x = -23.4 + Double(j) * 10; let p = SVG.path("M\(x) -3 L\(x) -12 C\(x) -16 \(x + 6.8) -16 \(x + 6.8) -12 L\(x + 6.8) -3 Z"); i.v(p, j == 2 ? [0x4A2D1A, 0x2A180C] : [0xBFE2EA, 0x4E8494]); i.s(p, 0x7A4C28, 0.8); if j != 2 { i.l(x + 3.4, -15, x + 3.4, -3, 0x7A4C28, 0.6); i.l(x, -9, x + 6.8, -9, 0x7A4C28, 0.6) } }
        let roof = SVG.path("M-32 -18 L-26 -26 L26 -26 L32 -18 Z"); i.v(roof, [0xC25A3A, 0x8A3823]); i.clip(roof) { for j in 0..<40 { i.l(-32 + Double(j) * 1.7, -18, -30 + Double(j) * 1.55, -26, 0x6E2A18, 0.35, 0.7) } }
        i.v("M-9 -20 L-9 -29 L0 -34 L9 -29 L9 -20 Z", [0xF9E3A4, 0xE4B95C]); i.s("M-10.6 -28.4 L0 -34.4 L10.6 -28.4", 0x9A4029, 1.4); i.f(oval(0, -27.6, 2.7, 2.7), 0xFFFFFF); i.s(oval(0, -27.6, 2.7, 2.7), 0x5A3418, 0.6); i.l(0, -27.6, 0, -29.4, 0x222222, 0.45); i.l(0, -27.6, 1.3, -27, 0x222222, 0.45)
        i.f(i.r(-8, -23.8, 16, 4.4, 0.6), 0x1F4E8C); i.text("GA BẾN", 0, -21.6, 3.3, 0xFFFFFF)
        for (x, a, b) in [(-36.0, UInt32(0xD8474A), UInt32(0x2F3E63)), (-32, 0x2F8F83, 0x4A3A2C), (36, 0xF1F1EC, 0x33456B)] { i.at(x, -3, 0.62) { person(i, a, b, hat: x == -32) } }
        i.f(i.r(-39.4, -5.4, 2.2, 2.4, 0.4), 0x8A4B2A)
    }

    // MARK: Người (cao khoảng 24 đơn vị, mặt quay sang phải)

    static func person(_ i: Ink, _ shirt: UInt32, _ pants: UInt32, hat: Bool = false, step: Double = 0, skin: UInt32 = 0xD9A07A, dress: Bool = false) {
        i.f(ribbon([(pt(0.4, -11), 1.9), (pt(-0.6 - step, -5.6), 1.4), (pt(-1.2 - step * 2, -0.8), 1)]), pants); i.f(ribbon([(pt(0.2, -11), 2), (pt(0.9 + step, -5.6), 1.5), (pt(0.9 + step * 2, -0.8), 1)]), pants)
        i.f(oval(-0.4 - step * 2, -0.5, 1.5, 0.7), 0x2B211B); i.f(oval(1.8 + step * 2, -0.5, 1.5, 0.7), 0x2B211B)
        if dress { i.v("M-2.6 -18 C-3 -12 -4.4 -6 -5 -2.6 L3.6 -2.6 C3.4 -7 3 -13 2.6 -18 Z", [shirt, shirt]); i.l(0.6, -11, 0.2, -2.8, 0x000000, 0.4, 0.18) }
        i.v("M-2.7 -17.6 C-2.4 -19.4 2.2 -19.4 2.7 -17.6 L2.7 -10.4 L-2.7 -10.4 Z", [shirt, shirt]); i.clip(SVG.path("M-2.7 -17.6 C-2.4 -19.4 2.2 -19.4 2.7 -17.6 L2.7 -10.4 L-2.7 -10.4 Z")) { i.f(i.r(-3, -20, 2, 12), 0x000000, 0.14) }
        i.f(ribbon([(pt(0, -17.2), 1.15), (pt(0.6 - step * 0.6, -13.6), 0.95), (pt(2.4 - step, -10.6), 0.75)]), shirt); i.f(oval(2.7 - step, -10, 0.85, 0.85), skin)
        i.f(i.r(-0.7, -20, 1.6, 2), skin); i.f(oval(0.3, -21.6, 2.15, 2.5), skin); i.f("M-2.3 -20.6 C-3 -24.6 2 -25.2 2.4 -22.6 C1 -23 0 -22.6 -0.6 -21.6 L-0.9 -19.8 Z", 0x231711); i.f(oval(1.5, -21.6, 0.28, 0.35), 0x231711)
        if hat { nonla(i, 0.2, -22.8, 1) }
    }
    static func nonla(_ i: Ink, _ x: Double, _ y: Double, _ z: Double) { i.at(x, y, z) { i.v("M-5.4 1.2 L0 -4.2 L5.4 1.2 C3 2.2 -3 2.2 -5.4 1.2 Z", [0xFBE9B8, 0xD9B56E]); for j in 1..<4 { let u = Double(j) / 4; i.s("M\(-5.4 * u) \(-4.2 + 5.4 * u) C\(-3 * u) \(-3.2 + 5.4 * u) \(3 * u) \(-3.2 + 5.4 * u) \(5.4 * u) \(-4.2 + 5.4 * u)", 0xB08A4A, 0.3, 0.8) }; i.l(-2.6, 1, -1.4, 3.4, 0xC23B4E, 0.4) } }
    /// Người cấy lúa đang cúi.
    static func planter(_ i: Ink, _ shirt: UInt32) {
        i.f(ribbon([(pt(-3, -9), 2), (pt(-2.4, -4.6), 1.3), (pt(-2.6, 0), 0.8)]), 0x2C2A33); i.f(ribbon([(pt(-3, -9), 2), (pt(-0.4, -4.8), 1.3), (pt(-0.4, 0), 0.8)]), 0x3A3843)
        i.f(ribbon([(pt(-3.4, -9.6), 2.4), (pt(0.6, -11.4), 2.4), (pt(4.2, -10), 1.9)]), shirt); i.f(ribbon([(pt(3.6, -9.6), 1), (pt(4.6, -5.8), 0.8), (pt(5.4, -2), 0.6)]), shirt); i.f(oval(5.5, -1.6, 0.8, 0.8), 0xD9A07A); for d in [-0.8, 0, 0.8] { i.l(5.6, -1.6, 5.8 + d, -5.4, 0x8CC63E, 0.5) }
        i.f(oval(6.2, -9.8, 1.8, 1.9), 0xD9A07A); i.at(6.6, -10.8, 0.95, rot: 0.5) { nonla(i, 0, 0, 1) }
    }

    // MARK: Trâu, cò

    static let buffaloFrame = CGRect(x: -24, y: -40, width: 54, height: 42)
    static func buffalo(_ i: Ink, _ ph: Double, boy: Bool) {
        let d: UInt32 = 0x4B454F, m: UInt32 = 0x645C68, li: UInt32 = 0x857C88
        func leg(_ x: Double, _ o: Double, _ far: Bool) { let s = 2.6 * sin(ph + o), up = max(0, cos(ph + o)) * 1.6; i.f(ribbon([(pt(x, -11), 2.7), (pt(x + s * 0.4 + 0.4, -6), 1.7), (pt(x + s, -1.4 - up), 1.35)]), far ? 0x38333C : d); i.f("M\(x + s - 1.5) \(-1.6 - up) L\(x + s + 1.7) \(-1.6 - up) L\(x + s + 1.9) \(-up) L\(x + s - 1.6) \(-up) Z", 0x1E1A20) }
        leg(-10, 2, true); leg(9, 5.2, true)
        i.s("M-16 -17 C-19 -14 -18.6 -9 -18 -6.6", d, 1); i.f(oval(-18, -5.6, 1, 2), 0x231F26)
        let b = SVG.path("M-16 -16 C-17 -20.6 -11 -22.4 -5 -21.6 C1 -21 6 -23 11 -21.8 C15 -20.6 16.4 -16 14.6 -12 C12 -8 3 -7.4 -4 -7.8 C-11 -8 -15.4 -10.6 -16 -16 Z"); i.v(b, [li, m, d])
        i.clip(b) { for j in 0..<50 { let x = -16 + 31 * hash(j, 1), y = -22 + 14 * hash(j, 2); i.l(x, y, x - 1.4, y + 0.9, j % 3 == 0 ? 0xA79EAA : 0x332E37, 0.3, 0.5) }; i.s("M5 -20 C3 -16 4 -12 7 -9", 0x332E37, 0.6, 0.5); i.s("M-9 -20.6 C-7 -17 -8 -12 -11 -9.4", 0x332E37, 0.6, 0.5); for j in 0..<4 { i.s("M\(-3 + Double(j) * 2) -18 Q\(-4 + Double(j) * 2) -14 \(-2.6 + Double(j) * 2) -10.6", 0x332E37, 0.4, 0.35) } }
        leg(-12, 0, false); leg(11, 3.2, false)
        i.f(ribbon([(pt(12, -18), 4.6), (pt(16.6, -19), 3.6), (pt(19, -18.4), 3)]), m)
        i.f("M17 -21.6 C14 -24 9.4 -24.4 7 -22.4 C10 -28 17 -27.4 20 -22.4 Z", 0xD9CBA4); i.s("M16.6 -22 C14 -24 10.6 -24.6 8 -23.4", 0x8E7F58, 0.4)
        i.v("M16 -21.6 C19 -23.6 22.4 -22.4 23.4 -19.4 L25.8 -14.4 C26.6 -12.4 25 -10.8 22.8 -11.4 C19.4 -12.4 16.4 -15.4 16 -21.6 Z", [m, 0x3D3841]); i.f("M22.6 -14.6 C24 -15.4 25.8 -14.8 26 -13.2 C26 -11.6 24.6 -10.9 23.2 -11.3 C21.8 -11.8 21.6 -13.8 22.6 -14.6 Z", 0x8E8490); i.f(oval(25.2, -13.4, 0.4, 0.5), 0x1A161C); i.f(oval(20.6, -19, 0.75, 0.85), 0x120E13); i.f(oval(20.8, -19.3, 0.25, 0.25), 0xFFFFFF)
        i.f("M16.6 -20.4 C14 -20.6 12 -18.8 11.6 -17.4 C13.6 -16.8 16 -17.4 17.2 -18.8 Z", d); i.s("M22.8 -14 C18 -12.6 10 -14 5 -20", 0xB59A5C, 0.4)
        if boy { i.at(-1, -20.4, 0.86) { // Bé chăn trâu thổi sáo
            i.f(ribbon([(pt(0, -2), 1.9), (pt(3.6, 0), 1.6), (pt(4.4, 5.4), 1.1)]), 0x5A3B2A); i.f(oval(5, 6.2, 1.4, 0.8), 0xD9A07A); i.f("M-2.6 0 C-3 -5 -2.4 -8.4 0 -8.6 C2.6 -8.6 3 -5 2.6 0 Z", 0xF2EDE0)
            i.f(oval(0.6, -11, 2.2, 2.5), 0xD9A07A); i.f(oval(1.9, -11, 0.3, 0.4), 0x231711); i.l(2.6, -9.8, 9.4, -8.6, 0xB98A3C, 0.8); i.f(ribbon([(pt(0.2, -7.4), 1.1), (pt(3, -6.4), 0.9), (pt(5, -9), 0.7)]), 0xF2EDE0); i.f(oval(5.3, -9.2, 0.8, 0.8), 0xD9A07A); nonla(i, 0.4, -12.6, 1.05) } }
    }
}
