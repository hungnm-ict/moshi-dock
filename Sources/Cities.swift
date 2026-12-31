import AppKit
import SwiftUI

// Theme thành phố: Hà Nội, Sài Gòn, Điện Biên Phủ, Huế, Đà Lạt. Công trình dựng theo tỉ lệ ảnh chụp thật.

extension Ink {
    private static var svgs: [String: NSImage] = [:]
    /// Hình Fluent Emoji trong gói app, quay mặt sang trái. Chân chạm y = 0, tâm ở x = 0, cao `size`.
    func cast(_ n: String, _ size: Double, foot: Double = 1, hue: Double = 0, tone: UInt32? = nil, _ amount: Double = 1) {
        let im = Ink.svgs[n] ?? { let m = Bundle.main.resourceURL.flatMap { NSImage(contentsOf: $0.appendingPathComponent("cast/\(n).svg")) } ?? NSImage(); Ink.svgs[n] = m; return m }()
        if hue != 0 || tone != nil { // xoay sắc độ cả hình để có bầy nhiều màu, hoặc nhuộm một màu (ngựa sắt, rùa vàng)
            let n = 512, b = CGContext(data: nil, width: n, height: n, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!, o = NSGraphicsContext.current
            NSGraphicsContext.current = NSGraphicsContext(cgContext: b, flipped: false); im.draw(in: CGRect(x: 0, y: 0, width: n, height: n)); NSGraphicsContext.current = o
            if let g = b.makeImage() { var q = CIImage(cgImage: g); if hue != 0 { q = q.applyingFilter("CIHueAdjust", parameters: ["inputAngle": hue]) }; if let tone { q = q.applyingFilter("CIColorMonochrome", parameters: ["inputColor": CIColor(red: Double(tone >> 16 & 255) / 255, green: Double(tone >> 8 & 255) / 255, blue: Double(tone & 255) / 255), "inputIntensity": amount]) }; if let r = CIContext().createCGImage(q, from: CGRect(x: 0, y: 0, width: n, height: n)) { c.saveGState(); c.translateBy(x: 0, y: foot); c.scaleBy(x: 1, y: -1); c.interpolationQuality = .high; c.draw(r, in: CGRect(x: -size / 2, y: 0, width: size, height: size)); c.restoreGState() } }
            return }
        let old = NSGraphicsContext.current; NSGraphicsContext.current = NSGraphicsContext(cgContext: c, flipped: true)
        im.draw(in: CGRect(x: -size / 2, y: -size + foot, width: size, height: size), from: .zero, operation: .sourceOver, fraction: 1, respectFlipped: true, hints: [.interpolation: NSImageInterpolation.high.rawValue]); NSGraphicsContext.current = old
    }
    /// Vòm nhọn hoặc tròn.
    func arch(_ x: Double, _ y: Double, _ w: Double, _ h: Double, _ col: UInt32, frame: UInt32? = nil) {
        let p = Path { p in p.move(to: pt(x, y)); p.addLine(to: pt(x, y - h * 0.55)); p.addQuadCurve(to: pt(x + w / 2, y - h), control: pt(x + w * 0.04, y - h * 0.88)); p.addQuadCurve(to: pt(x + w, y - h * 0.55), control: pt(x + w * 0.96, y - h * 0.88)); p.addLine(to: pt(x + w, y)); p.closeSubpath() }
        f(p, col); if let q = frame { s(p, q, 0.5) }
    }
    /// Mái ngói cong kiểu Việt: tâm, mép dưới, rộng, cao, nửa rộng bờ nóc, đầu đao hất lên.
    func roof(_ cx: Double, _ y: Double, _ W: Double, _ H: Double, _ top: Double, _ up: Double, _ cs: [UInt32], ridge: UInt32) {
        let a = W / 2, p = Path { p in p.move(to: pt(cx - a, y - up)); p.addQuadCurve(to: pt(cx - a * 0.6, y), control: pt(cx - a * 0.86, y)); p.addLine(to: pt(cx + a * 0.6, y)); p.addQuadCurve(to: pt(cx + a, y - up), control: pt(cx + a * 0.86, y)); p.addQuadCurve(to: pt(cx + top, y - H), control: pt(cx + top + (a - top) * 0.3, y - H * 0.42)); p.addLine(to: pt(cx - top, y - H)); p.addQuadCurve(to: pt(cx - a, y - up), control: pt(cx - top - (a - top) * 0.3, y - H * 0.42)); p.closeSubpath() }
        v(p, cs); clip(p) { let n = Int(W / 1.3); for j in 0...n { let u = Double(j) / Double(n) * 2 - 1; l(cx + u * a, y + 0.4, cx + u * top, y - H, cs.last!, 0.34, 0.75) }; l(cx - a, y - 0.3, cx + a, y - 0.3, ridge, 0.8, 0.8) }
        l(cx - top, y - H, cx + top, y - H, ridge, 1.1); for d in [-1.0, 1] { s(Path { $0.move(to: pt(cx + d * top, y - H)); $0.addQuadCurve(to: pt(cx + d * (a + 0.7), y - up - 0.9), control: pt(cx + d * (top + (a - top) * 0.3), y - H * 0.42)) }, ridge, 0.75); f(oval(cx + d * top, y - H - 0.7, 0.9, 1), ridge) }
    }
    func star(_ x: Double, _ y: Double, _ r: Double, _ col: UInt32) { f(starPath(x, y, r), col) }
    /// Vết bẩn, rêu, loang cho mảng tường cũ.
    func age(_ b: CGRect, _ n: Int, _ s: Int, _ cs: [UInt32], _ a: Double = 0.3) { for j in 0..<n { let z = 0.4 + 1.3 * hash(j, s + 2); self.f(oval(b.minX + b.width * hash(j, s), b.minY + b.height * hash(j, s + 1), z, z * 1.5), cs[j % cs.count], a) } }
}
func starPath(_ x: Double, _ y: Double, _ r: Double) -> Path { Path { p in for j in 0..<10 { let a = Double(j) * .pi / 5 - .pi / 2, d = j % 2 == 0 ? r : r * 0.4, q = pt(x + cos(a) * d, y + sin(a) * d); if j == 0 { p.move(to: q) } else { p.addLine(to: q) } }; p.closeSubpath() } }

extension Art {
    // MARK: Hà Nội

    static let grove = CGRect(x: -130, y: -46, width: 260, height: 48)
    /// Rặng cây quanh hồ, hai đầu thấp dần.
    static func trees(_ i: Ink, _ s: Int, _ cs: [UInt32], _ H: Double) { for j in 0..<26 { let u = (Double(j) + 0.5) / 26, x = -120 + 240 * u, e = pow(sin(u * .pi), 0.6), r = (6 + 6 * hash(j, s)) * (0.5 + 0.5 * e); bush(i, x, 1 - H * e * hash(j, s + 1) * 0.55, r, s * 50 + j, cs) } }
    static let turtleFrame = CGRect(x: -46, y: -50, width: 92, height: 58)
    static func turtleTower(_ i: Ink) {
        i.f(oval(0, 0.6, 42, 2.4), 0x4E6B2E, 0.9); i.v("M-42 0.6 C-34 -2.4 -20 -3.4 0 -3.4 C20 -3.4 34 -2.4 42 0.6 C30 2.6 -30 2.6 -42 0.6 Z", [0x9CC25A, 0x5F8A38])
        for j in 0..<70 { let x = -38 + 76 * hash(j, 1); i.l(x, 0.4, x + 0.8, -1.6 - 1.6 * hash(j, 2), j % 3 == 0 ? 0xC6DB7A : 0x4F7A30, 0.4) }
        let st: [UInt32] = [0xE6DFCD, 0xB9B09B], dk: UInt32 = 0x2C2A26, gr: [UInt32] = [0x7A7566, 0x5C5A4C, 0x8E9A6A]
        func cornice(_ y: Double, _ w: Double) { i.v(i.r(-w / 2, y - 1.6, w, 1.7), [0xF2ECDC, 0x8F8772]); i.l(-w / 2, y + 0.2, w / 2, y + 0.2, 0x5C5748, 0.4, 0.8) }
        i.v(i.r(-15.5, -4.6, 31, 3.4), [0xC9C1AC, 0x8E8672]); i.f(i.r(-4, -2.8, 8, 1.6), 0x777160)
        i.v(i.r(-13, -18, 26, 14), st, across: true); i.age(CGRect(x: -13, y: -18, width: 26, height: 13), 46, 3, gr); for x in [-10.6, -2.8, 5.0] { i.arch(x, -4.6, x == -2.8 ? 5.6 : 5.4, 10.4, dk, frame: 0xF5F0E2) }; cornice(-18, 29)
        i.v(i.r(-10.6, -29, 21.2, 9.6), st, across: true); i.age(CGRect(x: -10.6, y: -29, width: 21, height: 9), 34, 8, gr); for x in [-8.4, -2.2, 4.0] { i.arch(x, -19.8, 4.4, 7, dk, frame: 0xF5F0E2) }; for j in 0..<13 { i.l(-13 + Double(j) * 2.17, -19.8, -13 + Double(j) * 2.17, -21.6, 0xD8D0BC, 0.6) }; i.l(-13.4, -21.8, 13.4, -21.8, 0xE9E2D0, 0.7); cornice(-29, 23.6)
        i.v(i.r(-6.8, -37.6, 13.6, 7.2), st, across: true); i.age(CGRect(x: -6.8, y: -37, width: 13.6, height: 6), 20, 13, gr); i.f(oval(0, -33.8, 2.1, 2.1), dk); i.s(oval(0, -33.8, 2.1, 2.1), 0xF5F0E2, 0.6); for x in [-5.6, 3.8] { i.arch(x, -31.6, 1.9, 4, dk) }
        i.roof(0, -37.4, 18, 4.4, 5.4, 2.4, [0x9A8F78, 0x575142], ridge: 0xCFC6B0); i.v(i.r(-3.4, -44, 6.8, 2.6), [0xD8D0BC, 0x9A917C]); i.roof(0, -43.6, 10.4, 3, 2.8, 1.6, [0x9A8F78, 0x575142], ridge: 0xCFC6B0); i.star(0, -47.6, 1.1, 0xCFC6B0)
        bush(i, -14.6, -3.6, 2.4, 7); bush(i, 16, -3, 1.9, 9); bush(i, -9.4, -29.6, 1.3, 11); bush(i, 7.6, -19, 1.1, 14)
    }
    static let huc = CGRect(x: -72, y: -44, width: 150, height: 50)
    /// Cầu Thê Húc son đỏ và cổng Đắc Nguyệt Lâu dẫn vào đền Ngọc Sơn.
    static func theHuc(_ i: Ink) {
        func y(_ x: Double) -> Double { -8 - 8.4 * (1 - pow((x + 14) / 58, 2)) }
        for j in 0..<9 { bush(i, 44 + Double(j) * 3.6, -2 - 8 * hash(j, 4), 7 + 3 * hash(j, 5), 60 + j, [0x2C5A34, 0x3F7A40, 0x6CA552]) }
        i.v(i.r(38, -5, 36, 8, 1), [0xB7AE98, 0x756E5C]); i.age(CGRect(x: 38, y: -5, width: 36, height: 6), 24, 3, [0x5C5A4C, 0x8E9A6A])
        // Cổng hai tầng
        i.v(i.r(47, -20, 17, 15.6), [0xE9D9B0, 0xC4AE7E]); i.arch(52, -4.6, 7, 11.6, 0x4A2A1C, frame: 0x8E3A26); for x in [48.2, 60.6] { i.f(i.r(x, -15, 2.2, 9), 0xC9382B); i.l(x + 1.1, -14, x + 1.1, -7, 0xF2C94C, 0.5) }; i.roof(55.5, -19.6, 24, 4.8, 8, 2.6, [0xA85A3C, 0x6E3626], ridge: 0xD9C08A)
        i.v(i.r(50, -29, 11, 5), [0xE9D9B0, 0xC4AE7E]); i.f(oval(55.5, -26.6, 1.8, 1.8), 0x4A2A1C); i.s(oval(55.5, -26.6, 1.8, 1.8), 0xC9382B, 0.6); i.roof(55.5, -28.6, 18, 5, 4.6, 2.6, [0xA85A3C, 0x6E3626], ridge: 0xD9C08A)
        // Chân cầu từng cặp choãi
        for j in 0..<10 { let x = -66 + Double(j) * 11.4; for d in [-1.0, 1] { i.l(x + d * 0.8, y(x), x + d * 3, 4, 0x7E1A16, 1.5); i.l(x + d * 0.8 - 0.3, y(x), x + d * 3 - 0.3, 4, 0xD8402F, 0.6) }; i.l(x - 2, -2.4, x + 2, -2.4, 0xA8281F, 0.9) }
        var deck = Path(), rail = Path(), mid = Path(); var x = -70.0; while x <= 48 { let q = pt(x, y(x)); if x == -70 { deck.move(to: q); rail.move(to: q + pt(0, -6)); mid.move(to: q + pt(0, -3.4)) } else { deck.addLine(to: q); rail.addLine(to: q + pt(0, -6)); mid.addLine(to: q + pt(0, -3.4)) }; x += 2 }
        i.s(deck, 0x8E1C17, 2.8); i.s(deck, 0xE5503A, 1); for j in 0..<20 { let a = -70 + Double(j) * 5.9, b = a + 5.9; i.l(a, y(a) - 3.4, b, y(b) - 0.8, 0xC22E22, 0.6); i.l(a, y(a) - 0.8, b, y(b) - 3.4, 0xC22E22, 0.6) }
        i.s(mid, 0xC9301F, 0.8); i.s(rail, 0xE2442F, 1.2); for j in 0...20 { let a = -70 + Double(j) * 5.9; i.l(a, y(a), a, y(a) - 7, 0xB3251B, 1.1); i.f(oval(a, y(a) - 7.4, 0.9, 0.9), 0xF0785A) }
    }
    static let khue = CGRect(x: -26, y: -52, width: 52, height: 54)
    /// Khuê Văn Các: bốn trụ gạch, gác gỗ son có cửa tròn toả tia.
    static func khueVan(_ i: Ink) {
        i.v(i.r(-22, -3, 44, 4), [0xC9B99A, 0x8A7A60]); i.v(i.r(-18, -5, 36, 2.2), [0xD8C8A8, 0x9A8A6E])
        for (x, w) in [(-14.0, 5.0), (9, 5)] { i.v(i.r(x, -23, w, 18.4), [0xF2E2C0, 0xBFA67C], across: true); i.age(CGRect(x: x, y: -23, width: w, height: 18), 12, Int(x) + 40, [0x8A7A5E, 0x9AA06E]); i.s(i.r(x + 1, -21, w - 2, 14, 0.4), 0x9E8258, 0.4); i.f(i.r(x - 0.7, -23.6, w + 1.4, 1.4), 0xD8C49A) }
        for (x, w) in [(-7.4, 3.0), (4.4, 3)] { i.v(i.r(x, -22, w, 17.4), [0xB89C72, 0x8A7050], across: true) }
        i.v(i.r(-16, -25.4, 32, 2.4), [0x9A3A24, 0x5E2014])
        i.v(i.r(-11.4, -36.6, 22.8, 11.4), [0xC23A24, 0x8A2216]); for j in 0..<11 { i.l(-11 + Double(j) * 2.2, -28.6, -11 + Double(j) * 2.2, -25.6, 0xF08A5A, 0.5) }; i.l(-11.6, -28.8, 11.6, -28.8, 0xF08A5A, 0.8)
        for a in 0..<16 { let q = dir(Double(a) * .pi / 8); i.l(q.x * 2.6, -32.6 + q.y * 2.6, q.x * 4.7, -32.6 + q.y * 4.7, 0xFFCF7A, 0.45) }; i.f(oval(0, -32.6, 2.9, 2.9), 0xFFE9B0); i.s(oval(0, -32.6, 4.4, 4.4), 0xF2B45A, 0.5); i.s(oval(0, -32.6, 2.9, 2.9), 0x7A2A14, 0.7)
        i.roof(0, -36.2, 33, 5.2, 10, 2.6, [0xB4573C, 0x6E3022], ridge: 0xE0C08A); i.v(i.r(-8, -43, 16, 2.6), [0xA8321F, 0x7A2016]); i.roof(0, -42.6, 24, 5, 6.6, 2.4, [0xB4573C, 0x6E3022], ridge: 0xE0C08A); i.f(oval(0, -48.4, 1.3, 1.3), 0xF2C94C)
        bush(i, -22, 0, 4, 3); bush(i, 22, 0, 4.4, 5)
    }
    static let cotco = CGRect(x: -26, y: -46, width: 52, height: 48)
    static func flagTower(_ i: Ink) {
        for (w, y, h) in [(46.0, 0.0, 7.0), (34, -7, 6), (23, -13, 5)] { i.v(SVG.path("M\(-w / 2) \(y) L\(-w / 2 + 1.4) \(y - h) L\(w / 2 - 1.4) \(y - h) L\(w / 2) \(y) Z"), [0xC98A62, 0x8A4E36]); for r in 0..<Int(h) { i.l(-w / 2 + 1, y - Double(r), w / 2 - 1, y - Double(r), 0x6E3A28, 0.25, 0.6) }; i.f(i.r(-w / 2 + 0.6, y - h - 0.9, w - 1.2, 1.3), 0xE0B088) }
        i.arch(-2.6, 0, 5.2, 6, 0x3A1E14, frame: 0xE0B088); i.arch(-2, -13, 4, 4.4, 0x3A1E14, frame: 0xE0B088)
        i.v("M-5 -18 L-3.4 -37 L3.4 -37 L5 -18 Z", [0xD39A70, 0x8A4E36]); i.l(-1.7, -18, -1.2, -37, 0x6E3A28, 0.35); i.l(1.7, -18, 1.2, -37, 0xF0C49C, 0.35); for y in [-22.0, -27, -32] { for x in [-0.6, 2.6] { i.f(oval(x - 1, y, 0.5, 0.9), 0x3A1E14) } }
        i.v(i.r(-4.6, -40.6, 9.2, 3.8), [0xE0B088, 0xA8694A]); i.f(i.r(-5.4, -41.6, 10.8, 1.3), 0xF0C8A0); i.f("M-4.4 -41.4 L0 -44.6 L4.4 -41.4 Z", 0x9A5A40)
    }
    static let flowerFrame = CGRect(x: -26, y: -30, width: 50, height: 32)
    /// Xe đạp chở hoa dắt bộ qua phố.
    static func flowerBike(_ i: Ink, _ st: Double) {
        for x in [-6.0, 11] { i.s(oval(x, -5.6, 5.2, 5.2), 0x23262B, 1); i.s(oval(x, -5.6, 4.6, 4.6), 0xB8C0C8, 0.3); for a in 0..<6 { let q = dir(Double(a) * .pi / 6) * 4.6; i.l(x - q.x, -5.6 - q.y, x + q.x, -5.6 + q.y, 0xC8D0D8, 0.22) } }
        i.s("M-6 -5.6 L-2 -13 L8 -13.6 L2 -5.6 L-6 -5.6 M2 -5.6 L-2 -13 M11 -5.6 L8 -15.6 L5.6 -17", 0x2F6E62, 0.9)
        for (x, y) in [(-8.0, -13.0), (12.4, -12.6)] { i.v("M\(x - 5) \(y) L\(x + 5) \(y) L\(x + 3.6) \(y + 5) L\(x - 3.6) \(y + 5) Z", [0xD0A060, 0x8A5E30]); for j in 0..<26 { let q = [UInt32(0xFF7FA8), 0xFFD15C, 0xFFFFFF, 0xF2566A, 0xC79AF0][j % 5], a = hash(j, Int(x) + 30) * 2 * .pi, d = sqrt(hash(j, 6)); if j < 9 { i.f(oval(x + cos(a) * 5.6 * d, y - 1.6 + sin(a) * 3.4 * d, 1.5, 1), 0x4E8F46) }; i.f(oval(x + cos(a) * 5 * d, y - 2.4 + sin(a) * 3.2 * d, 1.15, 1.1), q); i.f(oval(x + cos(a) * 5 * d, y - 2.4 + sin(a) * 3.2 * d, 0.4, 0.4), 0xFFF2C0) } }
        i.at(-17, 0) { person(i, 0xF2EDE2, 0x2B2F3A, hat: true, step: st) }; i.f(ribbon([(pt(-16.6, -17), 1), (pt(-10, -15.6), 0.8), (pt(-3, -14.6), 0.6)]), 0xF2EDE2)
    }

    // MARK: Sài Gòn

    /// Nhà cao tầng xa, tối dần và có cửa sổ sáng.
    static func skyline(_ i: Ink, _ s: Int, _ cs: [UInt32], _ win: UInt32, _ H: Double) {
        var x = -146.0, j = 0; while x < 144 { let u = (x + 146) / 292, e = 0.35 + 0.65 * pow(sin(u * .pi), 0.7), w = 6 + 9 * hash(j, s), h = (10 + H * hash(j, s + 1)) * e, b = i.r(x, -h, w, h + 1); i.v(b, cs); i.l(x + w - 0.4, -h, x + w - 0.4, 0, 0xFFD2A0, 0.7, 0.45); if hash(j, s + 2) < 0.35 { i.f(i.r(x + w * 0.3, -h - 2.4, w * 0.4, 2.6), cs[0]); i.l(x + w / 2, -h - 2, x + w / 2, -h - 6, cs[0], 0.5) }
            var y = -h + 2; while y < -1 { var q = x + 1.2; while q < x + w - 1.6 { if hash(Int(q * 7) + j, Int(-y * 5)) < 0.42 { i.f(i.r(q, y, 1, 1.1), win, 0.85) }; q += 1.9 }; y += 2.2 }; x += w + 0.6 + 2.4 * hash(j, s + 3); j += 1 }
    }

    // MARK: Điện Biên Phủ


    // MARK: Huế


    // MARK: Đà Lạt

    /// Đầu máy hơi nước chạy tuyến răng cưa Đà Lạt.
    static func steam(_ i: Ink) {
        i.f(i.r(0, -8, 56, 3), 0x1E2428); i.v(i.r(16, -19, 34, 11.4, 3), [0x5E7A6E, 0x24382F, 0x1A2A24]); for x in [23.0, 31, 39] { i.f(i.r(x, -19, 1.2, 11.4), 0xD8A84A) }; i.v(i.r(49, -19.6, 5, 12.4, 1.4), [0x4A5054, 0x16191C]); i.f(oval(54.2, -13.4, 0.9, 4), 0x8A9298)
        i.v("M44 -19 L43 -28 L49 -28 L48 -19 Z", [0x4A5054, 0x16191C]); i.f(i.r(42, -29.4, 8, 2, 0.6), 0xD8A84A); i.v("M30 -19 C30 -24 36 -24 36 -19 Z", [0xF2CC78, 0xA8742A]); i.v("M22 -19 C22 -22.4 26 -22.4 26 -19 Z", [0x5E7A6E, 0x24382F])
        i.v(i.r(-1, -25, 17, 18), [0x3E6254, 0x1E342C]); i.v(i.r(2, -22, 5, 6.4, 0.6), [0xFFF0B8, 0xF0B45A]); i.v(i.r(9, -22, 5, 6.4, 0.6), [0xFFF0B8, 0xF0B45A]); i.f(oval(11.4, -17.4, 1.3, 1.6), 0x24405E); i.f(oval(11.4, -19.6, 1, 1.1), 0xD9A67E); i.f(i.r(-3, -27, 21, 2.4, 1), 0x9A3A2A); i.s(i.r(0, -14.4, 15, 6.4, 0.6), 0xD8A84A, 0.5); i.text("131", 7.4, -11.2, 4, 0xF2CC78)
        for x in [6.0, 18, 30] { i.f(oval(x, -5, 5, 5), 0x16191C); i.s(oval(x, -5, 4, 4), 0xB03A2A, 1.1); i.f(oval(x, -5, 1.2, 1.2), 0xD8A84A); for a in 0..<8 { let q = dir(Double(a) * .pi / 4) * 3.6; i.l(x, -5, x + q.x, -5 + q.y, 0xB03A2A, 0.5) } }; for x in [42.0, 50] { i.f(oval(x, -3.2, 3.2, 3.2), 0x16191C); i.s(oval(x, -3.2, 2.4, 2.4), 0xB03A2A, 0.8) }; i.v(i.r(38, -9.4, 9, 4, 0.8), [0x6A7278, 0x22272A]); i.l(6, -4, 40, -5.4, 0xD0D6DA, 1); i.f("M54 -6.6 L60 -0.6 L53 -0.6 Z", 0x9A3A2A); i.f(oval(55.4, -18, 1.7, 1.7), 0xFFF6D0); i.s(oval(55.4, -18, 1.7, 1.7), 0xD8A84A, 0.7)
    }
}
