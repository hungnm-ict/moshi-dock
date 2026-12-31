import AppKit
import SwiftUI

extension Ink {
    func pixel(_ f: CGRect, _ q: Double, _ paint: (Ink) -> Void) {
        let W = max(1, Int((f.width / q).rounded(.up))), H = max(1, Int((f.height / q).rounded(.up)))
        guard let b = CGContext(data: nil, width: W, height: H, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue), let raw = b.data else { return }
        b.translateBy(x: 0, y: Double(H)); b.scaleBy(x: 1 / q, y: -1 / q); b.translateBy(x: -f.minX, y: -f.minY); paint(Ink(c: b))
        let d = raw.assumingMemoryBound(to: UInt8.self), row = b.bytesPerRow
        for y in 0..<H {
            for x in 0..<W {
                let p = d + y * row + x * 4, a = Double(p[3])
                if a < 110 { p[0] = 0; p[1] = 0; p[2] = 0; p[3] = 0; continue }
                for n in 0..<3 { p[n] = UInt8(min(255, (Double(p[n]) / a * 17).rounded() * 15)) }
                p[3] = 255
            }
        }
        guard let m = b.makeImage() else { return }
        c.saveGState(); c.interpolationQuality = .none; c.translateBy(x: f.minX, y: f.minY + Double(H) * q); c.scaleBy(x: 1, y: -1)
        c.draw(m, in: CGRect(x: 0, y: 0, width: Double(W) * q, height: Double(H) * q)); c.restoreGState()
    }
}

extension Art {
    static let koiFrame = CGRect(x: -26, y: -12, width: 44, height: 24)
    static func holoKoi(_ i: Ink, _ col: UInt32, _ t: Double) {
        let sp = (0...7).map { (e: Int) -> (P, Double) in
            let v = Double(e) / 7, fat = 0.6 + 4.2 * sin(min(1, v * 1.25 + 0.12) * .pi) * (1 - v * 0.3)
            return (pt(11 - 24 * v, 2.4 * sin(t * 2 * .pi - v * 4) * v), max(0.3, fat))
        }
        let b = ribbon(sp, cap: 0.4), e = sp[7].0; i.f(b, col, 0.42); i.s(b, col, 0.9, 0.95)
        for s in [-1.0, 1] { i.f(Path { $0.move(to: e); $0.addQuadCurve(to: pt(e.x - 9, e.y + s * 6), control: pt(e.x - 7, e.y + s)); $0.addQuadCurve(to: e, control: pt(e.x - 4, e.y)) }, col, 0.6) }
        for s in 0..<4 { let o = sp[1 + s].0; i.s(oval(o.x, o.y, 1.7, 2), 0xFFFFFF, 0.5, 0.35) }
        i.f(oval(8.4, sp[1].0.y - 1, 0.7, 0.7), 0xFFFFFF)
    }
    static let trailFrame = CGRect(x: -92, y: -12, width: 184, height: 24)
    static func trailCar(_ i: Ink, _ c: UInt32) {
        i.v(poly([(-14, -1), (-88, 0.4), (-14, 1.6)]), [c, c], [0, 0.75], across: true); flyer(i, c)
    }
    static let raceFrame = CGRect(x: -122, y: -28, width: 206, height: 31)
    static func racer(_ i: Ink, _ c: UInt32) {
        i.v(poly([(-16, -11), (-120, -9.4), (-16, -8)]), [0xFF2A3A, 0xFF2A3A], [0, 0.95], across: true)
        i.v(poly([(19, -10), (80, -15), (80, 0), (19, -8)]), [0xDFFBFF, 0xDFFBFF], [0.6, 0], across: true); moto(i, c)
    }
    static func banner(_ i: Ink, _ col: UInt32, _ ph: Double) {
        func q(_ u: Double, _ v: Double) -> P { pt(u * 13, v * 6.4 + 1.2 * u * sin(ph - u * 6 + 0.13)) }
        var p = Path(); p.move(to: q(0, 0)); for j in 1...8 { p.addLine(to: q(Double(j) / 8, 0)) }; p.addLine(to: q(0.72, 0.5)); for j in (0...8).reversed() { p.addLine(to: q(Double(j) / 8, 1)) }; p.closeSubpath()
        i.f(p, col); i.s(p, 0xF2C94C, 0.5, 0.8)
    }
    static func fossil(_ i: Ink, _ n: Int) {
        let bone: UInt32 = 0xF2E4C4, ink: UInt32 = 0x4A3226
        switch n % 4 {
        case 0:
            var p = Path(), ribs = Path()
            for j in 0...60 { let a = Double(j) * 0.28, e = 8 * exp(-0.136 * a), q = pt(cos(a) * e, sin(a) * e); if j == 0 { p.move(to: q) } else { p.addLine(to: q) } }
            for j in 0..<22 { let a = Double(j) * 0.28, e = 8 * exp(-0.136 * a); ribs.move(to: pt(cos(a) * e * 0.86, sin(a) * e * 0.86)); ribs.addLine(to: pt(cos(a) * e * 1.14, sin(a) * e * 1.14)) }
            i.s(p, bone, 2.6, 0.62); i.s(p, ink, 0.5, 0.55); i.s(ribs, ink, 0.5, 0.55)
        case 1:
            i.f(i.r(-9, -1.3, 18, 2.6), bone, 0.62); for (x, y) in [(-9.0, -1.9), (-9, 1.9), (9, -1.9), (9, 1.9)] { i.f(oval(x, y, 2.5, 2.3), bone, 0.62) }
        case 2:
            for j in 0..<9 { let x = -14 + Double(j) * 3.5, z = 3 + 4 * sin(Double(j) / 8 * .pi); i.f(oval(x, 0, 1.4, 1.2), bone, 0.62); i.s(Path { $0.move(to: pt(x, 0.6)); $0.addQuadCurve(to: pt(x - 1.6, z + 1), control: pt(x + 1.4, z * 0.6)) }, bone, 0.9, 0.62) }
        default:
            i.f("M-10 2 C-10 -5 -3 -7 3 -5 L12 -1.4 L12 1 L3 1.4 L10 3.4 L9.4 5 L-2 5 C-6 5.4 -10 5 -10 2 Z", bone, 0.62); i.f(oval(-3.4, -1.8, 1.9, 1.8), ink, 0.55); i.f(oval(3, -2, 1.4, 0.8), ink, 0.55)
            for j in 0..<5 { let x = Double(j) * 1.7; i.f(poly([(3.4 + x, 1), (4.6 + x, 1), (4 + x, 2.7)]), bone, 0.62) }
        }
    }
    static let ufoFrame = CGRect(x: -26, y: -46, width: 52, height: 72)
    static func ufo(_ i: Ink) {
        i.v(poly([(-7, -14), (7, -14), (19, 22), (-19, 22)]), [0xB8F06A, 0xB8F06A], [0.42, 0]); cast(i, "flying_saucer")
    }
}

extension Mural {
    static let oldWide = [46.0, 38, 50, 42, 40], silk: [UInt32] = [0xFF5A4A, 0xFFB347, 0xF07FC0, 0x6FD3E8, 0xB6E05A]
    static func oldRow(_ L: Double) -> [(n: Int, x: Double)] {
        var r: [(n: Int, x: Double)] = [], x = 0.0, j = 0
        while true { let n = (j * 3 + 2) % 5; if x + oldWide[n] > L - 24 { break }; r.append((n, x)); x += oldWide[n] + 21; j += 1 }
        let left = (L - (x - 21)) / 2; return r.map { ($0.n, $0.x + left) }
    }
    static func silkSpots(_ L: Double) -> [(x: Double, y: Double, c: UInt32)] {
        let r = oldRow(L); return r.indices.dropLast().flatMap { j in (0..<2).map { m in (x: r[j].x + oldWide[r[j].n] + 1 + 19 * (0.27 + 0.46 * Double(m)), y: m == 0 ? -21.0 : -20.6, c: silk[(j + m * 2) % 5]) } }
    }
    static let silkBox = CGRect(x: -6, y: -4.8, width: 12, height: 20.4)
    static func phocoSky(_ i: Ink, _ L: Double) {
        let r = oldRow(L)
        for (n, x) in r { i.at(x, 1) { i.pixel(CGRect(x: -4.8, y: -57.6, width: 62.4, height: 58.8), 1.2) { Art.oldHouse($0, n) } } }
        for j in r.indices.dropLast() { let a = r[j].x + oldWide[r[j].n] + 1; i.s("M\(a) -24 Q\(a + 9.5) -18 \(a + 19) -24", 0x2A1C14, 1.2) }
        for (n, s) in silkSpots(L).enumerated() { i.glow(s.x, s.y + 7, 17, s.c, 0.34); if n % 2 == 1 { i.at(s.x, s.y, 0.86) { i.pixel(silkBox, 1.2) { Art.lantern($0, s.c) } } } }
    }
    static func phocoStill(_ i: Ink, _ L: Double, _ H: Double) {
        for (n, s) in silkSpots(L).enumerated() where n % 2 == 0 { i.at(s.x, s.y, 0.86) { i.pixel(silkBox, 1.2) { Art.lantern($0, s.c) } } }
    }
    static func phocoGround(_ i: Ink, _ L: Double, _ H: Double) {
        i.v(i.r(-4, -1, L + 8, H + 4), [0x2A2358, 0x1A163D]); let c = 2.0
        for j in 0..<Int(L * 0.37) { let x = (hash(j, 301) * L / c).rounded(.down) * c, y = (hash(j, 302) * H * 0.72 / c).rounded(.down) * c; i.f(i.r(x, y, c, c), [0xFFE9A8, 0xB7A8F0, 0xFFB7C5][Int(hash(j, 303) * 2.99)], 0.25 + 0.6 * hash(j, 304)) }
        for s in silkSpots(L) { for m in 0..<5 { let y = 3 + Double(m) * 5.0, half = [4.0, 6, 4, 6, 2][m]; i.f(i.r(((s.x - half) / c).rounded() * c, y, half * 2, c), s.c, 0.4 - 0.07 * Double(m)) } }
        var y = H - 14, row = 0; while y < H { var x = row % 2 == 0 ? 0.0 : -6 * c; while x < L { i.f(i.r(x, y, 11 * c, 3 * c - 1), hash(Int(x) + 50, row) < 0.5 ? 0x4A3E78 : 0x3C3266); x += 12 * c }; y += 3 * c; row += 1 }
    }

    static let riceBox = CGRect(x: -3, y: -13, width: 98, height: 15), riceWide = 92.0
    static func rice(_ i: Ink, _ n: Int, _ t: Double) {
        let q = 1.25, cs: [UInt32] = [0x6E9E38, 0x8DBB45, 0xA9CC52, 0x557F2E]; var x = 0.0, j = n * 97
        while x < riceWide - q {
            let tall = 3 + Int(hash(j, 311) * 5), lean = (1.5 * sin(t * 2 * .pi - x * 0.05)).rounded(), c = cs[Int(hash(j, 312) * 3.99)]
            for m in 0..<tall { let dx = m > tall / 2 ? (lean * Double(m) / Double(tall)).rounded() * q : 0; i.f(i.r(x + dx, 1 - Double(m + 1) * q, q, q + 0.1), c) }
            if tall > 5 { let d = lean >= 0 ? 1.0 : -1; for m in 0..<3 { i.f(i.r(x + (lean + d * Double(m)) * q, 1 - (Double(tall) + (m == 1 ? 1 : 0)) * q, q, q), 0xF0CB4A) } }
            x += q * (hash(j, 313) < 0.6 ? 1 : 2); j += 1
        }
    }
    static func riceSpots(_ L: Double) -> [Double] { let n = max(2, Int(((L - 28) / riceWide).rounded(.up))), step = (L - 28 - riceWide) / Double(n - 1); return (0..<n).map { 14 + Double($0) * step } }
    static func dongluaSky(_ i: Ink, _ L: Double) {
        for (u, z, s) in [(0.17, 0.9, 1), (0.5, 0.8, 2), (0.82, 0.95, 3)] { i.put(hold(u * L, 170 * z, L), 0, z) { $0.pixel(CGRect(x: -170, y: -50, width: 340, height: 52.5), 1.25) { Art.hill($0, s) } } }
        for (u, z, d) in [(0.29, 0.9, 1.0), (0.71, 0.85, -1)] { i.put(u * L, 0, z, flip: d < 0) { $0.pixel(CGRect(x: -46.25, y: -40, width: 92.5, height: 42.5), 1.25) { Art.farm($0) } } }
        for u in [0.36, 0.555, 0.91] { i.put(u * L, 0, 0.8) { $0.pixel(CGRect(x: -11.25, y: -23.75, width: 26.25, height: 26.25), 1.25) { Art.egret($0) } } }
    }
    static func dongluaGround(_ i: Ink, _ L: Double, _ H: Double) {
        let c = 3.0, cs: [UInt32] = [0xCFE07A, 0xB6D35F, 0x9AC24D, 0x7FB043, 0x669C3B]; var cells = [Path(), Path(), Path(), Path(), Path()], seeds = Path(), y = 0.0, row = 0
        i.v(i.r(-4, -1, L + 8, H + 4), [0xCFE07A, 0x669C3B])
        while y < H { var x = 0.0, col = 0; while x < L { let b = Int(y / H * 4.2), d = hash(col / 2, row + 320) < 0.28 ? 1 : 0; cells[min(4, b + d)].addRect(CGRect(x: x, y: y, width: c + 0.4, height: c + 0.4)); if (col + row * 3) % 9 == 0 { seeds.addRect(CGRect(x: x, y: y, width: c, height: c)) }; x += c; col += 1 }; y += c; row += 1 }
        for (n, p) in cells.enumerated() { i.f(p, cs[n]) }; i.f(seeds, 0x4F8430, 0.55)
    }
    static func dongluaStill(_ i: Ink, _ L: Double, _ H: Double) { for (n, x) in riceSpots(L).enumerated() { i.at(x, 0) { rice(i, n % 3, 0) } } }

    static func towers(_ L: Double) -> [(x: Double, n: Int)] {
        let n = Int(L / 62); return (0..<n).compactMap { j in let u = (Double(j) + 0.5) / Double(n); return abs(u - 0.36) < 0.03 || abs(u - 0.7) < 0.035 ? nil : (36 + u * (L - 72), (j * 7 + (j / 12) * 5 + 1) % 12) }
    }
    static func cyberpunkSky(_ i: Ink, _ L: Double) {
        i.v(i.r(12, -30, L - 24, 31), [0xFF2A8A, 0xFF2A8A], [0, 0.2])
        strip(L, 5) { j, x, z in i.faint(0.9) { i.put(hold(x, 150 * z, L), 0, z * 1.1, flip: j % 2 == 1) { Art.skyline($0, 71 + j % 3 * 5, [0x4A2A6E, 0x3A2262, 0x241848], j % 2 == 0 ? 0xFF5FA2 : 0x4FE3F0, 34) } } }
        for (j, t) in towers(L).enumerated() { i.glow(t.x, -20, 24, Art.neon[t.n % 5], 0.2); i.put(t.x, 0, 0.84 + 0.14 * hash(j, 331)) { Art.mega($0, t.n) } }
        let x = 0.7 * L; i.v(poly([(x - 5, 0), (x + 5, 0), (x + 26, -50), (x - 26, -50)]), [0x00F0FF, 0x00F0FF], [0.03, 0.5])
        for j in 0..<16 { let y = -4 - Double(j) * 3, half = 5 + 21 * -y / 50; i.f(i.r(x - half, y, half * 2, 0.6), 0x9AF8FF, 0.24) }
        i.f(oval(x, -0.4, 11, 2), 0x0A0818); i.s(oval(x, -0.8, 9, 1.4), 0x00F0FF, 0.9)
        i.glow(0.36 * L, -14, 36, 0xFF8A3A, 0.34); i.put(0.36 * L, 0, 1) { Art.stall($0) }
        i.v(i.r(14, -5, L - 28, 6), [0xFCEE0A, 0xFCEE0A], [0, 0.26])
    }
    static func cyberpunkStill(_ i: Ink, _ L: Double, _ H: Double) { for (d, c) in [(1.0, UInt32(0xFF2A6D)), (-1, 0x00F0FF)] { i.at(0.7 * L + d * 8, -30 + d * 7, d, 1) { Art.holoKoi(i, c, 0.2) } } }
    static func cyberpunkGround(_ i: Ink, _ L: Double, _ H: Double) {
        i.v(i.r(-4, -1, L + 8, H + 4), [0x1E1838, 0x110D22, 0x08060F]); let cs: [UInt32] = [0x00F0FF, 0xFF2A6D, 0xB967FF, 0xFCEE0A]
        for j in 0..<Int(L / 11) {
            var x = hash(j, 341) * L, y = hash(j, 342) * H * 0.82, s = j * 5, p = Path(); let a = 0.13 + 0.2 * hash(j, 343); p.move(to: pt(x, y))
            for _ in 0..<3 { x += 14 + 50 * hash(s, 344); p.addLine(to: pt(x, y)); let d = (hash(s, 345) - 0.5) * 18; x += abs(d); y += d; p.addLine(to: pt(x, y)); s += 1 }
            i.s(p, cs[j % 4], 0.9, a); i.s(oval(x, y, 1.8, 1.8), cs[j % 4], 0.9, a)
        }
        for j in 0..<Int(L / 22) { let x = (Double(j) + hash(j, 346)) * 22, c = Art.neon[j % 5]; i.v(i.r(x, 0, 1.4 + 3 * hash(j, 347), (0.25 + 0.5 * hash(j, 348)) * H), [c, c], [0.34, 0]) }
        let b = 5.5; i.f(i.r(0, H - b, L, b + 2), 0xFCEE0A); var x = -b; while x < L { i.f(poly([(x, H + 1), (x + b, H - b), (x + b * 2.2, H - b), (x + b * 1.2, H + 1)]), 0x0A0812); x += b * 2.4 }; i.f(i.r(0, H - b - 1, L, 1), 0x000000, 0.6)
    }

    static let armies: (blue: UInt32, red: UInt32) = (0x2F6FC4, 0xC8322A)
    static func decheSky(_ i: Ink, _ L: Double) {
        ridge(i, L, 44, 1.2, [0x9CB6B0, 0xDCDCB4]); ridge(i, L, 24, 1.9, [0x7FA060, 0xBCC87A])
        for (u, s) in [(0.04, 1), (0.056, 2), (0.078, 3), (0.305, 1), (0.322, 4), (0.345, 2), (0.365, 5), (0.63, 3), (0.645, 1), (0.957, 2), (0.97, 4)] { i.at(u * L, 0, 0.72 + 0.3 * hash(s, 6)) { Art.tree(i, 0, 32, s + 30, [0x3E6E34, 0x5A8E40, 0x93B85A]) } }
        i.put(0.2 * L, 0, 1.04) { Art.townHall($0, armies.blue) }; i.put(0.87 * L, 0, 1) { Art.keep($0) }
        i.put(0.105 * L, 0, 1) { Art.mine($0, gold: true) }; i.put(0.29 * L, 0, 0.8) { Art.mine($0, gold: false) }
        for (u, z, flip) in [(0.4, 0.5, true), (0.42, 0.42, false)] { i.put(u * L, 0, z, flip: flip) { Art.cast($0, "deer") } }
        i.put(0.455 * L, 0, 0.9) { Art.catapult($0) }
        for j in 0..<Int((L - 28) / 4) { let x = 14 + (Double(j) + hash(j, 351)) * 4, tall = 2 + 3.4 * hash(j, 352); i.l(x, 1, x + 1.2 * sin(x * 0.02), -tall, j % 2 == 0 ? 0x5E8A34 : 0x93B84E, 0.9) }
    }
    static func decheStill(_ i: Ink, _ L: Double, _ H: Double) { i.at(0.455 * L + 1.8, -15.7, 0.9, rot: -0.35) { Art.arm(i, true) } }
    static func decheGround(_ i: Ink, _ L: Double, _ H: Double) {
        i.v(i.r(-4, -1, L + 8, H + 4), [0x8A7450, 0x5E4A30]); var x = 0.0, j = 0
        while x < L { let b = 26 + 22 * hash(j, 361); for y in [0.0, H - 9] { let q = i.r(x + 0.6, y + 0.5, b - 1.2, 8, 1.4); i.v(q, [j % 3 == 0 ? 0xC8BCA4 : 0xB8AA90, 0x857660]); i.l(x + 1.6, y + 1.2, x + b - 1.8, y + 1.2, 0xFFFFFF, 0.5, 0.35) }; x += b; j += 1 }
        i.v(i.r(-4, 9, L + 8, H - 18), [0x6E4A2C, 0x4A301C])
        for j in 0..<Int(L / 6) { let y = 10 + hash(j, 362) * (H - 20), x = hash(j, 363) * L; i.f(i.r(x, y, 30 + 160 * hash(j, 364), 0.8), j % 2 == 0 ? 0x2A180C : 0xB0804E, 0.22) }
        for y in [9.0, H - 10.6] { i.f(i.r(0, y, L, 1.6), 0xE4B95C); i.f(i.r(0, y + 1.6, L, 0.7), 0x000000, 0.4) }
    }

    static func khunglongSky(_ i: Ink, _ L: Double) {
        ridge(i, L, 38, 0.8, [0x8A7A8E, 0xD8A488]); let v = 0.52 * L
        i.at(v, -42, 1.9, 1) { i.glow(0, 0, 21, 0xFF6A2A, 0.62) }; i.put(v, 0, 0.88) { Art.volcano($0) }
        strip(L, 5) { j, x, z in if abs(x - v) > 90 { i.faint(0.92) { i.put(hold(x, 100 * z, L), 0, z * 0.8, flip: j % 2 == 1) { Art.trees($0, 21 + j % 2, [0x3A7060, 0x56907A, 0x86B890], 26) } } } }
        for (n, q) in [(0.04, 27.0, 1), (0.062, 18, 2), (0.185, 24, 3), (0.335, 20, 1), (0.41, 27, 2), (0.645, 25, 3), (0.665, 17, 1), (0.81, 27, 2), (0.935, 25, 1), (0.957, 18, 3)].enumerated() where n % 3 != 1 { i.at(q.0 * L, 0) { Art.cycad(i, q.1, q.2) } }
        i.put(0.74 * L, 0, 1) { Art.nest($0) }
    }
    static func khunglongGround(_ i: Ink, _ L: Double, _ H: Double) {
        i.v(i.r(-4, -1, L + 8, H + 4), [0x6E9A4A, 0x5A7A3A]); wavy(i, L, H, H * 0.15, 1.6, 0.03, [0x9A6E48, 0x7E5638], 0xC8E08A); wavy(i, L, H, H * 0.42, 2.4, 0.012, [0x84583C, 0x5E3E2E], 0xC49A6A); wavy(i, L, H, H * 0.72, 2, 0.016, [0x5E4236, 0x3A2A28], 0x9A7458)
        specks(i, L, H, 900, [0xD0A87A, 0x3A2820, 0xA87E54], 0.4, 1.7, 0.4, flat: 0.7, y0: 0.2, 371)
        var x = 40.0, n = 0; while x < L - 20 { let y = H * (0.45 + 0.34 * hash(n, 374)); i.at(x, y, 1.15, rot: (hash(n, 375) - 0.5) * 1.2) { Art.fossil(i, n) }; x += 95 + 80 * hash(n, 376); n += 1 }
    }
    static func ferns(_ i: Ink, _ L: Double) { let n = Int((L - 40) / 34); for j in 0..<n where hash(j, 381) < 0.72 { i.at(20 + (Double(j) + 0.2 + 0.6 * hash(j, 382)) * (L - 40) / Double(n), 0.8, 0.55 + 0.4 * hash(j, 383)) { Art.fern(i, j % 3) } } }
    static func khunglongStill(_ i: Ink, _ L: Double, _ H: Double) { ferns(i, L) }

    static func khonggianSky(_ i: Ink, _ L: Double) {
        for j in 0..<Int(L / 16) { let x = hash(j, 391) * L, y = -8 - hash(j, 392) * 54, e = taper(x, L, 120) * (0.45 + 0.55 * hash(j, 393)), z = 0.5 + hash(j, 394); if j % 7 == 0 { i.glow(x, y, 5, 0xBFD8FF, 0.5 * e) }; i.f(oval(x, y, z, z), [0xFFFFFF, 0xBFD8FF, 0xFFE6B8][j % 3], e) }
        var p = Path(); p.move(to: pt(14, 3)); var x = 14.0; while x <= L - 14 { let e = min(1, min(x - 14, L - 14 - x) / 60); p.addLine(to: pt(x, 1.5 - e * (3.6 + 2.2 * sin(x * 0.021) + 1.2 * sin(x * 0.057 + 1)))); x += 3 }; p.addLine(to: pt(L - 14, 3)); p.closeSubpath()
        i.v(p, [0xF2F0F8, 0xA8A4BE]); i.clip(p) { for j in 0..<Int(L / 15) { let x = hash(j, 395) * L, r = 1.4 + 4.4 * hash(j, 396), y = 0.6 + 2 * hash(j, 397) - 2; i.f(oval(x, y, r, r * 0.34), 0x7E7A9A); i.f(oval(x + r * 0.12, y + r * 0.1, r * 0.8, r * 0.22), 0xC4C0D6) } }
        i.put(0.305 * L, -1.5, 0.96) { Art.lander($0) }; i.put(0.1 * L, -1.5, 1.04) { Art.dome($0) }; i.put(0.81 * L, -1.5, 0.98, flip: true) { Art.dome($0) }; i.put(0.338 * L, -1.5, 0.76) { Art.astronaut($0, flag: true) }
        i.v(i.r(0.4 * L - 13, -3, 26, 4, 1), [0x9AA2B8, 0x5A6078]); for d in [-10.0, 10] { i.l(0.4 * L + d, -3, 0.4 * L + d, -9, 0x7A8298, 1.1); i.f(oval(0.4 * L + d, -9.4, 1, 1), 0xFF6A5A) }
    }
    static func khonggianStill(_ i: Ink, _ L: Double, _ H: Double) { i.at(0.4 * L, -22, rot: -.pi / 4) { i.at(0, 18) { Art.cast(i, "rocket") } } }
    static func khonggianGround(_ i: Ink, _ L: Double, _ H: Double) {
        i.v(i.r(-4, -1, L + 8, H + 4), [0x2A2560, 0x171540, 0x0B0A24])
        for j in 0..<Int(L / 23) { let z = 34 + 66 * hash(j, 401); i.at(hash(j, 402) * L, hash(j, 403) * H, 1.8, 0.42) { i.glow(0, 0, z, [0x7A4AD8, 0x2A6ED0, 0xD0488E, 0x3AA0C0][j % 4], 0.34) } }
        specks(i, L, H, 1000, [0xFFFFFF, 0xBFD8FF, 0xFFE6B8], 0.3, 1.05, 0.75, 404)
    }
}

extension Stage {
    func phoco() {
        for (n, s) in Mural.silkSpots(units).enumerated() where n % 2 == 0 {
            let l = art("silk\(s.c)", Mural.silkBox, X(s.x / units), top + s.y * k, 0.86) { i in i.pixel(Mural.silkBox, 1.2) { Art.lantern($0, s.c) } }
            sampled(l, "transform.rotation.z", 5.7, off: hash(n, 3), 16) { 0.09 * sin($0 * 2 * .pi) }
            if n % 4 == 0 { pulse(X(s.x / units), top + (s.y + 7) * k, 16, s.c, 0, 0.45, 4.2 + 2 * hash(n, 4), hash(n, 5)) }
        }
    }
    func donglua() {
        for (n, x) in Mural.riceSpots(units).enumerated() {
            sprite("lua\(n % 3)", scaled(Mural.riceBox, k), X(x / units), top, frames: 10, every: 4.6, off: 1 - 0.37 * Double(n)) { g, u in g.withCGContext { c in c.scaleBy(x: self.k, y: self.k); Mural.rice(Ink(c: c), n % 3, u) } }
        }
    }
    func cyberpunk() {
        haze(4, 6, 30, 0.12, 9); let x = X(0.7)
        if !small {
            for (n, c) in [UInt32(0xFF2A6D), 0x00F0FF].enumerated() {
                let f = sprite("koibay\(n)", scaled(Art.koiFrame, k), x, top - 30 * k, frames: 12, every: 1.3) { g, u in g.withCGContext { m in m.scaleBy(x: self.k, y: self.k); Art.holoKoi(Ink(c: m), c, u) } }
                sampled(f, "position", 9, off: Double(n) * 0.5, 40) { let a = $0 * 2 * .pi; return CGPoint(x: x + 15 * self.k * cos(a), y: self.top - (30 - 7 * sin(a)) * self.k) }
                sampled(f, "transform.scale.x", 9, off: Double(n) * 0.5, 40) { max(-1, min(1, -sin($0 * 2 * .pi) * 7)) }
            }
            smoke(0.36 + 7 / units, -14, 16, 0xFFE0D0, 0.35, 5, 3.4, r0: 1, r1: 3)
        }
        for (n, t) in Mural.towers(units).enumerated() where n % 3 == 0 { pulse(X(t.x / units), top - (18 + 16 * hash(n, 6)) * k, 20, Art.neon[t.n % 5], 0.02, 0.4, 2.4 + 2 * hash(n, 7), hash(n, 8)) }
        weather(Air(height: -30, isMorning: false, kind: .rain))
        inBody { for n in 0..<5 {
            let c = Art.neon[n], y = top + h * [0.2, 0.36, 0.55, 0.72, 0.84][n], long = 70 * k
            let l = sprite("tia\(n)", CGRect(x: -long, y: -2 * k, width: long + 2 * k, height: 4 * k), 0, y) { g, _ in g.fill(box(-long, -0.5, long, 1), with: .linearGradient(Gradient(colors: [Color(hex: c, 0), Color(hex: c, 0.9)]), startPoint: pt(-long, 0), endPoint: .zero)); g.fill(oval(0, 0, 1.5 * self.k, 1.5 * self.k), with: .color(Color(hex: c))) }
            loop(l, "position.x", 16 - 1.8 * Double(n), off: hash(n, 9), [-10 * k, w + long])
        } }
        let l = group(CGRect(x: 0, y: 0, width: w, height: top)) { for j in 0..<6 {
            let r = CALayer(), W = (20 + 80 * hash(j, 13)) * k, x = radius + hash(j, 11) * (w - radius * 2 - W); r.backgroundColor = NSColor(Color(hex: Art.neon[j % 5], 0.8)).cgColor; r.frame = CGRect(x: x, y: top - (6 + 44 * hash(j, 12)) * k, width: W, height: (1 + 2 * hash(j, 14)) * k); into.addSublayer(r)
        } }
        l.opacity = 0; loop(l, "opacity", 9, off: 0.4, times: [0, 0.01, 0.018, 0.026, 0.034, 1], jump: true, [1.0, 0.0, 1.0, 0.0, 0.0]); loop(l, "position.x", 9, off: 0.4, times: [0, 0.018, 0.026, 1], jump: true, [0.0, 30 * k, 0.0])
    }
    func deche() {
        haze(4, 6, 20, 0.28); let flag = CGRect(x: -1, y: -3, width: 16, height: 13)
        for (n, q) in [(0.2 - 35.4 / units, 55.0, Mural.armies.blue), (0.2 + 35.4 / units, 55, Mural.armies.blue), (0.87, 55, Mural.armies.red)].enumerated() {
            sprite("pennon\(q.2)", scaled(flag, k), X(q.0), top - q.1 * k, frames: 14, every: 1.4, off: hash(n, 3)) { g, u in g.withCGContext { c in c.scaleBy(x: self.k, y: self.k); Art.banner(Ink(c: c), q.2, u * 2 * .pi) } }
        }
        guard !small else { return }
        pulse(X(0.105), top - 9 * k, 11, 0xFFF3B0, 0, 0.7, 3.3); let a = X(0.455), y0 = top - 28 * k, end = X(0.87) - 30 * k, k = k
        for isFull in [false, true] {
            let l = art(isFull ? "armL" : "armE", Art.armFrame, a + 1.8 * k, top - 15.7 * k, 0.9) { Art.arm($0, isFull) }
            loop(l, "transform.rotation.z", 7, times: [0, 0.05, 0.5, 0.88, 1], [-0.35, 1.55, 1.55, -0.35, -0.35])
            loop(l, "opacity", 7, times: [0, 0.045, 0.9, 1], jump: true, isFull ? [1.0, 0.0, 1.0] : [0.0, 1.0, 0.0])
        }
        func shot(_ v: Double) -> CGPoint { CGPoint(x: a + v * (end - a), y: y0 - (120 * v * (1 - v) * 0.28 - 14 * v) * k) }
        for j in 0..<5 {
            let r = 2.4 - 0.3 * Double(j), l = sprite("da\(j)", scaled(CGRect(x: -3, y: -3, width: 6, height: 6), k), a, y0) { g, _ in g.fill(oval(0, 0, r * k, r * k), with: .color(j == 0 ? Color(hex: 0x6E6A64) : Color(hex: 0xFF9A3A, 0.42 - 0.07 * Double(j)))) }
            sampled(l, "position", 7, 80) { shot(min(1, max(0, ($0 - 0.05) / 0.25 - Double(j) * 0.025))) }
            loop(l, "opacity", 7, times: [0, 0.055, 0.3, 1], jump: true, [0.0, 1.0, 0.0])
        }
        let dust = sprite("bui", scaled(CGRect(x: -20, y: -20, width: 40, height: 24), k), end, top - 13 * k) { g, _ in for j in 0..<9 { let q = Double(j) / 8 * .pi; g.fill(oval(cos(q) * 13 * k, -sin(q) * 13 * k, 3.4 * k, 3.4 * k), with: .color(Color(hex: j % 2 == 0 ? 0xD8CDB8 : 0x8A7E6E))) } }
        loop(dust, "transform.scale", 7, times: [0, 0.3, 0.42, 1], [0.2, 0.2, 1.2, 1.2]); loop(dust, "opacity", 7, times: [0, 0.299, 0.3, 0.42, 1], [0, 0, 0.9, 0, 0])
        for j in 0..<6 {
            let l = art("ten", CGRect(x: -10, y: -2, width: 12, height: 4), 0, 0) { i in i.l(-9, 0, 0, 0, 0x6E4A2C, 0.9); i.l(-2, 0, 0.6, 0, 0xF2F4F8, 1.5); i.f(poly([(-9, 0), (-10, -1.4), (-7, 0), (-10, 1.4)]), 0xC8322A) }
            let x0 = X(0.87) - 14 * k, D = -(0.2 + 0.05 * hash(j, 3)) * w, A = 5 + 3 * hash(j, 4), late = Double(j) * 0.014
            func at(_ t: Double) -> Double { min(1, max(0, (t - late) / 0.3)) }
            sampled(l, "position", 5.2, 80) { let v = at($0); return CGPoint(x: x0 + D * v, y: self.top - (40 + 4 * A * v * (1 - v) - 36 * v) * k) }
            sampled(l, "transform.rotation.z", 5.2, 80) { let v = at($0); return atan2(-(4 * A * (1 - 2 * v) - 36) * k, D) }
            loop(l, "opacity", 5.2, times: [0, late + 0.002, late + 0.3, 1], jump: true, [0.0, 1.0, 0.0])
        }
    }
    func khunglong() {
        haze(4, 4, 20, 0.22); let v = X(0.52), y = top - 41 * k
        pulse(v, y, 24, 0xFF6A2A, 0.1, 0.6, 3.7); smoke(0.52, -44, 20 * k, 0x6E5A62, 0.6, 6, 9, r0: 4, r1: 11)
        for j in 0..<10 {
            let a = (hash(j, 1) - 0.5) * 50, sec = 1.7 + 0.5 * hash(j, 3), R = 1.1 * k, l = sprite("lava\(j % 2)", CGRect(x: -R, y: -R, width: R * 2, height: R * 2), v, y) { g, _ in g.fill(oval(0, 0, R * 0.9, R * 0.9), with: .color(Color(hex: j % 2 == 0 ? 0xFFD060 : 0xFF6A2A))) }
            sampled(l, "position", sec, off: hash(j, 2), 12) { CGPoint(x: v + a * $0 * self.k, y: y - (34 * $0 - 46 * $0 * $0) * self.k) }; loop(l, "opacity", sec, off: hash(j, 2), [1, 1, 0])
        }
        let n = Int((units - 40) / 34)
        for j in 0..<n where hash(j, 381) < 0.72 { art("fern\(j % 3)\(Int(hash(j, 383) * 4))", Art.fernFrame, X((20 + (Double(j) + 0.2 + 0.6 * hash(j, 382)) * (units - 40) / Double(n)) / units), top + 0.8 * k, 0.55 + 0.1 * Double(Int(hash(j, 383) * 4))) { Art.fern($0, j % 3) } }
    }
    func khonggian() {
        for n in 0..<7 { pulse(X(0.08 + 0.13 * Double(n) + 0.04 * hash(n, 1)), top - (22 + 36 * hash(n, 2)) * k, 5, [0xFFFFFF, 0xBFD8FF, 0xFFE6B8][n % 3], 0, 0.9, 2.4 + 2 * hash(n, 3), hash(n, 4)) }
        let sec = 26.0, x = X(0.4), base = top - 4 * k, k = k
        func lift(_ t: Double) -> Double { let v = t / 0.4; return v < 0.18 ? 0 : pow((min(v, 1) - 0.18) / 0.82, 2) * 120 }
        let cloud = sprite("khoi", scaled(CGRect(x: -46, y: -12, width: 92, height: 16), k), x, base + 2 * k) { g, _ in for j in 0..<18 { let d = (hash(j, 1) - 0.5) * 2; g.fill(oval(d * 36 * k, (-1 - 3 * hash(j, 2)) * k, (4 + 5 * hash(j, 3)) * k, (2.4 + 2.4 * hash(j, 4)) * k), with: .color(.white.opacity(0.55))) } }
        loop(cloud, "transform.scale", sec, times: [0, 0.035, 0.12, 1], [0.15, 0.15, 1.1, 1.1]); loop(cloud, "opacity", sec, times: [0, 0.035, 0.05, 0.11, 0.24, 1], [0, 0, 0.95, 0.9, 0, 0])
        let ship = group(CGRect(x: 0, y: 0, width: w, height: bot)) {
            let fire = group(CGRect(x: 0, y: 0, width: w, height: bot)) {
                sprite("lua", scaled(CGRect(x: -22, y: -22, width: 44, height: 44), k), x, base - 1 * k) { g, _ in g.fill(oval(0, 0, 22 * k, 22 * k), with: .radialGradient(Gradient(colors: [Color(hex: 0xFFB04A, 0.85), Color(hex: 0xFFB04A, 0)]), center: .zero, startRadius: 0, endRadius: 22 * k)) }
                sprite("phut", scaled(CGRect(x: -5, y: -6, width: 10, height: 26), k), x, base - 2 * k, frames: 6, every: 0.36) { g, u in let H = 15 + 3 * sin(u * 2 * .pi + 0.2); for (r, c) in [(4.0, UInt32(0xFF7A2A)), (2.4, 0xFFE07A)] { g.fill(Path { $0.move(to: pt(-r * k, -3 * k)); $0.addQuadCurve(to: pt(0, H * r / 4 * k), control: pt(-r * k, H * 0.4 * k)); $0.addQuadCurve(to: pt(r * k, -3 * k), control: pt(r * k, H * 0.4 * k)); $0.closeSubpath() }, with: .color(Color(hex: c))) } }
            }
            loop(fire, "opacity", sec, times: [0, 0.035, 0.045, 0.4, 1], [0, 0, 1, 1, 0])
            art("tenlua", CGRect(x: -26, y: -40, width: 52, height: 44), x, base) { i in i.at(0, -17, 0.98, rot: -.pi / 4) { i.at(0, 18) { Art.cast(i, "rocket") } } }
        }
        sampled(ship, "position.y", sec, 160) { -lift($0) * k }; loop(ship, "opacity", sec, times: [0, 0.02, 0.2, 0.27, 1], [0, 1, 1, 0, 0])
        let streak = sprite("saobang", scaled(CGRect(x: -54, y: -14, width: 56, height: 16), k), 0, 0) { g, _ in g.stroke(Path { $0.move(to: .zero); $0.addLine(to: pt(-52 * k, -12 * k)) }, with: .linearGradient(Gradient(colors: [.white, .white.opacity(0)]), startPoint: .zero, endPoint: pt(-52 * k, -12 * k)), style: StrokeStyle(lineWidth: 1.6 * k, lineCap: .round)) }
        let y0 = top - 58 * k; loop(streak, "position", 21, times: [0, 0.04, 0.34, 0.38, 0.7, 0.74, 1],[CGPoint(x: X(0.2), y: y0), CGPoint(x: X(0.2) + 150 * k, y: y0 + 34 * k), CGPoint(x: X(0.62), y: y0), CGPoint(x: X(0.62) + 150 * k, y: y0 + 34 * k), CGPoint(x: X(0.44), y: y0), CGPoint(x: X(0.44) + 150 * k, y: y0 + 34 * k), CGPoint(x: X(0.2), y: y0)])
        loop(streak, "opacity", 21, times: [0, 0.02, 0.04, 0.34, 0.36, 0.38, 0.7, 0.72, 0.74, 1], [0, 1, 0, 0, 1, 0, 0, 1, 0, 0])
    }
}
