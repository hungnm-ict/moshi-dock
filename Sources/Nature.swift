import SwiftUI

extension Art {
    static func insulator(_ i: Ink) {
        i.v(i.r(-1.4, -5, 2.8, 6), [0xC79A5A, 0x6E4A22], across: true)
        for (y, r) in [(-5.6, 4.2), (-8.4, 3.7), (-11.2, 3.1)] { i.v(oval(0, y, r, 1.7), [0xFFF8E8, 0xB9A684]); i.s(oval(0, y, r, 1.7), 0x7A6646, 0.3) }
        i.v(i.r(-1.6, -15, 3.2, 3.4, 1), [0xE8C98A, 0x8A6230], across: true); i.f(oval(-1.4, -6, 0.7, 0.4), 0xFFFFFF)
    }
    static let beastFrame = CGRect(x: -26, y: -49, width: 52, height: 55)
    static func beast(_ i: Ink, _ name: String, _ t: Double) {
        let a = t * 2 * .pi
        i.at(0, -1.5 * abs(sin(a)), -1, 1, rot: 0.045 * sin(a)) { cast(i, name) }
    }
    static let swimFrame = CGRect(x: -31, y: -18, width: 49, height: 36)
    static func goldfish(_ i: Ink, _ n: Int, _ t: Double) {
        let tails: [(UInt32, UInt32)] = [(0xF0641E, 0xFFD9A0), (0xF0562A, 0xFFF4E4), (0xF09A24, 0xFFF0C0), (0x232B5C, 0x7FA0F0), (0xB8322A, 0xFFC2A8), (0xC9CDC4, 0xFFFFFF)]
        let c = tails[n], sw = 3 * sin(t * 2 * .pi), long = n == 3 ? 1.7 : n == 5 ? 0.8 : 1.15, back = -10 - 11 * long
        var tail = Path(); tail.move(to: pt(-9, -1))
        tail.addCurve(to: pt(back, -8 * long + sw), control1: pt(-13, -3), control2: pt(-14, -9 + sw * 0.6))
        tail.addQuadCurve(to: pt(-11 - 6 * long, sw * 0.7), control: pt(-10 - 9 * long, -2 + sw))
        tail.addQuadCurve(to: pt(back, 8 * long + sw), control: pt(-10 - 9 * long, 3 + sw))
        tail.addCurve(to: pt(-9, 1), control1: pt(-14, 9 + sw * 0.6), control2: pt(-13, 3)); tail.closeSubpath()
        i.v(tail, [c.1, c.0], [0.8, 1], across: true)
        var rays = Path()
        for q in -3...3 { rays.move(to: pt(-10, 0)); rays.addQuadCurve(to: pt(-9 - 9 * long, Double(q) * 2.1 * long + sw), control: pt(-14, Double(q) * 0.8 + sw * 0.4)) }
        i.s(rays, c.0, 0.3, 0.55)
        fish(i, n)
        i.at(3.4, 1.6, rot: 0.5 + 0.35 * sin(t * 2 * .pi + 1)) { i.f("M0 0 C-2 -2.4 -6 -2 -6.6 1 C-5 2.4 -2 2 0 0 Z", c.1, 0.85); i.s("M-0.6 0 L-6 0.8 M-0.6 0 L-5.4 -0.8", c.0, 0.3, 0.6) }
    }
    static let schoolFrame = CGRect(x: -72, y: -16, width: 144, height: 32)
    static func school(_ i: Ink, _ t: Double) {
        for j in 0..<14 {
            let x = (hash(j, 21) - 0.5) * 120, y = 20 * (hash(j, 22) - 0.5) + 1.6 * sin(t * 2 * .pi + Double(j) * 2), s = sin(t * 4 * .pi + Double(j))
            i.at(x, y, 0.8) {
                i.f("M7 0 C4 -2.6 -2 -2.6 -5 -0.3 L-5 0.3 C-2 2.4 4 2.4 7 0 Z", 0xDDE7E4); i.f(poly([(-4.6, 0), (-8.4, -2.4 + s), (-7.4, s * 0.6), (-8.4, 2.4 + s)]), 0xF26A5A, 0.9)
                i.s("M5.4 -0.7 C2 -1.5 -2 -1.3 -4.4 -0.3", 0x35D0F2, 1); i.s("M1 0.9 C-1 1.2 -3 0.9 -4.6 0.3", 0xF0453A, 1); i.f(oval(5, -0.4, 0.6, 0.6), 0x101418)
            }
        }
    }
    static func weed(_ i: Ink, _ n: Int, _ H: Double) {
        let q: (UInt32, UInt32) = [(0x2F9E6B, 0x8FD98A), (0x5DBB63, 0xC2EE9A), (0x1F7F6B, 0x63C7A4), (0xB8485C, 0xF2A0A0)][n % 4]
        for j in 0..<3 {
            let o = Double(j - 1) * 4, tall = H * (0.72 + 0.14 * Double(j)), lean = Double(n % 3) + Double(j)
            func at(_ u: Double) -> P { pt(o * (1 + u) + 5 * u * sin(lean - u * 2.4), -tall * u) }
            if n % 3 == 0 {
                i.f(ribbon((0...6).map { m in let u = Double(m) / 6; return (at(u), (1.1 + 3.4 * sin(u * 2.7 + 0.2)) * 0.7) }), q.0)
                i.s(smooth((0...6).map { at(Double($0) / 6) }, closed: false), q.1, 0.6, 0.8)
            } else {
                i.s(smooth((0...5).map { at(Double($0) / 5) }, closed: false), q.0, 1)
                for m in 1...7 { let u = Double(m) / 7, a = at(u), z = 5.4 - 3 * u; for d in [-1.0, 1] {
                    var leaf = Path(); leaf.move(to: a); leaf.addQuadCurve(to: pt(a.x + d * z, a.y - z * 0.7), control: pt(a.x + d * z * 0.4, a.y - z * 0.95)); leaf.addQuadCurve(to: a, control: pt(a.x + d * z * 0.75, a.y + z * 0.1)); i.f(leaf, j == 1 ? q.1 : q.0, 0.95)
                } }
            }
        }
    }
    static let ladyFrame = CGRect(x: -6, y: -7, width: 12, height: 9)
    static func ladybird(_ i: Ink, _ t: Double) {
        for x in [-2.2, 0.2, 2.4] { i.l(x, -1, x + 0.9 * sin(t * 2 * .pi + x), 0.8, 0x1C1A18, 0.5) }
        i.f(oval(3.2, -1.8, 1.7, 1.5), 0x1C1A18); i.s("M4 -3 L5.2 -4.6 M3.4 -3.1 L3.8 -5", 0x1C1A18, 0.35)
        i.v("M-4 -0.6 C-4.2 -5 3 -5.6 3.2 -0.6 Z", [0xF25A3C, 0xB8261E]); for (x, y) in [(-2.2, -2.2), (-0.4, -3.6), (1.4, -2)] { i.f(oval(x, y, 0.65, 0.65), 0x1C1A18) }; i.f(oval(-1.6, -3.7, 0.8, 0.35), 0xFFFFFF, 0.6)
    }
}

extension Mural {
    static let rocks: [(u: Double, z: Double, s: Int)] = [(0.13, 0.95, 3), (0.4, 0.78, 8), (0.63, 0.9, 5), (0.88, 1, 11)]
    static func crag(_ i: Ink, _ s: Int) {
        Art.karst(i, s, far: pick([0xC98A92, 0xE5B49A], [0x8FB4C4, 0xB9D4DA]), near: pick([0x7C5A72, 0x4A3A5C], [0x8FA6A0, 0x4E6E6A]), leaf: pick([0x5A5560, 0x7A6A62, 0xA88A6A], [0x2F6B4A, 0x43885A, 0x6BAF6F]), lit: Tone.air != nil && Tone.dark < 0.4)
    }
    static func pier(_ i: Ink) {
        for x in [-24.0, -12, 2, 16, 27] { i.v(i.r(x, -6, 1.6, 9), [0x9A7448, 0x4E3620]) }
        i.v(i.r(-29, -7, 60, 2.2, 0.8), [0xD2A468, 0x8A6236]); for j in 0..<12 { i.l(-26 + Double(j) * 4.8, -6.8, -26 + Double(j) * 4.8, -5, 0x5E4022, 0.35, 0.7) }
        for x in [-18.0, 6] { i.v(i.r(x, -22, 1.4, 16), [0xA87B4C, 0x5E4022]) }
        i.v("M-27 -20 C-18 -28 -12 -32 -5 -33 C2 -32 8 -28 16 -20 Z", [0xD8B070, 0x8A6236]); for j in 0..<13 { let x = -24 + Double(j) * 3; i.l(-5 + (x + 5) * 0.2, -31.6, x, -20.4, 0x5E4022, 0.35, 0.6) }
        i.l(10, -20.4, 10, -17.6, 0x4E3620, 0.5); i.glow(10, -15.4, 10, 0xFFC861, 0.55); i.f(oval(10, -15.4, 1.8, 2.3), 0xFFC861); i.at(24, -7, 0.62) { Art.person(i, 0x7A4E9C, 0x232029, hat: true, step: 0) }
    }
    static func benSky(_ i: Ink, _ L: Double) {
        if Tone.air == nil { i.glow(L * 0.525, -17, 44, 0xFFC27A, 0.62); i.f(oval(L * 0.525, -17, 8.4, 8.4), 0xFFF0C8) }
        i.faint(0.5) { strip(L, max(4, Int(L / 260))) { j, x, z in i.put(hold(x, 80, L), 1, 0.62 * z, flip: j % 2 == 0) { crag($0, 17 + j % 3 * 4) } } }
        for r in rocks { i.put(hold(L * r.u, 116 * r.z, L), 1, r.z) { crag($0, r.s) } }
        i.put(L * 0.272, 0.5, 0.94, pier)
    }
    static func benGround(_ i: Ink, _ L: Double, _ H: Double) {
        water(i, L, H, pick([0xD17C52, 0x733B5C, 0x3A2450], [0x57A9C0, 0x2A7E98, 0x145066]), [0xFFD08A, 0xFFF0C8, 0xFF9A6A, 0xFFE3A0], 43)
        i.clip(i.r(0, 0, L, H)) { i.faint(0.26) { for r in rocks { i.at(hold(L * r.u, 116 * r.z, L), 0, r.z, -r.z * 0.6) { crag(i, r.s) } } } }
        if Tone.air == nil { for j in 0..<12 { let W = 26 * (1 - Double(j) / 15) * (0.6 + 0.5 * hash(j, 5)); i.f(i.r(L * 0.525 - W / 2 + 4 * (hash(j, 6) - 0.5), 2 + Double(j) * 5.4, W, 1.4, 0.7), 0xFFE3A0, 0.62 * (1 - Double(j) / 13)) } }
    }

    static func becaSky(_ i: Ink, _ L: Double) {
        let wall = "M0.5 3 L0.5 -23 Q0.5 -28 6 -28 L\(L - 6) -28 Q\(L - 0.5) -28 \(L - 0.5) -23 L\(L - 0.5) 3 Z"
        i.f(wall, 0xDDF6F8, 0.24)
        i.v(i.r(0.5, -23, L - 1, 26), [0x9BE0E2, 0x6CCAD0], [0.86, 1])
        for j in 0..<Int(L / 150) { let x = (Double(j) + 0.3 + 0.4 * hash(j, 71)) * 150; i.f(poly([(x, -23), (x + 24, -23), (x + 15, 3), (x - 9, 3)]), 0xFFFFFF, 0.08) }
        var top = Path(); top.move(to: pt(1, -23)); var x = 1.0; while x <= L - 1 { top.addLine(to: pt(x, -23 + 1.1 * sin(x * 0.03))); x += 5 }; i.s(top, 0xFFFFFF, 1.4, 0.85)
        i.s("M1 3 L1 -22 Q1 -27 7 -27 L\(L - 7) -27 Q\(L - 1) -27 \(L - 1) -22 L\(L - 1) 3", 0xE9FBFF, 2, 0.8)
        i.s("M4 3 L4 -21 M\(L - 4) 3 L\(L - 4) -21", 0xFFFFFF, 1, 0.3)
    }
    static func weeds(_ L: Double, _ H: Double, isLoose: Bool) -> [(n: Int, x: Double, tall: Double)] {
        (0..<Int(L / 58)).filter { ($0 % 3 == 1) == isLoose }.map { n in (n, min(L - 20, (Double(n) + 0.2 + 0.7 * hash(n, 9)) * 58), min(H - 8, 26 + 42 * hash(n, 8))) }
    }
    static func becaGround(_ i: Ink, _ L: Double, _ H: Double) {
        i.v(i.r(-4, -1, L + 8, H + 4), [0x6CCAD0, 0x2A93A8, 0x0E5870])
        for j in 0..<Int(L / 150) { let x = (Double(j) + 0.3 + 0.4 * hash(j, 71)) * 150 - 9; i.f(poly([(x, 0), (x + 24, 0), (x + 24 - H * 0.36, H), (x - H * 0.36 - 14, H)]), 0xFFFFFF, 0.075) }
        wavy(i, L, H, H - 8, 1.6, 0.021, [0xF0DCAE, 0xC9A66E], 0xFFF1D0); specks(i, L, H, 420, [0xB98F5B, 0xF7E9C8, 0x8C7A6B], 0.8, 2.2, 0.85, flat: 0.7, y0: (H - 6) / H, 63)
        let z = min(1.15, (H - 6) / 46)
        for j in 0..<6 { i.put(hold((Double(j) + 0.2 + 0.6 * hash(j, 77)) * L / 6, 60 * z, L), H - 5, z * (0.8 + 0.2 * hash(j, 78)), flip: j % 2 == 1) { Art.reef($0, j % 3 * 7 + 4) } }
        for w in weeds(L, H, isLoose: false) { i.at(w.x, H - 4) { Art.weed(i, w.n, w.tall) } }
        i.s("M1 0 L1 \(H - 8) Q1 \(H - 1) 8 \(H - 1) L\(L - 8) \(H - 1) Q\(L - 1) \(H - 1) \(L - 1) \(H - 8) L\(L - 1) 0", 0xE9FBFF, 2, 0.7)
    }
    static let shoal: [(u: Double, reach: Double, y: Double, z: Double, sec: Double)] = [
        (0.42, 0.36, -11, 1.15, 88), (0.6, 0.3, 14, 1.25, 104), (0.3, 0.22, 26, 1, 70), (0.7, 0.22, -9, 1.2, 76), (0.5, 0.4, 32, 1.05, 118), (0.24, 0.17, -10, 1.05, 64), (0.8, 0.14, 24, 1.1, 58), (0.52, 0.28, 6, 0.95, 82), (0.14, 0.09, 12, 1.1, 46)
    ]
    static func becaStill(_ i: Ink, _ L: Double, _ H: Double) {
        for j in 0..<max(9, Int(L / 110)) { let s = shoal[j % 9]; i.at((Double(j) + 0.5) * 110, min(s.y, H - 20), j % 3 == 1 ? -s.z : s.z, s.z) { Art.goldfish(i, j % 6, hash(j, 3)) } }
        for w in weeds(L, H, isLoose: true) { i.at(w.x, H - 4) { Art.weed(i, w.n, w.tall) } }
    }

    static func savannaGrass(_ i: Ink, _ L: Double) {
        for j in 0..<Int(L / 3) {
            let x = 14 + (L - 28) * hash(j, 81), thick = 0.5 + 0.5 * sin(x * 0.02) * sin(x * 0.007 + 1), tall = 3 + 9 * hash(j, 82) * thick, lean = (hash(j, 83) - 0.35) * 5
            i.s("M\(x) 2 Q\(x + lean * 0.2) \(-tall * 0.6) \(x + lean) \(-tall)", [0xB8842E, 0xE4B650, 0x8E6A24][j % 3], 0.6, 0.95)
            if j % 5 == 0 { i.f(oval(x + lean, -tall, 0.6, 1.5), 0xF6D88A) }
        }
    }
    static func thaonguyenSky(_ i: Ink, _ L: Double) {
        i.clip(i.r(-4, -64, L + 8, 65)) {
            i.glow(L * 0.44, -15, 78, 0xFFD070, 0.6); i.v(oval(L * 0.44, -15, 31, 31), [0xFFF6C4, 0xFFC04A, 0xFF8A3A])
            for (y, W) in [(-24.0, 38.0), (-17, 52), (-11, 44)] { i.f(i.r(L * 0.44 - W / 2 + 6 * sin(y), y, W, 1.5, 0.7), 0xFFE3A0, 0.55) }
        }
        ridge(i, L, 30, 0.7, [0xD8906A, 0xF6C88A], 0.3); ridge(i, L, 15, 1.5, [0xB8743E, 0xE0A85A], 0.3)
        for (u, z, s) in [(0.085, 1.05, 1), (0.27, 0.72, 2), (0.375, 0.58, 3), (0.62, 0.9, 2), (0.79, 0.66, 3), (0.94, 1.0, 1)] { i.put(L * u, 0.5, z) { Art.acacia($0, s) } }
        i.put(L * 0.715, 0.5, 1.04, Art.baobab); i.put(L * 0.715 + 3, -32, 0.34) { Art.cast($0, "monkey") }
        for u in [0.21, 0.545, 0.86] { i.put(L * u, 0.8, 0.92, Art.mound) }
        for (u, z, isFlipped) in [(0.115, 1.22, false), (0.6, 1.14, true), (0.915, 1.22, true)] { i.put(L * u, 1, z, flip: isFlipped) { Art.cast($0, "giraffe") } }
        i.v(oval(L * 0.485, 1.4, 40, 3), [0xBFE4EC, 0x6FA9C0])
        for (n, dx) in [-30.0, -20, 22, 32].enumerated() { i.put(L * 0.485 + dx, 1.6, [0.42, 0.36, 0.4, 0.34][n], flip: n % 2 == 1) { Art.cast($0, "flamingo") } }
        i.put(L * 0.485 - 2, 2.4, 0.5) { Art.cast($0, "hippopotamus") }
        savannaGrass(i, L)
    }
    static func thaonguyenGround(_ i: Ink, _ L: Double, _ H: Double) {
        i.v(i.r(-4, -1, L + 8, H + 4), [0xE0A24A, 0xB46A32, 0x6E3A24]); i.v(oval(L * 0.485, 1.4, 40, 3), [0xBFE4EC, 0x6FA9C0])
        wavy(i, L, H, H * 0.34, 2.4, 0.013, [0xC4803A, 0x8A4A2A], 0xF6D088); wavy(i, L, H, H * 0.66, 2, 0.019, [0x9A5630, 0x5A2E20], 0xD89A58)
        specks(i, L, H, 260, [0x7A3E20, 0xF0C070, 0x5E3018], 0.5, 1.5, 0.5, flat: 0.6, 67)
        for j in 0..<Int(L / 46) { let x = L * hash(j, 84), y = H * (0.2 + 0.7 * hash(j, 85)); for d in [-1.6, -0.5, 0.6, 1.7] { i.l(x + d, y, x + d * 2.2, y - 4.4 + abs(d), 0xE4B650, 0.6, 0.55) } }
    }

    static func dewDrop(_ i: Ink, _ x: Double, _ y: Double, _ z: Double) {
        i.f(oval(x, y + z * 0.35, z, z * 0.95), 0x06281A, 0.35); i.v(oval(x, y, z, z * 0.95), [0xE8FFE9, 0xE8FFE9], [0.35, 0.74]); i.f(oval(x - z * 0.32, y - z * 0.36, z * 0.26, z * 0.2), 0xFFFFFF, 0.95)
    }
    static func dew(_ j: Int, _ H: Double) -> (x: Double, y: Double, z: Double) { ((Double(j) + hash(j)) * 17, (0.08 + 0.84 * hash(j, 1)) * H, 1.6 + 4.2 * pow(hash(j, 2), 2)) }
    static func suongmaiSky(_ i: Ink, _ L: Double) {
        for j in 0..<Int(L / 76) {
            let x = (Double(j) + 0.25 + 0.5 * hash(j, 5)) * 76, z = 1.7 + 2.9 * hash(j, 6); guard x > 34, x < L - 34 else { continue }
            i.v(oval(x, -z * 0.45, z * 1.2, z), [0xF4FFF4, 0x8FCFA0], [0.96, 0.92]); i.f(oval(x - z * 0.4, -z * 0.8, z * 0.3, z * 0.2), 0xFFFFFF)
        }
    }
    static func suongmaiGround(_ i: Ink, _ L: Double, _ H: Double) {
        i.v(i.r(-4, -1, L + 8, H + 4), [0x4BA366, 0x1F6B45, 0x124230]); let mid = H * 0.52; var x = -40.0
        while x < L {
            for d in [-1.0, 1] {
                func vein(_ dx: Double) -> Path { Path { $0.move(to: pt(x + dx, mid)); $0.addQuadCurve(to: pt(x + dx + 46, mid + d * H * 0.6), control: pt(x + dx + 30, mid + d * H * 0.18)) } }
                i.s(vein(-3), 0x0E3A28, 5, 0.16); i.s(vein(0), 0xBFE6A8, 1.1, 0.34); i.s(vein(15), 0xBFE6A8, 0.5, 0.18)
            }
            x += 30
        }
        i.l(0, mid + 1.6, L, mid + 1.6, 0x0E3A28, 3, 0.25); i.l(0, mid, L, mid, 0xCDEFB6, 2, 0.6)
        i.v(i.r(0, 0, L, H * 0.22), [0xE8FFE0, 0xE8FFE0], [0.2, 0])
        for j in 0..<Int(L / 17) { let d = dew(j, H); dewDrop(i, d.x, d.y, d.z) }
    }

    static let bulbs: [UInt32] = [0xFF5A4A, 0xFFD15C, 0x5AD07A, 0x5AB4FF, 0xFF8AD0]
    static func bulb(_ j: Int) -> (x: Double, y: Double) { (22 + Double(j) * 25, 6.4 + 2.2 * sin(Double(j) * 1.9)) }
    static let firs: [(Double, Double, Int)] = [(0.05, 0.75, 1), (0.085, 0.52, 2), (0.225, 0.62, 3), (0.345, 0.9, 1), (0.37, 0.55, 2), (0.47, 0.7, 3), (0.555, 0.5, 1), (0.64, 1.02, 2), (0.675, 0.6, 3), (0.77, 0.72, 1), (0.9, 0.86, 3), (0.93, 0.56, 2)]
    static func giangsinhSky(_ i: Ink, _ L: Double) {
        for f in firs {
            i.put(L * f.0, 0, f.1) { Art.pine($0, f.2) }
            for j in 0..<Int(9 * f.1) { let v = hash(j, f.2 + 50), y = -8 - 32 * v; i.at(L * f.0, 0, f.1) { i.glow((hash(j, f.2 + 51) - 0.5) * 24 * (1 - v), y, 3.4, bulbs[j % 5], 0.7); i.f(oval((hash(j, f.2 + 51) - 0.5) * 24 * (1 - v), y, 1.1, 1.1), bulbs[j % 5]) } }
        }
        for u in [0.285, 0.835] { i.put(L * u, 0, 0.94, Art.cabin) }
        for u in [0.165, 0.42, 0.72] { i.put(L * u, 0, 0.92, Art.snowman) }
        for u in [0.625, 0.36, 0.915] { i.put(L * u, 0.4, 0.9, Art.gifts) }
        var bank = Path(); bank.move(to: pt(16, 3)); var x = 16.0
        while x <= L - 16 { let e = min(1, min(x - 16, L - 16 - x) / 30); bank.addLine(to: pt(x, 0.6 - e * (2.4 + 1.1 * sin(x * 0.05) + 0.7 * sin(x * 0.13)))); x += 3 }
        bank.addLine(to: pt(L - 16, 3)); bank.closeSubpath(); i.v(bank, [0xFFFFFF, 0xDCE8F2])
    }
    static func giangsinhGround(_ i: Ink, _ L: Double, _ H: Double) {
        let cw = 6.4, ch = 5.0, flake = ["....x....", ".x..x..x.", "..x.x.x..", "...xxx...", "xxxxxxxxx", "...xxx...", "..x.x.x..", ".x..x..x.", "....x...."].map { Array($0) }
        var white = Path(), green = Path(), red = Path()
        for y in 0..<(Int(H / ch) + 2) { for x in 0..<(Int(L / cw) + 2) {
            let fx = x % 14, fy = y - 2, X = Double(x) * cw, Y = Double(y) * ch - ch * 0.4, m = X + cw / 2; var q = Path()
            for d in [0.0, 1] {
                let x1 = X + d * cw; q.move(to: pt(x1, Y)); q.addQuadCurve(to: pt(m, Y + ch * 1.35), control: pt(x1, Y + ch * 0.85)); q.addLine(to: pt(m, Y + ch * 0.5)); q.addQuadCurve(to: pt(x1, Y), control: pt(m + (d - 0.5) * cw * 0.5, Y))
            }
            let isWhite = y == 0 ? x % 2 == 0 : fy >= 0 && fy < 9 && fx < 9 && flake[fy][fx] == "x"
            let isGreen = y == 1 || fx == 11 && fy > 0 && fy < 8 || (fx == 10 || fx == 12) && (fy == 3 || fy == 5 || fy == 6)
            if isWhite { white.addPath(q) } else if isGreen { green.addPath(q) } else { red.addPath(q) }
        } }
        i.f(i.r(-4, -1, L + 8, H + 4), 0x7E1220); i.f(red, 0xB4222F); i.f(green, 0x2F7D53); i.f(white, 0xF8EDE0)
        var wire = Path(); let n = Int((L - 40) / 25)
        for j in 0...n { let b = bulb(j), y = b.y - 2.8; if j == 0 { wire.move(to: pt(b.x, y)) } else { wire.addQuadCurve(to: pt(b.x, y), control: pt(b.x - 12.5, y + 3)) } }
        i.s(wire, 0x1C4A33, 1.2); for j in 0...n { let b = bulb(j); i.f(i.r(b.x - 1.3, b.y - 3.4, 2.6, 2.2, 0.5), 0x1C4A33); i.f(oval(b.x, b.y + 0.4, 2, 2.8), bulbs[j % 5]); i.f(oval(b.x - 0.6, b.y - 0.6, 0.5, 0.8), 0xFFFFFF, 0.8) }
    }

    static func quangStill(_ i: Ink, _ L: Double, _ H: Double) {
        i.clip(Path(roundedRect: CGRect(x: 0, y: 0, width: L, height: H), cornerRadius: 30)) { let x = L * 0.5; i.glow(x, H * 0.35, 150, 0xFFCF7A, 0.3); i.glow(x, H * 0.35, 80, 0xFFE3A6, 0.4) }
    }

    static func spans(_ L: Double) -> (n: Int, wide: Double) { let n = max(1, Int((L - 40) / 150)); return (n, (L - 40) / Double(n)) }
    static func daytocSky(_ i: Ink, _ L: Double) {
        let s = spans(L), wide = s.wide, end = 0.3 * wide, r = 3.6
        func sag(_ x: Double) -> Double { let u = x / wide; return -10 + 4 * u * (1 - u) * 8 }
        var back = Path(), front = Path(), lead = Path()
        for j in 0..<s.n {
            let a = 20 + Double(j) * wide
            for (from, to) in [(0.0, end), (wide - end, wide)] { lead.move(to: pt(a + from, sag(from))); var x = from; while x < to { x = min(to, x + 6); lead.addLine(to: pt(a + x, sag(x))) } }
            let loops = Int((wide - 2 * end) / 2.7), st = 12
            func q(_ m: Int) -> P { let th = Double(m) / Double(st) * 2 * .pi, x = end + (wide - 2 * end) * Double(m) / Double(loops * st); return pt(a + x + 1.3 * cos(th), sag(x) - r * sin(th)) }
            for m in 0..<loops * st { let isHot = m % st >= st / 4 && m % st < st * 3 / 4; if isHot { front.move(to: q(m)); front.addLine(to: q(m + 1)) } else { back.move(to: q(m)); back.addLine(to: q(m + 1)) } }
        }
        i.s(lead, 0xFF7A1F, 9, 0.1); i.s(lead, 0xFF7A1F, 5, 0.16)
        for j in 0..<s.n { i.at(20 + (Double(j) + 0.5) * wide, -2.6, 1, 0.3) { i.glow(0, 0, wide * 0.34, 0xFF7A1F, 0.5) } }
        i.s(back, 0xC9541A, 0.9); i.s(lead, 0xFFB066, 1.2); i.s(front, 0xFFC98A, 1.15)
        for j in 0...s.n { i.at(20 + Double(j) * wide, 1) { Art.insulator(i) } }
    }
    static func daytocGround(_ i: Ink, _ L: Double, _ H: Double) {
        i.v(i.r(-4, -1, L + 8, H + 4), [0x2B1C12, 0x17100B])
        for j in 0..<Int(L / 5) { let x = L * hash(j, 91), y = H * hash(j, 92); i.l(x, y, x + 20 + 60 * hash(j, 93), y, 0x4A3020, 0.4, 0.28) }
        i.v(i.r(0, 0, L, 26), [0xFF8A2B, 0xFF8A2B], [0.32, 0])
        let s = spans(L); for j in 0..<s.n { i.at(20 + (Double(j) + 0.5) * s.wide, 0, 1, 0.42) { i.glow(0, 0, s.wide * 0.42, 0xFFA04A, 0.34) } }
    }
}

struct Swimmer {
    var shift: CALayer
    var path: CALayer
    var turn: CALayer
    var body: CALayer
    var slot: Double
    var facing = 1.0
}

extension Stage {
    func swim(_ mid: Double, _ reach: Double, _ y: Double, _ bob: Double, _ sec: Double, _ off: Double, _ slot: Double, _ draw: () -> CALayer) -> Swimmer {
        let shift = group(CGRect(x: 0, y: 0, width: w, height: bot)) {}, path = CALayer(), turn = CALayer(), was = into
        shift.addSublayer(path); path.addSublayer(turn); into = turn; let body = draw(); into = was
        sampled(path, "position", sec, off: off, 60) { let a = $0 * 2 * .pi; return CGPoint(x: mid + reach * sin(a), y: y + bob * sin(a * 3 + off * 6)) }
        sampled(body, "transform.scale.x", sec, off: off, 60) { max(-1, min(1, cos($0 * 2 * .pi) * 7)) }
        return Swimmer(shift: shift, path: path, turn: turn, body: body, slot: slot)
    }
    func lure(_ x: Double, _ pull: Double) {
        for (n, s) in shoal.enumerated() {
            let b = Double((s.path.presentation() ?? s.path).position.x), isNear = abs(b - x) < 420 * k, goal = x + s.slot * 18 * k, move = (goal - b) * 0.55 * pull * (isNear ? 1 : 0.15)
            s.shift.position.x = move
            let own = ((s.body.presentation() ?? s.body).value(forKeyPath: "transform.scale.x") as? Double ?? 1) >= 0 ? 1.0 : -1
            let left = goal - b - move, want = pull > 0.4 && isNear && abs(left) > 20 * k ? (left > 0 ? own : -own) : 1
            guard want != s.facing else { continue }
            shoal[n].facing = want; s.turn.setValue(want, forKeyPath: "transform.scale.x")
            let a = CABasicAnimation(keyPath: "transform.scale.x"); a.fromValue = s.facing; a.toValue = want; a.duration = 0.3; s.turn.add(a, forKey: "face")
        }
    }
    func beca() {
        let H = h / k
        inBody { for q in Mural.weeds(units, H, isLoose: true) {
            let l = art("weed\(q.n)", CGRect(x: -14, y: -72, width: 28, height: 74), X(q.x / units), bot - 4 * k) { Art.weed($0, q.n, q.tall) }
            sampled(l, "transform.rotation.z", 5 + 3 * hash(q.n, 4), off: hash(q.n, 5), 16) { 0.07 * sin($0 * 2 * .pi) }
        } }
        for c in 0..<4 { let x = radius + (0.1 + 0.8 * hash(c, 3)) * (w - radius * 2); for j in 0..<4 {
            let r = (1 + 1.6 * hash(c * 5 + j, 5)) * k, sec = 7 + 5 * hash(c * 5 + j, 1), rise = h + 20 * k
            let l = sprite("bubble\(j)", CGRect(x: -r - 1, y: -r - 1, width: r * 2 + 2, height: r * 2 + 2), x, bot) { g, _ in g.stroke(oval(0, 0, r, r), with: .color(.white.opacity(0.8)), lineWidth: 0.7); g.fill(oval(-r * 0.35, -r * 0.35, r * 0.28, r * 0.28), with: .color(.white)) }
            sampled(l, "position", sec, off: hash(c, 6) + Double(j) * 0.09, 20) { CGPoint(x: x + 4 * self.k * sin($0 * 14 + Double(j)), y: self.bot - 6 * self.k - $0 * (rise - 6 * self.k)) }
            loop(l, "opacity", sec, off: hash(c, 6) + Double(j) * 0.09, times: [0, 0.08, 0.95, 1], [0, 1, 1, 0])
        } }
        _ = swim(X(0.5), w * 0.36, top + 4 * k, 5 * k, 130, 0.15, 0) { sprite("tetra", scaled(Art.schoolFrame, k), 0, 0, frames: 10, every: 1.2) { g, u in g.withCGContext { c in c.scaleBy(x: self.k, y: self.k); Art.school(Ink(c: c), u) } } }
        for (n, f) in Mural.shoal.enumerated() {
            let z = f.z * k, reach = min(f.reach * w, w / 2 - radius - 34 * k), mid = min(w - radius - 34 * k - reach, max(radius + 34 * k + reach, f.u * w)), y = top + min(f.y, H - 22) * k
            shoal.append(swim(mid, reach, y, 4 * k, f.sec, hash(n, 12), Double(n - 4)) {
                sprite("goldfish\(n % 6)-\(Int(f.z * 100))", scaled(Art.swimFrame, z), 0, 0, frames: 10, every: 1.1, off: hash(n, 13)) { g, u in g.withCGContext { c in c.scaleBy(x: z, y: z); Art.goldfish(Ink(c: c), n % 6, u) } }
            })
        }
    }
    func ben() {
        haze(4, 4, 24, 0.34, 4); ripples(26, 0xFFFFFF, 0.2, 3)
        if Tone.air == nil || Tone.dark > 0.3 { let z = 0.94, x = X(0.272) + 10 * z * k; pulse(x, top - 14 * k, 15, 0xFFC861, 0.3, 0.6, 3.4) }
    }
    func thaonguyen() {
        haze(4, 2, 16, 0.26, 4)
        let flock = CGRect(x: -7, y: -5, width: 14, height: 9)
        for n in 0..<9 {
            let y = -48 + 14 * hash(n, 31), l = sprite("chim\(n % 3)", scaled(flock, k * 0.8), 0, top + y * k, frames: 8, every: 0.9 + 0.3 * hash(n, 32), off: hash(n, 33)) { g, u in
                let f = 2.8 * sin(u * 2 * .pi + 0.2); g.withCGContext { c in c.scaleBy(x: self.k * 0.8, y: self.k * 0.8); Ink(c: c).s("M-6 \(-f) Q-3 \(-1.8 - f * 0.4) 0 0 Q3 \(-1.8 - f * 0.4) 6 \(-f)", 0x5A2E1C, 1) }
            }
            glide(l, 74, 0.1 + 0.018 * Double(n) + 0.01 * hash(n, 34), 12)
        }
    }
    func suongmai() {
        inBody { for n in 0..<5 {
            let x = X(0.1 + 0.2 * Double(n) + 0.06 * hash(n, 21)), r = 2.6 + 1.4 * hash(n, 22), H = h, l = art("giot\(n)", CGRect(x: -6, y: -6, width: 12, height: 13), x, top) { Mural.dewDrop($0, 0, 0, r) }
            sampled(l, "position", 26 + 9 * hash(n, 23), off: hash(n, 24), 40) { u in let v = u < 0.62 ? 0 : pow((u - 0.62) / 0.38, 2); return CGPoint(x: x + 1.5 * self.k * sin(v * 9), y: self.top + (0.12 + 0.12 * hash(n, 25)) * H + v * H) }
            loop(l, "opacity", 26 + 9 * hash(n, 23), off: hash(n, 24), times: [0, 0.12, 0.98, 1], [0, 1, 1, 0])
        } }
    }
    func giangsinh() {
        for u in [0.285, 0.835] { smoke(u + 13 / units, -37, 17 * k, 0xFFFFFF, 0.5, 5, 8) }
        for (n, f) in Mural.firs.enumerated() where n % 2 == 0 { pulse(X(f.0), top - 47 * f.1 * k, 7, 0xFFE9A0, 0.2, 0.75, 2.6 + hash(n, 3), hash(n, 4)) }
        inBody { for q in 0..<3 {
            let l = group(CGRect(x: 0, y: 0, width: w, height: bot)) { for j in stride(from: q, through: Int((units - 40) / 25), by: 3) {
                let b = Mural.bulb(j), c = Mural.bulbs[j % 5], R = 9 * k
                sprite("bong\(c)", CGRect(x: -R, y: -R, width: R * 2, height: R * 2), X(b.x / units), top + b.y * k) { g, _ in g.fill(oval(0, 0, R, R), with: .radialGradient(Gradient(colors: [Color(hex: c, 0.75), Color(hex: c, 0)]), center: .zero, startRadius: 0, endRadius: R)) }
            } }
            sampled(l, "opacity", 2.4, off: Double(q) / 3, 16) { 0.15 + 0.85 * max(0, sin($0 * 2 * .pi)) }
        } }
        drift("tuyet", 24, [0xFFFFFF], 0.62, "M-2 0 C-2 -2.7 2 -2.7 2 0 C2 2.7 -2 2.7 -2 0 Z", 0.05)
        drift("sao", 90, [0xFFFFFF, 0xE4F2FF, 0xFFFFFF], 0.8, "M0 -4 L0.7 -1.2 L3.5 -2 L1.4 0 L3.5 2 L0.7 1.2 L0 4 L-0.7 1.2 L-3.5 2 L-1.4 0 L-3.5 -2 L-0.7 -1.2 Z", 0.04)
    }
    func daytoc() {
        let s = Mural.spans(units)
        for j in 0..<s.n { let x = X((20 + (Double(j) + 0.5) * s.wide) / units); pulse(x, top - 3 * k, s.wide * 0.36, 0xFF8A2B, 0.12, 0.5, 2.1 + 1.6 * hash(j, 7), hash(j, 8), flat: 0.3) }
    }
}

struct Touch: Seen {
    static let ids: Set<ThemeID> = [.quang, .suongmai, .daytoc, .beca]
    var state: DockState
    var y: Double
    var isLow: Bool

    var seen: some View {
        let id = Store.shared.theme.id, k = state.k, pull = state.pull, w = state.total, h = state.height, top = Scene.head * k, x = (state.touch < 0 ? w / 2 : state.touch - state.x0), radius = Store.shared.theme.radius, sx = w / max(1, state.restW), isLow = isLow
        Canvas { g, _ in
            switch id {
            case .quang:
                let a = 0.35 + 0.65 * pull, R = 190 * k, p = pt(x, top + h * 0.35), body = CGRect(x: 0, y: top, width: w, height: h), shape = DockShape(radius: radius * k)
                g.scoped { l in l.clip(to: shape.path(in: body)); l.fill(box(x - R, top, R * 2, h), with: .radialGradient(Gradient(stops: [.init(color: Color(hex: 0xFFE3A6, 0.5 * a), location: 0), .init(color: Color(hex: 0xFFCF7A, 0.16 * a), location: 0.4), .init(color: Color(hex: 0xFFCF7A, 0), location: 1)]), center: p, startRadius: 0, endRadius: R)) }
                g.stroke(shape.inset(by: 0.75).path(in: body), with: .radialGradient(Gradient(colors: [Color(hex: 0xFFF6DF, a), Color(hex: 0xFFDF9A, 0)]), center: p, startRadius: 0, endRadius: R * 1.3), lineWidth: 1.6)
            case .suongmai where pull > 0.01:
                let from = max(0, Int((x - 170 * k) / (17 * k * sx))), to = Int((x + 170 * k) / (17 * k * sx))
                g.withCGContext { c in
                    let i = Ink(c: c); c.translateBy(x: 0, y: top); c.scaleBy(x: k, y: k); c.clip(to: CGRect(x: 0, y: 0, width: w / k, height: h / k))
                    for j in from...max(from, to) { let d = Mural.dew(j, h / k), X = d.x * sx, far = (X - x / k) / 90, grown = 0.9 * pull * exp(-far * far); if grown > 0.04 { Mural.dewDrop(i, X, d.y, d.z * (1 + grown)) } }
                }
            case .daytoc where pull > 0.01 && !isLow:
                g.scoped { l in l.blendMode = .plusLighter; l.translateBy(x: x, y: top - 5 * k); l.scaleBy(x: 1, y: 0.26); l.fill(oval(0, 0, 120 * k, 120 * k), with: .radialGradient(Gradient(colors: [Color(hex: 0xFFD9A0, 0.75 * pull), Color(hex: 0xFF8A2B, 0)]), center: .zero, startRadius: 0, endRadius: 120 * k)) }
            default: break
            }
        }.frame(width: max(1, w), height: h + top).offset(x: state.x0, y: y)
    }
}
