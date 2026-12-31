import SwiftUI

enum Beast {
    static let zombie = [Dots(rows: [
        "...hhhh.....",
        "..hhhhhh....",
        "..hgggwg....",
        "..ggggkg....",
        "...ggggg....",
        "...grrg.....",
        "..tttttggggg",
        "..tttttggggg",
        "..tTttt.....",
        "..ttttt.....",
        "..bbbbb.....",
        "..bb.bb.....",
        "..bb.bb.....",
        "..kk.kkk....",
    ], colors: ["h": 0x3E3A32, "g": 0x7AA85A, "w": 0xFFFFFF, "k": 0x1E1A20, "r": 0x8A2A2A, "t": 0x6E7A9A, "T": 0x4A5474, "b": 0x5A4A6E]).outlined(0x16141C), Dots(rows: [
        "...hhhh.....",
        "..hhhhhh....",
        "..hgggwg....",
        "..ggggkg....",
        "...ggggg....",
        "...grrg.....",
        "..tttttggggg",
        "..tttttggggg",
        "..tTttt.....",
        "..ttttt.....",
        "..bbbbb.....",
        ".bbb.bbb....",
        ".bb...bb....",
        "kkk...kkk...",
    ], colors: ["h": 0x3E3A32, "g": 0x7AA85A, "w": 0xFFFFFF, "k": 0x1E1A20, "r": 0x8A2A2A, "t": 0x6E7A9A, "T": 0x4A5474, "b": 0x5A4A6E]).outlined(0x16141C)]

    static let digger = Dots(rows: [
        "....hhhh.......",
        "...hhhhhh...s..",
        "...hhsssh..sss.",
        "...hsskss.c..ss",
        "....sssss..c..s",
        "...rrrrr..c....",
        "..rrrrrrsc.....",
        "..rRrrrrs......",
        "..sbbbbb.......",
        "...bbbbb.......",
        "...bb.bb.......",
        "...bb.bb.......",
        "...oo.ooo......",
    ], colors: ["h": 0x8A4E2A, "s": 0xFFCF9E, "k": 0x2A1E2E, "r": 0xD84A3A, "R": 0x9A2E2A, "b": 0x3E6AC8, "o": 0x5A3A24, "c": 0xB87A40]).outlined(0x16141C)

    static let crown = Dots(rows: [
        "y....y....y",
        "yy..yyy..yy",
        "yyyyyyyyyyy",
        "yrryybbyrry",
        "yyyyyyyyyyy",
        "ooooooooooo",
    ], colors: ["y": 0xFFD83A, "o": 0xC8861E, "r": 0xF0344A, "b": 0x3AD8F0]).outlined(0x3A2410)

    static let heart = Dots(rows: [
        ".rr.rr.",
        "rwrrrrr",
        "rrrrrrd",
        ".rrrrd.",
        "..rrd..",
        "...d...",
    ], colors: ["r": 0xF0344A, "w": 0xFFD0D4, "d": 0xA81830]).outlined(0x2A0A14)

    static let star = Dots(rows: [
        "...b...",
        "..bwb..",
        "bbbwbbb",
        ".bbbbb.",
        ".bb.bb.",
        ".b...b.",
    ], colors: ["b": 0x4A8AFF, "w": 0xE0F0FF]).outlined(0x0E1A4A)
}

extension Mural {
    static func giantEye(_ i: Ink, _ step: Int) {
        let u = 1.75, R = 11.4
        i.crisp {
            for t in 0..<7 {
                let base = (Double(t) - 3) * 2.9, long = 9 + Int(6 * hash(t, 3))
                for q in 0..<long {
                    let sway = sin(Double(q) * 0.55 + Double(step) * .pi / 4 + Double(t)) * Double(q) * 0.16, x = -R + 2.4 - Double(q) - abs(base) * 0.12, y = (base * (1 - Double(q) * 0.02) + sway).rounded()
                    i.cell((x.rounded() - 0.3) * u, (y - 0.4) * u, u * 1.5, 0x3A0A12); i.cell(x.rounded() * u, y * u, u * 1.02, q % 3 == 0 ? 0xE84A4A : 0xB02A34)
                }
            }
            mosaic(i, -12 * u, -12 * u, u, 24, 24) { c, r in
                let x = Double(c) - 11.5, y = Double(r) - 11.5, d = (x * x + y * y).squareRoot()
                if d > R { return nil }; if d > R - 1.1 { return 0x4A1420 }
                let ex = x - 4.4, ey = y - 0.6, e = (ex * ex * 1.25 + ey * ey).squareRoot()
                if e < 2.4 { return ex < -0.4 && ey < -0.4 ? 0xFFFFFF : 0x0C0A18 }; if e < 4.9 { return e > 4.1 ? 0x1A3A8A : ey < 0 ? 0x5AB0FF : 0x2F72E0 }
                let vein = abs(y - 3.2 * sin(x * 0.55 + Double(r / 6))) < 0.62 && x < 1.5
                if vein || hash(c, r + 5) > 0.95 && x < 2 { return 0xE03A44 }
                if x < -6 { return 0xE88A8A }
                return y > 5.5 ? 0xD8C8CC : y < -5 ? 0xFFFFFF : 0xF2E8EA
            }
        }
    }

    static func kingSlime(_ i: Ink, _ step: Int) {
        let u = 1.7, wide = step == 0 ? 13.0 : 14.6, tall = step == 0 ? 17.0 : 15
        i.crisp {
            mosaic(i, -16 * u, -tall * u, u, 32, Int(tall)) { c, r in
                let x = Double(c) - 15.5, t = Double(r) / (tall - 1), half = wide * pow(sin(min(1, t * 0.86 + 0.14) * .pi / 2), 0.62)
                if abs(x) > half { return nil }; if abs(x) > half - 1.1 || r == 0 || r == Int(tall) - 1 { return 0x14347A }
                if abs(x) < 3, r > 5, r < Int(tall) - 3 { if r < 9 { return r == 7 && abs(x) < 2.1 ? 0xE8D0B0 : 0x24386E }; return abs(x) < 2.2 || r % 3 == 0 ? 0x24386E : 0x3E7AE0 }
                if x < -wide * 0.42, t > 0.16, t < 0.5 { return 0xBCE0FF }
                return t < 0.3 ? 0x6AB0FF : t > 0.8 ? 0x2F62C8 : hash(c / 2, r / 2) > 0.86 ? 0x5AA0FA : 0x4288EE
            }
        }
        Beast.crown.draw(i, 0, -(tall - 1.6) * u, u)
    }

    static func skyIsland(_ i: Ink) {
        let u = 1.7
        i.crisp {
            for (w, y, a) in [(27, 3.0, 0xFFFFFF as UInt32), (33, 4, 0xEAF4FF), (24, 5, 0xD4E6F8)] { i.f(box(-Double(w) / 2 * u, y * u, Double(w) * u, u), a) }
            mosaic(i, -15 * u, 0, u, 30, 9) { c, r in
                let x = abs(Double(c) - 14.5), half = [15.0, 15, 14, 12, 10, 8, 5.4, 3, 1.4][r] + hash(c / 2, r) - 0.5
                if x > half { return nil }; if r == 0 { return pick([0x5BE07A, 0x3FC25A], hash(c, 2)) }; if r == 1 { return hash(c, 4) > 0.5 ? 0x2FA84A : 0x8A6043 }
                return pick([0x976B4B, 0x8A6043, 0xA5785A], hash(c / 2, r))
            }
            func q(_ x: Double, _ y: Double, _ w: Double, _ h: Double, _ c: UInt32) { i.f(box(x * u, -y * u, w * u, h * u), c) }
            q(-6, 7, 12, 7, 0x5A8AC8); q(-5, 6, 10, 6, 0x8AC0F0); q(-1.4, 4.4, 2.8, 4.4, 0x3A4A7A); q(-4, 5, 1.8, 2, 0xFFE68A); q(2.4, 5, 1.8, 2, 0xFFE68A)
            for r in 0..<4 { let half = 8 - Double(r) * 2; q(-half, 8 + Double(r), half * 2, 1.1, r % 2 == 0 ? 0xFFD83A : 0xE8A82A) }
            q(-12, 5, 1, 5, 0x96664A); q(-14, 8, 5, 3.4, 0x3FC25A); q(-13, 9, 3, 1.2, 0x5BE07A); q(10.4, 4, 1, 4, 0x96664A); q(9, 6.6, 4, 3, 0x3FC25A)
        }
    }

    static func terrariaCenter(_ i: Ink, _ m: Double) {
        i.at(m - 26, 0) {
            let t = 2.0
            i.crisp {
                mosaic(i, -7 * t, 1 - 17 * t, t, 14, 17) { c, r in
                    let x = Double(c) - 6.5, half = 2.8 + pow(Double(r) / 16, 3) * 4
                    if abs(x) > half { return nil }; if abs(x) > half - 1 { return 0x4A2E20 }; if r > 10, abs(x) < 1.6 { return r == 11 ? 0x4A2E20 : 0x2A1A14 }
                    return (c + r / 3) % 4 == 0 ? 0x6E4630 : 0x96664A
                }
                mosaic(i, -20 * t, 1 - 30 * t, t, 40, 15) { c, r in
                    let x = Double(c) - 19.5, y = Double(r) - 7.6, lump = 1 + 0.13 * sin(x * 0.8) + 0.1 * cos(y * 1.3 + x * 0.3), d = ((x * x) / 330 + (y * y) / 52).squareRoot() * lump
                    if d > 1 { return nil }; if d > 0.93 { return 0x1A6A34 }
                    return pick(y < -2 ? [0x5BE07A, 0x3FC25A, 0x74EA8E] : y > 3 ? [0x249040, 0x1E7E38] : [0x3FC25A, 0x2FA84A, 0x36B450], hash(c / 2, r))
                }
            }
        }
        i.crisp { for n in 0..<8 { Beast.heart.draw(i, m + 101 + Double(n) * 9.6, -53, 1.05) } }
        for n in 0..<3 { Beast.star.draw(i, m + 178, -44 + Double(n) * 9.4, 1.05) }
        i.at(m - 2, 1) { for (x, z) in [(0.0, 1.3), (17, 1)] { Pixel.chest.draw(i, x, 0, z) } }
    }

    static let terrariaCast: [Actor] = [
        Actor(key: "island", x: -103, y: -39, frame: CGRect(x: -32, y: -24, width: 64, height: 42), move: .bob(1.6, 7)) { i, _ in skyIsland(i) },
        Actor(key: "eye", x: 66, y: -39, frame: CGRect(x: -52, y: -24, width: 76, height: 48), steps: 8, every: 1.2, move: .drift(11, 3, 9)) { i, n in giantEye(i, n) },
        Actor(key: "king", x: 130, y: 1, frame: CGRect(x: -30, y: -42, width: 60, height: 44), steps: 2, every: 1.4) { i, n in kingSlime(i, n) },
        .pixel("zombie", Beast.zombie, 1.5, -84, 1, every: 0.8, off: 0.55, .roam(-40, 26)),
        .pixel("digger", [Beast.digger], 1.6, 44, 1, .bob(1.3, 0.8)),
    ]

    static func terrariaDeep(_ i: Ink, _ L: Double, _ H: Double) {
        let u = 1.7, m = Int(H / u) + 1
        i.crisp {
            mosaic(i, 0, 0, u, Int(L / u) + 1, m) { c, r in
                let y = Double(r) * u, x = Double(c) * u, lava = H - 5 + 1.6 * sin(x * 0.09)
                if y > lava { return y < lava + u ? 0xFFE04A : pick([0xFF7A1E, 0xF0561E], hash(c / 3, r)) }
                let rel = x / L, isCorrupt = rel > 0.8 && rel < 0.97, isJungle = rel > 0.03 && rel < 0.17
                guard isCorrupt || isJungle, y < 2.4 + 1.6 * hash(c / 2, 3) else { return nil }
                return isCorrupt ? pick([0x9A6AD8, 0x7E4EC0, 0xB084E8], hash(c, r)) : pick([0x9AD83A, 0x7EC02A], hash(c, r))
            }
            for (j, x) in [0.18, 0.36, 0.54, 0.72].enumerated() {
                let cx = L * x
                for s in 0..<3 { let a = cx + Double(s) * 7 - 7, t = 4 + 3 * hash(s, j); i.f(box(a, 30 - t, 1.6, t), 0xC8D8F8); i.f(box(a - 3.2, 30 - t - 2.6, 8, 2.8), 0x3A7AF8); i.f(box(a - 1.6, 30 - t - 4.2, 4.8, 1.8), 0x7AB4FF) }
                i.glow(cx, 25, 15, 0x4A8AFF, 0.55)
            }
        }
        for x in [0.27, 0.63] { i.glow(L * x + 1, 32, 12, 0xFF4A6A, 0.6); Beast.heart.draw(i, L * x, 36, 1.4) }
    }
}

extension Stage {
    func terraria() {
        inBody {
            for (j, u) in Mural.hollows.enumerated() { pulse(X(u), top + 41 * k, 26, 0xFFB84A, 0.08, 0.4, 1.9, Double(j) * 0.31) }
            for (j, u) in [0.18, 0.36, 0.54, 0.72].enumerated() { pulse(X(u), top + 25 * k, 16, 0x5A9AFF, 0.05, 0.55, 4.2, Double(j) * 0.27) }
            for j in 0..<5 { pulse(X(0.1 + 0.2 * Double(j)), bot, 50, 0xFF7A1E, 0.05, 0.42, 4.6, Double(j) * 0.21, flat: 0.24) }
        }
        cast()
        guard !small else { return }
        for (n, c) in [(0x4FD87A as UInt32, 0x1F7A48 as UInt32, 0xC4FFD0 as UInt32), (0x5A9AF5, 0x2448A0, 0xD0E4FF), (0xB87AF0, 0x5A2F9A, 0xEAD8FF)].enumerated() {
            let a = [0.04, 0.69, 0.8][n], b = [0.28, 0.82, 0.96][n], l = dots("mud\(n)", [Pixel.slime(c.0, c.1, c.2, false), Pixel.slime(c.0, c.1, c.2, true)], 1.5, 0, top, every: 1.2, off: Double(n) * 0.3)
            hop(l, a, b, top, 30 + 9 * Double(n), 0.3 + 0.5 * Double(n), high: 9, beat: 1.2)
        }
        let rabbit = dots("bunny", [Pixel.bunny], 1.2, 0, top, every: 1); hop(rabbit, 0.14, 0.3, top, 40, 0.6, high: 5, beat: 0.9)
    }
}
