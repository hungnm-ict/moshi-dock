import SwiftUI

extension Mural {
    static func saigonSky(_ i: Ink, _ L: Double) {
        let win = pick(0xFFE3A0 as UInt32, 0xE4EDF2)
        i.faint(0.78) { strip(L, max(4, Int(L / 215))) { j, x, z in i.put(hold(x, 148 * z, L), 1, z, flip: j % 2 == 1) { Art.skyline($0, 11 + j % 3 * 7, pick([0xB87A8E, 0x8E6A92, 0x6A5686], [0xC3D3DF, 0xA7BCCC, 0x92AABC]), win, 30) } } }
        strip(L, max(4, Int(L / 190))) { j, x, z in i.put(hold(x + 60, 92 * z, L), 1, 0.62 * z, flip: j % 2 == 0) { Art.skyline($0, 41 + j % 2 * 5, pick([0x7E5A84, 0x54427A, 0x3E3468], [0xE3DDD2, 0xBFC3C4, 0x94A2AA]), win, 26) } }
        for (H, u, lean) in [(34.0, 0.065, 3.0), (26, 0.235, -2), (32, 0.425, -3), (28, 0.59, 3), (34, 0.86, -3), (27, 0.875, 2), (30, 0.94, 3)] { i.put(L * u, -1.4, 0.86) { Art.palm($0, H, lean) } }
        i.put(L * 0.5, -1.4, 0.97, Art.landmark); i.put(L * 0.335, -1.4, 1, Art.bitexco); i.put(L * 0.145, -1.4, 0.96, Art.notreDame); i.put(L * 0.72, -1.4, 1, Art.benThanh)
        quay(i, L, 0, 1, 0xF0DCC4, 0x8A6E84)
    }
    static func saigonGround(_ i: Ink, _ L: Double, _ H: Double) {
        water(i, L, H, pick([0xE08A78, 0x8E4F7A, 0x3E2B5C], [0x9CC2BE, 0x5F969E, 0x2F6474]), [0xFFC24B, 0xFF8A5A, 0xFFE3A0, 0xF46A8A], 31); quay(i, L, 0, 1, 0xF0DCC4, 0x8A6E84)
    }
    static let choppers = CGRect(x: -20, y: -9, width: 34, height: 16)
    static func chopper(_ i: Ink, _ t: Double) {
        i.f("M8 0 C8 -4 2 -5 -3 -4.4 L-14 -3 L-15 -5.4 L-16.4 -5 L-15.4 -1.6 L-4 0.6 C-2 3 6 3 8 0 Z", 0x4A3E6E); i.f("M7.4 -0.6 C7 -3 4.4 -3.8 2 -3.8 L2.4 -0.4 Z", 0xFFE3B0)
        let r = 11 * abs(cos(t * .pi)) + 2; i.l(0, -4, 0, -6.4, 0x4A3E6E, 0.7); i.l(-r, -6.4, r, -6.4, 0x4A3E6E, 0.7); i.l(-4, 4, 6, 4, 0x4A3E6E, 0.7)
    }
    static let metroSet = CGRect(x: -252, y: -20, width: 258, height: 22)
    static func metroRun(_ i: Ink) { for n in 0..<4 { i.at(-62 * Double(n + 1), 0) { Art.metro(i, head: n == 0) } }; i.glow(3, -5, 12, 0xFFF3C8, 0.7) }

    static let ledFrame = CGRect(x: -4, y: -24, width: 380, height: 28)
    static func hueSpans(_ L: Double) -> (x: Double, step: Double, n: Int) { let step = Art.spanW * 0.86; return (L * 0.215, step, max(3, min(6, Int(L * 0.36 / step)))) }
    static func arches(_ i: Ink, _ n: Int, _ c: UInt32) {
        for j in 0..<n {
            let x0 = Double(j) * Art.spanW
            var p = Path(); p.move(to: pt(x0, -2)); for q in 1..<10 { let x = Double(q) * Art.spanW / 10; p.addLine(to: pt(x0 + x, Art.tyTop(x))) }; p.addLine(to: pt(x0 + Art.spanW, -2))
            i.s(p, c, 5, 0.3); i.s(p, c, 1.1)
        }
    }
    static func hueSky(_ i: Ink, _ L: Double) {
        ridge(i, L, 46, 0.9, pick([0x8E78B8, 0xE0A6B4], [0x86A9BC, 0xC6DCD4])); ridge(i, L, 24, 1.6, pick([0x6A5AA0, 0xB884AC], [0x5C8F7E, 0xA4C89A]))
        for (u, H, s) in [(0.045, 40.0, 1), (0.062, 32, 2), (0.142, 36, 3)] { i.put(L * u, -1.4, 0.9) { Art.pineTall($0, H, s) } }
        i.put(L * 0.098, -1.4, 0.98, Art.thienMu)
        for (n, u) in [0.655, 0.848, 0.9, 0.945].enumerated() { i.put(L * u, -1.4, [0.9, 1, 0.8, 0.95][n]) { Art.tree($0, 0, 32, 21 + n % 3, [0x5A7A3A, 0xD8402F, 0xFF7A4A]) } }
        i.put(L * 0.75, -1.4, 1, Art.ngoMon)
        let b = hueSpans(L); for j in 0..<b.n { i.put(b.x + Double(j) * b.step, -3.4, 0.86, Art.truongTien) }
        if Tone.air == nil || Tone.dark > 0.3 { Tone.light { i.put(b.x, -3.4, 0.86) { arches($0, b.n, 0xE58AF0) } } }
        quay(i, L, 0.6, 1, 0xE6CDC4, 0x7E6488); quay(i, L, 0, 0.165, 0xE6CDC4, 0x7E6488)
    }
    static func hueGround(_ i: Ink, _ L: Double, _ H: Double) {
        water(i, L, H, pick([0xC88AB0, 0x7450A0, 0x33265E], [0x93BFC0, 0x4F8C98, 0x2A5C6C]), [0xFFD9E4, 0xE58AF0, 0xFFC66B, 0x9AC4FF], 37)
        quay(i, L, 0.6, 1, 0xE6CDC4, 0x7E6488); quay(i, L, 0, 0.165, 0xE6CDC4, 0x7E6488)
    }

    static func hydrangeas(_ i: Ink, _ L: Double) { for n in 0..<Int((L - 24) / 78) { let x = 12 + (Double(n) + 0.5) * (L - 24) / Double(Int((L - 24) / 78)); i.at(x, 1) { for j in 0..<15 { Art.hydrangea(i, -34 + 68 * hash(j, n % 5), 3.4 + 3.4 * hash(j, n % 5 + 9), 2.5 + 1.4 * hash(j, n % 5 + 4), j + n % 5 * 20) } } } }
    static func dalatSky(_ i: Ink, _ L: Double) {
        ridge(i, L, 58, 0.75, [0x8FB4D0, 0xD8E6EA]); ridge(i, L, 38, 1.35, [0x5E93A0, 0xB4D2CC])
        i.faint(0.62) { strip(L, max(6, Int(L / 150))) { j, x, z in for q in 0..<4 { i.put(x + (hash(q, j) - 0.5) * 120, 0, 0.62 * z) { Art.pineTall($0, Double(30 + q * 4), q % 4 + 1) } } } }
        ridge(i, L, 20, 2.1, [0x3E7868, 0x8AB89E])
        for (u, H, s) in [(0.035, 38.0, 1), (0.055, 48, 2), (0.075, 34, 3), (0.255, 46, 4), (0.275, 36, 1), (0.292, 50, 3), (0.435, 42, 2), (0.45, 32, 4), (0.655, 48, 3), (0.672, 38, 2), (0.69, 52, 1), (0.89, 44, 4), (0.91, 52, 2), (0.932, 36, 3), (0.955, 46, 1)] { i.put(L * u, -0.5, 1) { Art.pineTall($0, H, s) } }
        i.put(L * 0.155, -0.5, 0.98, Art.rooster); i.put(L * 0.55, -0.5, 1.04, Art.gaDaLat)
        for (u, n) in [(0.36, 0), (0.775, 1), (0.835, 0)] { i.put(L * u, -0.5, 0.96, flip: u > 0.8) { Art.villa($0, n) } }
        hydrangeas(i, L)
    }
    static func dalatGround(_ i: Ink, _ L: Double, _ H: Double) {
        i.v(i.r(-4, -1, L + 8, H + 4), [0x6FA88A, 0x3F7A66]); wavy(i, L, H, H * 0.3, 3, 0.011, [0x5E9A7C, 0x2F6A58], 0xC4E8CC); wavy(i, L, H, H * 0.55, 3, 0.017, [0x3E7E68, 0x1F4E46], 0x9AD0B4)
        for (n, y) in [0.42, 0.68, 0.86].enumerated() {
            let cs: [UInt32] = [[0xB49AF0, 0xDCD0FF], [0xF08AB8, 0xFFD0E4], [0x7EA4F0, 0xD0E4FF]][n]
            for j in 0..<Int(L / 3.4) { let x = Double(j) * 3.4, z = (1 + 1.3 * hash(j, n)) * (0.8 + 0.25 * Double(n)); i.f(oval(x, H * y + 3 * sin(x * 0.014 + Double(n)) + (hash(j, n + 5) - 0.5) * 5, z, z * 0.85), cs[hash(j, n + 9) < 0.6 ? 0 : 1], 0.8) }
        }
        i.v(i.r(-4, H * 0.3, L + 8, H * 0.8), [0x143C38, 0x143C38], [0, 0.55]); hydrangeas(i, L)
    }
    static let steamSet = CGRect(x: -250, y: -33, width: 258, height: 36)
    static func steamRun(_ i: Ink) { for n in (0..<3).reversed() { i.at(-62 - 60 * Double(n + 1), 0) { Art.woodCar(i, n) } }; i.at(-62, 0) { Art.steam(i) }; i.glow(-4, -18, 12, 0xFFF3C0, 0.6) }
    static let trailFrame = CGRect(x: -100, y: -54, width: 110, height: 34)
    static func trail(_ i: Ink, _ t: Double) { for j in 0..<11 { let v = (Double(j) + t) / 11, r = 2 + 8 * v; i.f(oval(-16 - 72 * v, -28 - 15 * v, r * 1.3, r), 0xFFFFFF, 0.75 * (1 - v)) } }
    static let flyFrame = CGRect(x: -7, y: -6, width: 14, height: 12)
    static func butterfly(_ i: Ink, _ t: Double, _ c: UInt32) { let f = 0.25 + 0.75 * abs(cos(t * .pi)); for d in [-1.0, 1] { i.at(0, 0, d * f, 1) { i.f("M0 0 C1 -4.4 5.4 -5 5.6 -2.4 C5.6 -0.4 3 0.4 0 0 C2.6 0.4 4.6 1.6 3.8 3.4 C2.8 4.8 0.6 2.8 0 0 Z", c) } } }

    static let banFrame = CGRect(x: -20, y: -36, width: 40, height: 38)
    static func dienbienSky(_ i: Ink, _ L: Double) {
        ridge(i, L, 54, 1.1, [0x86A9B4, 0xC2D8CC]); ridge(i, L, 34, 1.7, [0x5C8F7E, 0xA4C89A])
        for (u, z, n) in [(0.13, 0.62, 2), (0.86, 0.7, 3), (0.5, 0.95, 1)] { i.put(L * u, 0, z) { Art.hill($0, n) } }
        i.put(L * 0.5, -4, 0.95, Art.monument)
        for (u, z, isBack) in [(0.105, 0.9, false), (0.145, 0.74, true), (0.845, 0.92, false), (0.885, 0.78, true)] { i.put(L * u, -1.5, z, flip: isBack, Art.stilt) }
        for (n, q) in [(0.055, 1.05), (0.185, 0.9), (0.405, 0.8), (0.595, 0.85), (0.805, 1.0), (0.935, 1.05)].enumerated() { i.put(L * q.0, 0, q.1) { Art.tree($0, 0, 32, n % 3 + 1, [0xE6A6C8, 0xF6D2E4, 0xFFFFFF]) } }
        i.put(L * 0.67, 0, 1, Art.gun); for u in [0.645, 0.722] { i.put(L * u, 0, 0.8) { Art.fern($0, 1) } }
    }
    static func dienbienGround(_ i: Ink, _ L: Double, _ H: Double) {
        i.v(i.r(-4, -1, L + 8, H + 4), [0xB9CC5A, 0x5E9440]); var x = -80.0, n = 0
        while x < L {
            let b = 80 + 100 * hash(n, 61), q = poly([(x, -1), (x + b, -1), (x + b + 30, H + 2), (x + 30, H + 2)]); i.f(q, [0xE4C94A, 0x9CC24E, 0xCBD45A, 0x78AC48, 0xF0D868][n % 5], 0.85)
            i.clip(q) { var y = x - 6; while y < x + b { for r in 0..<Int(H / 5.4) { let v = Double(r) * 5.4; i.l(y + 30 * v / H, v, y + 30 * (v + 3) / H, v + 3, 0x5A7A28, 1.5, 0.3) }; y += 6 } }
            i.l(x + b, 0, x + b + 30, H, 0x7A6A3A, 2); x += b; n += 1
        }
        i.v(i.r(-4, H * 0.25, L + 8, H * 0.85), [0x2A4A1C, 0x2A4A1C], [0, 0.62])
    }

    static let wires: [Double] = [0.02, 0.045, 0.32, 0.5, 0.77, 0.98]
    static func muaSky(_ i: Ink, _ L: Double) {
        i.faint(0.45) { strip(L, max(4, Int(L / 215))) { j, x, z in i.put(hold(x, 148 * z, L), 1, z, flip: j % 2 == 1) { Art.skyline($0, 11 + j % 3 * 7, [0x3A4666, 0x2A3450, 0x1E263C], 0xFFD98A, 30) } } }
        for (u, shops) in [(0.055, [0, 1, 2, 3]), (0.33, [4, 5, 0]), (0.51, [2, 1, 4, 5, 3]), (0.78, [1, 0, 3, 4])] { for (j, n) in shops.enumerated() { i.put(L * u + Double(j) * 28.6, 0, 0.98) { Art.shop($0, n) } } }
        let poles = [16.0, L * 0.055 - 9, L * 0.33 - 9, L * 0.51 - 9, L * 0.78 - 9, L - 18]
        for j in 0..<poles.count - 1 { for d in 0..<4 { let y = -(47 - Double(d) * 1.7), a = poles[j], b = poles[j + 1]; i.s(Path { $0.move(to: pt(a, y)); $0.addQuadCurve(to: pt(b, y), control: pt((a + b) / 2, y + min(13, (b - a) * 0.08) + Double(d) * 2)) }, 0x14161C, 0.7, 0.8) } }
        for x in poles { i.put(x, 0, 0.95, Art.pole) }
        for u in [0.215, 0.47, 0.745] { i.put(L * u, 0, 1, Art.lamp) }
        i.put(L * 0.265, 0, 0.92, Art.cart)
    }
    static func muaGround(_ i: Ink, _ L: Double, _ H: Double) {
        i.v(i.r(-4, -1, L + 8, H + 4), [0x1E2536, 0x0D111C]); let cs: [UInt32] = [0xFF5FA2, 0x4FE3F0, 0xFFC24B, 0x9D8CFF, 0xFF7A59, 0x6BF0A8]
        for j in 0..<Int(L / 15) {
            let x = L * hash(j, 71), b = 5 + 20 * hash(j, 72), c = cs[j % 6], y = H * (0.6 + 0.4 * hash(j, 73))
            for q in 0..<5 { let e = b * (1 - Double(q) * 0.18); i.v(i.r(x - e / 2, 0, e, y), [c, c, c], [0.13, 0.05, 0]) }
        }
        for j in 0..<Int(L / 2.6) { i.f(i.r(L * hash(j, 74), H * hash(j, 75), 4 + 16 * hash(j, 76), 0.8), 0x000000, 0.28) }
        i.f(i.r(0, 0, L, 1.6), 0x4A5670, 0.9)
    }
    static let beamFrame = CGRect(x: -26, y: -41, width: 106, height: 44)
    static func beamBike(_ i: Ink, _ n: Int) {
        i.at(-20, 0) {
            let q = poly([(33, -21), (98, -30), (98, 1), (33, -18)]); i.v(q, [0xFFF2B8, 0xFFF2B8], [0.62, 0], across: true); Art.bike(i, n)
            i.glow(33, -20.6, 9, 0xFFF6CF, 0.9); i.glow(1.6, -11.6, 6, 0xFF3030, 0.85)
        }
    }
}

extension Stage {
    func saigon() {
        haze(4, 5, 24, 0.34)
        mirror("l81", Art.l81Frame, X(0.5), 1, 0.4, Art.landmark); if !small { mirror("bit", Art.bitFrame, X(0.335), 1, 0.4, Art.bitexco) }
        ripples(60, 0xFFE0B8, 0.2, 3)
        pulse(X(0.5), top - 61 * k, 5, 0xFF4A4A, 0.05, 1, 2.6)
        for j in 0..<4 { pulse(X(0.5) + (hash(j, 2) - 0.5) * 9 * k, top - (12 + 11 * Double(j)) * k, 4, 0xFFF0C0, 0, 0.8, 3.4, hash(j, 3)) }
        guard !small else { return }
        clipped { let z = 0.82, l = art("metro4", Mural.metroSet, 0, top - 1.4 * k, z) { Mural.metroRun($0) }; passBy(l, 252 * z, 46, 0.36, 0.7) }
    }
    func hue() {
        haze(4, 4, 18, 0.32)
        let b = Mural.hueSpans(units), x = spot(b.x), y = top - 3.4 * k
        mirror("ngo", Art.ngoFrame, X(0.75), 1, 0.26, Art.ngoMon); if !small { for j in 0..<b.n { mirror("span", Art.spanFrame, x + Double(j) * b.step * k, 0.86, 0.3, Art.truongTien) } }
        ripples(60, 0xFFD9E4, 0.2, 3)
        if Tone.air == nil || Tone.dark > 0.3 { for (n, c) in [UInt32(0x6BD8F0), 0xFFB347, 0x8AF0A8].enumerated() { neon(Tone.light { art("ty\(c)", Mural.ledFrame, x, y, 0.86) { Mural.arches($0, b.n, c) } }, 27, Double(n) / 3) } }
        for j in 0..<(small ? 3 : 8) {
            let c = [UInt32(0xFF8AB4), 0xFFB36A, 0xE58AF0][j % 3], sec = 240 + 160 * hash(j, 5), off = hash(j, 4), y = top + 1.2 * k
            pulse(0, y - 2 * k, 13, 0xFFC060, 0.35, 0.6, 3.2, hash(j, 6)); let g = into.sublayers!.last!; loop(g, "position.x", sec, off: off, [X(0.18), X(0.59)])
            let l = Tone.light { art("lotus\(c)", Art.hoadang, 0, y, 0.72) { Art.lotus($0, c) } }
            loop(l, "position.x", sec, off: off, [X(0.18), X(0.59)]); loop(l, "opacity", sec, off: off, times: [0, 0.06, 0.94, 1], [0, 1, 1, 0]); sampled(l, "position.y", 5, off: hash(j, 7), 12) { y + 0.7 * self.k * sin($0 * 2 * .pi) }
        }
    }
    func dalat() {
        haze(6, 8, 32, 0.6, 7)
        for (u, o) in [(0.36, -28.0), (0.775, -28), (0.835, -28)] { smoke(u, o, 18, 0xFFFFFF, 0.5, 3) }
        guard !small else { return }
        clipped {
            let z = 0.84, l = art("steam3", Mural.steamSet, 0, top - 0.5 * k, z) { Mural.steamRun($0) }, s = sprite("trail", scaled(Mural.trailFrame, z * k), 0, top - 0.5 * k, frames: 8, every: 0.4) { g, u in g.withCGContext { c in c.scaleBy(x: z * self.k, y: z * self.k); Mural.trail(Ink(c: c), u) } }
            passBy(l, 250 * z, 58, 0.4, 0.75); passBy(s, 250 * z, 58, 0.4, 0.75)
        }
    }
    func dienbien() {
        haze(4, 6, 26, 0.5)
        for u in [0.105, 0.145, 0.845, 0.885] { smoke(u, -25, 20, 0xFFFFFF, 0.42, 3) }
        drift("ban", 44, [0xFFFFFF, 0xF6C6DE, 0xEFA3C8], 0.44, "M0 6 C-4.6 2 -4.4 -3.4 0 -6 C4.4 -3.4 4.6 2 0 6 Z")
    }
    func mua() {
        for (n, u) in [0.09, 0.15, 0.36, 0.41, 0.56, 0.62, 0.81, 0.87].enumerated() { pulse(X(u), top - (20 + 12 * hash(n, 4)) * k, 17, [0xFF5FA2, 0x4FE3F0, 0xFFC24B, 0x9D8CFF][n % 4], 0.06, 0.34, 2.6 + 2 * hash(n, 5), hash(n, 6)) }
        weather(Air(height: -30, isMorning: false, kind: .rain))
    }
}
