import SwiftUI

enum Dragon {
    static let spine: [(P, Double)] = {
        var o: [(P, Double)] = []
        func arch(_ a: Double, _ b: Double, _ h: Double, _ r: Double) { let n = Int((b - a) / 7); for j in 0...n { let u = Double(j) / Double(n); o.append((pt(a + (b - a) * u, 3 - (h + 3) * 4 * u * (1 - u)), r)) } }
        func dip(_ a: Double, _ b: Double, _ d: Double, _ r: Double) { let n = max(2, Int((b - a) / 9)); for j in 1..<n { let u = Double(j) / Double(n); o.append((pt(a + (b - a) * u, 3 + d * sin(u * .pi)), r)) } }
        for q in [(118.0, -25.0), (130, -25.5), (142, -21), (152, -13), (162, -5)] { o.append((pt(q.0, q.1), 4.6)) }
        dip(166, 235, 7, 4.6); arch(235, 437, 33, 4.6); dip(437, 529, 8, 4.8); arch(529, 760, 48, 5); dip(760, 815, 6, 4.2); arch(815, 918, 20, 3.7); dip(918, 944, 3, 3)
        for q in [(950.0, 0.0, 2.7), (960, -6, 2.3), (970, -11, 1.7), (980, -13.6, 1.1), (990, -14, 0.5)] { o.append((pt(q.0, q.1), q.2)) }
        return o
    }()
    static func normal(_ i: Int) -> P { let t = spine[min(spine.count - 1, i + 1)].0 - spine[max(0, i - 1)].0, m = max(0.01, len(t)); return pt(t.y / m, -t.x / m) }
    static let tubes: [Path] = [-0.84, -0.42, 0, 0.42, 0.84].map { o in smooth(spine.indices.map { spine[$0].0 + normal($0) * (spine[$0].1 * o) }, closed: false) }
    static let body = ribbon(spine.map { ($0.0, $0.1 + 0.7) }, cap: 0.2)
    static let ribs = Path { p in for i in spine.indices { let q = spine[i], n = normal(i); p.move(to: q.0 + n * q.1); p.addLine(to: q.0 - n * q.1) } }
    static let fins = Path { p in for i in 0..<spine.count - 1 { let q = spine[i], e = spine[i + 1], n = normal(i), h = q.1 * 0.95; p.move(to: q.0 + n * q.1); p.addQuadCurve(to: q.0 + n * (q.1 + h) + (e.0 - q.0) * 0.95, control: q.0 + n * (q.1 + h * 0.9)); p.addQuadCurve(to: e.0 + n * e.1, control: e.0 + n * (e.1 + h * 0.3)); p.closeSubpath() } }
    static let cables = Path { p in for q in spine where q.0.y < -7 && q.0.x > 235 && q.0.x < 918 { p.move(to: q.0); p.addLine(to: pt(q.0.x, 0)) } }
}

extension Mural {
    static let bridgeZ = 0.92
    static func bridgeX(_ L: Double) -> Double { (L - 1000 * bridgeZ) / 2 }
    static let steel: [UInt32] = [0xBD9235, 0xDBA93D, 0xF5BD45, 0xFFC547, 0xFFC547]

    static func serpent(_ i: Ink, _ cs: [UInt32], _ dark: UInt32) {
        i.s(Dragon.tubes[2], cs[2], 20, 0.18); i.f(Dragon.fins, cs[3]); i.s(Dragon.fins, dark, 0.45, 0.75); i.f(Dragon.body, dark)
        for (n, p) in Dragon.tubes.enumerated() { i.s(p, cs[n], 1.75) }
        i.s(Dragon.ribs, dark, 0.7, 0.55); i.s(Dragon.tubes[4], 0xFFFFFF, 0.5, 0.6); i.s(Dragon.tubes[3], 0xFFFFFF, 0.5, 0.3)
    }
    static func caurongSky(_ i: Ink, _ L: Double) {
        i.put(L * 0.13, 1, 1.05, Art.sontra); i.faint(0.8) { i.put(L * 0.46, 1, 0.72) { Art.city($0, 5) } }; i.put(L * 0.85, 1, 1) { Art.city($0, 2) }
        let z = bridgeZ, x0 = bridgeX(L), dy = -11.0
        for x in [205.0, 483, 788] {
            let X = x0 + x * z
            i.put(X, dy, z) { $0.v(poly([(-22, 4), (-14, 4), (0, 15), (14, 4), (22, 4), (6, 19), (-6, 19)]), pick([0x8C98D8, 0x3A3F7A], [0xD8DEE4, 0x8E98A4])) }
            i.glow(X, dy + 9 * z, 26 * z, 0x5A7BFF, Tone.air == nil ? 0.55 : 0.5 * Tone.dark)
        }
        var x = 14.0; while x < L - 14 { let u = (x - x0) / z; if u < 60 || u > 990 { i.f(i.r(x, dy + 3 * z, 3 * z, 12 * z), pick(0x5A64A8, 0xA9B2BC)) }; x += 46 * z }
        i.put(x0, dy, z) { i in i.s(Dragon.cables, 0xE9EEFF, 0.55, 0.5); Tone.light { serpent(i, steel, 0x5A2A08) } }
        i.v(i.r(6, dy, L - 12, 5 * z, 1.4 * z), pick([0x7C86C8, 0x2A2C5E], [0xD2D9E0, 0x838E9A])); i.f(i.r(6, dy + 3.6 * z, L - 12, 1.1 * z), 0x6FA0FF, 0.85)
        var n = 0; x = 10; while x < L - 10 {
            i.l(x, dy, x, dy - 2.2, 0xB9C4FF, 0.55, 0.7)
            if n % 7 == 3 { i.l(x, dy, x, dy - 8.4, 0xB9C4FF, 0.55, 0.8); Tone.light { i.f(oval(x, dy - 8.6, 1.1, 0.9), 0xFFF2C4); if Tone.air == nil || Tone.dark > 0.4 { i.glow(x, dy - 8.6, 6, 0xFFE3A0, 0.5) } } }
            x += 4.6; n += 1
        }
        i.l(8, dy - 2.2, L - 8, dy - 2.2, 0xB9C4FF, 0.55, 0.7)
        let hx = x0 + 110 * z; i.glow(hx, dy - 28 * z, 40, 0xFFB03A, Tone.air == nil ? 0.32 : 0.3 * Tone.dark); Tone.light { i.put(hx, dy - 28 * z, 0.62 * z, Art.dragonHead) }
    }
    static func caurongGround(_ i: Ink, _ L: Double, _ H: Double) {
        water(i, L, H, pick([0x2B2560, 0x17153C, 0x0B0B22], [0x86B8CC, 0x4A86A4, 0x2A5A78]), [0xFFC24B, 0xFFB84A, 0x6BA8FF, 0xFF5FA2, 0xFFC24B, 0x6BE4F0], 23)
        let x0 = bridgeX(L), a = Tone.air == nil ? 0.42 : 0.12 + 0.32 * Tone.dark
        Tone.light { for q in Dragon.spine where q.0.y < 0 { i.v(i.r(x0 + q.0.x * bridgeZ - 1.6, 0, 3.4, -q.0.y * 0.9 + 6), [0xFFC24B, 0xFFC24B], [a, 0]) } }
    }
    static let miniFrame = CGRect(x: -9, y: -6, width: 18, height: 7)
    static func mini(_ i: Ink, _ c: UInt32) {
        i.f("M-5.4 -0.6 L-5.4 -2.8 L-3.6 -3.2 L-2.2 -5 L2 -5 L3.6 -3 L5.4 -2.4 L5.4 -0.6 Z", c); i.f("M-2.6 -3.2 L-1.8 -4.5 L1.7 -4.5 L2.8 -3.2 Z", 0x1B2440)
        for q in [-3.2, 3.2] { i.f(oval(q, -0.6, 1.1, 1.1), 0x0C0E1C) }
        if Tone.air == nil || Tone.dark > 0.4 { Tone.light { i.glow(6.4, -2, 4, 0xFFF3C0, 0.9); i.glow(-5.6, -2.2, 2.6, 0xFF3A3A, 0.9) } }
    }

    static let breathFrame = CGRect(x: -112, y: -44, width: 126, height: 92)
    static func fire(_ i: Ink, _ t: Double) {
        i.plus {
            i.at(-44, 0, 1, 0.5) { i.glow(0, 0, 62, 0xFF6A1A, 0.34) }
            for m in 0..<64 {
                let u = (t + hash(m, 11)).truncatingRemainder(dividingBy: 1), s = (1 - exp(-2.4 * u)) / 0.909, R = 78 + 22 * hash(m, 1), side = (hash(m, 2) - 0.5) * 24
                let x = -R * s, y = side * pow(s, 1.3) - 15 * pow(u, 2.1), r = (2.6 + 11 * pow(u, 0.75)) * (0.72 + 0.5 * hash(m, 3)), a = min(1, u * 14) * pow(1 - u, 0.65)
                i.glow(x, y, r * 1.35, u < 0.22 ? 0xFFE9A0 : u < 0.5 ? 0xFF9A2C : 0xE8481A, a * (u < 0.5 ? 0.62 : 0.5))
                if u < 0.4 { i.glow(x, y, r * 0.7, 0xFFFBE0, a * 0.55) }
            }
        }
        for m in 0..<14 { let u = (t + hash(m, 21)).truncatingRemainder(dividingBy: 1), s = 1 - exp(-2.2 * u); i.f(oval(-(26 + 82 * hash(m, 7)) * s, (hash(m, 8) - 0.5) * 34 * s - 22 * u * u, 0.9 * (1 - 0.6 * u), 0.9 * (1 - 0.6 * u)), u < 0.4 ? 0xFFE79A : 0xFF8A34, 1 - u) }
    }
    static func jet(_ i: Ink, _ t: Double) {
        let fall = 41.0
        func way(_ u: Double, _ m: Int) -> P { let s = (1 - exp(-1.2 * u)) / 0.699, R = 70 + 30 * hash(m, 1), a = 50 + 24 * (hash(m, 2) - 0.5); return pt(-R * s, -a * u + (fall + a) * u * u) }
        for m in 0..<26 { let u = (t + hash(m, 31)).truncatingRemainder(dividingBy: 1), p = way(u, m); i.glow(p.x, p.y - 2 * u, 3 + 10 * pow(u, 0.85), 0xE4F4FF, 0.42 * min(1, u * 12) * pow(1 - u, 0.5)) }
        for m in 0..<110 {
            let u = (t + hash(m, 41)).truncatingRemainder(dividingBy: 1), p = way(u, m), q = way(max(0, u - 0.05), m)
            if hash(m, 6) < 0.3, u > 0.25 { i.f(oval(p.x + (hash(m, 8) - 0.5) * 7 * u, p.y, 0.6, 0.8), 0xF0FAFF, 0.85) } else { i.s(Path { $0.move(to: q); $0.addLine(to: p) }, u < 0.45 ? 0xF4FBFF : 0xCFE9FF, u < 0.45 ? 1.2 : 0.8, 0.7) }
        }
        for m in 0..<22 { let u = (t * 2 + hash(m, 51)).truncatingRemainder(dividingBy: 1), x = -(46 + 54 * hash(m, 52)); i.f(oval(x + (hash(m, 53) - 0.5) * 12 * u, fall - 18 * u * (1 - u) * (0.5 + hash(m, 54)), 0.7, 0.7), 0xF0FAFF, 0.8 * (1 - u)) }
    }
}

extension Stage {
    func caurong() {
        let z = Mural.bridgeZ, x0 = Mural.bridgeX(units), frame = CGRect(x: 100, y: -62, width: 900, height: 82), y = top - 11 * k
        let tints: [([UInt32], UInt32, Double)] = [([0x9A3F7A, 0xD85AA0, 0xF77ABF, 0xFF8ACB, 0xFF8ACB], 0x4A0E34, 0.0), ([0x2F8A9E, 0x3FB4C8, 0x5AD8E8, 0x6BE4F0, 0x6BE4F0], 0x0A3A4A, 0.5)]
        if Tone.air == nil || Tone.dark > 0.3 {
            for (n, tint) in tints.enumerated() {
                let l = Tone.light { art("dragonled\(n)", frame, spot(x0), y, z) { Mural.serpent($0, tint.0, tint.1) } }
                loop(l, "opacity", 64, off: tint.2, times: [0, 0.3, 0.4, 0.55, 0.65, 1], [0, 0, 1, 1, 0, 0])
            }
        }
        let mx = spot(x0 + 88 * z), my = top - (11 + 26.5 * z) * k
        for (n, f) in [Mural.fire, Mural.jet].enumerated() {
            let l = Tone.light { sprite("breath\(n)", scaled(Mural.breathFrame, z * k), mx, my, frames: 20, every: n == 0 ? 0.85 : 1) { g, u in g.withCGContext { c in c.scaleBy(x: z * self.k, y: z * self.k); f(Ink(c: c), u) } } }
            loop(l, "opacity", 48, off: 0.92 + 0.5 * Double(n), times: [0, 0.08, 0.1, 0.24, 0.27, 1], [0, 0, 1, 1, 0, 0])
        }
        ripples(50, 0xB9C4FF, 0.14, 3)
    }
}
