import SwiftUI

enum Familiar {
    static let dark: UInt32 = 0x14121C

    static let rex = Dots(rows: [
        "....................oooooooo..",
        "...................oodoodoooo.",
        "...................ooywkoooooo",
        "...................oooooodoodo",
        "...................odoooooowow",
        "..................ooowmbbbbbm.",
        ".................odoowbbbbbm..",
        "................ooooomwbwbwo..",
        "...............oodoooooooooo..",
        "..............oodooooyyoooo...",
        ".............ooodoooyyyy......",
        "oo..........oodooodoyyyoo.....",
        "ooo.......oooodooodoyyy.ow....",
        ".odo....ooodooooooooyyy.......",
        ".oodooooodoooodoooooyy........",
        "..oodooodooooooodoooo.........",
        "...ooooooooooodooooo..........",
        ".....oooooodooooooo...........",
        "........oooo...oooo...........",
        "........ood.....ood...........",
        "........ooo.....ooo...........",
        "........wowo....wowo..........",
    ], colors: ["o": 0xF0862A, "d": 0x4A2A1A, "y": 0xF8BE62, "w": 0xFFF6DC, "k": 0x1A1420, "b": 0x3E78C8, "m": 0x8A3A1E]).outlined(dark)

    static let rider = Dots(rows: [
        "..yy...yy....",
        ".ykkybykky...",
        ".bykkbykkbb..",
        "bbbbbbbbbbbb.",
        "bcbbcbbbbcbb.",
        "bwwwwwwwwwwb.",
        ".bbbbbbbbbb..",
        "..gssksskg...",
        ".ggssssssgg..",
        "gGgggggggGgss",
        "gGg.gGGg.gg.s",
        "....gggg.....",
        "...kkkkkk....",
    ], colors: ["b": 0x3A8AD8, "c": 0x8AD8F8, "y": 0xFFD84A, "k": 0x1A2438, "w": 0xF4FAFF, "g": 0x8C96AE, "G": 0xD4DCEC, "s": 0xFFCF9E]).outlined(dark)

    static let blade = Dots(rows: [
        "......ww",
        ".....wcw",
        "....wcw.",
        "...wcw..",
        "..wcw...",
        "y.cw....",
        ".yy.....",
        "b.y.....",
    ], colors: ["w": 0xE8FBFF, "c": 0x5AD8F0, "y": 0xFFC83A, "b": 0x8A5628]).outlined(dark)

    static let sprout = Dots(rows: [
        ".gGg..",
        "gGgggg",
        "gkgkgg",
        "gggggg",
        "gkkkgg",
        ".gggg.",
        "gggggG",
        ".gggG.",
        ".gg.g.",
    ], colors: ["g": 0x8CE03A, "G": 0xC8F87A, "k": 0x1E3A14]).outlined(dark)

    static let shade = Dots(rows: [
        "..k....k.....",
        "..kk..kk.....",
        ".kkkkkkkk....",
        "kkkkkkkkkk...",
        "kwwwkkwwwk...",
        "kwwwkkwwwk...",
        "kkkkkkkkkk...",
        ".kkkkkkkkkk..",
        "kkkgkkkkkkkk.",
        "kkgkkkkkk.kkk",
        "kkkkgkkkk..kk",
        "kkkkkkkkkk...",
        ".kkkkgkkkk...",
        ".kkgkkkkkk...",
        "..kkkkkkkk...",
        "..kkk..kkk...",
        "..kk....kk...",
    ], colors: ["k": 0x262433, "g": 0x44405A, "w": 0xFFF6D0]).outlined(0x0A0A10)

    static let lantern = Dots(rows: [
        "..rr..",
        ".rrrr.",
        "rrrrrr",
        "rwyywr",
        "rwyywr",
        "rwyywr",
        "rrrrrr",
        ".rrrr.",
    ], colors: ["r": 0xB85A3E, "w": 0xFFFBE0, "y": 0xFFE68A]).outlined(dark)

    static let raven = Dots(rows: [
        ".....c..c..c......",
        ".....kkkkkkk......",
        "....kkkkkkkkk.....",
        "c...kbbkkkbbk...c.",
        "cc..kbwkkkbwk..cc.",
        "ckc.kkkyyykkk.ckc.",
        "ckkc.kkyyykk.ckkc.",
        "ckkkckkkyokkckkkc.",
        "ckkkkkkkykkkkkkkc.",
        ".ckkkkkgggkkkkkc..",
        "..ckkkgkkkgkkkc...",
        "...cckgkokgkcc....",
        ".....kkgggkk......",
        ".....kkkkkkk......",
        "......kk.kk.......",
        ".....yyy.yyy......",
    ], colors: ["k": 0x1E2436, "c": 0x5AD8F8, "b": 0x3AA8F0, "w": 0xFFFFFF, "y": 0xFFC83A, "o": 0xE8862A, "g": 0xD8A83A]).outlined(dark)

    static let blaze = Dots(rows: [
        "....f...ff.....",
        "..f.fF.ffF.f...",
        "..ffFFffFFff...",
        ".ffFFFFFFFFFf..",
        ".fFFrrrrrrFFf..",
        ".fFrrrrrrrrFf..",
        ".fFrwwrrwwrFf..",
        ".ffrwkrrwkrff..",
        "..frrrrrrrrf...",
        "..frwrwrwrrf...",
        "...rkrkrkrr....",
        "...rrrrrrrr....",
        "..RRRRRRRRRR...",
        ".RRrRRyyRRrRRs.",
        ".RR.RRyyRR.RRs.",
        "....RRRRRR.....",
        "....RR..RR.....",
        "....kk..kk.....",
    ], colors: ["f": 0xFF8A1E, "F": 0xFFD84A, "r": 0xE8324A, "R": 0x9A1C34, "w": 0xFFF6DC, "k": 0x2A0E18, "y": 0xFFC83A, "s": 0xFFCF9E]).outlined(dark)

    static let troll = Dots(rows: [
        "...hh.hh.h......",
        "..hhhhhhhhh.....",
        "..hggggggggg....",
        "..ggyyggggyyg...",
        "..ggykggggykg...",
        "..ggggggggggg...",
        "..gwkwkkwkkwg...",
        "..gkkkkkkkkkg...",
        "..gkkkkkkkkkg...",
        "..gkkkrrrkkkg...",
        "..gkkrrrrrkkg...",
        "..gwkkwkkwkwg...",
        ".ggggggggggggg..",
        "gGgggGGGGggggGg.",
        "gG.gggggggggg.Gg",
        "gg.gggggggggg.gg",
        "gg..bbbbbbbb..gg",
        "....bbb..bbb....",
        "....ggg..ggg....",
        "...gggg..gggg...",
    ], colors: ["h": 0x2C4A34, "g": 0x6E9A4A, "G": 0x9AC462, "y": 0xFFE24A, "k": 0x1C1622, "r": 0xB83A4A, "w": 0xFFF6DC, "b": 0x6A4630]).outlined(dark)

    static let plume = Dots(rows: [
        "gg...pp",
        "ggg.ppp",
        ".ggppp.",
        "..ggp..",
        "bbbbbbb",
        "...b...",
        "...b...",
        "...b...",
        "...b...",
        "...b...",
        "...b...",
        "...b...",
        "...b...",
        "...b...",
        "...b...",
        "...b...",
        "...b...",
        "...b...",
        "...b...",
        "...b...",
    ], colors: ["g": 0x4AB86A, "p": 0xB85AD8, "b": 0x7A4E30]).outlined(dark)

    static let porter = Dots(rows: [
        "....nnnnnnn......",
        "...nnnnnnnnn.....",
        "...nnyyyyynn.....",
        "..kkkkkkkkkk.....",
        "....bbbbbbb......",
        "....bwwbwwb......",
        "....bwkbwkb......",
        "....bbbbbbb......",
        "....bwkwkwb......",
        ".....bbbbb.......",
        "..rrrwwwwwrrr....",
        ".rrrrrywyrrrrr...",
        ".rrRrrywyrrRrr...",
        ".rrRrrywyrrRrrs..",
        ".rr.rrrrrrr.rrs..",
        ".bb.rrRRRrr......",
        "....rrrrrrr......",
        "..ggggGgggGg.....",
        ".gGggyggggyggg...",
        ".gggggGgggggGgg..",
        "..ggGggggGgggg.g.",
        "....ggggggg..ggg.",
    ], colors: ["n": 0x2C3E72, "y": 0xFFC83A, "k": 0x1A2038, "b": 0x8A5A3E, "w": 0xFFF6DC, "r": 0xC8303A, "R": 0x861C2A, "s": 0xB0B8C8, "g": 0x5E8A44, "G": 0x8CC05A]).outlined(dark)

    static let ray = [Dots(rows: [
        ".......yyy........",
        ".....yyyyyy.......",
        "yyy.YyyyyyyYy.....",
        ".YyyyyyyyyyyyykY..",
        "...YYyyyyyyyyyyyw.",
        "......YYyyyyyy....",
        "........YYY.......",
    ], colors: ["y": 0xF0C83A, "Y": 0xA8842A, "k": 0x2A1E14, "w": 0xFFF6DC]).outlined(dark), Dots(rows: [
        "..................",
        "..................",
        "yyy...YyyyYy......",
        ".YyyyyyyyyyyyykY..",
        "...YyyyyyyyyyyyyyW",
        "....YyyyyyYyyy....",
        ".....YyyyY........",
    ], colors: ["y": 0xF0C83A, "Y": 0xA8842A, "k": 0x2A1E14, "W": 0xFFF6DC]).outlined(dark)]
}

extension Mural {
    static let deck = -9.0

    static var questCast: [Actor] {
        let u = 1.52
        return [
            Actor(key: "hero", x: -66, y: deck, frame: CGRect(x: -34, y: -54, width: 72, height: 56), off: 0.1, move: .strike(30, 0.08)) { i, _ in
                Familiar.rex.draw(i, 3, 0, u); Familiar.sprout.draw(i, -18, -15, u); Familiar.blade.draw(i, 13, -27, u); Familiar.rider.draw(i, -3, -16, u)
            },
            .pixel("blaze", [Familiar.blaze], u, -114, deck, off: 0.5, .strike(26, 0.58)),
            Actor(key: "shade", x: -154, y: deck, frame: CGRect(x: -15, y: -36, width: 46, height: 38), off: 0.8, move: .bob(1.1, 2.1)) { i, _ in
                Familiar.shade.draw(i, 0, 0, u); i.glow(15, -20, 14, 0xFFE08A, 0.5); Familiar.lantern.draw(i, 15, -12, u)
            },
            .pixel("raven", [Familiar.raven], u, -20, deck, off: 0.3, .strike(22, 0.32)),
            .pixel("porter", [Familiar.porter.flipped()], u, 48, deck, off: 0.7, .strike(-26, 0.2)),
            .pixel("porter", [Familiar.porter.flipped()], u, 82, deck, off: 0.2, .strike(-26, 0.7)),
            Actor(key: "troll", x: 122, y: deck, frame: CGRect(x: -14, y: -38, width: 36, height: 40), off: 0.4, move: .strike(-34, 0.45)) { i, _ in
                Familiar.plume.draw(i, 15, 0, u * 1.1); Familiar.troll.flipped().draw(i, 0, 0, u)
            },
            .pixel("ray", Familiar.ray.map { $0.flipped() }, u, 28, -44, every: 0.7, .drift(12, 3, 7)),
        ]
    }

    static func health(_ i: Ink, _ x: Double, _ y: Double, _ life: Double, _ turn: Double, _ cells: Int) {
        i.crisp {
            i.f(box(x - 11, y, 22, 3.6), 0x0E0C16); i.f(box(x - 9.4, y + 3.4, 18.8, 4), 0x0E0C16)
            i.f(box(x - 10.2, y + 0.7, 20.4, 2.2), 0xB83A5E); i.f(box(x - 10.2, y + 0.7, 20.4 * life, 2.2), 0x7CF02A); i.f(box(x - 10.2, y + 0.7, 20.4 * life, 0.7), 0xC4FF8A)
            i.f(box(x - 8.6, y + 3.6, 17.2 * turn, 1.1), 0x9A4AF0)
            for c in 0..<5 { i.f(box(x - 8.6 + Double(c) * 3.5, y + 5.2, 3, 1.4), c < cells ? 0x5AC8F8 : 0x5A5A6A) }
        }
    }

    static func questArena(_ i: Ink, _ m: Double) {
        let u = 2.0, half = 106, rows = 28
        let arches: [Double] = [-132, 0, 132]
        func inArch(_ x: Double, _ y: Double, _ grow: Double) -> Bool {
            for a in arches {
                let r = 27.0 + grow, dx = x - a, spring = -26.0
                if abs(dx) > r { continue }
                if y >= spring { return true }
                if (dx * dx + (y - spring) * (y - spring) * 1.7).squareRoot() < r { return true }
            }
            return false
        }
        i.crisp {
            mosaic(i, m - Double(half) * u, -55, u, half * 2, rows) { c, r in
                let x = Double(c - half) * u, y = -55 + Double(r) * u
                let edge = Double(min(c, half * 2 - 1 - c)), broken = max(0, 13 - edge * 0.55) + 3 * hash(c / 4, 8) + (c / 6 % 2 == 0 ? 2 : 0)
                if Double(r) < broken { return nil }
                if inArch(x, y, 0) {
                    if y > -22 + 3 * sin(x * 0.08) { return pick([0x4E7A34, 0x5E8E3C, 0x426A30], hash(c, r)) }
                    if y > -30 + 4 * sin(x * 0.05 + 1) { return pick([0x2E4A5E, 0x34546A], hash(c / 2, r)) }
                    return hash(c * 3, r * 5) > 0.985 ? 0xFFF6D0 : pick([0x2A2A64, 0x302E70], hash(c / 5, r / 2))
                }
                if inArch(x, y, 4.5) { return (c + r) % 5 == 0 ? 0x3E6098 : 0x6A92D0 }
                let row = r / 4, shift = row % 2 == 0 ? 0 : 5, q = (c + shift) % 10, z = hash((c + shift) / 10, row + 70)
                if r % 4 == 3 || q == 9 { return 0x1C2A4C }
                if r % 4 == 0 { return z > 0.7 ? 0x5A82BE : 0x4A6EA8 }
                return z > 0.8 ? 0x426498 : z < 0.2 ? 0x2E4878 : 0x38588C
            }
            mosaic(i, m - Double(half + 4) * u, deck, u, (half + 4) * 2, 5) { c, r in
                if r == 0 { return pick([0x8EA4C8, 0x7C92B8], hash(c / 3, 4)) }
                let q = (c + r * 3) % 13
                if q == 12 { return 0x26304A }
                return pick([0x55688E, 0x4A5C82, 0x60749A], hash((c + r * 3) / 13, r / 2))
            }
        }
        i.glow(m - 6, deck, 46, 0x6AF0E8, 0.28); i.f(oval(m - 2, deck + 0.8, 24, 1.1), 0x9AFFF4, 0.75)
        for a in [-66.0, 66] { Pixel.torch.draw(i, m + a, -24, 1.5) }
        for (x, life, turn, cells) in [(-154.0, 0.95, 0.8, 1), (-114, 0.6, 0.4, 2), (-64, 0.82, 1, 4), (-20, 0.9, 0.7, 2), (48, 0.7, 0.5, 1), (82, 0.92, 0.3, 2), (122, 0.45, 0.9, 3)] { health(i, m + x, deck + 1.2, life, turn, cells) }
        i.crisp {
            i.at(m + 166, -11) {
                i.f(box(-9, -41, 18, 42), 0x14121C); i.f(box(-8, -40, 16, 40), 0xFFFFFF); i.f(box(-6.8, -38.8, 13.6, 37.6), 0x6EC82A); i.f(box(-6.8, -38.8, 13.6, 18), 0x86DC3A)
                for (n, t) in ["A", "U", "T", "O"].enumerated() { Dots.word(t, 0xFFFFFF).outlined(0x1E3A10).draw(i, 0.7, -28.6 + Double(n) * 8.8, 1.35) }
            }
        }
    }

    static func questTown(_ i: Ink, _ L: Double) {
        i.crisp { i.at(L * 0.205, 1) {
            let u = 1.7
            func q(_ x: Double, _ y: Double, _ w: Double, _ h: Double, _ c: UInt32) { i.f(box(x * u, -y * u, w * u, h * u), c) }
            q(-14, 12, 28, 12.5, 0x8A5A34); q(-14, 12, 28, 1, 0xB87A48); for x in [-9.0, -3, 3, 9] { q(x, 11, 0.7, 11, 0x6A4228) }
            for c in 0..<8 { q(-16 + Double(c) * 4, 16, 4, 4, c % 2 == 0 ? 0xE8443A : 0xFFF6E8); q(-16 + Double(c) * 4 + 0.6, 12, 2.8, 1, c % 2 == 0 ? 0xE8443A : 0xFFF6E8) }
            q(-16, 18, 32, 2, 0xF4FAFF); q(-13, 19, 25, 1, 0xF4FAFF); q(-11, 25, 22, 7, 0x4A2E1E); q(-10, 24, 20, 5, 0xE8B45A)
            Dots.word("SHOP", 0x4A2E1E).draw(i, 0.8, -19.4 * u, u * 1.05)
        } }
        Pixel.chest.draw(i, L * 0.205, 1, 1.5)
        for (n, x) in [0.182, 0.228].enumerated() { Pixel.coin.draw(i, L * x, 1, 1.1 - Double(n) * 0.2) }
    }
}

extension Stage {
    func quest() {
        for a in [-66.0, 66] { flame(X(0.5) + a * k, top - 31 * k, 0.9, a) }
        pulse(X(0.5) - 2 * k, top - 9 * k, 30, 0x7AFFF4, 0.1, 0.6, 3.6, flat: 0.12)
        pulse(X(0.8), top - 12 * k, 15, 0xC88AFF, 0.1, 0.7, 3.8)
        pulse(X(0.5) - 140 * k, top - 24 * k, 17, 0xFFE08A, 0.15, 0.6, 2.6)
        cast()
        popup("243", 0xFFFFFF, 48, -40, at: 0.1)
        popup("731", 0xFFD84A, -20, -34, at: 0.22)
        popup("489", 0xFFFFFF, 82, -40, at: 0.34)
        popup("1216", 0xFF6A4A, -66, -44, at: 0.47)
        popup("907", 0xFFD84A, 122, -40, at: 0.6)
        popup("58", 0x7CF02A, -114, -38, at: 0.72)
    }
}
