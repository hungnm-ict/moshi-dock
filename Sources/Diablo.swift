import SwiftUI

extension Mural {
    static func diabloCenter(_ i: Ink, _ m: Double) {
        i.glow(m, -26, 78, 0xFF2A0E, 0.34)
        diabloTown(i, m)
        i.at(m, 0) { diabloLord(i) }
        diabloPortal(i, m + 82)
        for (x, c, n) in [(116.0, UInt32(0xFF8A1E), 0), (-52, 0xFFE04A, 1)] { diabloLoot(i, m + x, c, n) }
        diabloGlobe(i, m - 153, isLife: true); diabloGlobe(i, m + 153, isLife: false)
    }

    private static func diabloTown(_ i: Ink, _ m: Double) {
        let wall: [UInt32] = [0x5A4642, 0x261A1C]
        i.at(m - 96, 0) {
            i.glow(0, -20, 44, 0xFF7A1E, 0.42)
            gothic(i, -17, 13, 30, 21); gothic(i, 17, 13, 26, 22)
            i.v("M-15 1 L-15 -24 L0 -44 L15 -24 L15 1 Z", wall); i.s("M-15 -24 L0 -44 L15 -24", 0x9A7A6A, 0.7)
            i.f(oval(0, -24, 5.4, 5.4), 0x1A0E0C); i.f(oval(0, -24, 4.5, 4.5), 0xFF8A2A)
            for a in 0..<6 { let t = Double(a) * .pi / 6; i.l(cos(t) * 4.5, -24 + sin(t) * 4.5, -cos(t) * 4.5, -24 - sin(t) * 4.5, 0x1A0E0C, 0.7) }
            i.arch(-5, 1, 10, 14, 0xFF6A1E, frame: 0x8A6E66); i.l(0, 1, 0, -12, 0x1A0E0C, 0.8)
            i.l(0, -44, 0, -52, 0xB0906A, 0.9); i.l(-2.4, -49, 2.4, -49, 0xB0906A, 0.8)
        }
        i.at(m + 50, 0) {
            i.v("M-13 1 L-13 -11 L11 -11 L11 1 Z", [0x4E3A30, 0x241815]); i.v("M-16 -10 L-7 -22 L8 -22 L14 -10 Z", [0x6A4A36, 0x33211A]); i.f(i.r(-8, -8, 4, 4), 0xFFB04A); i.f(i.r(3, -9, 4.4, 10), 0x160C0A)
        }
    }

    private static func diabloLord(_ i: Ink) {
        let bone: [UInt32] = [0xF2DEB4, 0x7A5638], skin: [UInt32] = [0xE8381E, 0x7E100A]
        for d in [1.0, -1.0] {
            i.at(0, 0, d, 1) {
                i.v("M0 1 L0 -22 C9 -24 17 -26 25 -21 C35 -16 41 -7 42 1 Z", [0xB8241A, 0x3E0806])
                i.s("M4 -17 C12 -20 20 -19 27 -13 M6 -10 C14 -13 23 -11 30 -4 M10 -4 C16 -6 22 -5 26 0", 0x4A0A08, 1.1, 0.8)
                i.s("M4 -18 C12 -21 20 -20 27 -14", 0xFF7A4A, 0.6, 0.7)
                for (x, y, ex, ey) in [(17.0, -23.0, 24.0, -37.0), (26, -19, 37, -30), (34, -12, 47, -19)] {
                    let mid = pt((x + ex) / 2 + 2, (y + ey) / 2 + 3)
                    i.v(ribbon([(pt(x, y), 2.6), (mid, 1.8), (pt(ex, ey), 0.3)]), bone)
                }
                i.v(ribbon([(pt(7, -46), 3.6), (pt(17, -48), 3), (pt(25, -54), 1.9), (pt(25, -64), 0.3)]), bone)
                i.s("M12 -49.6 L13 -44.6 M17 -50.6 L18.4 -45.6 M21.4 -53 L24 -49.4", 0x6A4A30, 0.6, 0.8)
                i.v(ribbon([(pt(9, -35), 2.2), (pt(16, -34), 1.7), (pt(20, -28), 1), (pt(18, -21), 0.2)]), bone)
                i.v("M0 -52 C6 -53 11 -48 12 -42 C12.6 -37 10.4 -33 9 -30 C8 -24 4.6 -19 0 -18 Z", skin)
                i.v("M0 -46 C4 -45 8 -46 11 -44 C9 -41 5 -40 1.6 -38 L0 -36 Z", [0xFF6A3A, 0xB82014])
                i.f("M2.2 -38.4 L9.4 -42 C9.2 -38.8 6 -36.8 2.8 -37 Z", 0x2A0604); i.f("M3.4 -38.4 L8.6 -41 C8.2 -38.8 6 -37.6 3.8 -37.6 Z", 0xFFE24A)
                i.f(oval(1.6, -33.6, 0.8, 1.3), 0x2A0604)
                i.f("M0 -31 L6.8 -33 C7.4 -29 5 -24 0 -22.6 Z", 0x240403); i.v("M0 -28 L5 -29.6 C5 -26.4 3 -24.2 0 -23.4 Z", [0xFF6A1E, 0xFFD24A])
                for x in [0.9, 2.9, 5] { i.f(poly([(x - 0.8, -31.2 - x * 0.25), (x + 0.8, -31.4 - x * 0.25), (x, -28.4)]), 0xFFF2D4) }
                for x in [1.4, 3.6] { i.f(poly([(x - 0.7, -23.2 - x * 0.5), (x + 0.7, -23.6 - x * 0.5), (x, -26.4 - x * 0.2)]), 0xFFF2D4) }
                i.v(ribbon([(pt(3.4, -20.6), 1.2), (pt(5, -17), 0.8), (pt(4.6, -13), 0.2)]), bone)
                i.s("M10.6 -43 C8 -47 4 -48.6 0 -48.8", 0xFFA07A, 0.5, 0.8)
            }
        }
        i.v(ribbon([(pt(0, -19.4), 1.5), (pt(0.3, -15), 1), (pt(0, -10.4), 0.2)]), bone)
        i.glow(0, -44, 9, 0xFF3A5A, 0.8); i.v(poly([(0, -49), (2.4, -44.6), (0, -40), (-2.4, -44.6)]), [0xFFC0B8, 0xFF2A3A, 0x8A0418]); i.s(poly([(0, -49), (2.4, -44.6), (0, -40), (-2.4, -44.6)]), 0xFFE0C0, 0.4)
    }

    private static func diabloPortal(_ i: Ink, _ x: Double) {
        i.at(x, -27) {
            i.glow(0, 0, 40, 0x2A7AFF, 0.6); i.f(oval(0, 0, 15.4, 27), 0x0A2A9A); i.v(oval(0, 0, 13.6, 25), [0x8AD0FF, 0x2A6AF0, 0x0C2A9A])
            i.f(oval(0, 0, 9, 18), 0x071A66, 0.85); i.f(oval(0.4, 0.6, 5, 11), 0x2A7AF8, 0.8); i.f(oval(0.6, 1, 2.2, 5.4), 0xD8F4FF)
            i.s(oval(0, 0, 14.2, 25.8), 0xC8ECFF, 1.1, 0.95)
        }
    }

    private static func diabloLoot(_ i: Ink, _ x: Double, _ c: UInt32, _ n: Int) {
        i.v(i.r(x - 3.4, -62, 6.8, 62), [c, c], [0, 0.55]); i.v(i.r(x - 1, -64, 2, 64), [0xFFFFFF, 0xFFF0C0], [0, 0.95]); i.glow(x, -2, 16, c, 0.75)
        i.at(x, -5, rot: n == 0 ? 0.5 : -0.6) {
            i.v("M-1.6 5 L-1.6 -13 L0 -17 L1.6 -13 L1.6 5 Z", [0xFFFFFF, 0x9AA8B8]); i.v(i.r(-5.4, 4, 10.8, 1.9, 0.6), [0xFFE08A, 0xA86A1E]); i.f(i.r(-1, 5.8, 2, 4.4, 0.5), 0x5A2E18); i.f(oval(0, 10.8, 1.6, 1.6), c)
        }
    }

    private static func diabloGlobe(_ i: Ink, _ x: Double, isLife: Bool) {
        let stone: [UInt32] = isLife ? [0x7A6A62, 0x2A201E] : [0xA4A8B0, 0x3E4450], d = isLife ? 1.0 : -1.0
        i.at(x, 0, d, 1) {
            if isLife {
                for s in [1.0, -1.0] { i.at(0, 0, s, 1) { i.v("M6 -34 C16 -40 24 -50 21 -61 C26 -50 28 -36 22 -22 L10 -16 Z", stone); i.s("M9 -30 C18 -36 23 -46 21 -58", 0xB8A294, 0.5, 0.7); i.v(ribbon([(pt(4, -46), 1.8), (pt(9, -51), 1.3), (pt(8, -58), 0.2)]), stone) } }
            } else {
                for s in [1.0, -1.0] { i.at(0, 0, s, 1) { i.v("M5 -36 C12 -50 20 -58 27 -62 C27 -50 26 -34 19 -18 L9 -14 Z", stone); i.s("M9 -34 C14 -46 20 -54 26 -60 M10 -28 C16 -38 21 -46 26 -52 M11 -22 C16 -30 21 -36 25 -42", 0xE4E8F0, 0.5, 0.7) } }
                i.s(oval(0, -56, 5.4, 1.5), 0xFFE9A0, 0.9)
            }
            i.v("M-14 1 C-15 -14 -12 -32 -5 -40 L5 -40 C12 -32 15 -14 14 1 Z", stone); i.v(oval(0, -45, 5, 6), stone)
            for s in [-1.0, 1] { i.f(oval(s * 1.9, -45.4, 1, 0.8), isLife ? 0xFF3A1E : 0x8AD0FF) }
        }
        i.at(x, -3, 1.24) { orb(i, 0, isLife ? [0xFF7A5A, 0xD8141E, 0x4A0408] : [0x7AC8FF, 0x1E54E8, 0x081048]) }
    }

    static let diabloCast: [Actor] = [
        Actor(key: "swirl", x: 82, y: -27, frame: CGRect(x: -14, y: -26, width: 28, height: 52), steps: 16, every: 2.4) { i, n in
            let turn = Double(n) / 16 * 2 * .pi
            for a in 0..<3 {
                var p = Path()
                for q in 0...22 {
                    let t = Double(q) / 22, r = 12.6 * (1 - t), ang = turn + Double(a) * 2.0944 + t * 5.2, z = pt(cos(ang) * r, sin(ang) * r * 1.86)
                    if q == 0 { p.move(to: z) } else { p.addLine(to: z) }
                }
                i.s(p, a == 0 ? 0xFFFFFF : 0x9ADCFF, a == 0 ? 0.9 : 1.3, 0.75)
            }
        },
    ]
}

extension Stage {
    func diablo() {
        cast()
        let m = X(0.5)
        pulse(m - 5.8 * k, top - 39 * k, 6, 0xFFE24A, 0.2, 0.95, 2.8); pulse(m + 5.8 * k, top - 39 * k, 6, 0xFFE24A, 0.2, 0.95, 2.8)
        pulse(m, top - 26 * k, 9, 0xFF8A1E, 0.1, 0.8, 1.6); pulse(m, top - 44 * k, 8, 0xFF3A5A, 0.1, 0.8, 3.4, 0.4)
        for (x, c, o) in [(-153.0, UInt32(0xFF3A2E), 0.0), (153, 0x3A8AFF, 0.5)] { pulse(m + x * k, top - 20 * k, 21, c, 0.05, 0.46, 4, o) }
        for (x, c, o) in [(116.0, UInt32(0xFF8A1E), 0.2), (-52, 0xFFE04A, 0.6)] { pulse(m + x * k, top - 4 * k, 17, c, 0.1, 0.8, 2.4, o) }
        for (n, a) in [(-111.0, 26.0, 1.5), (-101, 40, 1.2), (-90, 38, 1.4), (-78, 24, 1.6), (-96, 12, 1.1), (40, 20, 1.3), (54, 21, 1.6)].enumerated() { flame(m + a.0 * k, top - a.1 * k, a.2, Double(n) * 0.29) }
        for d in [-1.0, 1] { flame(m + d * 45 * k, top, 1.7, d * 0.3); flame(m + d * 38 * k, top, 1.2, d * 0.5) }
        for (u, hs) in [(0.225, [5.0, 8, 4]), (0.245, [7.0, 4]), (0.77, [5.0, 7])] { for (j, q) in hs.enumerated() { flame(X(u) + Double(j) * 4.4 * k, top - (q + 0.8) * k, 0.5, u * 7 + Double(j) * 0.37) } }
        embers(small ? 10 : 28, 0.06, 0.94, top + 3 * k, top - 56 * k, [0xFF7A2A, 0xFFC04A, 0xFF4A1E], 0.8)
        inBody { for (j, u) in [0.12, 0.31, 0.52, 0.74, 0.9].enumerated() { pulse(X(u), bot - 2 * k, 46, 0xFF4A12, 0.08, 0.42, 5, Double(j) * 0.23, flat: 0.34) } }
    }
}
