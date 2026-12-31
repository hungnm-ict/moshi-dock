import SwiftUI

extension Mural {
    static let ochre: [[UInt32]] = [[0xD9A24A, 0x9A6428], [0xC98E3C, 0x85552A], [0xDDB868, 0xA07A3E], [0xD0983F, 0x8C5A26], [0xCDBE98, 0x877A5C], [0xE0AC52, 0xA26C2E], [0xBE8A40, 0x7C5228], [0xD6B070, 0x967242]]

    static func grime(_ i: Ink, _ x: Double, _ w: Double, _ H: Double, _ s: Int) {
        let wall = CGRect(x: x, y: -H, width: w, height: H - 20)
        i.clip(i.r(x, -H, w, H - 20)) {
            i.age(wall, 26, s * 7 + 3, [0x6A5A34, 0x5C6A3A, 0xF2DCA0], 0.2)
            for j in 0..<7 { let u = x + w * hash(j, s + 21), drop = 4 + 11 * hash(j, s + 23); i.v(i.r(u, -H, 0.8 + 1.8 * hash(j, s + 25), drop), [0x3E3A22, 0x3E3A22], [0.42, 0]) }
        }
    }
    static func shopfront(_ i: Ink, _ x: Double, _ w: Double, _ s: Int) {
        let kind = s % 4, inner = i.r(x + 2, -16, w - 4, 17)
        i.f(i.r(x + 1, -17, w - 2, 18), 0x2A1812)
        if kind == 2 {
            i.v(inner, [0x4A7A60, 0x2A4C3C])
            var q = x + 4.6; while q < x + w - 2 { i.l(q, -16, q, 1, 0x14281F, 0.5, 0.7); q += 2.6 }
            i.l(x + 2, -11, x + w - 2, -11, 0x14281F, 0.6, 0.7)
            i.text("KHOAN CẮT BÊ TÔNG", x + w / 2, -5.4, 2, 0xF2E6C4)
        } else {
            i.v(inner, [0xFFE3A0, 0xFF9C46]); i.glow(x + w / 2, -9, w * 0.7, 0xFFC060, 0.6)
            if kind == 0 {
                let n = Int((w - 6) / 4.6)
                for r in 0..<2 { for q in 0..<n {
                    let lx = x + 5.2 + Double(q) * (w - 10.4) / Double(max(1, n - 1)), ly = -12 + Double(r) * 5.4 + Double(q % 2) * 1.2, c: UInt32 = (q + r) % 3 == 2 ? 0xF2B53A : 0xDE2F28
                    i.l(lx, -16, lx, ly, 0x7A1A16, 0.3); i.f(oval(lx, ly + 1.6, 1.9, 1.7), c); i.f(oval(lx, ly + 1.6, 0.7, 1.6), 0xFFE9A8, 0.6); i.l(lx, ly + 3.2, lx, ly + 4.8, 0xF2B53A, 0.5)
                } }
            } else if kind == 1 {
                for q in 0..<3 { let sx = x + 4 + Double(q) * (w - 8) / 3, y = -10.6 + Double(q % 2) * 2; i.f(i.r(sx, y, (w - 10) / 3, 0.7), 0x7A3E1E, 0.8); for g in 0..<3 { i.f(i.r(sx + 0.4 + Double(g) * 1.7, y - 2.4, 1, 2.4, 0.3), [0x9A3428, 0x3C7A52, 0x8A5A2A][g], 0.85) } }
            } else {
                i.f(i.r(x + 4, -10.4, w - 8, 0.7), 0x7A3E1E)
                var q = x + 5; while q < x + w - 6 { i.f(i.r(q, -13, 1.5, 2.6, 0.3), 0xF2B52E); i.f(i.r(q, -13.4, 1.5, 0.8, 0.3), 0xFFFFFF); q += 2.5 }
                for g in 0..<Int((w - 8) / 6) { i.v(i.r(x + 4.4 + Double(g) * 6, -7, 4.8, 8, 1), [0xE4EAEE, 0x7C8894], across: true); i.l(x + 4.4 + Double(g) * 6, -3.4, x + 9.2 + Double(g) * 6, -3.4, 0x4A5560, 0.5) }
            }
        }
        let cloth: [UInt32] = [[0x9C3A2E, 0x6A221C], [0x3C6A54, 0x223E32], [0x7A5E3C, 0x4A3622], [0x44688C, 0x283E58]][(s * 3) % 4]
        i.v("M\(x + 0.4) -21 L\(x + w - 0.4) -21 L\(x + w + 1.4) -15.6 L\(x - 1.4) -15.6 Z", cloth); i.l(x - 1.4, -15.5, x + w + 1.4, -15.5, 0xFFD9A0, 0.5, 0.5)
        for q in 1..<4 { let u = Double(q) / 4; i.l(x + 0.4 + (w - 0.8) * u, -21, x - 1.4 + (w + 2.8) * u, -15.6, 0x000000, 0.4, 0.25) }
    }
    static func redFlag(_ i: Ink, _ x: Double, _ y: Double, _ z: Double = 1) {
        i.at(x, y, z) {
            i.l(-1, 1, 6.4, -8.4, 0xC9A060, 0.7)
            i.v("M6 -8 C8.6 -9.4 11 -6.8 15 -8 L14.6 -1.6 C11 -0.4 8.6 -3 5.8 -1.6 Z", [0xF0382C, 0xC01E1A]); i.star(10.4, -4.8, 1.9, 0xFFDC3A)
        }
    }
    static func speaker(_ i: Ink, _ x: Double, _ y: Double) {
        for d in [-1.0, 1] { i.at(x, y, d, 1) { i.v("M1 -0.9 L5.4 -3.2 L5.4 3.2 L1 0.9 Z", [0xD8DCD6, 0x868C88]); i.f(oval(5.4, 0, 1.1, 3.2), 0x4A504E); i.f(i.r(0, -1, 1.6, 2), 0x5A605E) } }
    }
    static func cathedral(_ i: Ink) {
        let stone: [UInt32] = [0xC2BAAA, 0x7A7268], band: UInt32 = 0xE4DCC8, dark: UInt32 = 0x2C2624, lit: [UInt32] = [0xFFE7A6, 0xFFB04E]
        func pane(_ x: Double, _ y: Double, _ w: Double, _ h: Double, _ isLit: Bool) {
            i.arch(x, y, w, h, isLit ? 0xFFC66A : dark, frame: band)
            if isLit { i.l(x + w / 2, y, x + w / 2, y - h * 0.9, 0x5A3A24, 0.4); i.l(x, y - h * 0.5, x + w, y - h * 0.5, 0x5A3A24, 0.4) } else { for r in 1..<Int(h / 1.5) { i.l(x + 0.5, y - Double(r) * 1.4, x + w - 0.5, y - Double(r) * 1.4, 0x7A7268, 0.35) } }
        }
        func cross(_ x: Double, _ y: Double, _ h: Double) { i.l(x, y, x, y - h, 0xF2EAD6, 0.9); i.l(x - h * 0.28, y - h * 0.66, x + h * 0.28, y - h * 0.66, 0xF2EAD6, 0.9) }
        i.glow(0, -24, 56, 0xFFC872, 0.42)
        i.v(i.r(-11, -34, 22, 35), stone); i.v("M-11.4 -33.6 L0 -43 L11.4 -33.6 Z", stone); i.s("M-11.8 -33.4 L0 -43.4 L11.8 -33.4", band, 1); cross(0, -43, 6)
        i.f(oval(0, -36.6, 2.5, 2.5), 0xFFF6DC); i.s(oval(0, -36.6, 2.5, 2.5), dark, 0.5); i.l(0, -36.6, 0, -38.4, dark, 0.45); i.l(0, -36.6, 1.3, -36, dark, 0.45)
        pane(-6, -17, 12, 14.4, true); i.l(-3, -17, -3, -28, 0x5A3A24, 0.4); i.l(3, -17, 3, -28, 0x5A3A24, 0.4); i.f(i.r(-11, -16.6, 22, 1.2), band)
        i.arch(-4.4, 0.6, 8.8, 13.6, 0x4A2A1C, frame: band); i.l(0, 0.6, 0, -11, 0x1E120E, 0.5); for x in [-9.6, 6.8] { i.arch(x, -3, 2.8, 8, dark, frame: band) }
        for d in [-1.0, 1] {
            i.at(d * 18, 0) {
                i.v(i.r(-7.4, -50, 14.8, 51), stone, across: true)
                for x in [-8.6, 5.8] { i.v(i.r(x, -43, 2.8, 44), [0xCFC7B6, 0x857D72]) }
                for y in [-50.0, -36, -18] { i.f(i.r(-8.4, y - 0.7, 16.8, 1.5), band) }
                pane(-4.8, -38, 4, 10, false); pane(0.8, -38, 4, 10, false); pane(-3, -20.6, 6, 12, true); i.arch(-3.6, 0.6, 7.2, 12.4, 0x4A2A1C, frame: band)
                for q in 0..<5 { i.f(i.r(-7.4 + Double(q) * 3.3, -52.4, 1.7, 2), 0xB0A898) }
                for x in [-8.0, 8] { i.f("M\(x - 1) -50 L\(x) -55 L\(x + 1) -50 Z", band) }
                cross(0, -52, 6)
            }
        }
        i.age(CGRect(x: -26, y: -50, width: 52, height: 48), 60, 71, [0x3E3A36, 0x4A5038, 0x2C2826], 0.13)
        for j in 0..<16 { i.v(i.r(-25 + 50 * hash(j, 81), [-49.0, -35, -17][j % 3], 0.9, 4 + 7 * hash(j, 83)), [0x2C2826, 0x2C2826], [0.4, 0]) }
        i.v(i.r(-26, -20, 52, 21), lit, [0, 0.34]); i.f(i.r(-29, -0.6, 58, 1.8), 0xB8AE9C)
    }
    static func willow(_ i: Ink, _ H: Double) {
        i.f(ribbon([(pt(0, 1), 2), (pt(1.4, -H * 0.34), 1.5), (pt(-0.6, -H * 0.7), 1), (pt(2.4, -H * 0.88), 0.5)]), 0x4A3626)
        Art.bush(i, 1, -H * 0.72, H * 0.24, 17, [0x1E4A34, 0x2F6A44, 0x64984E])
        for j in 0..<34 {
            let u = Double(j) / 33 * 2 - 1, sx = u * H * 0.27 + 1, sy = -H * (0.95 - 0.2 * u * u), ex = sx + u * H * 0.17 + 2 * (hash(j, 5) - 0.5), ey = -H * (0.1 + 0.3 * hash(j, 7))
            i.s("M\(sx) \(sy) Q\(ex) \(sy + 3) \(ex) \(ey)", [0x2A6040, 0x4A8448, 0x86AE58][j % 3], 0.9, 0.9)
        }
    }
    static func hanoiRow(_ i: Ink, _ a: Double, _ b: Double, _ seed: Int) {
        var x = a, n = seed
        while x < b {
            let w = min(25 + 11 * hash(n, 61), b - x), H = (n % 3 == 1 ? 33.0 : 40) + 8 * hash(n, 63)
            if w > 16 { tube(i, x, w, H, ochre[n % 8], n + 1); if n % 2 == 0 { redFlag(i, x + w + 12 > b ? x + w * 0.4 : x + w - 4, -23, 0.92) } }
            x += w + 0.4; n += 1
        }
    }
    static func lakeside(_ i: Ink, _ L: Double) {
        i.at(L * 0.88, 0.6, 0.6) { Art.trees(i, 5, [0x12261F, 0x1D3E2E, 0x33604A], 24) }
        for j in 0..<16 { i.glow(L * (0.79 + 0.19 * hash(j, 91)), -2 - 5 * hash(j, 93), 3, 0xFFCF7A, 0.8) }
        i.glow(L * 0.805, -10, 46, 0xFF6A3C, 0.4)
        i.at(L * 0.808, 0.6, 0.62) { Art.theHuc(i); for j in 0...10 { let x = -70 + Double(j) * 11.8, y = -8 - 8.4 * (1 - pow((x + 14) / 58, 2)); i.glow(x, y - 8, 6, 0xFFD27A, 0.9); i.f(oval(x, y - 8, 1, 1), 0xFFF6D0) } }
        i.glow(L * 0.922, -20, 50, 0xFFC45A, 0.55)
        i.at(L * 0.922, 0.6, 0.96) { Art.turtleTower(i); i.v(i.r(-13, -29, 26, 25), [0xFFB43C, 0xFFB43C], [0, 0.4]); for (x, y) in [(-10.6, -4.6), (-2.8, -4.6), (5.0, -4.6), (-8.4, -19.8), (-2.2, -19.8), (4.0, -19.8)] { i.arch(x + 0.6, y, 4.2, y < -10 ? 5.8 : 9, 0xFFC860) } }
        i.at(L * 0.758, 0.6) { willow(i, 44) }
    }
    static func lakeWater(_ i: Ink, _ L: Double, _ H: Double) {
        let edge = L * 0.748
        var shore = Path(); shore.move(to: pt(edge, -1)); shore.addCurve(to: pt(edge - 24, H + 4), control1: pt(edge + 6, H * 0.4), control2: pt(edge - 24, H * 0.5)); shore.addLine(to: pt(L + 10, H + 4)); shore.addLine(to: pt(L + 10, -1)); shore.closeSubpath()
        i.s(shore, 0x8E867A, 6); i.s(shore, 0x4A443E, 2); i.v(shore, [0x2F5A54, 0x183A40, 0x0C1E28])
        i.clip(shore) {
            i.faint(0.4) { i.at(L * 0.922, 1, 0.96, -0.86) { Art.turtleTower(i) }; i.at(L * 0.808, 3, 0.62, -0.5) { Art.theHuc(i) } }
            for (u, r, c) in [(0.922, 26.0, 0xFFC45A as UInt32), (0.79, 20, 0xFF6A3C), (0.83, 20, 0xFF8A4A)] { i.at(L * u, 10, 0.7, 1.5) { i.glow(0, 0, r, c, 0.5) } }
            for j in 0..<46 { let y = 3 + (H - 4) * hash(j, 231), x = edge - 20 + (L - edge + 20) * hash(j, 233); i.f(i.r(x, y, 8 + 20 * hash(j, 235), 0.7, 0.3), j % 3 == 0 ? 0xFFDFA0 : 0x0A1820, j % 3 == 0 ? 0.3 : 0.5) }
        }
    }
}
