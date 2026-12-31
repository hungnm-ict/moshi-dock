import AppKit
import SwiftUI

extension Art {
    static func squadFrame(_ n: Int, _ gap: Double, _ head: Double = 44) -> CGRect { let W = Double(n - 1) * gap; return CGRect(x: -W / 2 - 17, y: -head - 2, width: W + 38, height: head + 4) }
    static func squad(_ i: Ink, _ n: Int, _ gap: Double, _ t: Double, _ f: (Int, Double) -> Void) {
        for j in 0..<n { let a = (t + Double(j) * 0.31) * 2 * .pi; i.at((Double(j) - Double(n - 1) / 2) * gap, -0.7 * abs(sin(a))) { f(j, sin(a)) } }
    }
    static func warFlag(_ i: Ink, _ W: Double, _ H: Double, _ cs: [UInt32], _ hem: UInt32, _ ph: Double) {
        func q(_ u: Double, _ v: Double) -> P { pt(u * W, v * H + 1.5 * u * sin(ph - u * 6 + 0.13)) }
        var p = Path(), m = Path(); p.move(to: q(0, 0)); m.move(to: q(0, 0.1))
        for j in 1...10 { p.addLine(to: q(Double(j) / 10, j % 2 == 1 ? -0.1 : 0)) }; for j in 0...6 { p.addLine(to: q(j % 2 == 1 ? 1.1 : 1, Double(j) / 6)) }; for j in (0...10).reversed() { p.addLine(to: q(Double(j) / 10, j % 2 == 1 ? 1.1 : 1)) }; p.closeSubpath()
        for j in 1...8 { m.addLine(to: q(Double(j) / 8 * 0.9, 0.1)) }; for j in (0...8).reversed() { m.addLine(to: q(Double(j) / 8 * 0.9, 0.9)) }; m.closeSubpath()
        i.f(p, hem); i.v(m, cs, across: true)
    }
    static func fireJet(_ i: Ink, _ L: Double, _ z: Double, _ t: Double) {
        i.at(L * 0.45, 0, 1, 0.4) { i.glow(0, 0, L * 0.62, 0xFF7A1A, 0.5) }
        for m in (0..<26).map({ n in (n, (t + Double(n) / 26).truncatingRemainder(dividingBy: 1)) }).sorted(by: { $0.1 > $1.1 }) {
            let u = m.1, s = (1 - exp(-2.4 * u)) / 0.909, r = (1.4 + 5.4 * pow(u, 0.8)) * z * (0.7 + 0.5 * hash(m.0, 3)), x = L * s * (0.8 + 0.3 * hash(m.0, 1)), y = ((hash(m.0, 2) - 0.5) * 9 * s - 7 * u * u) * z
            i.f(oval(x, y, r * 1.4, r), u < 0.25 ? 0xFFF6C0 : u < 0.55 ? 0xFFB83A : u < 0.8 ? 0xFF7A2A : 0x9A4A3A, 0.85 * min(1, u * 10) * pow(1 - u, 0.6))
        }
    }
    static func coil(_ L: Double, _ amp: Double, _ waves: Double, _ t: Double, _ n: Int) -> [P] {
        (0..<n).map { j in let u = Double(j) / Double(n - 1), a = amp * (0.35 + 0.65 * min(1, u * 3)) * (1 - 0.35 * u); return pt(-u * L, a * sin((t - u * waves) * 2 * .pi)) }
    }
    static func dragon(_ i: Ink, _ q: [P], _ z: Double, _ cs: [UInt32], _ fin: [UInt32], _ line: UInt32, _ t: Double) {
        let n = q.count
        func wide(_ j: Int) -> Double { let u = Double(j) / Double(n - 1); return z * 4.9 * (u < 0.12 ? 0.8 + 1.7 * u : 1) * (1 - 0.9 * pow(u, 2.4)) }
        func up(_ j: Int) -> P { let d = q[max(0, j - 1)] - q[min(n - 1, j + 1)], m = max(0.001, len(d)), v = pt(-d.y / m, d.x / m); return v.y > 0 ? v * -1 : v }
        for (a, s) in [(0.2, 1.0), (0.26, -1), (0.6, 1), (0.66, -1)] {
            let p = q[Int(a * Double(n))], sw = 2.2 * sin(t * 2 * .pi + a * 20), e = p + pt((-2 + sw * s) * z, 7.4 * z), f = e + pt(3.4 * z, 3.4 * z)
            i.f(ribbon([(p, 2.3 * z), (e, 1.6 * z), (f, 0.9 * z)]), cs[1]); for r in [-0.7, 0, 0.7, 1.4] { i.l(f.x, f.y, f.x + (2.8 - 0.6 * abs(r)) * z, f.y + (0.6 + r * 1.5) * z, 0xFFF6D8, 0.7 * z) }
        }
        var back = Path(); for j in 1..<n - 2 { let v = up(j), a = q[j] + v * (wide(j) * 0.7), b = q[j + 1] + up(j + 1) * (wide(j + 1) * 0.7), m = lerp(a, b, 0.8) + v * (wide(j) * 0.5 + 1.8 * z); back.move(to: a); back.addLine(to: m); back.addLine(to: b); back.closeSubpath() }
        i.f(back, fin[0]); i.s(back, line, 0.35 * z, 0.5)
        let e = q[n - 1], d = e - q[n - 3], f = d * (1 / max(0.001, len(d))), s = pt(-f.y, f.x)
        for (a, L) in [(-0.7, 10.0), (0.7, 10), (0, 14)] { let tip = e + f * (L * z) + s * (a * 8 * z), c1 = e + f * (L * 0.5 * z) + s * ((a * 9 + 2) * z), c2 = e + f * (L * 0.4 * z) + s * ((a * 5 - 2) * z); i.f(Path { $0.move(to: e + s * (1.4 * z)); $0.addQuadCurve(to: tip, control: c1); $0.addQuadCurve(to: e - s * (1.4 * z), control: c2) }, fin[a == 0 ? 0 : 1]) }
        let body = ribbon(q.indices.map { (q[$0], wide($0)) }); i.v(body, cs)
        var belly = Path(), s1 = Path(), s2 = Path()
        for j in 0..<n { let v = up(j), w = wide(j), p1 = q[j] - v * (w * 0.62), p2 = q[j] + v * (w * 0.1), p3 = q[j] + v * (w * 0.52); if j == 0 { belly.move(to: p1); s1.move(to: p2); s2.move(to: p3) } else { belly.addLine(to: p1); s1.addLine(to: p2); s2.addLine(to: p3) } }
        i.f(belly.strokedPath(StrokeStyle(lineWidth: 2 * z, dash: [1.7 * z, 0.6 * z])), 0xFFF4D0, 0.75); i.f(s1.strokedPath(StrokeStyle(lineWidth: 2.2 * z, dash: [0.8 * z, 1.8 * z])), line, 0.32); i.f(s2.strokedPath(StrokeStyle(lineWidth: 1.5 * z, dash: [1 * z, 1.6 * z], dashPhase: 1.3 * z)), 0xFFFFFF, 0.34); i.s(body, line, 0.55 * z, 0.75)
        let r = q[0] - q[2]; i.at(q[0].x, q[0].y, z, rot: atan2(r.y, r.x) * 0.7) { dragonLy(i, cs, fin, line) }
    }
    static let beatFrame = CGRect(x: -36, y: -46, width: 72, height: 48)
    static func bronzeBeat(_ i: Ink, _ shirt: UInt32, _ t: Double) {
        drum(i)
        for d in [-1.0, 1] {
            let v = d > 0 ? t : (t + 0.5).truncatingRemainder(dividingBy: 1), hit = v < 0.2 ? sin(v / 0.2 * .pi) : 0
            i.at(d * 20, 0, d > 0 ? -0.9 : 0.9, 0.9) { troop(i, shirt, 0xC98F68, .feather, .none, step: 0.6) }; i.l(d * 17.4, -11.6, d * 5, -21.5 - 8 * (1 - hit), 0xE8C078, 1.1)
        }
    }
    static func warBeat(_ i: Ink, _ t: Double) {
        let hit = t < 0.25 ? sin(t / 0.25 * .pi) : 0; trong(i); i.at(-17, 0, 0.94) { troop(i, 0x8A3A6A, 0x33283E, .vanh, .none, step: 0.7) }; i.l(-14.6, -10, -9 + 4 * hit, -22 + 6 * hit, 0xF2D8A0, 1.3)
    }
}

extension Mural {
    static func curl(_ i: Ink, _ x: Double, _ y: Double, _ z: Double, _ c: UInt32, _ a: Double) {
        var p = Path()
        for (dx, R, d) in [(-6.0, 3.4, 1.0), (0, 4.8, 1), (6, 3.4, -1)] { for j in 0...22 { let u = Double(j) / 22, A = d > 0 ? .pi - u * 4.6 : u * 4.6, m = R * (1 - 0.72 * u), q = pt(x + (dx + cos(A) * m) * z, y - sin(A) * m * z); if j == 0 { p.move(to: q) } else { p.addLine(to: q) } } }
        p.move(to: pt(x - 9.4 * z, y + z)); p.addQuadCurve(to: pt(x + 9.4 * z, y + z), control: pt(x, y + 3.4 * z)); i.s(p, c, 0.95 * z, a)
    }
    static func brocade(_ i: Ink, _ L: Double, _ H: Double, _ dx: Double, _ dy: Double, _ z: Double, _ c: UInt32, _ a: Double) { var n = 0, y = dy * 0.7; while y < H + 6 { var x = n % 2 == 0 ? dx * 0.27 : dx * 0.77; while x < L { curl(i, x, y, z, c, a); x += dx }; y += dy; n += 1 } }
    static func shade(_ i: Ink, _ L: Double, _ H: Double, _ c: UInt32, _ a: Double, from: Double = 0.3) { i.v(i.r(-4, H * from, L + 8, H * (1 - from) + 4), [c, c], [0, a]) }
    static func wood(_ i: Ink, _ L: Double, _ list: [(Double, Double, Int)], _ cs: [UInt32]) { for (u, z, s) in list { i.at(hold(u * L, 16, L), 1, z) { Art.tree(i, 0, 32, s, cs) } } }
    static func homes(_ i: Ink, _ L: Double, _ list: [(Double, Double, Int)]) { for (u, z, n) in list { i.at(hold(u * L, 28 * z, L), 0, z) { Art.san(i, n) } } }
    static func rocks(_ i: Ink, _ L: Double, _ list: [(Double, Double, Int)], far: [UInt32], near: [UInt32], leaf: [UInt32]) { for (u, z, s) in list { i.at(hold(u * L, 90 * z, L), 1, z) { Art.karst(i, s, far: far, near: near, leaf: leaf, lit: false) } } }
    static func grass(_ i: Ink, _ L: Double, _ a: UInt32, _ b: UInt32, _ H: Double) { for j in 0..<Int((L - 28) / 4) { let x = 14 + (Double(j) + hash(j, 501)) * 4; i.l(x, 1, x + 1.4 * sin(x * 0.02), -1.6 - H * hash(j, 502), j % 2 == 0 ? a : b, 0.9) } }

    static func laclongSky(_ i: Ink, _ L: Double) {
        i.at(0.42 * L, 0) { ridge(i, L * 0.58, 58, 1.3, [0x7FA8A8, 0xC6DCC4]); ridge(i, L * 0.58, 36, 1.9, [0x4E8A72, 0xA0C890]) }
        rocks(i, L, [(0.09, 0.5, 2), (0.31, 0.42, 3)], far: [0x7FB0B8, 0xB8D8D8], near: [0x7E9A98, 0x456A6A], leaf: [0x2F6B4A, 0x43885A, 0x7ABF7A])
        wood(i, L, [(0.64, 1, 61), (0.66, 0.84, 62), (0.76, 1.06, 63), (0.93, 0.9, 61), (0.955, 1.06, 64)], [0x2F6B3E, 0x4E9450, 0x9AC868]); homes(i, L, [(0.845, 0.8, 0)])
        let x = L / 2; i.at(x, -20, 1, 0.9) { i.glow(0, 0, 44, 0xFFF0B8, 0.85) }; for j in 0..<14 { let a = Double(j) / 14 * 2 * .pi; i.l(x + cos(a) * 21, -18 + sin(a) * 15, x + cos(a) * 33, -18 + sin(a) * 24, 0xFFF6D0, 1.2, 0.42) }
        i.at(x - 42, 0, 0.94) { Art.longQuan(i) }
    }
    static func laclongGround(_ i: Ink, _ L: Double, _ H: Double) {
        i.v(i.r(-4, -1, L + 8, H + 4), [0x2E8E9E, 0x14607A, 0x0A3850]); let R = 15.0; var p = Path(), n = 0, y = 6.0
        while y < H + R { var x = n % 2 == 0 ? 0 : R; while x < L + R { for q in [1.0, 0.68, 0.36] { p.move(to: pt(x - R * q, y)); p.addArc(center: pt(x, y), radius: R * q, startAngle: .degrees(180), endAngle: .degrees(360), clockwise: false) }; x += 2 * R }; y += R * 0.62; n += 1 }
        i.s(p, 0xBFF4E8, 0.8, 0.2); for j in 0..<Int(L / 18) { let z = 0.8 + 1.8 * hash(j, 511); i.s(oval(hash(j, 512) * L, hash(j, 513) * H, z, z), 0xE8FFFA, 0.7, 0.4) }; shade(i, L, H, 0x062838, 0.5)
    }

    static let sunDrum = 48.0
    static func trongdongSky(_ i: Ink, _ L: Double) {
        i.at(L / 2, 0, 1, 0.62) { i.glow(0, 0, 100, 0xFFC860, 0.7) }; for j in 0..<30 { let a = (Double(j) + 0.5) / 30 * .pi, R = sunDrum, e = j % 2 == 0 ? 8.0 : 12; i.l(L / 2 + cos(a) * (R + 2.6), -sin(a) * (R + 2.6), L / 2 + cos(a) * (R + e), -sin(a) * (R + e), 0xFFE3A0, 1.6, 0.4) }
        ridge(i, L, 18, 1.4, [0xC8A468, 0x8E6E3A], 0.25); homes(i, L, [(0.045, 0.72, 0), (0.105, 0.92, 1), (0.895, 0.92, 0), (0.955, 0.72, 1)])
    }
    static func trongdongStill(_ i: Ink, _ L: Double, _ H: Double) { i.clip(i.r(0, -64, L, 64)) { i.at(L / 2, 0, sunDrum / 50) { Art.drumFace(i) } } }
    static func trongdongGround(_ i: Ink, _ L: Double, _ H: Double) {
        i.v(i.r(-4, -1, L + 8, H + 4), [0xB08A46, 0x7E5E2C, 0x4A381C]); let gold: UInt32 = 0xF6D48A
        for j in 0..<Int(L / 9) { let z = 6 + 26 * hash(j, 521); i.f(oval(hash(j, 522) * L, hash(j, 523) * H, z * 1.5, z * 0.5), hash(j, 524) < 0.6 ? 0x4E8A72 : 0x2E2412, 0.1) }
        for y in [7.0, 15, H - 15, H - 7] { i.f(i.r(0, y, L, 0.8), gold, 0.6); i.f(i.r(0, y + 0.9, L, 0.7), 0x2A1E0C, 0.45) }
        var x = 0.0, comb = Path(), rings = Path(); while x < L { comb.move(to: pt(x, 1.5)); comb.addLine(to: pt(x, 6)); comb.move(to: pt(x, H - 5.6)); comb.addLine(to: pt(x, H - 1.4)); x += 3 }; i.s(comb, gold, 0.7, 0.45)
        for y in [11.4, H - 10.6] { var x = 0.0; while x < L { rings.addEllipse(in: CGRect(x: x + 0.5, y: y - 2.5, width: 5, height: 5)); rings.addEllipse(in: CGRect(x: x + 2.2, y: y - 0.8, width: 1.6, height: 1.6)); rings.move(to: pt(x + 5, y - 1.6)); rings.addLine(to: pt(x + 8.2, y + 1.6)); x += 7.4 } }; i.s(rings, gold, 0.7, 0.55)
        x = 30; while x < L { i.faint(0.3) { i.at(x, H / 2, 0.86) { Art.lac(i, 0.7, gold, 0x4A381C) } }; x += 62 }; shade(i, L, H, 0x20160A, 0.42)
    }

    static func giongSky(_ i: Ink, _ L: Double) {
        ridge(i, L, 54, 0.8, [0x9AB8A8, 0xE8DCA8]); ridge(i, L, 30, 1.6, [0x7AA06A, 0xD0D084])
        for (n, q) in [(0.03, 0.96), (0.062, 0.84), (0.205, 0.9), (0.3, 0.76)].enumerated() { i.at(hold(q.0 * L, 14, L), 0, q.1) { Art.tre(i, 54, n % 3, false) } }
        i.at(0.128 * L, 0, 0.92) { Art.farm(i) }
        for (u, d, c) in [(0.147, 1.0, UInt32(0x7A4E2C)), (0.1985, -1, 0xB4583A)] { i.at(u * L, 0, 0.84 * d, 0.84) { Art.troop(i, c, 0x3A2A22, .non, .none, step: 0.3) } }
        for u in [0.158, 0.172, 0.186] { i.at(u * L, 0, 0.86) { Art.pot(i) } }
        for (n, q) in [(0.9, 0.86), (0.935, 1.0), (0.968, 0.84)].enumerated() { i.at(q.0 * L, 0, q.1) { Art.tre(i, 54, n + 5, true) } }
        grass(i, L, 0x7A9A3A, 0xE0C85A, 5)
    }
    static func giongGround(_ i: Ink, _ L: Double, _ H: Double) {
        i.v(i.r(-4, -1, L + 8, H + 4), [0xC8B054, 0x8E8236, 0x565A22]); let b = 9.0; var y = 0.0, n = 0
        while y < H + b { var x = 0.0, m = 0; while x < L { if (m + n) % 2 == 0 { i.v(i.r(x + 0.5, y - b * 0.42, b - 1, b * 1.84), [0x7E7A30, 0xC4B45A, 0x7E7A30], across: true) } else { i.v(i.r(x - b * 0.42, y + 0.5, b * 1.84, b - 1), [0xB8A248, 0x8A7E34]) }; x += b; m += 1 }; y += b; n += 1 }
        i.f(i.r(-4, -1, L + 8, H + 4), 0x2E3A14, 0.34); shade(i, L, H, 0x1C260C, 0.62)
    }

    static let loaAt = 0.31
    static func aulacSky(_ i: Ink, _ L: Double) {
        ridge(i, L, 50, 1.1, [0x9AAE9A, 0xE6D6A8]); ridge(i, L, 26, 1.8, [0x7E9A5E, 0xCCC07E]); i.at(loaAt * L, 0) { Art.coLoa(i) }; i.l(loaAt * L + 4, -46, loaAt * L + 4, -56, 0x5A3A22, 0.9)
        homes(i, L, [(0.045, 0.86, 0), (0.1, 1, 1), (0.9, 1, 1), (0.955, 0.82, 0)]); wood(i, L, [(0.013, 0.8, 81), (0.142, 0.9, 82), (0.745, 0.9, 84), (0.86, 0.96, 81), (0.985, 0.8, 82)], [0x4E7A34, 0x729A40, 0xB4C45E])
        i.glow(0.572 * L, -12, 28, 0xFFF0B0, 0.6); i.at(0.572 * L, 1, -0.8, 0.8) { i.cast("turtle", 40, foot: 1, tone: 0xFFC83A, 0.85) }; i.at(0.5 * L - 23, 0, 0.96) { Art.troop(i, 0x8A3A24, 0xC98F68, .feather, .none, step: 0.8) }
        grass(i, L, 0x6E8E34, 0xB8B04E, 3.6)
    }
    static func aulacStill(_ i: Ink, _ L: Double, _ H: Double) { i.at(0.5 * L, 0, 1.06) { Art.no(i, true) } }
    static func aulacGround(_ i: Ink, _ L: Double, _ H: Double) {
        i.v(i.r(-4, -1, L + 8, H + 4), [0xB4794A, 0x8A5434, 0x563222]); var y = 0.0, n = 0; while y < H { let t = 5 + 5 * hash(n, 531); i.f(i.r(0, y, L, t), [0xD8A066, 0x6A3E26, 0xB4784A][n % 3], 0.24); i.f(i.r(0, y, L, 0.7), 0x3A1E10, 0.3); y += t; n += 1 }
        specks(i, L, H, 1400, [0xE8BC84, 0x3E2214, 0xC08A58], 0.4, 1.4, 0.34, flat: 0.8, 532); var x = 26.0, j = 0
        while x < L {
            i.at(x, H * (0.2 + 0.64 * hash(j, 535)), 1.1, rot: hash(j, 536) * 6) {
                if j % 3 != 2 { i.f("M0 -7 L2.6 1 L0.9 0.4 L0.9 6 L-0.9 6 L-0.9 0.4 L-2.6 1 Z", 0x7EB09A, 0.72); i.l(0, -6, 0, 5, 0xE8D08A, 0.6, 0.7) } else { i.f("M-7 -3 C-3 -5 4 -5 7 -2 L4 4 L-5 3 Z", 0xE0A878, 0.6); for q in [-1.4, 0.8] { i.l(-5, q, 5, q, 0x5A2E1A, 0.6, 0.6) } }
            }
            x += 44 + 50 * hash(j, 537); j += 1
        }
        shade(i, L, H, 0x24120A, 0.52)
    }

    static func haibatrungSky(_ i: Ink, _ L: Double) {
        ridge(i, L, 58, 1, [0x8E6A9A, 0xE8A89A]); ridge(i, L, 36, 1.7, [0x6E4E86, 0xCC8A92])
        for (u, z, n) in [(0.04, 0.9, 1), (0.075, 1.0, 2), (0.93, 1.0, 3), (0.965, 0.86, 1)] { i.at(hold(u * L, 14, L), 0, z * 0.92) { Art.tre(i, 50, n + 20, false) } }
        homes(i, L, [(0.125, 0.86, 0), (0.88, 0.86, 1)]); for j in 0..<10 { let x = L * (0.17 + 0.073 * Double(j)); i.l(x, 0, x, -47, 0x6E3A24, 1.1) }
    }
    static func haibatrungGround(_ i: Ink, _ L: Double, _ H: Double) { i.v(i.r(-4, -1, L + 8, H + 4), [0xB83E52, 0x7E2448, 0x431634]); brocade(i, L, H, 48, 15, 1.02, 0xFFD27A, 0.27); shade(i, L, H, 0x260A1E, 0.5) }

    static let knoll = 0.205
    static func bachdangSky(_ i: Ink, _ L: Double) {
        ridge(i, L, 44, 1.2, [0x5E7E92, 0xB8C4BC]); rocks(i, L, [(0.065, 0.62, 2), (0.3, 0.4, 3), (0.94, 0.7, 5)], far: [0x7F98A6, 0xAEC2C4], near: [0x7E8E8A, 0x40565A], leaf: [0x2F5B4A, 0x43785A, 0x6B9F6F])
        let x = knoll * L; i.at(x, 1) { i.v("M-32 2 C-26 -8 -14 -13 0 -14 C14 -13 26 -8 32 2 Z", [0x8AA05A, 0x4E6E4A]); for j in 0..<9 { Art.bush(i, -26 + 52 * hash(j, 2), 0.6 - 5 * hash(j, 3), 2, 30 + j) } }
        i.l(x + 7, -13, x + 7, -54, 0x6E4426, 1.3); i.at(x - 3, -13, 0.94) { Art.troop(i, 0xC2302A, 0x4A2420, .helm, .sword, step: 0.7, belt: 0xF2C94C) }
        i.at(x - 17, -8, 0.8) { Art.troop(i, 0x8A4A2A, 0x3A2A24, .khan, .spear, step: 0.6) }; i.at(x + 19, -8, -0.8, 0.8) { Art.troop(i, 0x8A4A2A, 0x3A2A24, .khan, .bow, step: 0.6) }
    }
    static func stakes(_ i: Ink, _ L: Double, _ rise: Double, _ isFront: Bool) {
        for n in 0..<26 where (n % 2 == 1) == isFront { let x = L * (0.4 + 0.5 * (Double(n) + 0.5 * hash(n, 1)) / 26); i.at(x, 28 - rise * (0.8 + 0.4 * hash(n, 4)), isFront ? 0.95 : 0.8, rot: (hash(n, 3) - 0.35) * 0.42) { Art.coc(i, n % 4) } }
    }
    static let junks: [(u: Double, z: Double, tilt: Double)] = [(0.53, 0.86, -1), (0.665, 1, 1), (0.81, 0.88, -1)]
    static func bachdangStill(_ i: Ink, _ L: Double, _ H: Double) {
        i.clip(i.r(0, -64, L, 67)) { stakes(i, L, 13, false); for (n, q) in junks.enumerated() { i.at(q.u * L, 1, -0.92 * q.z, 0.92 * q.z, rot: 0.1 * q.tilt) { Art.lau(i, n != 1) } }; stakes(i, L, 13, true) }
    }
    static func bachdangGround(_ i: Ink, _ L: Double, _ H: Double) {
        i.v(i.r(-4, -1, L + 8, H + 4), [0x4E8088, 0x24505E, 0x0E2A38]); for j in 0..<Int(L / 50) { let x = hash(j, 541) * L, b = 20 + 50 * hash(j, 542); i.v(poly([(x, 0), (x + b, 0), (x + b - 34, H), (x - 60, H)]), [0xE0FFF4, 0xE0FFF4], [0.1, 0]) }
        var x = 6.0, j = 0
        while x < L { let t = H * (0.46 + 0.36 * hash(j, 543)), z = 1.9 + 1.3 * hash(j, 544), e = x + (hash(j, 545) - 0.35) * 22, a = 0.22 + 0.3 * hash(j, 546); i.v(poly([(x - z, H), (e - z * 0.86, H - t + 11), (e, H - t), (e + z * 0.86, H - t + 11), (x + z, H)]), [0xC0A87E, 0x4A3A28], [a, a]); i.f(poly([(e - z * 0.86, H - t + 11), (e, H - t), (e + z * 0.86, H - t + 11)]), 0xDCE8EC, a * 1.1); x += 17 + 30 * hash(j, 547); j += 1 }
        shade(i, L, H, 0x08202C, 0.55, from: 0.4)
    }

    static let lotusAt = 0.735
    static func thanglongSky(_ i: Ink, _ L: Double) {
        ridge(i, L, 44, 0.9, [0xC8A8B8, 0xFFDCB8]); wood(i, L, [(0.02, 0.86, 91), (0.055, 1, 92), (0.27, 0.9, 93), (0.655, 0.9, 91), (0.86, 1, 92), (0.945, 0.92, 93), (0.985, 0.8, 91)], [0x4E8A52, 0x78B060, 0xD8D47A])
        for (u, z) in [(0.125, 0.62), (0.205, 0.46), (0.9, 0.56)] { i.at(u * L, 0, z) { Art.dienLy(i) } }; for (u, d) in [(0.415, 1.0), (0.585, -1)] { i.at(u * L, 0, 0.5 * d, 0.5) { Art.dienLy(i) } }
        i.at(0.335 * L, 0, 0.98) { Art.thapBao(i) }; i.at(0.5 * L, 0, 1.02) { Art.dienLy(i) }; let x = lotusAt * L; i.at(x, 0.6, 1.08) { Art.lienHoa(i) }
        for j in 0..<15 { let q = x + (Double(j) - 7) * 12.5 + 5 * hash(j, 1), y = -2 - 5 * hash(j, 5); if abs(q - x) < 9 { continue }; i.f(oval(q + 5, 1.2, 6, 1.6), 0x4E9A6A); if j % 3 != 2 { i.l(q, y, q + 1, 1, 0x4E9A6A, 0.9); i.at(q, y, 0.62 + 0.4 * hash(j, 2)) { Art.lotus(i, j % 2 == 0 ? 0xFF8AB0 : 0xFFC0D4) } } }
    }
    static let flyBox = CGRect(x: -212, y: -26, width: 262, height: 54), swimBox = CGRect(x: -152, y: -46, width: 184, height: 48)
    static func goldDragon(_ i: Ink, _ t: Double) {
        let y = Art.coil(200, 8, 3, t, 54); Art.dragon(i, y, 0.7, [0xFFF2B0, 0xFFC53A, 0xD8841A], [0xF0603A, 0xFFB04A], 0x8A4210, t); i.glow(37, 2 * sin(t * 2 * .pi), 11, 0xFFF6D0, 0.95); i.f(oval(37, 2 * sin(t * 2 * .pi), 2.8, 2.8), 0xFFFFFF)
    }
    static func seaDragon(_ i: Ink, _ t: Double) { i.clip(i.r(-160, -50, 200, 52)) { i.at(0, -20) { Art.dragon(i, Art.coil(128, 11, 1.7, t, 34), 0.8, [0x9AF0DC, 0x2AA6A8, 0x0E5E7E], [0xFFD25A, 0xF08A3A], 0x0A3A4E, t) } } }
    static func thanglongStill(_ i: Ink, _ L: Double, _ H: Double) { i.at(0.62 * L, -39) { goldDragon(i, 0.2) } }
    static func laclongStill(_ i: Ink, _ L: Double, _ H: Double) { i.at(0.3 * L, 0) { seaDragon(i, 0.2) } }
    static func thanglongGround(_ i: Ink, _ L: Double, _ H: Double) {
        i.v(i.r(-4, -1, L + 8, H + 4), [0x9ED0B4, 0x5E9E86, 0x33695E]); var p = Path()
        for j in 0..<Int(L * 0.37) { var q = pt(hash(j, 551) * L, hash(j, 552) * H), a = hash(j, 553) * 6.28; p.move(to: q); for m in 0..<4 { a += (hash(j * 4 + m, 554) - 0.5) * 1.5; q = q + pt(cos(a), sin(a)) * (5 + 12 * hash(j * 4 + m, 555)); p.addLine(to: q) } }
        i.s(p, 0x1E4A40, 0.6, 0.17); var x = 30.0, n = 0; let Y = H / 2
        while x < L { let d = n % 2 == 0 ? 1.0 : -1; i.s(Path { $0.move(to: pt(x - 38, Y - d * 9)); $0.addQuadCurve(to: pt(x, Y), control: pt(x - 19, Y - d * 27)); $0.addQuadCurve(to: pt(x + 38, Y + d * 9), control: pt(x + 19, Y + d * 27)) }, 0xE8FFF0, 1.3, 0.2); for a in stride(from: -1.2, through: 1.2, by: 0.4) { i.at(x, Y + d * 6, rot: a) { i.s("M0 0 C-3.6 -4 -3 -9 0 -13 C3 -9 3.6 -4 0 0 Z", 0xE8FFF0, 0.9, 0.26) } }; x += 76; n += 1 }
        shade(i, L, H, 0x143E38, 0.6)
    }

    static func champaSky(_ i: Ink, _ L: Double) {
        i.glow(0.655 * L, -36, 27, 0xFFE0A0, 0.9); i.f(oval(0.655 * L, -36, 11, 11), 0xFFF4CC); ridge(i, L, 40, 1, [0x9A88B8, 0xF6BE9A]); ridge(i, L, 17, 0.7, [0xF2B878, 0xD88A50]); let x = L / 2
        for (u, H, a) in [(0.03, 50.0, 3.0), (0.055, 42, -3), (0.93, 46, 3), (0.965, 52, -4)] { i.at(hold(u * L, 14, L), 0, 0.94) { Art.palm(i, H, a) } }
        i.at(x + 64, 0, 0.98) { Art.chamFire(i) }; i.at(x + 118, 0, 0.96) { Art.chamGate(i) }; i.at(x - 62, 0, 0.72) { Art.chamGate(i) }; i.at(x, 0) { Art.chamMain(i) }
        for (u, n) in [(0.085, 1), (0.345, 2), (0.69, 3), (0.9, 4)] { i.at(u * L, 0, 0.84) { Art.cactus(i, n) } }
    }
    static func champaGround(_ i: Ink, _ L: Double, _ H: Double) {
        i.v(i.r(-4, -1, L + 8, H + 4), [0xC4683E, 0x964428, 0x5A2618]); let t = 7.6; var y = 0.0, n = 0, j = 0
        while y < H { var x = n % 2 == 0 ? 0.0 : -11; while x < L { i.f(i.r(x + 0.6, y + 0.6, 20.8, t - 1.2), hash(j, 561) < 0.4 ? 0xF0A070 : 0x3E160C, 0.06 + 0.16 * hash(j, 562)); x += 22; j += 1 }; i.f(i.r(0, y, L, 0.8), 0x3A140A, 0.34); y += t; n += 1 }
        var x = 12.0; while x < L { for (Y, d) in [(5.4, 1.0), (H - 5.4, -1)] { i.at(x, Y, 1, d) { i.s("M-9 3 C-6 -4 -1 -4 0 2 C1 -4 6 -4 9 3 M-3 3 C-2 0 2 0 3 3", 0xFFD09A, 1, 0.4) } }; x += 18 }; shade(i, L, H, 0x2E100A, 0.55)
    }

    static let fortAt = 0.86, kingAt = 0.38
    static func quangtrungSky(_ i: Ink, _ L: Double) {
        ridge(i, L, 46, 1.1, [0x4A2A3E, 0x8E3A34]); ridge(i, L, 24, 1.8, [0x3A1E2E, 0x6E2A28]); i.at(fortAt * L, -14, 1, 0.52) { i.glow(0, 0, 96, 0xFF7A2A, 0.6) }; i.at(fortAt * L, 0) { Art.don(i) }
        wood(i, L, [(0.03, 0.9, 10), (0.075, 1.05, 11), (0.115, 0.88, 12)], [0xD85A86, 0xF58AB0, 0xFFD0E0]); for x in standards(L) { i.l(x.0, 0, x.0, x.1, 0x5E2A1A, 1.1) }; i.glow(kingAt * L, -42, 22, 0xFFD080, 0.5)
    }
    static func standards(_ L: Double) -> [(Double, Double)] { (0..<10).map { (kingAt * L - 150 + Double($0) * 26, -46 - 5 * hash($0, 2)) } }
    static func quangtrungGround(_ i: Ink, _ L: Double, _ H: Double) {
        i.v(i.r(-4, -1, L + 8, H + 4), [0x8E2A26, 0x561A28, 0x260E1E]); for j in 0..<Int(L / 26) { i.at(hash(j, 571) * L, H * (0.2 + 0.7 * hash(j, 572)), 1.3, 0.36) { i.glow(0, 0, 34 + 60 * hash(j, 573), j % 3 != 0 ? 0xFF7A3A : 0x14060F, 0.36) } }
        for j in 0..<Int(L / 10) { let x = hash(j, 574) * L, y = hash(j, 575) * H; if j % 2 == 0 { let z = 0.5 + hash(j, 576); i.f(oval(x, y, z, z), 0xFFC04A, 0.55) } else { i.at(x, y, 0.62, rot: hash(j, 577) * 6) { i.f("M0 6 C-4.6 2 -4.4 -3.4 0 -6 C4.4 -3.4 4.6 2 0 6 Z", 0xF58AB0, 0.45) } } }; shade(i, L, H, 0x14060F, 0.5)
    }

    static func courtiers(_ L: Double) -> [(x: Double, n: Int, d: Double)] {
        var r: [(x: Double, n: Int, d: Double)] = []; for n in 0..<4 { let x = 167 + 83 * Double(n); if x + 21 < L / 2 - 100 { r.append((L / 2 - x, n, 1)); r.append((L / 2 + x, n, -1)) } }; return r
    }
    static func trieunguyenSky(_ i: Ink, _ L: Double) {
        ridge(i, L, 34, 0.8, [0xB8A0B8, 0xFFD9B0]); for (n, u) in [0.02, 0.05, 0.09, 0.91, 0.95, 0.98].enumerated() { i.at(hold(u * L, 10, L), 0, [0.7, 0.92, 0.76, 0.76, 0.92, 0.7][n]) { Art.pineTall(i, [48.0, 52, 44][n % 3], n % 3 + 1) } }
        let x = L / 2; i.glow(x, -24, 34, 0xFFF0B0, 0.5); i.at(x, 0, 1.12) { Art.thaiHoa(i) }; for d in [-126.0, -112, 112, 126] { i.l(x + d, 0, x + d, -48, 0xA82A1E, 1.3) }; i.at(x, 0, 0.98) { Art.vua(i) }
        for c in courtiers(L) { i.at(c.x + c.d * 41.5, 0.6, 0.9) { Art.dinh(i) } }
    }
    static func trieunguyenGround(_ i: Ink, _ L: Double, _ H: Double) {
        i.v(i.r(-4, -1, L + 8, H + 4), [0xF6CC5A, 0xEBB440, 0xD8982C]); brocade(i, L, H, 44, 13, 0.92, 0xB4701A, 0.26); let cs: [UInt32] = [0x2E6EA0, 0xF6F0DC, 0xD8402E, 0x2E8A66, 0xF2C94C]; var x = 0.0, j = 0
        while x < L { for (q, R) in [6.4, 5, 3.6, 2.2].enumerated() { i.f(Path { $0.addArc(center: pt(x, H - 1), radius: R, startAngle: .degrees(180), endAngle: .degrees(360), clockwise: false) }, cs[(q + j) % 5], 0.8) }; x += 9.4; j += 1 }
        i.f(i.r(0, -1, L, 4.6), 0xA8241C); i.f(i.r(0, 3.6, L, 0.9), 0xFFE9A0); i.f(i.r(0, H - 1.6, L, 4), 0xA8241C)
    }
}

extension Stage {
    @discardableResult func reel(_ key: String, _ f: CGRect, _ x: Double, _ y: Double, cols: Int, frames n: Int, every sec: Double, off: Double = 0, _ paint: @escaping (Ink, Double) -> Void) -> CALayer {
        let q = scaled(f, k), cw = q.width.rounded(.up) + 2, ch = q.height.rounded(.up) + 2, rows = (n + cols - 1) / cols, k = k
        let l = sprite("reel\(key)", CGRect(x: 0, y: 0, width: cw * Double(cols) - 2, height: ch * Double(rows) - 2), x, y) { g, _ in
            for j in 0..<n { g.withCGContext { c in c.saveGState(); c.translateBy(x: Double(j % cols) * cw - 1, y: Double(j / cols) * ch - 1); c.clip(to: CGRect(x: 0, y: 0, width: cw, height: ch)); c.translateBy(x: 1 - q.minX, y: 1 - q.minY); c.scaleBy(x: k, y: k); paint(Ink(c: c), Double(j) / Double(n)); c.restoreGState() } }
        }
        let u = 1 / Double(cols), v = 1 / Double(rows); l.bounds = CGRect(x: 0, y: 0, width: cw, height: ch); l.anchorPoint = CGPoint(x: (1 - q.minX) / cw, y: (1 - q.minY) / ch); l.contentsRect = CGRect(x: 0, y: 0, width: u, height: v)
        loop(l, "contentsRect", sec, off: off, jump: true, (0..<n).map { CGRect(x: Double($0 % cols) * u, y: Double($0 / cols) * v, width: u, height: v) }); return l
    }
    func march(_ l: CALayer, _ a: Double, _ b: Double, _ sec: Double, _ off: Double) { if b < a { l.transform = CATransform3DMakeScale(-1, 1, 1) }; loop(l, "position.x", sec, off: off, [a, b]); loop(l, "opacity", sec, off: off, times: [0, 0.1, 0.9, 1], [0, 1, 1, 0]) }
    func flying(_ key: String, _ u: Double, _ dx: Double, _ y: Double, _ W: Double, _ H: Double, _ cs: [UInt32], _ hem: UInt32, _ off: Double) {
        sprite("co\(key)", scaled(CGRect(x: -1, y: -4, width: W * 1.1 + 3, height: H * 1.1 + 7), k), X(u) + dx * k, top + y * k, frames: 14, every: 1.5, off: off) { g, t in g.withCGContext { c in c.scaleBy(x: self.k, y: self.k); Art.warFlag(Ink(c: c), W, H, cs, hem, t * 2 * .pi) } }
    }
    func volley(_ n: Int, _ x0: Double, _ y0: Double, _ far: Double, _ high: Double, _ sec: Double, _ share: Double, _ color: UInt32, fire: Bool = false) {
        for j in 0..<n {
            let l = art("ten\(color)\(fire)", CGRect(x: -11, y: -7, width: 18, height: 14), x0, top - y0 * k) { i in if fire { i.glow(0, 0, 6.5, 0xFF8A2A, 0.9) }; i.l(-9, 0, 0, 0, color, 0.9); i.l(-1.6, 0, 1.4, 0, fire ? 0xFFE08A : 0xFFE9B0, 1.5); i.f(poly([(-9, 0), (-10, -1.3), (-7.4, 0), (-10, 1.3)]), 0xFFF2D8) }
            let D = far * (0.78 + 0.3 * hash(j, 4)), A = high * (0.8 + 0.4 * hash(j, 5)), late = share * 0.28 * hash(j, 3), fly = share * 0.72, drop = y0 - 2
            func at(_ t: Double) -> Double { min(1, max(0, (t - late) / fly)) }
            sampled(l, "position", sec, 80) { let v = at($0); return CGPoint(x: x0 + D * v, y: self.top - (y0 + 4 * A * v * (1 - v) - drop * v) * self.k) }
            sampled(l, "transform.rotation.z", sec, 80) { atan2(-(4 * A * (1 - 2 * at($0)) - drop) * self.k, D) }
            loop(l, "opacity", sec, times: [0, late + 0.004, late + fly, 1], jump: true, [0.0, 1.0, 0.0])
        }
    }
    func blaze(_ u: Double, _ dx: Double, _ y: Double, _ z: Double, _ n: Int) {
        let x = X(u) + dx * k; for (j, q) in [(-2.6, 0.8), (2.4, 0.72), (0, 1.1)].enumerated() { flame(x + q.0 * z * k, top + y * k, 2 * z * q.1, hash(n * 3 + j, 9)) }
        let c = k; puffs(4, x, top + (y - 10 * z) * k, 3.4, 0x3A2A2E, 2 * z * k, 6 * z * k, 0.42, 1.1) { CGPoint(x: 9 * $0 * z * c, y: -20 * $0 * z * c) }
    }

    func laclong() {
        haze(4, 8, 34, 0.4); inBody { into.bounds.origin.y = top; ripples(70, 0xD8FFFA, 0.2, 3) }
        for r in 0..<2 { let n = Int(0.42 * w / (26 * k)); for j in 0..<n {
            let x = radius + (Double(j) + 0.5 * Double(r) + 0.4) * 26 * k, l = art("song\(r)", CGRect(x: -20, y: -7, width: 40, height: 9), x, top + 0.8 * k) { i in i.f("M-19 1 C-10 1 -6 -5 1 -5.4 C8 -5.4 8 1 19 1 Z", [0x2E8E9E, 0x4AB4B8][r], 0.96); i.s("M-15 0.2 C-9 -0.6 -5 -5 1 -5.4 C5 -5.4 7 -3 10 -1.4", 0xE8FFFA, 0.8, 0.75) }
            sampled(l, "transform.scale.y", 4.6 - Double(r), off: 1 - Double(j) * 0.17, 14) { 0.25 + 0.75 * pow(0.5 + 0.5 * sin($0 * 2 * .pi), 1.6) }
        } }
        let s = reel("bien", Mural.swimBox, 0, top, cols: 6, frames: 36, every: 3.9) { Mural.seaDragon($0, $1) }; walk(s, X(small ? 0.2 : 0.17), X(small ? 0.24 : 0.36), 34, 0.2)
        guard !small else { return }
        for j in 0..<14 {
            let isSea = j % 2 == 0, z = (0.78 + 0.12 * hash(j, 3)) * k, d = isSea ? -1.0 : 1, a = X(0.5) + d * 62 * k, b = isSea ? X(0.37) : X(0.94)
            let l = sprite("con\(j % 12)", scaled(Art.kidFrame.insetBy(dx: 0, dy: -2), z), a, top, frames: 10, every: 0.8, off: hash(j, 2)) { g, t in g.withCGContext { c in c.scaleBy(x: z, y: z); let i = Ink(c: c), q = sin(t * 2 * .pi); i.at(0, -1.6 * abs(q)) { Art.kid(i, j % 12, 1.3 * q) } } }; march(l, a, b, isSea ? 20 : 44, Double(j) / 14 + 0.04 * hash(j, 1))
        }
    }
    func trongdong() {
        let l = group(CGRect(x: 0, y: 0, width: w, height: top)) {
            let R = Mural.sunDrum, f = art("mat", Art.faceFrame, X(0.5), top, R / 50) { Art.drumFace($0) }; loop(f, "transform.rotation.z", 140, [0, 2 * Double.pi])
            for n in 0..<2 { let r = sprite("vong", scaled(CGRect(x: -R - 2, y: -R - 2, width: R * 2 + 4, height: R * 2 + 4), k), X(0.5), top) { g, _ in g.stroke(oval(0, 0, R * self.k, R * self.k), with: .color(Color(hex: 0xFFE9B0)), lineWidth: 1.6 * self.k) }, o = 1 - 0.2 * Double(n); loop(r, "transform.scale.x", 2.4, off: o, [1, 2.1]); loop(r, "transform.scale.y", 2.4, off: o, [1, 1.24]); loop(r, "opacity", 2.4, off: o, times: [0, 0.7, 1], [0.55, 0, 0]) }
        }
        l.masksToBounds = true; if !small { for (n, u) in [0.17, 0.83].enumerated() { pulse(X(u), top - 20 * k, 13, 0xFFE9A8, 0, 0.6, 0.6, Double(n) * 0.5) } }
    }
    func giong() { haze(4, 6, 26, 0.36); if !small { for (n, u) in [0.158, 0.172, 0.186].enumerated() { smoke(u, -11, 16, 0xFFFFFF, 0.45, 3, 3.4 + 0.3 * Double(n), r0: 1, r1: 3.6) } }; pulse(X(0.935), top - 26 * k, 34, 0xFFE68A, 0.05, 0.3, 4.2) }
    func aulac() {
        haze(4, 6, 24, 0.36); let nx = X(0.5), box = CGRect(x: -24, y: -32, width: 50, height: 34)
        if !small { sprite("pennonAu", scaled(CGRect(x: -1, y: -3, width: 16, height: 13), k), X(Mural.loaAt) + 4 * k, top - 56 * k, frames: 14, every: 1.4) { g, u in g.withCGContext { c in c.scaleBy(x: self.k, y: self.k); Art.banner(Ink(c: c), 0xD8322A, u * 2 * .pi) } } }
        for isFull in [false, true] {
            let l = art(isFull ? "noL" : "noE", box, nx, top, 1.06) { Art.no($0, isFull) }; loop(l, "position.x", 5, times: [0, 0.02, 0.07, 1], [nx, nx - 2.4 * k, nx, nx]); loop(l, "opacity", 5, times: [0, 0.03, 0.55, 1], jump: true, isFull ? [1.0, 0.0, 1.0] : [0.0, 1.0, 0.0])
        }
        guard !small else { return }
        volley(14, nx + 20 * k, 21, w * 0.2 - 20 * k, 17, 5, 0.42, 0x8A5E2E); pulse(X(0.572), top - 12 * k, 26, 0xFFF0B0, 0.1, 0.5, 3.8)
        let n = 5, f = Art.squadFrame(n, 14), z = 0.86 * k, l = sprite("trieu", scaled(f, z), 0, top, frames: 10, every: 0.6) { g, t in g.withCGContext { c in c.scaleBy(x: z, y: z); let i = Ink(c: c); Art.squad(i, n, 14, t) { j, q in Art.troop(i, 0x3E4A6E, 0x23283E, .helm, [.spear, .shield, .none, .sword][j % 4], step: 1.4 * q, belt: 0x8E9AB0) } } }; march(l, X(0.655), X(0.73), 10, 0.1)
        pulse(X(0.79), top - 21 * k, 12, 0xFFE9A8, 0, 0.5, 0.7)
    }
    func haibatrung() {
        haze(4, 6, 30, 0.36); if !small { for j in 0..<10 { flying("hb\(j % 2)", 0.17 + 0.073 * Double(j), 0, -46, 12, 7.4, j % 2 == 0 ? [0xFFD24A, 0xE8A92E, 0xFFE07A] : [0xF0483A, 0xC8282A, 0xFF6A54], j % 2 == 0 ? 0xC8282A : 0xFFD05A, hash(j, 5)) }; for (n, u) in [0.215, 0.79].enumerated() { pulse(X(u), top - 15 * k, 16, 0xFFE9A8, 0, 0.4, 0.9, Double(n) * 0.5) } }
        drift("hoaHB", 74, [0xFFC93A, 0xF2704A, 0xFFE9B0], 0.38, "M0 6 C-4 2 -4 -3 0 -6 C4 -3 4 2 0 6 Z")
    }
    func bachdang() {
        haze(5, 4, 30, 0.4); inBody { ripples(80, 0xE0F2EC, 0.24, 3); ripples(36, 0x0A2230, 0.4, 2) }; let sec = 40.0, L = units, k = k
        func low(_ t: Double) -> Double { 0.5 - 0.5 * cos(t * 2 * .pi) }
        let field = CGRect(x: 0, y: -40, width: L, height: 100)
        let tide = group(CGRect(x: 0, y: 0, width: w, height: top + 3 * k)) {
            @MainActor func pales(_ isFront: Bool) { let l = sprite("coc\(isFront)", scaled(field, k), 0, top) { g, _ in g.withCGContext { c in c.scaleBy(x: k, y: k); Mural.stakes(Ink(c: c), L, 0, isFront) } }; sampled(l, "position.y", sec, off: 0.35, 40) { self.top - (1.5 + 17 * low($0)) * k } }
            pales(false)
            for (n, q) in Mural.junks.enumerated() where !small || n == 1 {
                let l = art("lau\(n != 1)", Art.lauFrame, X(q.u), top + 1.4 * k, 0.92 * q.z) { i in i.at(0, 0, -1, 1) { Art.lau(i, n != 1) } }; sampled(l, "transform.rotation.z", sec, off: 0.35, 60) { q.tilt * 0.17 * low($0) + 0.016 * (1 - low($0)) * sin($0 * 18 * .pi + Double(n)) }
                let f = group(CGRect(x: 0, y: 0, width: w, height: bot)) { if n != 1 { blaze(q.u, 12, -21 * q.z, 0.9, n) }; blaze(q.u, -16 * q.tilt, -13 * q.z, 0.66, n + 5) }; loop(f, "opacity", sec, off: 0.35, times: [0, 0.22, 0.36, 0.7, 0.82, 1], [0, 0, 1, 1, 0, 0])
            }
            pales(true)
        }
        tide.masksToBounds = true; guard !small else { return }
        flying("ngo", Mural.knoll, 7, -53, 22, 13, [0xE83A2E, 0xB81E1C, 0xF0503A], 0xF2C94C, 0); volley(11, X(0.34), 12, 0.27 * w, 24, 4.6, 0.6, 0x5E3E24, fire: true)
    }
    func thanglong() {
        inBody { ripples(60, 0xF4FFF0, 0.2, 3) }; mirror("lien", Art.motCot, X(Mural.lotusAt), 1.08, 0.3, Art.lienHoa); haze(5, 6, 36, 0.42, 6)
        let l = reel("vang", Mural.flyBox, 0, top - 39 * k, cols: 6, frames: 48, every: 4.2) { Mural.goldDragon($0, $1) }; walk(l, X(small ? 0.7 : 0.3), X(small ? 0.76 : 0.88), 56, 0.35); sampled(l, "position.y", 12.6, 16) { self.top - (39 + 1.5 * sin($0 * 2 * .pi)) * self.k }
    }
    func champa() {
        haze(4, 4, 22, 0.34); pulse(X(0.5), top - 9 * k, 13, 0xFFB04A, 0.2, 0.6, 1.9); pulse(X(0.655), top - 36 * k, 27, 0xFFE0A0, 0, 0.35, 6); if !small { let u = 0.5 + 64 / units; smoke(u, -34, 20, 0xFFFFFF, 0.36, 4, 7, r0: 1.4, r1: 5) }
        for j in 0..<14 { let l = art("cat", CGRect(x: -2, y: -1, width: 4, height: 2), 0, top - (1 + 13 * hash(j, 2)) * k) { $0.f(oval(0, 0, 0.8, 0.5), 0xFFE9C0, 0.8) }; glide(l, 12 + 9 * hash(j, 1), hash(j), 6) }
    }
    func quangtrung() {
        haze(4, 6, 30, 0.2); for (n, q) in [(-34.0, -36.0, 1.0), (-14, -13, 0.8), (12, -22, 0.9), (33, -36, 1.05)].enumerated() where !small || n < 2 { blaze(Mural.fortAt, q.0, q.1, q.2, n) }
        if !small { for (j, q) in Mural.standards(units).enumerated() { flying("dao", q.0 / units, 0, q.1, 15, 10, [0xF03A2E, 0xC0201C, 0xFF5A44], 0xFFC83A, hash(j, 7)) }; let x = X(Mural.kingAt) + 160 * k; volley(12, x, 20, max(60 * k, X(Mural.fortAt) - x - 30 * k), 20, 4.2, 0.55, 0xD8A878, fire: true) }
        embers(small ? 8 : 18, 0.55, 0.98, top - 4 * k, 6 * k, [0xFFC04A, 0xFF7A2A], 1.1); drift("hoaQT", 92, [0xF58AB0, 0xFFC0D4, 0xF06A9A], 0.42, "M0 6 C-4.6 2 -4.4 -3.4 0 -6 C4.4 -3.4 4.6 2 0 6 Z")
    }
    func trieunguyen() {
        haze(4, 10, 34, 0.4); pulse(X(0.5), top - 24 * k, 34, 0xFFF0B0, 0, 0.35, 4.8)
        for d in [-1.0, 1] { flying("tnA", 0.5, d * 112, -48, d > 0 ? 9 : 17, 11, [0xFFD24A, 0xE8A01E, 0xFFE07A], 0xD8322A, 0.2 * d + 0.3); flying("tnB", 0.5, d * 126, -48, d < 0 ? 9 : 17, 11, [0xE8483A, 0xB3261E, 0xF0604A], 0xFFD96A, 0.2 * d + 0.6) }
        let cs: [(UInt32, UInt32)] = [(0x8E3AA0, 0x5A2270), (0x2E6EB0, 0x1C4478), (0x2E8A66, 0x1C5844), (0xC8402E, 0x86241C)], z = 0.96 * k, n = 8, frame = CGRect(x: -40, y: -35, width: 82, height: 38)
        for c in Mural.courtiers(units) where !small {
            let l = sprite("quan\(c.n)", scaled(frame, z), X(c.x / units), top, frames: n) { g, t in g.withCGContext { m in m.scaleBy(x: z, y: z); let i = Ink(c: m); for j in 0..<3 { i.at(Double(j - 1) * 22, 0) { Art.quan(i, cs[c.n].0, cs[c.n].1, t * 8 / 7) } } } }
            if c.d < 0 { l.transform = CATransform3DMakeScale(-1, 1, 1) }
            let seq = [0, 1, 2, 3, 4, 5, 6, 7, 7, 7, 6, 5, 4, 3, 2, 1, 0], times = seq.indices.map { Double($0) * 0.018 } + [1.0]; loop(l, "contentsRect", 9, off: 1 - 0.036 * Double(c.n), times: times, jump: true, seq.map { CGRect(x: Double($0) / Double(n), y: 0, width: 1 / Double(n), height: 1) })
            smoke(c.x / units + c.d * 41.5 / units, -14, 26, 0xFFFFFF, 0.4, 4, 8, r0: 1.2, r1: 4.6)
        }
    }
}
