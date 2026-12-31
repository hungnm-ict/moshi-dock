import SwiftUI

struct Dots {
    var rows: [String]
    var colors: [Character: UInt32]
    var width: Int { rows.map(\.count).max() ?? 0 }
    var height: Int { rows.count }

    func draw(_ i: Ink, _ x: Double, _ y: Double, _ u: Double) {
        let left = x - Double(width) * u / 2, up = y - Double(height) * u
        i.crisp {
            for (r, row) in rows.enumerated() {
                var c = 0; let line = Array(row)
                while c < line.count {
                    guard let color = colors[line[c]] else { c += 1; continue }
                    var e = c; while e + 1 < line.count, line[e + 1] == line[c] { e += 1 }
                    i.f(box(left + Double(c) * u, up + Double(r) * u, Double(e - c + 1) * u, u), color); c = e + 1
                }
            }
        }
    }
    func frame(_ u: Double) -> CGRect { CGRect(x: -Double(width) * u / 2 - 1, y: -Double(height) * u - 1, width: Double(width) * u + 2, height: Double(height) * u + 2) }
}

extension Ink {
    func crisp(_ f: () -> Void) { c.saveGState(); c.setShouldAntialias(false); f(); c.restoreGState() }
    func cell(_ x: Double, _ y: Double, _ u: Double, _ color: UInt32, _ a: Double = 1) { f(box(x, y, u, u), color, a) }
}

enum Pixel {
    static let u = 1.6

    static func hero(_ n: Int, _ step: Int) -> Dots {
        let legs = step == 0 ? ["..pp.pp...", "..oo.oo..."] : [".pp...pp..", ".oo...oo.."], bodies: [[String]] = [
            ["...hhhh.f.", "..hHHHHhf.", "..hHHHHh..", "..hkskkk..", "..hssss...", "..bbbbb..w", ".lbbgbbs.w", ".lLbbbbs.w", ".llbbbb..y"],
            ["....hh....", "...hhhh...", "..hhHhhh..", ".hhhhhhhh.", "..sskssk..", "..ssssss.g", "..bbbbb.gw", ".sbbgbbs.y", "..bbbbbb.y"],
            ["...hhhh...", "..hhhhhh..", "..hhsssh..", "..hskssk..", "..hssss...", "..bbbbb.y.", ".sbbbbbs.y", ".qbbgbb..y", "..bbbbb.y."],
            ["..h....h..", "..hhhhhh..", "..hHHHHh..", "..hskssk..", "...ssss...", "..bbbbb..w", ".sbbgbbsww", "..bbbbb.ww", "..bbbbb..y"],
        ]
        let pal: [[Character: UInt32]] = [
            ["h": 0x8FA2B8, "H": 0xDCE6F0, "f": 0xE8443A, "b": 0x3F7FE0, "g": 0xFFD23F, "w": 0xEAF2FA, "y": 0xA8682E, "l": 0xC9A24A, "L": 0xFFE58A],
            ["h": 0x7A3FC4, "H": 0xFFD23F, "b": 0x9A5BE8, "g": 0x5FF0E0, "w": 0xC8FFFA, "y": 0x9A6232],
            ["h": 0x2F9A4A, "b": 0x55C060, "g": 0xFFD23F, "y": 0xB87838, "q": 0x8A5628],
            ["h": 0xD8683A, "H": 0xF2A65A, "b": 0xC8393A, "g": 0xFFD23F, "w": 0xC6D0DA, "y": 0x8A5628],
        ]
        var c = pal[n % 4]; c["s"] = 0xFFCF9E; c["k"] = 0x2A1E2E; c["p"] = 0x4A3A5E; c["o"] = 0x2A1E2E
        return Dots(rows: bodies[n % 4] + legs, colors: c)
    }
    static func slime(_ base: UInt32, _ dark: UInt32, _ light: UInt32, _ flat: Bool) -> Dots {
        let tall = ["....dddd....", "..ddggggdd..", ".dglggggggd.", ".dllgggggggd", "dglgkggkgggd", "dgggkggkgggd", "dggggggggggd", ".dddddddddd."], low = ["............", "............", "...dddddd...", ".ddggggggdd.", "dgllgggggggd", "dglgkggkgggd", "dggggggggggd", "dddddddddddd"]
        return Dots(rows: flat ? low : tall, colors: ["d": dark, "g": base, "l": light, "k": 0x1C1A24])
    }
    static let chest = Dots(rows: ["..dddddddddd..", ".dwwwwwwwwwwd.", "dwbbbbyybbbbwd", "dbbbbbyybbbbbd", "dyyyyykkyyyyyd", "dbbbbbyybbbbbd", "dbbbbbbbbbbbbd", "dbbbbbbbbbbbbd", "dddddddddddddd"], colors: ["d": 0x4A2614, "w": 0xE8A050, "b": 0xB86A2C, "y": 0xFFD23F, "k": 0x2A1E2E])
    static let torch = Dots(rows: ["..y..", ".yoy.", ".oro.", ".oro.", "..b..", "..b..", "..b..", "..b.."], colors: ["y": 0xFFF0A0, "o": 0xFFB030, "r": 0xF0602A, "b": 0x8A5A30])
    static let coin = Dots(rows: [".yyyy.", "ywwyyo", "ywyyyo", "ywyyyo", "yyyyoo", ".oooo."], colors: ["y": 0xFFD23F, "w": 0xFFF6B8, "o": 0xD08A1E])
    static let bat = [Dots(rows: ["d..........d", "ddd.d..d.ddd", "dddddddddddd", ".dddrddrddd.", "...dddddd...", ".....dd....."], colors: ["d": 0x5A3A8A, "r": 0xFF5A5A]), Dots(rows: ["............", "....d..d....", "..dddddddd..", "ddddrddrdddd", "ddd.dddd.ddd", "d....dd....d"], colors: ["d": 0x5A3A8A, "r": 0xFF5A5A])]
    static func pig(_ step: Int) -> Dots { Dots(rows: ["............ppppp", ".ppppppppppppkppk", ".pppppppppppppddp", "wppppppppppppdkkd", ".pppppppppppppppp", ".qqqqqqqqqqqqqqqq", step == 0 ? ".qq.qq....qq.qq.." : "..qq.qq..qq.qq...", step == 0 ? ".ee.ee....ee.ee.." : "..ee.ee..ee.ee..."], colors: ["p": 0xF5A8A8, "q": 0xDB8A8C, "w": 0xDB8A8C, "k": 0x3A2630, "d": 0xD0797E, "e": 0xB8686E]) }
    static func sheep(_ step: Int) -> Dots { Dots(rows: ["............wwww.", ".wwwwwwwwwwwwwwww", "wwwwwwwwwwwwwsskk", "wwvwwwvwwwvwwssss", "wwwwwwwwwwwwwsspp", "wvwwwvwwwvwww....", "vvvvvvvvvvvvv....", step == 0 ? ".ss.ss...ss.ss..." : "..ss.ss.ss.ss....", step == 0 ? ".ss.ss...ss.ss..." : "..ss.ss.ss.ss...."], colors: ["w": 0xF7F5EE, "v": 0xD8D5CA, "s": 0xD9B49A, "k": 0x2A2226, "p": 0xE8A0A0]) }
    static func cow(_ step: Int) -> Dots { Dots(rows: [".............g..g", ".bbbwwbbbbbbbbbbb", "bbbwwwwbbbwwbbwkb", "bbbwwwbbbwwwbbbbb", "bbbbbbbbbbwwbqqqq", "bbbwwbbbbbbbbqkkq", ".bbwwbbbbbbb.....", step == 0 ? ".bb.bb...bb.bb..." : "..bb.bb.bb.bb....", step == 0 ? ".kk.kk...kk.kk..." : "..kk.kk.kk.kk...."], colors: ["b": 0x4A3428, "w": 0xEFEAE0, "g": 0xC9C2B4, "k": 0x1E1614, "q": 0xC8AFA4]) }
    static let bunny = Dots(rows: ["......w.w", "......w.w", "......wpw", "..wwwwwkw", ".wwwwwwww", "wwwwwwww.", ".wwwwwww.", ".vv...vv."], colors: ["w": 0xF7F1E8, "v": 0xD6CCBE, "p": 0xF0A8A8, "k": 0x2A2226])

    static func cloud(_ w: Int, _ s: Int) -> Dots {
        let n = 3; return Dots(rows: (0..<n).map { r in let cut = [w / 4, w / 10, 0][r] + Int(hash(r, s) * Double(w) / 10); return String(repeating: ".", count: cut) + String(repeating: r == n - 1 ? "v" : "w", count: max(2, w - cut * 2)) + String(repeating: ".", count: cut) }, colors: ["w": 0xFFFFFF, "v": 0xDCEBF6])
    }
}

extension Mural {
    static func texture(_ i: Ink, _ x: Double, _ y: Double, _ u: Double, _ n: Int, _ m: Int, _ f: (Int, Int) -> UInt32) {
        for r in 0..<m { var c = 0; while c < n { let color = f(c, r); var e = c; while e + 1 < n, f(e + 1, r) == color { e += 1 }; i.f(box(x + Double(c) * u, y + Double(r) * u, Double(e - c + 1) * u, u), color); c = e + 1 } }
    }
    static func pick(_ cs: [UInt32], _ v: Double) -> UInt32 { cs[min(cs.count - 1, Int(v * Double(cs.count)))] }

    static let dirt: [UInt32] = [0x79553A, 0x8A6444, 0x6B4A32, 0x93704E], stone: [UInt32] = [0x7C7F84, 0x8B8E93, 0x6E7176, 0x83868B], grass: [UInt32] = [0x63A83E, 0x74BC4A, 0x559636, 0x82C856]

    private static let ore: Set<Int> = [18, 19, 13, 42, 37, 38, 46, 51]
    static func khoivuongGround(_ i: Ink, _ L: Double, _ H: Double) {
        let u = 2.25, b = u * 8; i.f(i.r(0, 0, L, H), stone[0])
        i.crisp {
            for col in 0...Int(L / b) { for row in 0...Int(H / b) {
                let x = Double(col) * b, y = Double(row) * b, s = col * 37 + row * 7, z = hash(col, row + 900), deep = row >= 2 || row == 1 && z < 0.3
                let gem: UInt32? = !deep ? nil : z > 0.93 ? 0x5DECE4 : z > 0.86 ? 0xFFD94A : z > 0.78 ? 0xE0A88A : z > 0.7 ? 0x2C2E32 : z > 0.67 ? 0xE83A2E : nil
                texture(i, x, y, u, 8, 8) { c, r in
                    let v = hash(c + r * 8, s)
                    if row == 0 { let edge = 2 + Int(hash(c, s) * 2.6); if r < edge { return pick(grass, v) }; return pick(dirt, v) }
                    if !deep { return pick(dirt, v) }
                    if let gem, ore.contains(c + r * 8) { return gem }
                    return pick(stone, hash(c / 2 + r * 5, s))
                }
                i.f(box(x, y, b, 0.5), 0xFFFFFF, 0.07); i.f(box(x, y, 0.5, b), 0x000000, 0.12)
            } }
        }
        i.v(i.r(0, 0, L, H), [0x101418, 0x101418, 0x101418], [0.02, 0.24, 0.42])
    }
    static func oak(_ i: Ink, _ x: Double, _ u: Double, _ tall: Int, _ s: Int, birch: Bool = false) {
        let b = u * 4, leaf: [UInt32] = birch ? [0x7FB455, 0x92C566, 0x6BA046] : [0x3F8A34, 0x4F9E3E, 0x31742A]
        i.crisp {
            for r in 0..<tall { texture(i, x - b / 2, 1 - Double(r + 1) * b, u, 4, 4) { c, q in birch ? (hash(c + q * 4, r + s) < 0.2 ? 0x3A3A38 : 0xE6E4DA) : pick([0x6E5032, 0x5C4228, 0x7C5C3A], hash(c, r + s)) } }
            let top = 1 - Double(tall) * b; for (dy, half) in [(0.0, 2.5), (-1, 2.5), (-2, 1.5), (-3, 0.5)] { texture(i, x - half * b, top + (dy - 0.4) * b, u, Int(half * 8), 4) { c, q in pick(leaf, hash(c + q * 21, s + Int(-dy) * 5)) } }
        }
    }
    static func khoivuongSky(_ i: Ink, _ L: Double) {
        let b = 6.6
        i.crisp {
            i.f(box(L * 0.505, -61, 17, 17), 0xFFE36E); i.f(box(L * 0.505 + 2.4, -58.6, 12.2, 12.2), 0xFFF6C0)
            for layer in 0..<2 { let cs: [UInt32] = layer == 0 ? [0x8FB8A0, 0x86B098] : [0x6FAE4C, 0x66A345], side: UInt32 = layer == 0 ? 0x7FA794 : 0x7A5A3C, H = layer == 0 ? 38.0 : 21; var col = 4; while Double(col + 1) * b < L - 24 { let x = Double(col) * b, q = layer == 0 ? 0.011 : 0.019, e = taper(x, L, 220), h = max(1, (H * e * (0.5 + 0.34 * sin(x * q + Double(layer) * 2) + 0.16 * sin(x * q * 2.7 + 1)) / b).rounded()); i.f(box(x, 1 - h * b, b + 0.2, h * b), side); i.f(box(x, 1 - h * b, b + 0.2, b * 0.55), cs[col % 2]); col += 1 } }
        }
        for (u, z, t, s, w) in [(0.07, 1.55, 3, 1, false), (0.115, 1.3, 2, 2, true), (0.215, 1.65, 3, 3, false), (0.42, 1.5, 3, 4, true), (0.465, 1.6, 2, 5, false), (0.62, 1.7, 3, 6, false), (0.76, 1.35, 3, 7, true), (0.8, 1.6, 2, 8, false), (0.915, 1.5, 3, 9, false)] { oak(i, L * u, z, t, s, birch: w) }
        i.at(L * 0.32, 1) { i.crisp {
            let q = 5.4; for r in 0..<4 { for c in 0..<8 { texture(i, Double(c) * q - q * 4, -Double(r + 1) * q, q / 4, 4, 4) { a, d in let log = c == 0 || c == 7; if log { return pick([0x6E5032, 0x5C4228], hash(a, c)) }; return d == 3 ? 0x8E6C40 : pick([0xB98F58, 0xC49A62, 0xAD844E], hash(c + d, r)) } } }
            for r in 0..<5 { let half = Double(5 - r) * q; i.f(box(-half, -4 * q - Double(r + 1) * q * 0.72, half * 2, q * 0.74), r % 2 == 0 ? 0x8A5A34 : 0x7A4C2A) }
            i.f(box(-q * 2.5, -3 * q, q * 1.5, q * 1.5), 0xBDE6F6); i.f(box(-q * 1.8, -3 * q, 0.8, q * 1.5), 0x8E6C40); i.f(box(q * 1.4, -3 * q, q * 1.5, q * 1.5), 0xFFE9A0); i.f(box(q * 2.1, -3 * q, 0.8, q * 1.5), 0x8E6C40)
            i.f(box(-q * 0.6, -2 * q, q * 1.2, q * 2), 0x5C4228); i.f(box(q * 0.24, -1.1 * q, 1, 1), 0xFFE36E); i.f(box(q * 1.5, -8.4 * q, q * 0.9, q * 2.6), 0x7C7F84)
        } }
        i.crisp { for j in 0..<Int(L / 17) { let x = 34 + (L - 68) * hash(j, 71), c: UInt32 = [0xF0443A, 0xFFD94A, 0x74BC4A, 0xF7F5EE][j % 4]; i.f(box(x, -4, 1, 5), 0x4F9E3E); i.f(box(x - 1, -6, 3, 2.4), c); if j % 4 == 2 { i.f(box(x - 2, -3, 1, 4), 0x4F9E3E); i.f(box(x + 2, -3.6, 1, 4.6), 0x74BC4A) } } }
    }

    static let hollows = [0.09, 0.27, 0.45, 0.63, 0.81, 0.94]
    static func longdatGround(_ i: Ink, _ L: Double, _ H: Double) {
        let u = 1.7, n = Int(L / u) + 1, m = Int(H / u) + 1
        func cave(_ c: Int, _ r: Int) -> Double {
            let x = Double(c) * u, y = Double(r) * u, rough = 0.22 * hash(c / 2, r / 2); var best = 9.0
            for (j, z) in hollows.enumerated() {
                let cx = L * z, wide = 30 + 9 * hash(j, 6), dx = (x - cx) / wide, floor = 53 + 1.5 * sin(x * 0.2), roof = 34 + 4 * sin(x * 0.13 + Double(j)), dy = y > 45 ? (y - 45) / (floor - 45) : (45 - y) / (45 - roof)
                best = min(best, pow(abs(dx), 3) + pow(abs(dy), 2) + rough)
                let end = cx + wide * 2.6, line = 47 + 5 * sin((x - cx) * 0.045); if x > cx, x < end { best = min(best, pow((y - line) / 4.4, 2) + rough) }
            }
            return best
        }
        i.crisp { texture(i, 0, 0, u, n, m) { c, r in
            let v = hash(c, r + 300), y = Double(r) * u, edge = 2.4 + 1.6 * hash(c / 2, 3), line = H * 0.5 + 5 * sin(Double(c) * 0.05) + 3 * sin(Double(c) * 0.13)
            if y < edge { return pick([0x3FC25A, 0x2FA84A, 0x5BD86E], v) }
            if y > 24 { let z = cave(c, r); if z < 1 { return pick([0x3A2923, 0x32231E, 0x432F27], hash(c / 3, r / 3)) }; if z < 1.32 { return pick([0x5A5058, 0x4F474F], v) } }
            let ore = hash(c / 3 + 7, r / 3 + 50); if y > 18, ore > 0.965, v > 0.25 { return pick([0xF5B83C, 0xE8743A, 0x9FC8E8, 0xC05AE0], hash(c / 3, r / 3 + 77)) }
            return y < line ? pick([0x976B4B, 0x8A6043, 0xA5785A], hash(c / 2, r / 2)) : pick([0x7F8088, 0x74757E, 0x8A8B93], hash(c / 2, r / 2 + 9))
        } }
        i.v(i.r(0, 0, L, H), [0x141018, 0x141018, 0x141018], [0.02, 0.2, 0.34])
        for (j, z) in hollows.enumerated() { i.glow(L * z, 41, 26, 0xFFB04A, 0.42); Pixel.torch.draw(i, L * z, 47, 1.2); if j % 2 == 0 { Pixel.chest.draw(i, L * z + 17, 54, 0.8) } }
    }
    static func longdatSky(_ i: Ink, _ L: Double) {
        let u = 2.2
        i.crisp {
            for (layer, spec) in [(42.0, 0.010, UInt32(0x9CC6DE), UInt32(0x8AB8D4)), (27, 0.017, 0x5FAE8A, 0x4F9C7A)].enumerated() { var c = 9; while Double(c + 1) * u < L - 20 { let x = Double(c) * u, h = (spec.0 * taper(x, L, 220) * (0.52 + 0.32 * sin(x * spec.1 + Double(layer)) + 0.16 * sin(x * spec.1 * 3.1)) / u).rounded() * u; i.f(box(x, 1 - h, u + 0.2, h), spec.2); i.f(box(x, 1 - h, u + 0.2, u * 2), spec.3); c += 1 } }
            for (j, a) in [(0.065, 15), (0.105, 19), (0.2, 14), (0.235, 21), (0.43, 17), (0.47, 13), (0.58, 20), (0.62, 15), (0.78, 18), (0.82, 14), (0.91, 19)].enumerated() {
                let x = L * a.0, t = 1.7; for r in 0..<a.1 { i.f(box(x - t, 1 - Double(r + 1) * t, t * 2, t), r % 3 == 0 ? 0x7A4F36 : 0x96664A) }; i.f(box(x + t, 1 - Double(a.1 / 2) * t, t * 2, t), 0x96664A)
                let top = 1 - Double(a.1) * t; for r in 0..<8 { let half = [2.0, 4, 5, 6, 6, 6, 5, 3][r]; for c in 0..<Int(half * 2) { i.cell(x + (Double(c) - half) * t, top - 6 * t + Double(r) * t, t + 0.1, pick([0x3FC25A, 0x2FA84A, 0x5BD86E, 0x249040], hash(c + r * 13, j) * (r > 4 ? 0.7 : 1))) } }
            }
            let q = 2.0; i.c.saveGState(); i.c.translateBy(x: L * 0.335, y: 1)
            for r in 0..<11 { for c in 0..<26 { let edge = c < 2 || c > 23; i.cell(Double(c - 13) * q, -Double(r + 1) * q, q + 0.1, edge ? pick([0x6E4630, 0x5E3A28], hash(r, c)) : r % 3 == 2 ? 0x8E5E3E : pick([0xB07C52, 0xA87449], hash(c / 4, r / 3))) } }
            for r in 0..<7 { let half = Double(16 - r * 2); i.f(box(-half * q, -Double(12 + r) * q, half * 2 * q, q), r % 2 == 0 ? 0xC4503A : 0xA83E30) }
            i.f(box(-9 * q, -9 * q, 5 * q, 4 * q), 0xFFE08A); i.f(box(-6.7 * q, -9 * q, 0.6 * q, 4 * q), 0x6E4630); i.f(box(4 * q, -9 * q, 5 * q, 4 * q), 0xFFE08A); i.f(box(6.2 * q, -9 * q, 0.6 * q, 4 * q), 0x6E4630); i.f(box(-1.6 * q, -7 * q, 3.4 * q, 7 * q), 0x5E3A28); i.f(box(0.8 * q, -4 * q, 0.6 * q, 0.6 * q), 0xFFD94A)
            i.c.restoreGState()
            for j in 0..<Int(L / 15) { let x = 32 + (L - 64) * hash(j, 81), c: UInt32 = [0xFFE05A, 0xF07AB8, 0x5FA8F0][j % 3]; i.f(box(x, -3, 1.4, 4), 0x2FA84A); i.f(box(x - 1.4, -5.4, 4.2, 2.6), c); i.f(box(x, -4.8, 1.4, 1.4), 0xFFF6D0) }
        }
        Pixel.chest.draw(i, L * 0.52, 1, 1.35)
    }

    static func anhhungGround(_ i: Ink, _ L: Double, _ H: Double) {
        let u = 2.0, n = Int(L / u) + 1, m = Int(H / u) + 1
        i.crisp { texture(i, 0, 0, u, n, m) { c, r in
            if r < 2 { return pick([0x8BE05A, 0x7AD04C], hash(c / 2, r)) }; if r < 4 { return hash(c / 2, 5) > 0.45 || r == 2 ? 0x4FAE3E : 0x4A3E78 }
            let row = (r - 4) / 6, q = (r - 4) % 6, s = (c + (row % 2 == 0 ? 0 : 7)) % 14, id = (c + (row % 2 == 0 ? 0 : 7)) / 14, z = hash(id, row + 40)
            if q == 5 || s == 13 { return 0x342B5C }; if q == 0 || s == 0 { return z > 0.82 ? 0x8E7CC8 : 0x74659E }
            return z > 0.82 ? 0x7666AE : z < 0.14 ? 0x4F5E8E : 0x5C4E8A
        } }
        i.v(i.r(0, 0, L, H), [0x1A1438, 0x1A1438, 0x1A1438], [0, 0.18, 0.38])
    }
    static func pixelCastle(_ i: Ink) {
        let u = 2.0; func q(_ x: Double, _ y: Double, _ w: Double, _ h: Double, _ c: UInt32) { i.f(box(x * u, -y * u, w * u, h * u), c) }
        for (x, w, h) in [(-19.0, 7.0, 17.0), (12, 7, 17), (-6, 12, 21)] { q(x, h, w, h + 0.5, 0xB9B4D8); q(x + w - 2, h, 2, h + 0.5, 0x8E88B8); var c = 0.0; while c < w { q(x + c, h + 2, 1.6, 2.2, 0xD6D2EE); c += 2.7 }; q(x + w / 2 - 1, h - 5, 2, 3, 0x3A2E5E) }
        q(-13, 11, 26, 11.5, 0xA49EC8); var c = -13.0; while c < 13 { q(c, 13, 2, 2.2, 0xD6D2EE); c += 4 }; q(-3, 8, 6, 8.5, 0x3A2E5E); q(-2, 9, 4, 1, 0x3A2E5E); q(-2, 7, 4, 7.5, 0x7A4A2C); q(-0.2, 7, 0.5, 7.5, 0x4A2E1E)
        for (x, h, f) in [(-15.5, 19.0, UInt32(0xE8443A)), (15.5, 19, 0x3F7FE0), (0, 23, 0xFFC23A)] { for r in 0..<5 { let half = 4.6 - Double(r) * 0.95; q(x - half, h + Double(r) * 1.1, half * 2, 1.2, f) }; q(x - 0.2, h + 7.6, 0.4, 3, 0x4A3E78); q(x, h + 7.6, 2.6, 1.5, f) }
    }
    static func anhhungSky(_ i: Ink, _ L: Double) {
        i.crisp {
            for (layer, spec) in [(34.0, 0.013, UInt32(0x8FA6E8)), (19, 0.021, 0x5FB868)].enumerated() { let u = 2.0; var c = 10; while Double(c + 1) * u < L - 20 { let x = Double(c) * u, h = (spec.0 * taper(x, L, 200) * (0.56 + 0.3 * sin(x * spec.1 + Double(layer) * 2) + 0.14 * sin(x * spec.1 * 2.9)) / u).rounded() * u; i.f(box(x, 1 - h, u + 0.1, h), spec.2); i.f(box(x, 1 - h, u + 0.1, u), layer == 0 ? 0xB4C6F8 : 0x7AD47C); c += 1 } }
            i.at(L * 0.3, 1) { pixelCastle(i) }
            for (j, a) in [(0.07, 1.0), (0.1, 0.8), (0.19, 0.95), (0.42, 1.05), (0.455, 0.8), (0.6, 1), (0.73, 0.85), (0.76, 1.1), (0.9, 1), (0.93, 0.8)].enumerated() { let x = L * a.0, u = 1.9 * a.1; i.f(box(x - u, -6 * u, u * 2, 6 * u + 1), 0x8A5628); for r in 0..<9 { let half = [1.0, 2, 3, 2.5, 3.5, 4.5, 4, 5, 6][r]; i.f(box(x - half * u, -(15 - Double(r)) * u, half * 2 * u, u + 0.1), r % 3 == 2 ? 0x258A52 : j % 2 == 0 ? 0x3CB464 : 0x2FA05A); i.f(box(x - half * u, -(15 - Double(r)) * u, half * 0.7 * u, u + 0.1), 0x6ADC86) } }
            let u = 2.0; for r in 0..<20 {
                let o = r < 13 ? 10.0 : [9.0, 9, 8, 7, 6, 4, 2][r - 13]
                for c in Int(-o)..<Int(o) {
                    let a = Double(c) + 0.5, b = Double(r) - 7.5, d = (a * a + b * b).squareRoot(), inner = abs(a) < o - 3 && r < 17
                    let swirl = d + 1.5 * sin(atan2(b, a) * 3 + d * 0.9), color = inner ? pick([0xF0DCFF, 0xC48CF8, 0x8E50DC, 0x5A2EA8, 0x361C70], min(0.99, max(0, swirl) / 10)) : pick([0x74659E, 0x8878B4, 0x64568C, 0x9A8CD0], hash(c / 2 + (r / 2 % 2), r / 2))
                    i.cell(L * 0.6775 + Double(c) * u, 1 - Double(r + 1) * u, u + 0.1, color)
                }
            }
        }
        i.glow(L * 0.6775, -14, 22, 0xB06CFF, 0.5)
        Pixel.chest.draw(i, L * 0.86, 1, 1.55); Pixel.coin.draw(i, L * 0.86 + 17, 1, 1); Pixel.coin.draw(i, L * 0.86 + 24, 1, 0.8)
        Pixel.torch.draw(i, L * 0.6775 - 28, -4, 1.4); Pixel.torch.draw(i, L * 0.6775 + 28, -4, 1.4)
    }

    static func hamquyGround(_ i: Ink, _ L: Double, _ H: Double) {
        i.v(i.r(0, 0, L, H), [0x35211C, 0x21130F, 0x120908]); var y = 0.0, r = 0
        while y < H { let h = 13 + 3 * hash(r, 2); var x = -hash(r, 3) * 40, n = 0; while x < L { let w = 26 + 26 * hash(n, r + 20), p = i.r(x + 0.7, y + 0.7, w - 1.4, h - 1.4, 1.6), z = hash(n, r + 60); i.v(p, z < 0.3 ? [0x4A2E27, 0x2C1A16] : z < 0.7 ? [0x3E2621, 0x261613] : [0x35201C, 0x1E110F]); i.l(x + 2, y + 1.3, x + w - 2.4, y + 1.3, 0x8A5A48, 0.5, 0.4); if z > 0.72 { i.s("M\(x + w * 0.3) \(y + 1) l\(w * 0.08) \(h * 0.35) l\(-w * 0.05) \(h * 0.25) l\(w * 0.1) \(h * 0.3)", 0x0C0605, 0.6, 0.9) }; x += w; n += 1 }; y += h; r += 1 }
        for (j, u) in [0.12, 0.31, 0.52, 0.74, 0.9].enumerated() {
            for (part, reach) in [(0, 1.0), (1, 0.55)] {
                var p = Path(); let n = 13, W = (74 + 26 * hash(j, 4)) * reach, x0 = L * u - W / 2 + Double(part) * 18
                for q in 0...n { let t = Double(q) / Double(n), rise = sin(t * .pi) * (9 + 7 * hash(j, part + 7)), jag = (hash(q, j * 3 + part) - 0.5) * 6, z = pt(x0 + W * t + (hash(q, j + 20) - 0.5) * 4, H + 2 - rise - jag * sin(t * .pi)); if q == 0 { p.move(to: z) } else { p.addLine(to: z) } }
                i.s(p, 0xFF4A16, 5 * reach, 0.18); i.s(p, 0xFF6A1E, 1.7 * reach, 0.75); i.s(p, 0xFFD66A, 0.55, 0.95 * reach)
            }
        }
        i.v(i.r(0, 0, L, H), [0x000000, 0x5A1206], [0, 0.22])
    }
    static func candle(_ i: Ink, _ x: Double, _ h: Double) { i.v(i.r(x - 1.3, -h, 2.6, h + 1, 0.5), [0xF2E2BE, 0xB8986A]); i.f(oval(x - 0.8, -h + 1.6, 0.6, 2), 0xFFF6DC); i.l(x, -h, x, -h - 1.2, 0x2A1A14, 0.4) }
    static func gothic(_ i: Ink, _ x: Double, _ w: Double, _ h: Double, _ s: Int) {
        let st: [UInt32] = [0x5E4A48, 0x2E2224]; i.at(x, 0) {
            i.v(i.r(-w / 2, -h, w, h + 1), st); i.v("M\(-w / 2 - 1.2) \(-h) L0 \(-h - w * 1.15) L\(w / 2 + 1.2) \(-h) Z", [0x4A3A40, 0x221A20]); i.l(0, -h - w * 1.1, 0, -h - w * 1.1 - 4, 0x8A6A5A, 0.6); i.l(-1.2, -h - w * 1.1 - 2.4, 1.2, -h - w * 1.1 - 2.4, 0x8A6A5A, 0.5)
            i.arch(-w * 0.2, -h * 0.42, w * 0.4, h * 0.36, 0xFF7A2A, frame: 0x8A6E66); i.l(0, -h * 0.42, 0, -h * 0.76, 0x2E2224, 0.5); i.l(-w * 0.2, -h * 0.55, w * 0.2, -h * 0.55, 0x2E2224, 0.4)
            for j in 0..<9 { i.f(i.r((hash(j, s) - 0.5) * w * 0.9 - 1, -h * hash(j, s + 1), 2.4, 1, 0.3), 0x8A7068, 0.3) }; for d in [-1.0, 1] { i.v("M\(d * w / 2 - 0.9) \(-h + 1) L\(d * w / 2) \(-h - 6) L\(d * w / 2 + 0.9) \(-h + 1) Z", st) }
        }
    }
    static func hamquySky(_ i: Ink, _ L: Double) {
        i.v(range(L, 26, 1.9), [0x4A2A2C, 0x241416])
        for (u, w, h, s) in [(0.115, 11.0, 24.0, 1), (0.145, 15, 34, 2), (0.175, 10, 21, 3), (0.285, 12, 26, 4), (0.71, 12, 25, 5), (0.825, 10, 22, 6), (0.855, 15, 33, 7), (0.885, 11, 25, 8)] { gothic(i, L * u, w, h, s) }
        i.at(L * 0.5, 0) {
            i.glow(0, -18, 46, 0xFF3A12, 0.4); let st: [UInt32] = [0x74584E, 0x32231F]
            i.v("M-30 1 L-30 -30 L-22 -46 L-19 -52 L-16 -44 L0 -56 L16 -44 L19 -52 L22 -46 L30 -30 L30 1 Z", st); i.s("M-30 -30 L-22 -46 L-19 -52 L-16 -44 L0 -56 L16 -44 L19 -52 L22 -46 L30 -30", 0xB08A72, 0.7, 0.8)
            for (a, c) in [(18.0, UInt32(0x4A342E)), (15.6, 0x8A6A58), (13.6, 0x2A1A18)] { i.arch(-a, 1, a * 2, a * 2.5, c) }; i.c.saveGState(); i.c.addPath(Path { p in p.move(to: pt(-12, 1)); p.addLine(to: pt(-12, -15)); p.addQuadCurve(to: pt(0, -30), control: pt(-11, -26)); p.addQuadCurve(to: pt(12, -15), control: pt(11, -26)); p.addLine(to: pt(12, 1)); p.closeSubpath() }.cgPath); i.c.clip(); i.v(i.r(-13, -31, 26, 33), [0x8A1408, 0xE8420E, 0xFFC04A]); i.glow(0, 0, 18, 0xFFF0A0, 0.8); i.c.restoreGState()
            for x in stride(from: -9.0, through: 9, by: 4.5) { i.l(x, 1, x, -25 + abs(x) * 0.6, 0x1A0E0C, 0.9) }; for y in [-6.0, -14] { i.l(-12, y, 12, y, 0x1A0E0C, 0.7) }
            i.at(0, -39) { i.v("M-5 -3 C-5 -8 5 -8 5 -3 C5 -0.6 3.4 0 3 2.8 L-3 2.8 C-3.4 0 -5 -0.6 -5 -3 Z", [0xF0E2C8, 0xA88E6E]); i.f(oval(-2, -2.4, 1.4, 1.5), 0x3A0E08); i.f(oval(2, -2.4, 1.4, 1.5), 0x3A0E08); i.f(oval(-2, -2.2, 0.6, 0.6), 0xFF5A1E); i.f(oval(2, -2.2, 0.6, 0.6), 0xFF5A1E); for x in [-1.8, -0.6, 0.6, 1.8] { i.l(x, 0.8, x, 2.6, 0x3A2418, 0.3) }; i.v("M-4.4 -5.6 C-9 -6 -11 -10 -9.6 -13.6 C-8.6 -10 -6.4 -8.6 -3 -7.4 Z", [0xD8C09A, 0x7A5E42]); i.v("M4.4 -5.6 C9 -6 11 -10 9.6 -13.6 C8.6 -10 6.4 -8.6 3 -7.4 Z", [0xD8C09A, 0x7A5E42]) }
            for d in [-1.0, 1] { i.at(d * 38, 0) { i.v(i.r(-3.6, -20, 7.2, 21, 0.6), st); i.v(i.r(-5, -23, 10, 3.4, 0.6), [0x9A7A68, 0x4A342E]); i.v("M-5 -23 L-6.4 -27 L6.4 -27 L5 -23 Z", [0x5A4A44, 0x2A1E1C]) } }
        }
        for (u, hs) in [(0.225, [5.0, 8, 4]), (0.245, [7.0, 4]), (0.37, [6.0, 9, 5]), (0.63, [8.0, 5, 6]), (0.77, [5.0, 7])] { for (j, h) in hs.enumerated() { candle(i, L * u + Double(j) * 4.4, h) } }
        for (a, b) in [(0.305, 0.4), (0.6, 0.69)] { var x = L * a; while x < L * b { i.l(x, 1, x, -11, 0x1E1618, 0.9); i.f(poly([(x - 1.1, -11), (x, -14.4), (x + 1.1, -11)]), 0x1E1618); x += 5 }; i.l(L * a, -8.6, L * b, -8.6, 0x1E1618, 0.8); i.l(L * a, -2.4, L * b, -2.4, 0x1E1618, 0.8) }
        for (u, H, d) in [(0.205, 25.0, 1.0), (0.42, 22, -1), (0.59, 24, 1), (0.79, 26, -1)] { i.at(L * u, 1) { i.v(ribbon([(pt(0, 0), 1.7), (pt(d * 1.6, -H * 0.45), 1.1), (pt(d * 0.4, -H), 0.3)]), [0x3A2A2A, 0x1C1214]); for (a, e, q) in [(0.4, 9.0, 1.0), (0.55, -8, -1), (0.72, 6, 1), (0.8, -5, -1)] { i.s("M\(d * 1.2) \(-H * a) Q\(e * 0.6 * d) \(-H * a - 2) \(e * d) \(-H * a - 7) M\(e * 0.7 * d) \(-H * a - 4) l\(q * 3 * d) -0.6", 0x2A1C1E, 0.7) } } }
        for d in [0.0, 1] { orb(i, d == 0 ? 40 : L - 40, d == 0 ? [0xFF6A4A, 0xC8141A, 0x4A0408] : [0x7AC8FF, 0x1E54D8, 0x081048]) }
        i.v(i.r(26, -1.6, L - 52, 3, 0.8), [0x8A6A58, 0x3E2A24])
    }
    static func orb(_ i: Ink, _ x: Double, _ cs: [UInt32]) {
        i.at(x, -14.6) { i.glow(0, 0, 25, cs[1], 0.45); i.f(oval(0, 0, 13.6, 13.6), 0x140C0A); i.v(oval(0, 0, 12, 12), [cs[0], cs[1], cs[2]]); i.clip(oval(0, 0, 12, 12)) { i.v(SVG.path("M-13 -5 Q-6 -8 0 -5 Q6 -2 13 -5 L13 -13 L-13 -13 Z"), [0x140C0A, 0x140C0A], [0.75, 0.3]) }; i.f(oval(-4.4, -6, 3.8, 2.2), 0xFFFFFF, 0.55); i.f(oval(-6.6, -1.4, 1, 1.8), 0xFFFFFF, 0.25); i.s(oval(0, 0, 13, 13), 0xC8A05A, 1.5); i.s(oval(0, 0, 14.2, 14.2), 0x4A3218, 0.7)
            i.v("M-15 15.6 C-17 8 -15.4 3 -11.6 0.8 C-13 6 -10.4 11.6 -4 13.6 L4 13.6 C10.4 11.6 13 6 11.6 0.8 C15.4 3 17 8 15 15.6 Z", [0xD8B46A, 0x6A4620]); for d in [-1.0, 1] { i.v("M\(d * 11.6) 1.6 C\(d * 13.6) -3 \(d * 12.6) -8 \(d * 8.8) -11 C\(d * 10.8) -7 \(d * 11) -2.6 \(d * 9.6) 2 Z", [0xE8CC8A, 0x7A5428]) }; i.f(oval(0, 13.8, 2.2, 2), cs[1]); i.s(oval(0, 13.8, 2.2, 2), 0xE8CC8A, 0.6) }
    }

    static func luudayGround(_ i: Ink, _ L: Double, _ H: Double) {
        i.v(i.r(0, 0, L, H), [0x2F3D3B, 0x1C2827, 0x0F1717])
        for j in 0..<Int(L / 16) { let x = L * hash(j, 2), y = H * hash(j, 3), r = 9 + 20 * hash(j, 4); i.f(oval(x, y, r, r * 0.3), j % 2 == 0 ? 0x4C625E : 0x0A1111, 0.13) }
        i.v(i.r(0, 0, L, 4.6), [0xD8B872, 0x8A6A36, 0x4A3618]); i.l(0, 4.8, L, 4.8, 0x0A0A08, 0.7, 0.7); var x = 6.0, n = 0; while x < L { i.f(poly([(x, 0.9), (x + 1.7, 2.3), (x, 3.7), (x - 1.7, 2.3)]), n % 4 == 0 ? 0x8AE0D8 : 0x5A421E); x += 9; n += 1 }
        for y in [H - 4.2] { i.l(0, y, L, y, 0xA88A52, 0.7, 0.55); x = 30; while x < L { i.s("M\(x - 14) \(y) q7 -7 14 0 q7 -7 14 0", 0xA88A52, 0.6, 0.35); x += 56 } }
    }
    static func gem(_ i: Ink, _ x: Double, _ y: Double, _ r: Double, _ cs: [UInt32]) {
        i.at(x, y) { i.glow(0, 0, r * 2.4, cs[1], 0.5); i.f(oval(0, 0, r * 1.36, r * 1.36), 0x1A140C); i.s(oval(0, 0, r * 1.3, r * 1.3), 0xC8A05A, 0.9); let p = poly((0..<6).map { (j: Int) -> (Double, Double) in let a = Double(j) * .pi / 3 + .pi / 6; return (cos(a) * r, sin(a) * r) }); i.v(p, cs); i.f(poly([(-r * 0.5, -r * 0.3), (0, -r * 0.62), (r * 0.5, -r * 0.3), (0, r * 0.06)]), 0xFFFFFF, 0.42); i.s(p, 0xFFFFFF, 0.3, 0.5) }
    }
    static let gems: [[UInt32]] = [[0xFF9A8A, 0xE0302E, 0x6A0A12], [0xA8F0A0, 0x2FB04A, 0x0A4A22], [0x9AD4FF, 0x2F7FE8, 0x0C2A78]]
    static func luudaySky(_ i: Ink, _ L: Double) {
        i.v(range(L, 40, 1.05), [0x6A8286, 0x3E5254]); i.v(range(L, 23, 1.9), [0x44585A, 0x263434])
        func cliff(_ x: Double, _ w: Double, _ h: Double, _ s: Int) { var p: [(Double, Double)] = [(x - w / 2, 1)]; for j in 0...8 { let u = Double(j) / 8; p.append((x - w * 0.42 + w * 0.84 * u, -h * (0.55 + 0.45 * sin(u * .pi)) * (0.8 + 0.3 * hash(j, s)))) }; p.append((x + w / 2, 1)); let q = poly(p); i.v(q, [0x5C6E6C, 0x212C2C]); i.clip(q) { for j in 0..<13 { let a = x - w / 2 + w * hash(j, s + 1); i.s("M\(a) \(-h) l\(4 * hash(j, s + 2) - 2) \(h * 0.5) l\(5 * hash(j, s + 3) - 2.5) \(h * 0.6)", j % 2 == 0 ? 0x8CA29E : 0x121A1A, 0.6, 0.4) } } }
        cliff(L * 0.13, 88, 40, 1); cliff(L * 0.195, 50, 25, 2); cliff(L * 0.86, 92, 38, 3); cliff(L * 0.79, 46, 23, 4)
        i.at(L * 0.125, -33) { i.v("M-5 6 L-3.6 -20 L3.6 -20 L5 6 Z", [0x9AA8A0, 0x48564F]); i.v(i.r(-4.8, -22.4, 9.6, 2.6, 0.4), [0xB8A67A, 0x6A5630]); i.glow(0, -25, 13, 0xFFC86A, 0.6); i.f(i.r(-2.4, -26.6, 4.8, 4.4, 0.6), 0xFFE4A0); i.v("M-4 -26 L0 -30.4 L4 -26 Z", [0x5E6A60, 0x2E3834]) }
        i.at(L * 0.3, 0) { let wd: [UInt32] = [0x8A6E4E, 0x3A2A1E]; i.v("M-44 1 C-42 -10 -30 -13 -14 -9 L20 -4 L34 1 Z", wd); for j in 0..<7 { let x = -36 + Double(j) * 9.4, h = [17.0, 25, 29, 27, 22, 15, 9][j]; i.v(ribbon([(pt(x, -4), 1.4), (pt(x - 3.4, -h * 0.62), 1.1), (pt(x + 1.4, -h), 0.4)]), wd) }; i.l(-40, -11, 20, -5, 0xB09068, 0.7, 0.8); i.v(ribbon([(pt(-10, -8), 1.5), (pt(-2, -34), 1.1), (pt(1, -47), 0.5)]), wd); i.l(-12, -33, 11, -37, 0x6A5238, 1); i.f("M-10 -32.4 C-7 -24 -9 -18 -13 -13 C-11 -21 -13 -28 -12 -32 Z M-1 -34 L9 -36 C10 -30 6 -25 8 -20 C3 -23 1 -28 -1 -34 Z", 0xB8AC90, 0.85) }
        i.at(L * 0.5, 0) { i.glow(0, -14, 44, 0x4AB8FF, 0.35); let st: [UInt32] = [0x8C9890, 0x3A4642]; i.v("M-34 1 L-29 -4.4 L29 -4.4 L34 1 Z", st); i.v("M-25 -4.2 L-21.6 -8.6 L21.6 -8.6 L25 -4.2 Z", st); for d in [-1.0, 1] { i.v("M\(d * 24 - 3) -4 L\(d * 23 - 2) -37 L\(d * 20) -42 L\(d * 19 + 2) -36 L\(d * 20 + 2.6) -4 Z", st); i.s("M\(d * 22) -30 l2.4 3 l-2.4 3 l-2.4 -3 Z M\(d * 22) -22 l0 10", 0x8AE8FF, 0.6) }
            i.f(oval(0, -9, 15, 2.6), 0x0E3A5A); i.f(oval(0, -9, 12, 1.9), 0x5AC8FF); i.f(oval(0, -9, 7, 1), 0xE8FBFF) }
        for (u, r, c) in [(0.395, 4.4, 0), (0.62, 4.4, 1), (0.66, 4, 2)] { i.at(L * u, 0) { i.v("M-6 1 L-4 -9.6 L4 -9.6 L6 1 Z", [0x8C7A58, 0x3E3322]); i.v(i.r(-6.4, -11.6, 12.8, 2.6, 0.6), [0xC8A868, 0x6A5228]); gem(i, 0, -11.6 - r * 1.3, r, gems[c]) } }
        i.at(L * 0.715, 0) { i.v("M-7 1 L-5.4 -25 L5.4 -25 L7 1 Z", [0x8A6A48, 0x3E2A1C]); for (y, c) in [(-19.0, UInt32(0xD8583A)), (-9, 0x3FA89A)] { i.f(oval(-2.4, y, 1.7, 1.4), 0xF0E2C0); i.f(oval(2.4, y, 1.7, 1.4), 0xF0E2C0); i.f(oval(-2.4, y, 0.7, 0.9), 0x1E1410); i.f(oval(2.4, y, 0.7, 0.9), 0x1E1410); i.f(i.r(-3.4, y + 3, 6.8, 2, 0.5), 0x1E1410); for x in [-2.4, -0.8, 0.8, 2.4] { i.f(poly([(x - 0.6, y + 3), (x + 0.6, y + 3), (x, y + 4.4)]), 0xF0E2C0) }; i.l(-6, y - 3, 6, y - 3, c, 1.1) }; for a in [-0.9, -0.45, 0, 0.45, 0.9] { let p = pt(sin(a) * 15, -25 - cos(a) * 14); i.v(ribbon([(pt(sin(a) * 4, -24), 0.8), (pt(p.x * 0.6, -25 - cos(a) * 9), 2), (p, 0.4)]), a == 0 ? [0xE85A3A, 0x8A2418] : [0x4AB8A8, 0x1E5A54]) } }
        for j in 0..<Int(L / 24) { let x = 34 + (L - 68) * hash(j, 44); for q in 0..<4 { i.s("M\(x + Double(q)) 1 q\(Double(q) - 1.5) -4 \((Double(q) - 1.5) * 2.4) \(-6 - 3 * hash(q, j))", [0x7A8A5E, 0x55683E][q % 2], 0.6) } }
        for j in 0..<Int(L / 40) { let x = 40 + (L - 80) * hash(j, 48), r = 2 + 3 * hash(j, 49); i.v("M\(x - r * 1.5) 1 L\(x - r) \(-r * 0.9) L\(x + r * 0.3) \(-r * 1.3) L\(x + r * 1.5) 1 Z", [0x72827E, 0x2C3836]) }
        i.v(i.r(26, -1, L - 52, 2.4, 0.8), [0x8C9A8E, 0x3A4642])
    }
}
