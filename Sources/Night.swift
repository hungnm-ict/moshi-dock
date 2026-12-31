import SwiftUI

extension Mural {
    static let carFrame = CGRect(x: -48, y: -32, width: 256, height: 35)
    static func suv(_ i: Ink, _ u: Double) {
        i.v(SVG.path("M37 -13.4 L206 -31 L206 2 L37 -10 Z"), [0xFFF6D0, 0xFFF6D0], [0.6, 0], across: true)
        i.f(oval(0, 0.4, 38, 1.6), 0x000000, 0.4)
        let b = SVG.path("M-36 -5 C-38 -9 -37.6 -15 -35 -17.4 L-31 -19 C-28.6 -24 -26 -27 -21 -27.4 L4 -27.6 C9 -27.4 13 -23 17.4 -18.4 C25 -17.6 33 -16 35.4 -13.4 C37.4 -11 37 -7 36.4 -5 Z")
        i.v(b, [0x9FB0C4, 0x566A84, 0x2A364A])
        i.clip(b) { i.f(i.r(-40, -9.6, 80, 5), 0x10161F, 0.62); i.s("M-37 -15.4 C-10 -16.4 14 -16 36 -12.6", 0xDDE8F4, 0.6, 0.8); i.l(-37, -9.8, 38, -9.4, 0xC23030, 0.5, 0.9) }
        i.v("M-28.4 -19 C-26.6 -23.6 -24.4 -25.4 -20.6 -25.6 L-9.4 -25.8 L-9.4 -18.6 Z", [0x24324A, 0x0E1624]); i.v("M-7.8 -25.8 L3 -25.8 C7.4 -25.4 10.6 -21.6 13.6 -18.2 L-7.8 -18.4 Z", [0x30425E, 0x0E1624])
        i.s("M-24 -28 L2 -28.4", 0x1A2230, 0.9); i.l(-8.6, -18, -8.4, -6, 0x1E2838, 0.4); i.l(9, -17.6, 9, -6, 0x1E2838, 0.4); i.f(i.r(-6.6, -15.4, 3.6, 0.8, 0.3), 0xDDE8F4); i.f("M14 -18 L18 -19.6 L18.4 -17 L14.6 -16.4 Z", 0x3A4A62)
        i.f("M29 -14.6 L36.4 -12.8 L36.6 -10.8 L30 -12 Z", 0xF6FCFF); i.f("M-37 -14.8 L-31.6 -15.4 L-32 -12.8 L-37.4 -12.2 Z", 0xFF3A34); i.glow(-37, -13.6, 9, 0xFF3A34, 0.75); i.glow(37, -12, 13, 0xFFFBE4, 0.95)
        for x in [-22.6, 23] {
            i.f(oval(x, -5.6, 7.8, 7.8), 0x0C1118); i.f(oval(x, -5, 6.4, 6.4), 0x14181F); i.f(oval(x, -5, 4.7, 4.7), 0xB8C4D2); i.f(oval(x, -5, 3.9, 3.9), 0x222A36)
            for q in 0..<5 { let a = (Double(q) + u) / 5 * 2 * .pi; i.l(x, -5, x + cos(a) * 4.2, -5 + sin(a) * 4.2, 0xD4DEEA, 0.9) }
            i.f(oval(x, -5, 0.9, 0.9), 0xC23030)
        }
    }
    static func pass(_ L: Double) -> [CGPoint] {
        func bend(_ a: CGPoint, _ b: CGPoint, _ c: CGPoint, _ d: CGPoint) -> [CGPoint] {
            (0...16).map { n in
                let u = Double(n) / 16, v = 1 - u, p = v * v * v, q = 3 * v * v * u, r = 3 * v * u * u, s = u * u * u
                return pt(a.x * p + b.x * q + c.x * r + d.x * s, a.y * p + b.y * q + c.y * r + d.y * s)
            }
        }
        let one = bend(pt(L * 0.61, -8), pt(L * 0.79, -8), pt(L * 0.77, -15), pt(L * 0.71, -17)), two = bend(pt(L * 0.71, -17), pt(L * 0.63, -19), pt(L * 0.62, -24), pt(L * 0.68, -26))
        return one + two.dropFirst() + bend(pt(L * 0.68, -26), pt(L * 0.735, -28), pt(L * 0.73, -32), pt(L * 0.70, -34)).dropFirst()
    }
    static func pine(_ i: Ink, _ x: Double, _ H: Double, _ c: UInt32) { i.f(cutTree(x, H), c) }
    static func deodemSky(_ i: Ink, _ L: Double) {
        i.glow(L * 0.24, -44, 20, 0xCFE0FF, 0.5); i.f(oval(L * 0.24, -44, 9.4, 9.4), 0xF4F6FF); for (a, b, r) in [(-3.0, -2.0, 2.0), (4, 3, 1.5), (2, -6, 1.1), (-5, 4, 1)] { i.f(oval(L * 0.24 + a, -44 + b, r, r), 0xCAD4EA) }
        let far = range(L, 58, 0.7), mid = range(L, 46, 1.25), near = range(L, 21, 1.9, ends: 90)
        i.v(far, [0x6478B0, 0x3A4A86]); i.s(far, 0xA9BCEB, 0.6, 0.5)
        i.v(mid, [0x3C4C88, 0x232E5C]); i.s(mid, 0x7388C8, 0.5, 0.5)
        let road = Path { p in for (n, q) in pass(L).enumerated() { if n == 0 { p.move(to: q) } else { p.addLine(to: q) } } }
        i.s(road, 0x141B38, 3.4); i.s(road, 0x5E6C98, 2.2); i.s(road, 0xFFD890, 0.5, 0.8)
        for (n, q) in pass(L).enumerated() where n % 5 == 2 { i.glow(q.x, q.y - 1.6, 4, 0xFFC86A, 0.85); i.f(oval(q.x, q.y - 1.8, 0.5, 0.5), 0xFFF3C8) }
        for j in 0..<13 { let x = L * (0.33 + 0.24 * hash(j, 21)), y = -14 - 9 * hash(j, 22); i.f("M\(x - 1.8) \(y) L\(x) \(y - 1.8) L\(x + 1.8) \(y) Z", 0x10172E); i.f(i.r(x - 1.3, y, 2.6, 1.8), 0x1A2342); i.glow(x, y + 0.8, 4, 0xFFC86A, 0.75); i.f(i.r(x - 0.5, y + 0.4, 1, 0.9), 0xFFE8A8) }
        i.v(near, [0x1E2850, 0x121932])
        for j in 0..<34 { let x = 34 + (L - 68) * hash(j, 31), e = min(1, min(x, L - x) / 120); pine(i, x, (13 + 13 * hash(j, 33)) * (0.5 + 0.5 * e), j % 3 == 0 ? 0x1A2446 : 0x10172E) }
        i.at(L * 0.135, 0) {
            i.f("M-17 -13 L-13 -24 L13 -24 L17 -13 Z", 0x2C2438); i.s("M-17 -13 L-13 -24 L13 -24 L17 -13", 0x6A5A78, 0.5)
            i.v(i.r(-13, -13.4, 26, 10), [0x5A3C34, 0x38262A]); for x in [-9.6, -2.2, 5.2] { i.glow(x + 2.2, -8.4, 8, 0xFFB04A, 0.6); i.v(i.r(x, -11, 4.4, 5.4), [0xFFE7A2, 0xFFB050]); i.l(x + 2.2, -11, x + 2.2, -5.6, 0x5A3C34, 0.4) }
            for x in [-11.4, -4, 4, 11.4] { i.l(x, -3.6, x, 1, 0x4A342E, 1) }
        }
        var x = 26.0; while x < L - 24 { i.v(i.r(x, -7.4, 1.6, 8), [0xC6CEDC, 0x5C6680]); i.f(i.r(x + 0.1, -7, 1.4, 1.6), 0xFF6A46); x += 27 }
        i.v(i.r(24, -5.6, L - 48, 2, 0.8), [0xAEBACE, 0x66728C]); i.l(24, -4.6, L - 24, -4.6, 0x4A5672, 0.4)
        i.at(L * 0.445, 1) {
            i.v("M-6.4 0 L-6.4 -13 C-6.4 -18.4 6.4 -18.4 6.4 -13 L6.4 0 Z", [0xF6F7FA, 0xC2C9D6]); i.v("M-6.4 -10.4 L-6.4 -13 C-6.4 -18.4 6.4 -18.4 6.4 -13 L6.4 -10.4 Z", [0xE2473A, 0xB02A26])
            i.text("SA PA", 0, -7.6, 3.3, 0x1C2333, .heavy); i.text("12 km", 0, -3.6, 3.3, 0x1C2333, .bold)
        }
        i.at(L * 0.885, 1) { i.v(i.r(-0.8, -30, 1.6, 31), [0xB8C2D4, 0x66728A]); i.at(0, -36) { i.f("M0 -10.6 L10.6 7.4 L-10.6 7.4 Z", 0xC8302A); i.f("M0 -7.4 L7.8 5.8 L-7.8 5.8 Z", 0xF6C830); i.s("M-2 4.4 C-5.4 0.6 4.8 1.6 1.6 -3.6 M1.6 -3.6 L-0.4 -2 M1.6 -3.6 L2.8 -1.4", 0x14181F, 1.2) } }
    }
    static func deodemGround(_ i: Ink, _ L: Double, _ H: Double) {
        i.v(i.r(-10, -1, L + 20, H + 5), [0x343C4E, 0x1E2432, 0x10141E]); grain(i, i.r(0, 0, L, H), 0x6A7690, 0.07, 101) { _, v in 0.8 - 0.4 * v }; grain(i, i.r(0, 0, L, H), 0x05070B, 0.07, 107) { _, _ in 0.8 }
        i.f(i.r(-10, 3, L + 20, 1.1), 0xE8EEF6, 0.7); i.f(i.r(-10, H - 5.4, L + 20, 1.1), 0xE8EEF6, 0.5)
        var x = 14.0; while x < L { i.f("M\(x) \(H * 0.55) L\(x + 30) \(H * 0.55) L\(x + 29) \(H * 0.55 + 2.2) L\(x - 1) \(H * 0.55 + 2.2) Z", 0xF2D27A, 0.85); x += 58 }
    }

    static func sitter(_ i: Ink, _ shirt: UInt32, _ stool: UInt32, _ lift: Double, _ hair: Int = 0) {
        i.f("M-4.6 -5 L2.2 -5 L3.2 0 L1.9 0 L1.4 -3.2 L-3.8 -3.2 L-4.3 0 L-5.6 0 Z", stool); i.l(-4.4, -4.6, 2, -4.6, 0xFFFFFF, 0.4, 0.4)
        i.f(ribbon([(pt(-1.4, -6.2), 2), (pt(4.6, -7), 1.7), (pt(5.2, -0.8), 1.1)]), 0x2C3348); i.f(oval(5.8, -0.5, 1.7, 0.7), 0x14101A)
        i.f("M-3.8 -5 C-4.6 -11.4 -3 -14.4 0.2 -14.4 C3 -14.2 2.8 -8.4 2.4 -5 Z", shirt); i.f("M-3.8 -5 C-4.6 -11.4 -3 -14.4 -1 -14.2 C-2.6 -11 -2.6 -8 -2.2 -5 Z", 0x000000, 0.2)
        i.f(oval(0.9, -17.2, 2.2, 2.5), 0xE0A878); i.f("M-1.8 -16 C-2.8 -20.6 2.6 -21.2 3.1 -18.4 C1.6 -18.8 0.4 -18.2 0 -16.6 L-0.4 -15 Z", 0x1A1216); if hair == 1 { i.f("M-1.9 -17.6 C-3.6 -15 -3.4 -12 -2.6 -10.8 L-0.4 -14.6 Z", 0x1A1216) }
        i.f(ribbon([(pt(0, -12.6), 1.2), (pt(3, -10), 1), (pt(6.4, -10.4 - lift), 0.8)]), shirt); i.f(oval(6.8, -10.6 - lift, 0.9, 0.9), 0xE0A878)
        i.v(i.r(7, -13 - lift, 2.6, 4, 0.4), [0xFFD35A, 0xE08A1E]); i.f(i.r(6.8, -14 - lift, 3, 1.6, 0.7), 0xFFFDF2)
    }
    static func lowTable(_ i: Ink, _ n: Int) {
        i.f("M-7 -6.6 L7 -6.6 L7 -5.2 L6 -5.2 L6.6 0 L5.4 0 L4.6 -4.6 L-4.6 -4.6 L-5.4 0 L-6.6 0 L-6 -5.2 L-7 -5.2 Z", 0x2F6FB8)
        i.v(i.r(-5.2, -10.4, 2.4, 3.8, 0.3), [0xFFD35A, 0xE08A1E]); i.f(i.r(-5.4, -11.2, 2.8, 1.4, 0.6), 0xFFFDF2)
        if n % 2 == 0 { i.f("M-1.4 -7.8 L4 -7.8 C3.6 -6.6 -1 -6.6 -1.4 -7.8 Z", 0xF4F1EA); for j in 0..<5 { i.f(oval(-0.4 + Double(j) * 0.9, -8.2, 0.7, 0.5), 0xC98A4A) } } else { i.v(i.r(0.6, -13, 2, 6.4, 0.6), [0x5AA860, 0x2C6E3A]); i.f(i.r(1.1, -14.8, 1, 2, 0.3), 0x5AA860); i.f(i.r(0.6, -11, 2, 2.2), 0xF6E9C6) }
    }
    static let scootFrame = CGRect(x: -18, y: -27, width: 84, height: 29)
    static func scooter(_ i: Ink, _ paint: UInt32, _ shirt: UInt32, _ helmet: UInt32, _ rear: UInt32?) {
        i.v(SVG.path("M12 -12 L66 -18 L66 1 L12 -9 Z"), [0xFFF2C4, 0xFFF2C4], [0.55, 0], across: true)
        for x in [-9.4, 10] { i.f(oval(x, -3.8, 3.8, 3.8), 0x14121A); i.f(oval(x, -3.8, 2, 2), 0x9AA4B2); i.f(oval(x, -3.8, 0.8, 0.8), 0x2A2C34) }
        i.s("M9.8 -4 L7.4 -14 L5.4 -15.4", 0x8A94A2, 0.9)
        i.f("M-14 -8 C-12 -11 -5 -11 -1 -8.8 L2.4 -5.4 L6 -5.4 L6.4 -13 L9 -12.6 L10 -7 L7 -3.4 L-6 -3.4 C-6.4 -7 -12 -7.4 -14 -8 Z", paint); i.s("M-12.6 -8.6 C-9 -9.8 -4 -9.4 -1 -7.4", 0xFFFFFF, 0.4, 0.6); i.f(i.r(-11, -12, 11, 1.8, 0.9), 0x1E1A22); i.f(oval(-14, -8.6, 1, 0.9), 0xFF3A34); i.glow(-14, -8.6, 4, 0xFF3A34, 0.8)
        i.f(ribbon([(pt(-3, -12), 2), (pt(3.6, -11), 1.6), (pt(3.4, -5.6), 1.1)]), 0x2C3348); i.f(oval(4.2, -5.2, 1.7, 0.7), 0x14101A)
        func rider(_ x: Double, _ c: UInt32, _ hat: UInt32, _ isFront: Bool) {
            i.f("M\(x - 2.8) -11.6 C\(x - 3.2) -17.4 \(x - 1.6) -19.8 \(x + 0.8) -19.6 C\(x + 3) -19 \(x + 2.6) -14 \(x + 2.4) -11.6 Z", c)
            if isFront { i.f(ribbon([(pt(x + 0.6, -18), 1.1), (pt(x + 3.6, -15.4), 0.9), (pt(x + 7.4, -15.6), 0.7)]), c) }
            i.f(oval(x + 1.2, -22, 1.9, 2.1), 0xE0A878); i.f("M\(x - 1.4) -21.4 C\(x - 1.8) -26.4 \(x + 4) -26.4 \(x + 3.8) -22.2 L\(x + 4.6) -21.8 Z", hat)
        }
        if let rear { rider(-7.4, rear, 0xF2F2EC, false) }
        rider(-2.4, shirt, helmet, true); i.glow(11, -11, 6, 0xFFFBE4, 0.95); i.f(oval(10.4, -11, 1, 1.2), 0xFFFFFF)
    }
    static func shutter(_ i: Ink, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ isLit: Bool, _ c: UInt32) {
        i.f(i.r(x - 0.6, y - 0.6, w + 1.2, h + 1.2), 0xE9DCC0, 0.35)
        if isLit { i.glow(x + w / 2, y + h / 2, w * 1.3, 0xFFB45A, 0.5); i.v(i.r(x, y, w, h), [0xFFE6A4, 0xFFAE52]); i.l(x + w / 2, y, x + w / 2, y + h, 0x6A3A1C, 0.4); i.l(x, y + h * 0.36, x + w, y + h * 0.36, 0x6A3A1C, 0.4) } else { i.f(i.r(x, y, w, h), 0x1C2430) }
        let p = w * (isLit ? 0.34 : 0.5), a = isLit ? x - p : x
        for q in [a, x + w - (isLit ? 0 : p)] { i.f(i.r(q, y, p, h), c); var s = y + 1; while s < y + h - 0.4 { i.l(q + 0.4, s, q + p - 0.4, s, 0x000000, 0.35, 0.4); s += 1.2 } }
    }
    static func tube(_ i: Ink, _ x: Double, _ w: Double, _ H: Double, _ wall: [UInt32], _ s: Int) {
        let green: UInt32 = [0x2E7A5E, 0x34697C, 0x3E7F48, 0x6B4A3A][s % 4]
        switch s % 4 {
        case 0: i.v(SVG.path("M\(x - 1.6) \(-H) L\(x + 2) \(-H - 5) L\(x + w - 2) \(-H - 5) L\(x + w + 1.6) \(-H) Z"), [0x9A4A34, 0x5E2A22]); var q = x; while q < x + w { i.l(q, -H, q + 0.6, -H - 4.8, 0x35140F, 0.35, 0.7); q += 1.8 }
        case 1: i.f("M\(x) \(-H + 1) L\(x) \(-H - 2) L\(x + w * 0.24) \(-H - 2) C\(x + w * 0.3) \(-H - 7) \(x + w * 0.7) \(-H - 7) \(x + w * 0.76) \(-H - 2) L\(x + w) \(-H - 2) L\(x + w) \(-H + 1) Z", wall[0]); i.f(oval(x + w / 2, -H - 2.4, 1.6, 1.6), 0x3A2A24); i.l(x, -H, x + w, -H, 0xFFF0CC, 0.6, 0.35)
        case 2: i.v(i.r(x + w * 0.2, -H - 6, w * 0.36, 4.6, 1.8), [0xD6DEE6, 0x7C8894]); for q in [0.24, 0.52] { i.l(x + w * q, -H - 2, x + w * q, -H, 0x7C8894, 0.6) }; i.l(x + w * 0.8, -H, x + w * 0.8, -H - 7, 0x8A8F9A, 0.5); for q in 0..<3 { i.l(x + w * 0.8 - 2.4 + Double(q) * 0.5, -H - 6.6 + Double(q) * 1.4, x + w * 0.8 + 2.4 - Double(q) * 0.5, -H - 6.6 + Double(q) * 1.4, 0x8A8F9A, 0.4) }
        default: for q in 0..<Int(w / 3) { i.f(i.r(x + 0.6 + Double(q) * 3, -H - 2.6, 1.4, 2.8), wall[0]) }; i.f(i.r(x, -H - 3.4, w, 1.1), wall[0]); for q in 0..<4 { i.f(oval(x + 3 + Double(q) * (w - 6) / 3, -H - 4.2, 2, 1.6), 0x3F7A46) }
        }
        i.v(i.r(x, -H, w, H + 1), [wall[0], wall[1]]); i.f(i.r(x + w - 1.6, -H, 1.6, H + 1), 0x000000, 0.22); i.v(i.r(x, -24, w, 25), [0xFFA84A, 0xFFA84A], [0, 0.34])
        let n = w > 29 ? 2 : 1, ww = n == 2 ? 6.4 : 7.6
        var y = -H + 4, r = 0
        while y < -25 {
            for q in 0..<n { shutter(i, x + w * (Double(q) + 0.5) / Double(n) - ww / 2, y, ww, 9, hash(q + r * 3, s + 40) > 0.36, green) }
            if hash(r, s + 7) > 0.3 {
                i.f(i.r(x + 1.6, y + 9.4, w - 3.2, 1), 0xE9DCC0, 0.7); i.l(x + 2, y + 5.6, x + w - 2, y + 5.6, 0x15121A, 0.5); var q = x + 2; while q <= x + w - 2 { i.l(q, y + 5.6, q, y + 9.6, 0x15121A, 0.35); q += 1.7 }
                for g in 0..<3 where hash(g, s + r * 5) > 0.35 { let gx = x + 4 + (w - 8) * Double(g) / 2; i.f(oval(gx, y + 4.8, 2.2, 1.5), 0x4C9A4E); i.f(oval(gx - 0.8, y + 4.2, 0.6, 0.6), 0xF26A7E) }
            }
            y += 13.4; r += 1
        }
        i.f(i.r(x + 1, -16, w - 2, 17), 0x2A1812); i.v(i.r(x + 2, -15, w - 4, 16), [0xFFE3A0, 0xFF9C46]); i.glow(x + w / 2, -9, w * 0.7, 0xFFC060, 0.6)
        for q in 0..<3 { let sx = x + 4 + Double(q) * (w - 8) / 3; i.f(i.r(sx, -10.6 + Double(q % 2) * 2, (w - 10) / 3, 0.7), 0x7A3E1E, 0.8); for g in 0..<3 { i.f(i.r(sx + 0.4 + Double(g) * 1.7, -13 + Double(q % 2) * 2, 1, 2.4, 0.3), [0x9A3428, 0x3C7A52, 0x8A5A2A][g], 0.85) } }
        let stripe: [UInt32] = [[0xC8352E, 0xF6E6C4], [0x2F6FA8, 0xF2F2EC], [0x2E7A4E, 0xF6E6C4], [0xD98324, 0xF6E6C4]][s % 4], m = Int(w / 3.2)
        for q in 0..<m { let a = x - 1 + Double(q) * (w + 2) / Double(m), b = (w + 2) / Double(m); i.f("M\(a + 0.6) -20 L\(a + b + 0.6) -20 L\(a + b) -15.4 Q\(a + b / 2) -13.6 \(a) -15.4 Z", stripe[q % 2]) }
        i.v(i.r(x - 1, -20, w + 2, 5), [0x000000, 0x000000], [0.3, 0])
    }
    static let signs: [(u: Double, y: Double, text: String, back: UInt32, ink: UInt32)] = [(0.152, -26, "PHỞ BÒ", 0xD8281E, 0xFFF0B0), (0.262, -35, "KHÁCH SẠN", 0x1D4FA0, 0xFFFFFF), (0.342, -25, "BIA HƠI", 0xF2B01E, 0x8A1A12), (0.505, -26, "TẠ HIỆN BEER", 0x18804A, 0xFFF6C8), (0.6, -35, "NEM NƯỚNG", 0xD8281E, 0xFFFFFF), (0.683, -25, "CÀ PHÊ TRỨNG", 0x5A3018, 0xFFD890), (0.782, -26, "BÚN CHẢ", 0xE2571E, 0xFFFFFF)]
    static func board(_ i: Ink, _ x: Double, _ y: Double, _ t: String, _ back: UInt32, _ fore: UInt32) {
        let w = Double(t.count) * 3.7 + 5
        i.glow(x, y, w * 0.72, back, 0.55); i.f(i.r(x - w / 2 - 0.7, y - 4.2, w + 1.4, 8.4, 1.4), 0xFFF3D2, 0.9); i.v(i.r(x - w / 2, y - 3.5, w, 7, 1), [back, back]); i.v(i.r(x - w / 2, y - 3.5, w, 3, 1), [0xFFFFFF, 0xFFFFFF], [0.25, 0]); i.text(t, x, y, 5, fore, .heavy)
    }
    static func bunting(_ i: Ink, _ a: CGPoint, _ b: CGPoint, _ sag: Double, _ n: Int, _ s: Int) {
        i.s(Path { $0.move(to: a); $0.addQuadCurve(to: b, control: pt((a.x + b.x) / 2, max(a.y, b.y) + sag * 2)) }, 0x120E18, 0.5)
        for j in 1..<n {
            let u = Double(j) / Double(n), v = 1 - u, x = a.x * v * v + 2 * v * u * (a.x + b.x) / 2 + b.x * u * u, y = a.y * v * v + 2 * v * u * (max(a.y, b.y) + sag * 2) + b.y * u * u, c: UInt32 = [0xFF5A3C, 0xFFC23E, 0xFF8A3C, 0xFFE08A][(j + s) % 4]
            i.glow(x, y + 2.4, 7, c, 0.75); i.f(oval(x, y + 2.5, 2.3, 2), c); i.f(oval(x, y + 2.5, 0.9, 1.9), 0xFFF3C8, 0.75); i.f(i.r(x - 0.9, y + 0.2, 1.8, 0.6), 0x3A1410); i.l(x, y + 4.6, x, y + 6.4, 0xFFC23E, 0.5)
        }
    }
    static func cables(_ i: Ink, _ x: Double, _ L: Double) {
        i.v(i.r(x - 1.5, -56, 3, 57), [0x8C8894, 0x4A4654]); for y in [-52.0, -47] { i.f(i.r(x - 7, y, 14, 1.2), 0x3A3642) }
        for j in 0..<13 { let d = j % 2 == 0 ? 1.0 : -1, e = x + d * (70 + 60 * hash(j, 3)), y = -53 + Double(j % 7) * 1.5; i.s("M\(x) \(y) Q\((x + e) / 2) \(y + 6 + 7 * hash(j, 5)) \(min(L - 34, max(34, e))) \(y + 3 * hash(j, 7) - 1)", 0x0C0A12, 0.55, 0.95) }
        for j in 0..<6 { i.s(oval(x + 3.2 * (hash(j, 9) - 0.3), -45 + 3 * hash(j, 11), 3.6 + 1.6 * hash(j, 13), 2.8 + 1.4 * hash(j, 15)), 0x0C0A12, 0.6) }
        i.f(i.r(x - 3.4, -40, 6.8, 6, 0.6), 0x6E6A78); i.f(i.r(x - 2.6, -39, 5.2, 2, 0.3), 0xB4C4D0)
    }
    static func oldGate(_ i: Ink) {
        i.v("M-24 1 L-22 -21 L22 -21 L24 1 Z", [0xB4705A, 0x6E3A34]); i.clip(SVG.path("M-24 1 L-22 -21 L22 -21 L24 1 Z")) { for r in 0..<11 { let y = -20 + Double(r) * 2; i.l(-25, y, 25, y, 0x3E1C1C, 0.3, 0.6); for q in 0..<13 { let x = -25 + Double(q) * 4 + Double(r % 2) * 2; i.l(x, y, x, y + 2, 0x3E1C1C, 0.3, 0.5) } }; i.v(i.r(-26, -14, 52, 16), [0xFFA84A, 0xFFA84A], [0, 0.4]) }
        i.f(i.r(-23.4, -22.6, 46.8, 2.2), 0xD9A486); for q in 0..<10 { i.f(i.r(-22.6 + Double(q) * 4.7, -25.4, 2.6, 3), 0xA8624E) }
        i.f("M-8 1 L-8 -9 C-8 -17 8 -17 8 -9 L8 1 Z", 0xE0B090); i.v("M-6.6 1 L-6.6 -8.6 C-6.6 -15 6.6 -15 6.6 -8.6 L6.6 1 Z", [0xFFD88A, 0xE07A34]); for x in [-16.4, 16.4] { i.f("M\(x - 3) 1 L\(x - 3) -5 C\(x - 3) -9.4 \(x + 3) -9.4 \(x + 3) -5 L\(x + 3) 1 Z", 0x3A1A1A) }
        i.f(i.r(-9, -20, 18, 3.8, 0.4), 0xF0DCB4); i.text("東河門", 0, -18.1, 3.2, 0x7A1E18, .bold)
        for (y, w, h) in [(-25.0, 15.0, 8.0), (-37.4, 10, 6)] { i.v(i.r(-w + 2, y - h, w * 2 - 4, h + 0.6), [0x6A3A30, 0xC27A46]); for q in 0..<4 { i.f(i.r(-w + 3.6 + Double(q) * (w * 2 - 9.6) / 3, y - h + 1.4, 2.4, h - 2.4), 0xFFD07A) }; roof(i, y - h, w + 4, 5, [0x8A4634, 0x4E2420], 0xF0B98A) }
    }
    static func hanoidemSky(_ i: Ink, _ L: Double) {
        let walls: [[UInt32]] = [[0xB07A38, 0x7A4A2A], [0x6A8A86, 0x3E5254], [0xA85A48, 0x6A322E], [0xB8A078, 0x7A6048], [0x6A7AA0, 0x3C4560], [0xC08A3C, 0x86502A], [0x8A6E8E, 0x503E5A], [0xA89A6A, 0x6A5A3C]]
        i.glow(L * 0.42, -20, 190, 0xFF9A3C, 0.16)
        var x = L * 0.105, n = 0
        while x < L * 0.845 {
            let w = min(25 + 13 * hash(n, 61), L * 0.85 - x), H = (n % 3 == 1 ? 34.0 : 43) + 9 * hash(n, 63)
            if w > 16 { tube(i, x, w, min(52, H * taper(x + w / 2, L, 230)), walls[n % 8], n + 1) }
            x += w + 0.4; n += 1
        }
        Art.tree(i, L * 0.062, 50, 4, [0x14301F, 0x265234, 0x5C7E3A]); i.glow(L * 0.075, -26, 26, 0xFFA84A, 0.22)
        i.at(L * 0.9, 0, 0.96) { oldGate(i) }
        for p in [0.222, 0.645] { cables(i, L * p, L) }
        for (n, s) in signs.enumerated() { board(i, L * s.u, s.y, s.text, s.back, s.ink); if n % 2 == 0 { i.l(L * s.u - 6, s.y + 4.4, L * s.u - 6, s.y + 6.4, 0x120E18, 0.4) } }
        i.at(L * 0.428, -21) { i.f(i.r(-16, -4, 32, 8, 0.8), 0xFFFFFF); i.f(i.r(-15.3, -3.3, 30.6, 6.6, 0.5), 0x1C57B0); i.text("PHỐ TẠ HIỆN", 0, 0, 3.8, 0xFFFFFF, .bold) }
        bunting(i, pt(L * 0.225, -43), pt(L * 0.43, -44), 5, 12, 0); bunting(i, pt(L * 0.43, -44), pt(L * 0.643, -43), 5, 12, 2); bunting(i, pt(L * 0.648, -43), pt(L * 0.838, -38), 5, 10, 1)
        i.at(L * 0.152, 0) {
            i.f(i.r(-15, -9.6, 30, 1.6), 0xB8C0CA); i.v(i.r(-14, -8, 28, 9), [0xD9E2EA, 0x7C8896]); i.v(i.r(-11, -17, 11, 7.6, 1), [0xE2E8EE, 0x8A94A0]); i.f(oval(-5.5, -17, 5.8, 1.4), 0xF6E6C0); for j in 0..<4 { i.f(oval(4 + Double(j) * 2.6, -10.4, 1.6, 1), [0xF4EFE2, 0x6DAA48, 0xC8553A, 0xF4EFE2][j]) }; i.text("PHỞ", 0, -3.6, 5, 0xC8281E, .heavy)
        }
        i.at(L * 0.128, 0, 0.92) { Art.person(i, 0xF4F1EA, 0x2C3348) }
        for (n, u) in [0.3, 0.385, 0.47, 0.56, 0.735].enumerated() { i.at(L * u, 0.6, 1.02) { lowTable(i, n) } }
        i.at(L * 0.612, 0.6, 0.96) { Art.person(i, 0xE8505A, 0x26304A, step: 0.8) }; i.at(L * 0.835, 0.6, 0.98) { Art.vendor(i, 1) }
    }
    static func hanoidemGround(_ i: Ink, _ L: Double, _ H: Double) {
        i.v(i.r(-10, -1, L + 20, H + 5), [0x3A2C40, 0x221B30, 0x130F1E]); i.v(i.r(-10, 0, L + 20, 14), [0xFFA84A, 0xFFA84A], [0.42, 0])
        i.clip(i.r(0, 0, L, H)) {
            for (n, s) in signs.enumerated() { for d in [-9.0, 6] { i.at(L * s.u + d, 6 + 5 * hash(n, 3), 0.42, 2.1) { i.glow(0, 0, 17, s.back, 0.62) } } }
            for j in 0..<30 { let u = 0.12 + 0.76 * hash(j, 201); i.at(L * u, 4, 0.2, 1.2) { i.glow(0, 0, 17 + 10 * hash(j, 203), j % 3 == 0 ? 0xFF6A3C : 0xFFC868, 0.5) } }
            for j in 0..<Int(L / 7) { let W = 8 + 26 * hash(j, 205), y = 4 + (H - 6) * hash(j, 206); i.f(i.r(L * hash(j, 207), y, W, 0.6, 0.3), j % 3 == 0 ? 0xFFD9A0 : 0x0C0915, j % 3 == 0 ? 0.13 : 0.4) }
        }
        i.f(i.r(-10, 0, L + 20, 2.2), 0x8A7480); i.f(i.r(-10, 2.2, L + 20, 0.8), 0x120D1A, 0.7)
    }
}

extension Stage {
    func deodem() {
        let road = Mural.pass(units).map { CGPoint(x: ($0.x - self.shift) * k, y: top + ($0.y - 1) * k) }
        for n in 0..<3 {
            let isUp = n != 1, l = sprite("pass\(isUp)", scaled(CGRect(x: -5, y: -5, width: 10, height: 10), k), 0, 0) { g, _ in g.withCGContext { c in c.scaleBy(x: self.k, y: self.k); let i = Ink(c: c); i.glow(0, 0, 4.6, isUp ? 0xFF4A3A : 0xFFF3C0, 0.95); i.f(oval(0, 0, 0.9, 0.8), isUp ? 0xFF8A7A : 0xFFFFFF) } }
            loop(l, "position", 26 + 5 * Double(n), off: 0.13 + 0.37 * Double(n), isUp ? road : road.reversed())
            sampled(l, "opacity", 26 + 5 * Double(n), off: 0.13 + 0.37 * Double(n), 20) { min(1, min($0, 1 - $0) * 12) }
        }
        for j in 0..<(small ? 2 : 5) { let W = (90 + 60 * hash(j, 41)) * k; fog(W, 0.09, top - (11 + 15 * hash(j, 42)) * k, (3 + 3 * hash(j, 43)) * k, hash(j, 44)) { x in 0.62 * min(1, max(0, min(x, self.w - x) - self.radius) / W) } }
    }
    func hanoidem() {
        for (n, s) in Mural.signs.enumerated() { pulse(X(s.u), top + s.y * k, 25, s.back, 0.1, 0.55, 2.4 + 0.7 * Double(n % 3), hash(n, 51), flat: 0.42) }
        for j in 0..<(small ? 4 : 10) { pulse(X(0.24 + 0.6 * hash(j, 53)), top - (31 + 5 * hash(j, 54)) * k, 11, j % 2 == 0 ? 0xFFB23E : 0xFF6A3C, 0.08, 0.55, 2 + 2.4 * hash(j, 55), hash(j, 56)) }
        let a = self.k
        puffs(4, X(0.152) - 5.5 * a, top - 18 * a, 3.4, 0xFFF3DC, 1.6 * a, 6 * a, 0.34, 1) { CGPoint(x: 4 * a * sin($0 * 5), y: -20 * a * $0) }
        puffs(3, X(0.782), top - 10 * a, 3, 0xE8D8C8, 1.4 * a, 6 * a, 0.3, 1) { CGPoint(x: 5 * a * $0, y: -18 * a * $0) }
    }
}
