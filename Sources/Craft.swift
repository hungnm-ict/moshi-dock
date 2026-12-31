import SwiftUI

extension Mural {
    private static let leaf: [UInt32] = [0x4FB83E, 0x3E9E32, 0x6AD056, 0x8ADE78, 0x348A2C]

    static func creeper(_ i: Ink, _ step: Int) {
        let u = 1.5, face = ["........", "........", ".kk..kk.", ".kk..kk.", "...kk...", "..kkkk..", "..kkkk..", "..k..k.."].map { Array($0) }
        i.crisp {
            i.f(box(-5 * u, -27 * u, 10 * u, 10 * u), 0x12240E); i.f(box(-4 * u, -18 * u, 8 * u, 13 * u), 0x12240E); i.f(box(-5.6 * u, -7 * u, 11.2 * u, 7.4 * u), 0x12240E)
            texture(i, -3.4 * u, -18 * u, u * 0.85, 8, 14) { c, r in pick(c == 0 || c == 7 ? [0x2F7A28, 0x3A8A30] : leaf, hash(c + 9, r + 40)) }
            texture(i, -4 * u, -26 * u, u, 8, 8) { c, r in face[r][c] == "k" ? (r == 3 || r == 6 ? 0x050805 : 0x16240F) : pick(leaf, hash(c, r + 20)) }
            for d in [0, 1] {
                let lift = step == d ? 0.0 : 0.5
                texture(i, (d == 0 ? -4.8 : 0.4) * u, (-6 - lift) * u, u, 4, 6) { c, r in r == 5 ? (c % 2 == 0 ? 0x2A3A26 : 0x16240F) : pick(leaf, hash(c + d * 5, r + 60)) }
            }
        }
    }

    static func enderman(_ i: Ink) {
        let u = 1.14, skin: [UInt32] = [0x16141A, 0x1E1B24, 0x100E14]
        i.crisp {
            i.f(box(-4.6 * u, -50.6 * u, 9.2 * u, 9.2 * u), 0x4A3A5E)
            texture(i, -4 * u, -50 * u, u, 8, 8) { c, r in
                if r == 4 { return [0xF0A8FF, 0xD84AFA, 0xF0A8FF, 0x100E14, 0x100E14, 0xF0A8FF, 0xD84AFA, 0xF0A8FF][c] }
                return pick(skin, hash(c, r))
            }
            texture(i, -4 * u, -42 * u, u, 8, 12) { c, r in pick(skin, hash(c, r + 9)) }
            for d in [-1.0, 1] {
                texture(i, (d < 0 ? -3.4 : 1.4) * u, -30 * u, u, 2, 30) { c, r in pick(skin, hash(c, r + 30)) }
                i.f(box((d < 0 ? -6.4 : 4.2) * u, -42 * u, 2.2 * u, 18 * u), 0x1A1820); i.f(box((d < 0 ? -6.4 : 2.6) * u, -26 * u, 3.8 * u, 2.2 * u), 0x24212C)
            }
            texture(i, -5.6 * u, -34.6 * u, u * 1.4, 8, 8) { c, r in r < 2 || r == 2 && hash(c, 3) > 0.5 ? pick(grass, hash(c, r)) : pick(dirt, hash(c, r)) }
        }
    }

    static func miner(_ i: Ink) {
        let u = 1.1
        let rows = [
            "....hhhhhhhh....", "....hhhhhhhh....", "....hsssssshh...", "....ssssssss....", "....swbssbws....", "....sssnnsss....", "....ssmmmmss....", "....smmmmmms....",
            "tttttttsstttttt.", "Ttttttttttttttt.", "tttttttttttttttt", "Tttttttttttttttt", "sssTttttttttTsss", "sssstttttttt.sss", "sss.tttttttt.sss", "sss.Tttttttt.sss",
            "sss.tttttttt.sss", "sss.tttttttt.sss", "sss.tttttTtt.sss", "....pppppppp....", "....pppppppp....", "....ppppPppp....", "....ppppPppp....", "....ppppPppp....",
            "....ppppPppp....", "....ppppPppp....", "....ppppPppp....", "....ppppPppp....", "....gggggggg....", "....gggggggg....", "....gggggggg....",
        ]
        Dots(rows: rows, colors: ["h": 0x3A2414, "s": 0xC68C66, "w": 0xFFFFFF, "b": 0x4A3AA0, "n": 0x9A6244, "m": 0x5E3622, "t": 0x12B4B4, "T": 0x0A8A8E, "p": 0x4A44A8, "P": 0x383488, "g": 0x5A5A5E]).outlined(0x181418).draw(i, 0, 1, u)
        let sword = Dots(rows: [
            ".........dcc", "........dcwc", ".......dcwcd", "......dcwcd.", ".....dcwcd..", "kk..dcwcd...", "kck.cwcd....", ".kckccd.....", "..kckk......", ".b.kck......", "b...kk......",
        ], colors: ["d": 0x1E8A8A, "c": 0x4AEDD9, "w": 0xD4FFF8, "k": 0x127A70, "b": 0x7A5230])
        sword.outlined(0x0E2A2A).draw(i, 16, -11, 1.35)
    }

    static func tnt(_ i: Ink, _ x: Double, _ y: Double, _ z: Double) {
        let u = z
        i.crisp { i.at(x, y) {
            i.f(box(-8.8 * u, -16.8 * u, 17.6 * u, 17.6 * u), 0x3A0E0A)
            texture(i, -8 * u, -16 * u, u, 16, 16) { c, r in r > 4 && r < 11 ? 0xF4F0EA : c % 4 == 3 ? 0x9A2418 : r % 8 == 0 ? 0xF07A5E : hash(c, r) > 0.7 ? 0xE8583A : 0xDB4427 }
            Dots.word("TNT", 0x1A1618).draw(i, 0.55 * u, -5.4 * u, u * 1.18)
        } }
    }

    private static let gateBlock = 7.4
    static func craftCenter(_ i: Ink, _ m: Double) {
        i.at(m - 78, 1) {
            let b = gateBlock, u = b / 4; i.glow(0, -b * 2.6, 36, 0x9A3AF0, 0.5)
            i.crisp { for c in 0..<4 { for r in 0..<5 where c == 0 || c == 3 || r == 0 || r == 4 {
                texture(i, Double(c - 2) * b, -Double(r + 1) * b, u, 4, 4) { q, w in let v = hash(q + c * 4, w + r * 4); return q == 0 || w == 0 ? 0x3E2A62 : v > 0.82 ? 0x5A3E8E : pick([0x140E22, 0x1C142E, 0x221838], v) }
            } } }
        }
        tnt(i, m + 96, 1, 1.02); tnt(i, m + 114.5, 1, 1.02); tnt(i, m + 105, -16.4, 1.02)
        i.s("M\(m + 105) -34 q1.6 -4 5 -4.6", 0x4A4440, 1.1)
        i.at(m + 144, 1) { i.crisp {
            let b = 6.4
            for (c, r, g) in [(0, 0, 0x5DECE4 as UInt32), (1, 0, 0xFFD94A), (2, 0, 0x5DECE4), (0, 1, 0xE83A2E), (1, 1, 0x5DECE4)] {
                texture(i, Double(c) * b * 1.0 - b * 1.5, -Double(r + 1) * b, b / 8, 8, 8) { q, w in ore.contains(q + w * 8) ? g : pick(stone, hash(q / 2 + w * 5, c + r * 3)) }
            }
        } }
    }

    static let craftCast: [Actor] = [
        Actor(key: "nether", x: -78, y: 1 - 7.4 * 2.5, frame: CGRect(x: -7.6, y: -11.4, width: 15.2, height: 22.8), steps: 12, every: 2.4) { i, n in
            let turn = Double(n) / 12 * 2 * .pi
            i.crisp { texture(i, -7.4, -11.1, 14.8 / 12, 12, 18) { c, r in
                let v = 0.5 + 0.28 * sin(Double(c) * 0.9 + Double(r) * 0.5 + turn) + 0.22 * sin(Double(r) * 0.8 - Double(c) * 0.5 - turn)
                return pick([0x4A0E9A, 0x6A1EC8, 0x8A32E8, 0xAA5AFA, 0xD49AFF], min(0.99, max(0, v)))
            } }
        },
        Actor(key: "creeper", x: 0, y: 1, frame: CGRect(x: -10, y: -42, width: 20, height: 44), steps: 2, every: 1.1, move: .drift(9, 0, 13)) { i, n in creeper(i, n) },
        Actor(key: "steve", x: -40, y: 0, frame: CGRect(x: -12, y: -38, width: 42, height: 42), move: .bob(0.9, 1.7)) { i, _ in miner(i) },
        Actor(key: "ender", x: 52, y: 1, frame: CGRect(x: -9, y: -60, width: 18, height: 62), move: .bob(1.4, 3.1)) { i, _ in enderman(i) },
    ]
}

extension Stage {
    func craft() {
        let m = X(0.5)
        pulse(m - 78 * k, top - 18 * k, 30, 0xA24AFF, 0.12, 0.6, 3.2)
        embers(small ? 4 : 9, 0.4, 0.44, top - 4 * k, top - 44 * k, [0xC87AFF, 0x8A3AF0], 0.7)
        cast()
        pulse(m + 52 * k, top - 52 * k, 11, 0xD84AFA, 0.1, 0.65, 2.7)
        pulse(m + 110 * k, top - 38 * k, 7, 0xFFC04A, 0.2, 1, 0.7)
        inBody { for i in 0..<5 { pulse(X(0.1 + 0.2 * Double(i)), bot - (10 + 18 * hash(i, 5)) * k, 13, [0x5DECE4, 0xFFD94A][i % 2], 0, 0.3, 5, Double(i) * 0.27) } }
        guard !small else { return }
        for (n, a) in [("pig", [Pixel.pig(0), Pixel.pig(1)], 0.06, 0.27, 66.0), ("sheep", [Pixel.sheep(0), Pixel.sheep(1)], 0.67, 0.86, 72), ("cow", [Pixel.cow(0), Pixel.cow(1)], 0.72, 0.94, 84)].enumerated() { let l = dots(a.0, a.1, 1.62, 0, top, every: 0.8, off: Double(n) * 0.3); walk(l, X(a.2), X(a.3), a.4, 0.2 + 0.45 * Double(n)) }
    }
}
