import SwiftUI

extension Ink {
    func multiply(_ f: () -> Void) { c.saveGState(); c.setBlendMode(.multiply); f(); c.restoreGState() }
    func lifted(_ a: Double, _ blur: Double, _ dy: Double, _ f: () -> Void) {
        c.saveGState(); c.setShadow(offset: CGSize(width: 0, height: -dy * 2), blur: blur * 2, color: CGColor(srgbRed: 0.1, green: 0.04, blue: 0.12, alpha: a)); f(); c.restoreGState()
    }
}

extension Mural {
    static let coral: UInt32 = 0xFF7A68, navy: UInt32 = 0x3558C0, honey: UInt32 = 0xFFCB52, mint: UInt32 = 0x93D3B8, cream: UInt32 = 0xF7EFDF

    static func blade(_ x: Double, _ y: Double, _ L: Double, _ a: Double, _ fat: Double = 0.34) -> Path {
        let d = pt(cos(a), sin(a)), n = pt(-d.y, d.x), e = pt(x, y) + d * L, m = pt(x, y) + d * (L * 0.45)
        var p = Path(); p.move(to: pt(x, y)); p.addQuadCurve(to: e, control: m + n * (L * fat)); p.addQuadCurve(to: pt(x, y), control: m - n * (L * fat * 0.86)); return p
    }
    static let flowerFrame = CGRect(x: -26, y: -58, width: 52, height: 62)
    static func risoFlower(_ i: Ink, _ kind: Int, _ H: Double) {
        let bend = kind == 1 ? -3.0 : 3
        i.s(Path { $0.move(to: pt(0, 3)); $0.addQuadCurve(to: pt(bend, -H), control: pt(-bend, -H * 0.5)) }, navy, 2)
        let left = blade(-0.6, -H * 0.12, H * 0.5, -2.5), right = blade(0.6, -H * 0.2, H * 0.46, -0.62)
        i.f(left, mint); i.f(right, mint)
        grain(i, left, navy, 1.1, 3 + kind) { u, _ in 0.1 + 0.62 * u }
        grain(i, right, navy, 1.1, 9 + kind) { u, _ in 0.72 - 0.62 * u }
        i.at(bend, -H) {
            switch kind {
            case 0:
                let cup = SVG.path("M-9 -11 C-6 -9 -4 -9 -3 -13 C-1 -10 1 -10 3 -13 C4 -9 6 -9 9 -11 C11 -2 7 5 0 5 C-7 5 -11 -2 -9 -11 Z")
                i.f(cup, coral); i.at(1.1, -0.9) { i.multiply { i.f("M-3 -13 C-1 -10 1 -10 3 -13 C5 -6 4 2 0 5 C-4 2 -5 -6 -3 -13 Z", honey) } }
                grain(i, cup, 0xC23F52, 1.2, 21) { u, v in 0.55 * v * (1.1 - u) }
            case 1:
                for j in 0..<9 { let a = Double(j) / 9 * 2 * .pi; i.f(blade(0, 0, 13, a, 0.3), honey) }
                let ring = oval(0, 0, 13, 13); grain(i, ring, coral, 0.9, 27) { u, v in 0.75 - 1.5 * hypot(u - 0.5, v - 0.5) }
                i.at(0.8, -0.7) { i.f(oval(0, 0, 4.2, 4.2), navy) }; i.f(oval(-1, -1.8, 1.1, 1.1), cream)
            case 2:
                let bowl = SVG.path("M-12 -3 C-12 -12 12 -12 12 -3 C12 5 -12 5 -12 -3 Z")
                i.f(bowl, coral); i.at(-1, 0.7) { i.multiply { i.f(oval(0, -3.6, 5, 3), navy) } }
                grain(i, bowl, cream, 0.9, 33) { _, v in 0.55 * (1 - v) }
                for j in 0..<7 { let a = Double(j) / 7 * 2 * .pi; i.f(oval(6.6 * cos(a), -3.6 + 3.8 * sin(a), 0.7, 0.7), navy) }
            default:
                for j in 0..<5 { let a = -Double.pi / 2 + (Double(j) - 2) * 0.5, p = blade(0, 4, 16, a, 0.24); i.multiply { i.f(p, j % 2 == 0 ? 0xF5A6C0 : coral) } }
                i.f(oval(0, 3.4, 3, 2.2), navy)
            }
        }
    }
    static func risoSky(_ i: Ink, _ L: Double) {
        let back = range(L, 40, 0.8), front = range(L, 23, 1.6), cx = L * 0.5
        i.clip(i.r(0, -64, L, 65)) {
            let sun = oval(cx, -20, 35, 35)
            i.f(sun, coral); grain(i, sun, honey, 0.85, 41) { _, v in 0.75 * (1 - v) }
            i.f(back, mint); grain(i, back, navy, 0.8, 47) { _, v in 0.08 + 0.42 * v * v }
            i.multiply { i.at(1.2, 0.8) { i.f(front, 0x5C7BD2) } }
            grain(i, front, cream, 0.8, 53) { _, v in 0.42 * (1 - v) }
            for (n, u) in [0.262, 0.3, 0.7, 0.735].enumerated() {
                let x = u * L, h = 13.0 + 7 * hash(n, 57), tree = oval(x, -11 - h, 6.4, h * 0.7)
                i.l(x, 1, x, -11 - h * 0.6, navy, 1.2); i.f(tree, n % 2 == 0 ? honey : mint); grain(i, tree, n % 2 == 0 ? coral : navy, 1.1, 59 + n) { q, _ in 0.6 * q }
            }
            i.at(cx + 78, 1) {
                i.f(i.r(-10, -13, 20, 14), cream); i.f("M-13 -12 L0 -24 L13 -12 Z", coral); i.at(0.9, -0.6) { i.f(i.r(-6.6, -9, 4.6, 5), honey); i.f(i.r(1.6, -9, 5, 10), navy) }
                grain(i, SVG.path("M-13 -12 L0 -24 L13 -12 Z"), 0xC23F52, 1.2, 67) { u, _ in 0.7 * u }; i.f(i.r(5, -23, 3, 6), navy)
            }
        }
    }
    static func risoGround(_ i: Ink, _ L: Double, _ H: Double) {
        i.f(i.r(-10, -1, L + 20, H + 5), cream)
        let a = swell(L, H * 0.56, H, 5, 310, 0.6), b = swell(L, H * 0.76, H, 4.4, 240, 2.4)
        i.f(a, 0xFBD9C6); grain(i, a, 0xF7A996, 0.4, 71) { _, v in 0.3 * v }
        i.f(b, 0xC9E5D8); grain(i, b, 0x7FBFA8, 0.5, 77) { _, v in 0.42 * v }
        grain(i, i.r(0, 0, L, H * 0.6), 0xC9D2E6, 0.16, 83) { _, v in 0.5 * (1 - v) }
        i.l(0, 1.2, L, 1.2, navy, 1.1, 0.85)
    }
    static let swallowFrame = CGRect(x: -14, y: -9, width: 28, height: 18)
    static func swallow(_ i: Ink, _ flap: Double, _ c: UInt32) {
        let up = 6 * cos(flap * 2 * .pi)
        i.f("M10 -1 C6 -3 1 -2.6 -3 -0.6 L-12 -3 L-7.6 0 L-12 3.4 L-3 1.4 C2 2.8 7 1.4 10 -1 Z", c)
        i.f(Path { p in p.move(to: pt(3, -1)); p.addQuadCurve(to: pt(-5, -up - 1), control: pt(0, -up * 0.9)); p.addQuadCurve(to: pt(-2, 0.6), control: pt(-2.4, -up * 0.3)); p.closeSubpath() }, c)
        i.f(oval(7.4, -1.1, 0.5, 0.5), cream)
    }

    static func fluff(_ i: Ink, _ p: Path, _ low: UInt32 = 0xCFE6F8, _ a: Double = 1) {
        let b = p.boundingRect
        i.at(0, 1.3) { i.f(p, 0x9FD0F2, 0.4 * a) }
        i.v(p, [0xFFFFFF, 0xFFFFFF, low], [a, a, a])
        i.clip(p) { for j in 0..<4 { let x = b.minX + b.width * (0.16 + 0.22 * Double(j)); i.glow(x, b.maxY - b.height * 0.06, b.height * 0.42, low, 0.5 * a) } }
    }
    static func puffy(_ seed: Int, _ W: Double, _ H: Double) -> Path {
        let n = 3 + Int(5 * hash(seed, 1)), peak = 0.28 + 0.44 * hash(seed, 2)
        var p = Path()
        for j in 0..<n {
            let u = (Double(j) + 0.5) / Double(n), d = abs(u - peak) / max(peak, 1 - peak)
            let r = max(H * 0.17, H * (0.52 - 0.34 * d) * (0.78 + 0.44 * hash(j, seed + 3))), x = (u - 0.5) * (W - r) + 4 * (hash(j, seed + 5) - 0.5)
            p = p.union(oval(x, -r * (0.72 + 0.5 * (1 - d) * hash(j, seed + 7)), r * (1.05 + 0.4 * hash(j, seed + 9)), r))
        }
        let base = H * 0.26
        p = p.union(Path(roundedRect: CGRect(x: -W / 2, y: -base, width: W, height: base), cornerRadius: base / 2))
        return p.intersection(box(-W, -H * 2, W * 2, H * 2))
    }
    static func wisp(_ i: Ink, _ seed: Int, _ W: Double) {
        for j in 0..<4 {
            let y = Double(j) * 2.6 - 4, a = -W * (0.3 + 0.2 * hash(j, seed)), b = W * (0.28 + 0.24 * hash(j, seed + 1)), rise = 3 + 4 * hash(j, seed + 2)
            i.f(ribbon([(pt(a, y + 1), 0.2), (pt(a * 0.4, y - rise * 0.3), 1.2), (pt(b * 0.5, y - rise * 0.6), 0.9), (pt(b, y - rise * 1.5), 0.1)]), 0xFFFFFF, 0.72)
        }
    }
    static let cloudFrame = CGRect(x: -52, y: -36, width: 104, height: 42)
    static let rabbitCloud: Path = {
        var p = oval(-3, -8, 15, 8); for q in [oval(12, -14, 7, 6.4), oval(-18, -9, 4.2, 4), oval(7.4, -24, 2.7, 7.4), oval(13.4, -24.6, 2.7, 7.6), oval(-11, -3, 7, 3.6), oval(6, -3, 6, 3.4)] { p = p.union(q) }; return p
    }()
    static let whaleCloud: Path = {
        var p = oval(3, -8, 19, 8.6); for q in [SVG.path("M-10 -9 C-20 -8 -24 -13 -25 -18 C-30 -17 -33 -21 -32 -25 C-27 -25 -24 -23 -23 -20 C-21 -24 -17 -25 -14 -23 C-14 -19 -17 -17 -20 -16 C-17 -12 -10 -14 -6 -15 Z"), oval(8, -2.6, 9, 3)] { p = p.union(q) }; return p
    }()
    static let octoCloud: Path = {
        var p = oval(0, -17, 12, 11); for (x, r) in [(-13.0, 4.0), (-6, 4.6), (1.6, 4.4), (9, 4.2), (15, 3.2)] { p = p.union(oval(x, -4.4, r, r)) }; return p.union(box(-9, -12, 18, 8))
    }()
    static let bank: [(Double, Double, Double)] = [(0.07, 104, 17), (0.145, 58, 30), (0.196, 40, 11), (0.3, 132, 20), (0.41, 44, 26), (0.452, 62, 12), (0.565, 150, 28), (0.655, 36, 14), (0.742, 84, 19), (0.8, 40, 31), (0.9, 122, 16), (0.955, 50, 9)]
    static func skySky(_ i: Ink, _ L: Double) {
        i.clip(i.r(0, -64, L, 65)) {
            for (n, c) in [0xFF9AA8 as UInt32, 0xFFC98A, 0xFFF0A0, 0xB4EBB0, 0xA6D8FF, 0xCFB8FA].enumerated() {
                let r = 60 - Double(n) * 3.3
                i.s(Path { $0.addArc(center: pt(L * 0.335, 6), radius: r, startAngle: .degrees(180), endAngle: .degrees(360), clockwise: false) }, c, 3.5, 0.78)
            }
        }
        for (n, b) in bank.enumerated() { i.at(L * b.0, 3) { fluff(i, puffy(n * 11 + 5, b.1, b.2)) } }
    }
    static func skyGround(_ i: Ink, _ L: Double, _ H: Double) {
        i.v(i.r(-10, -1, L + 20, H + 5), [0x6FBEF5, 0xA2D8FB, 0xDDF2FF])
        i.v(i.r(-10, -1, L + 20, 9), [0xFFFFFF, 0xFFFFFF], [0.75, 0])
        for (n, b) in [(0.1, 30.0, 74.0, 17.0), (0.24, 54, 46, 22), (0.38, 26, 34, 9), (0.5, 60, 108, 20), (0.63, 34, 56, 12), (0.76, 62, 40, 24), (0.88, 42, 92, 14)].enumerated() { i.at(L * b.0, b.1) { fluff(i, puffy(n * 13 + 40, b.2, b.3), 0xD6ECFB, 0.62) } }
        for (n, u) in [0.17, 0.44, 0.7, 0.95].enumerated() { i.at(L * u, 22 + 18 * hash(n, 5)) { wisp(i, n * 5, 70) } }
    }
    static let balloonFrame = CGRect(x: -20, y: -46, width: 40, height: 48)
    static func balloon(_ i: Ink, _ a: UInt32, _ b: UInt32) {
        i.l(-4.6, -13, -2.4, -4, 0x8A6A4A, 0.4); i.l(4.6, -13, 2.4, -4, 0x8A6A4A, 0.4)
        let q = SVG.path("M0 -44 C16 -44 20 -26 5 -12.4 L-5 -12.4 C-20 -26 -16 -44 0 -44 Z")
        i.f(q, a)
        i.clip(q) {
            i.f("M0 -44 C-9 -38 -9 -24 -2.6 -12.4 L2.6 -12.4 C9 -24 9 -38 0 -44 Z", b); i.f("M-16 -44 C-15 -36 -14 -24 -4 -12.4 L-9 -12 L-22 -24 Z", b); i.f("M16 -44 C15 -36 14 -24 4 -12.4 L9 -12 L22 -24 Z", b)
            i.glow(-6, -36, 11, 0xFFFFFF, 0.6); i.glow(9, -18, 13, 0x3A5A8A, 0.25)
        }
        i.v(i.r(-2.9, -4.4, 5.8, 4.6, 0.8), [0xC98F55, 0x8A5A30])
    }
    static let kiteFrame = CGRect(x: -20, y: -12, width: 40, height: 50)
    static func kite(_ i: Ink, _ a: UInt32, _ b: UInt32) {
        i.s("M0 7 C6 16 -4 22 4 34", 0xFFFFFF, 0.5, 0.9); i.f("M-17 0 C-10 -8 10 -8 17 0 C9 -3 -9 -3 -17 0 Z", a); i.f("M-6 -2 L0 8 L6 -2 C3 -3 -3 -3 -6 -2 Z", b)
        i.s("M-7 -6.4 L7 -6.4", 0xB98A3C, 1.3); for x in [-6.0, 0, 6] { i.f(oval(x, -7.4, 1.2, 0.9), 0x8A5A2A) }
    }
    static func paperPlane(_ i: Ink) { i.f("M-10 0 L10 -7 L1 3 Z", 0xFFFFFF); i.f("M1 3 L10 -7 L-3 1.6 Z", 0xC6DDF0); i.f("M-3 1.6 L-2 6 L1 3 Z", 0x9DC0DC); i.s("M-13 3 Q-20 7 -28 4", 0xFFFFFF, 0.7, 0.6) }

    static func cutTree(_ x: Double, _ H: Double) -> Path {
        var p = Path(); p.addRect(CGRect(x: x - 0.9, y: -H * 0.3, width: 1.8, height: H * 0.3 + 2))
        for r in 0..<3 { let y = -H * (0.18 + 0.24 * Double(r)), w = H * (0.24 - 0.055 * Double(r)); p.move(to: pt(x - w, y)); p.addLine(to: pt(x, y - H * 0.36)); p.addLine(to: pt(x + w, y)); p.closeSubpath() }
        return p
    }
    static func deer(_ i: Ink, _ col: UInt32) {
        i.f("M-11 -17 C-12 -20 -9 -21 -6 -20.4 L5 -20.6 C7 -22 8 -27 9 -30 C7 -31 7 -33 9 -33 L15 -31.6 C16.6 -31 16.4 -29.6 15 -29.4 L12.4 -29 C12.4 -24 12 -19 9.4 -16 L9.4 0 L7.6 0 L7 -13 L-6 -13 L-7.4 0 L-9.2 0 L-9.4 -13 Z M4.6 -14 L4.4 0 L2.8 0 L2.6 -14 Z M-4 -14 L-4.6 0 L-6 0 L-6.2 -14 Z M-11 -17 L-13 -19.6 L-10 -19.4 Z", col)
        i.s("M9.6 -32.6 C6 -36 6 -41 8 -45 M7 -37.6 C4.6 -38.6 3.4 -41 3.6 -43 M11 -32.8 C10.6 -37 13 -41 16 -43.6 M11.4 -37.4 C13.6 -37.6 16.6 -38.6 17.6 -40.4", col, 1.2)
    }
    static func cutSky(_ i: Ink, _ L: Double) {
        i.clip(i.r(0, -64, L, 65)) {
            i.lifted(0.3, 2.4, 1) { i.f(oval(L * 0.62, -30, 25, 25), 0xFFEBC4) }; i.lifted(0.18, 1.6, 0.7) { i.f(oval(L * 0.62, -30, 18, 18), 0xFFF7E2) }
            let cs: [UInt32] = [0xF9C39A, 0xEF937A, 0xCF6476]
            for (n, a) in [(44.0, 0.9), (31, 1.5), (17, 2.2)].enumerated() {
                var p = range(L, a.0, a.1)
                if n > 0 { for j in 0..<(n == 1 ? 16 : 22) { let x = 40 + (L - 80) * hash(j, n * 7 + 1); p.addPath(cutTree(x, (n == 1 ? 20 : 17) + 10 * hash(j, n + 3)).applying(.init(translationX: 0, y: n == 1 ? -13 * min(1, min(x, L - x) / 160) : -5))) } }
                i.lifted(0.34, 2.2, 1.1) { i.f(p, cs[n]) }
            }
            i.lifted(0.3, 1.4, 0.8) { i.at(L * 0.3, 0, 0.95) { deer(i, 0x6E3558) } }; i.lifted(0.3, 1.4, 0.8) { i.at(L * 0.355, 0, 0.66) { deer(i, 0x6E3558) } }
            i.lifted(0.3, 1.4, 0.8) {
                i.f(i.r(L * 0.78 - 9, -13, 18, 14), 0xFFE2B8); i.f("M\(L * 0.78 - 13) -12 L\(L * 0.78) -25 L\(L * 0.78 + 13) -12 Z", 0x8A4468); i.f(i.r(L * 0.78 - 5.6, -9.6, 4.4, 4.6), 0xFFB84A); i.f(i.r(L * 0.78 + 1.6, -9.6, 4.6, 10), 0x6E3558)
            }
        }
    }
    static func cutGround(_ i: Ink, _ L: Double, _ H: Double) {
        i.f(i.r(-10, -1, L + 20, H + 5), 0x9C4F6E)
        for (n, c) in [0x8A4468 as UInt32, 0x6E3558, 0x532A4A, 0x3A203B].enumerated() { i.lifted(0.42, 2.6, -1.2) { i.f(swell(L, 3 + Double(n) * 17, H, 4.4, [150.0, 118, 176, 134][n], Double(n) * 1.9), c) } }
    }
    static func paperCloud(_ i: Ink, _ seed: Int, _ c: UInt32) { i.lifted(0.26, 1.8, 1) { i.f(puffy(seed, 44, 19), c) } }

    static let white: UInt32 = 0xEAF4FF, chalk: UInt32 = 0xFFE08A
    static let gearFrame = CGRect(x: -25, y: -25, width: 50, height: 50)
    static func gear(_ i: Ink) {
        for r in [13.0, 5] { i.s(oval(0, 0, r, r), white, 1) }
        for j in 0..<5 { let q = dir(Double(j) / 5 * 2 * .pi); i.l(q.x * 5, q.y * 5, q.x * 13, q.y * 13, white, 0.6) }
        var p = Path()
        for j in 0..<16 { let t = Double(j) / 16 * 2 * .pi; for (n, a) in [(17.0, -0.13), (22, -0.08), (22, 0.08), (17, 0.13)].enumerated() { let q = pt(cos(t + a.1) * a.0, sin(t + a.1) * a.0); if j == 0 && n == 0 { p.move(to: q) } else { p.addLine(to: q) } } }
        p.closeSubpath(); i.s(p, white, 0.9)
    }
    static let sketchTrain = CGRect(x: -82, y: -12, width: 84, height: 14)
    static func outlineTrain(_ i: Ink) {
        for j in 0..<3 {
            let x = -26 - Double(j) * 27, isLoco = j == 0
            i.f(i.r(x, -9, 25, 7.4, 1), 0x1E5AA8); i.s(i.r(x, -9, 25, 7.4, 1), isLoco ? chalk : white, 0.8)
            for q in 0..<4 { i.s(i.r(x + 3 + Double(q) * 5.4, -7.4, 3.4, 2.6, 0.3), isLoco ? chalk : white, 0.45) }
            for q in [4.0, 9, 17, 22] { i.s(oval(x + q, -0.8, 1.1, 1.1), white, 0.5) }
        }
        i.l(-1, -5, 1.6, -5, chalk, 0.7)
    }
    static func planSky(_ i: Ink, _ L: Double) {
        i.clip(i.r(0, -64, L, 65)) {
            let a = L * 0.07, b = L * 0.72, m = 8, s = (b - a) / Double(m)
            let sheet = box(L * 0.02, -62, L * 0.96, 64)
            i.f(sheet, 0x1E5AA8, 0.92); i.s(sheet, white, 0.7, 0.8)
            var x = L * 0.02, n = 0, y = -56.0
            while x < L * 0.98 { i.l(x, -62, x, 1, white, 0.25, n % 5 == 0 ? 0.3 : 0.12); x += 7; n += 1 }
            while y < 0 { i.l(L * 0.02, y, L * 0.98, y, white, 0.25, 0.12); y += 7 }
            i.l(a - 16, -8, b + 16, -8, white, 1.4); i.l(a - 16, -11, b + 16, -11, white, 0.6)
            for j in 0..<m {
                let q = a + Double(j) * s, k = s / 8, tall = j % 2 == 0
                func high(_ u: Double) -> Double { tall ? -30 - 14 * sin(u * .pi) : -30 }
                var up = Path(); up.move(to: pt(q, -11)); for r in 0...8 { up.addLine(to: pt(q + Double(r) * k, r == 0 || r == 8 ? -30 : high(Double(r) / 8))) }; up.addLine(to: pt(q + s, -11)); i.s(up, white, 1.1)
                for r in 1..<8 {
                    let c = q + Double(r) * k
                    i.l(c, -11, c, high(Double(r) / 8), white, 0.6)
                    if r < 5 { i.l(c - k, r == 1 ? -30 : high(Double(r - 1) / 8), c, -11, white, 0.5) }
                    if r > 3 { i.l(c + k, r == 7 ? -30 : high(Double(r + 1) / 8), c, -11, white, 0.5) }
                }
                i.f(i.r(q - 3, -8, 6, 9), 0x1E5AA8); i.s(i.r(q - 3, -8, 6, 9), white, 0.8); i.l(q - 3, -4, q + 3, -8, white, 0.4); i.l(q - 3, 0, q + 3, -4, white, 0.4)
            }
            i.s(i.r(b - 3, -8, 6, 9), white, 0.8)
            i.l(a, -52, a + s, -52, chalk, 0.6); for q in [a, a + s] { i.l(q, -55, q, -32, chalk, 0.4) }
            i.f("M\(a) -52 L\(a + 5) -53.6 L\(a + 5) -50.4 Z", chalk); i.f("M\(a + s) -52 L\(a + s - 5) -53.6 L\(a + s - 5) -50.4 Z", chalk)
            i.f(i.r(a + s / 2 - 11, -56, 22, 8), 0x1E5AA8); i.text("51 200", a + s / 2, -52.2, 6, chalk, .medium)
            i.text("CẦU LONG BIÊN  1:500", a + s * 5.4, -54, 6.4, white, .semibold)
            let g = pt(L * 0.815, -30)
            i.s(oval(g.x, g.y, 20, 20), white, 0.5, 0.7); i.l(g.x - 27, g.y, g.x + 27, g.y, chalk, 0.4); i.l(g.x, g.y - 27, g.x, g.y + 27, chalk, 0.4); i.l(g.x + 14, g.y - 14, g.x + 30, g.y - 24, chalk, 0.5); i.text("R20", g.x + 36, g.y - 24.4, 5.6, chalk, .medium)
            i.s(i.r(L * 0.895, -22, L * 0.077, 21), white, 0.7); i.l(L * 0.895, -12, L * 0.972, -12, white, 0.5); i.text("MOSHI DOCK", L * 0.9335, -17, 5.6, white, .semibold); i.text("A3   HN-01", L * 0.9335, -6.6, 5, white, .regular)
        }
    }
    static func planGround(_ i: Ink, _ L: Double, _ H: Double) {
        i.v(i.r(-10, -1, L + 20, H + 5), [0x1E5AA8, 0x174684])
        var x = 0.0, n = 0; while x < L { i.l(x, 0, x, H, white, 0.3, n % 5 == 0 ? 0.36 : 0.14); x += 7; n += 1 }
        var y = 7.0; n = 1; while y < H { i.l(0, y, L, y, white, 0.3, n % 5 == 0 ? 0.36 : 0.14); y += 7; n += 1 }
        i.l(0, 0.6, L, 0.6, white, 1, 0.8)
    }
}
