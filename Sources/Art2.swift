import SwiftUI

extension Art {
    // MARK: Sông nước


    // MARK: Sài Gòn mưa

    static let lampFrame = CGRect(x: -10, y: -58, width: 32, height: 60)
    static func lamp(_ i: Ink) { i.v(i.r(-0.7, -46, 1.4, 47), [0x3F4A60, 0x1E2536]); i.f(i.r(-2, -3, 4, 4, 0.6), 0x2A3246); i.s("M0 -45 C0 -51 6 -52 9 -48", 0x3F4A60, 1.1); i.f("M6.6 -48.4 L11.4 -48.4 L10.4 -46.6 L7.6 -46.6 Z", 0x5A6680); i.glow(9, -46, 10, 0xFFE0A0, 0.75); i.f(oval(9, -46.4, 1.6, 0.9), 0xFFF6DC) }

    /// Xích lô trùm bạt.
    static let cycloFrame = CGRect(x: -4, y: -36, width: 50, height: 38)
    static func cyclo(_ i: Ink) {
        for x in [7.0, 32, 37] { i.s(oval(x, -6, 6, 6), 0x15181F, 1.2); i.s(oval(x, -6, 5.2, 5.2), 0xAEB8C6, 0.4); for q in 0..<10 { let a = Double(q) / 10 * .pi; i.l(x - cos(a) * 5, -6 - sin(a) * 5, x + cos(a) * 5, -6 + sin(a) * 5, 0xAEB8C6, 0.2, 0.8) } }
        i.s("M7 -6 L15 -7 L20 -13 L8 -17 L7 -6 M15 -7 L9 -17 M20 -12 L34 -7", 0x3D6FB4, 1.1); i.s("M6 -18 L10 -18", 0x1D2027, 1.6); i.s(oval(15, -7, 2, 2), 0xAEB8C6, 0.6)
        i.v("M21 -8 L40 -8 C42 -8 42 -11 40 -11.4 L27 -13 L24 -24 L21 -24 Z", [0xC63B34, 0x7E1D1C]); i.at(31, -8.6, 0.62) { i.f("M-3 -4 C-3 -11 3 -11 3 -4 L8 -3 L8 0 L-3 0 Z", 0xF7F3EE); i.f(oval(0, -13, 2.2, 2.5), 0xD9A07A); i.f("M-2.4 -12 C-3 -16 2 -16.6 2.4 -14 L-1 -13 L-1 -9 Z", 0x231711) }
        i.v("M20 -25 C22 -33 36 -33 41 -22 L38 -21.4 C34 -27 27 -27 24 -23 Z", [0x2F8F83, 0x1C5B54]); i.f("M38 -21.6 L41 -22 L41 -9 L39 -9 Z", 0xCDE9F2, 0.35); i.s("M24 -23 L22 -9", 0x9AA4B6, 0.6)
        i.f(ribbon([(pt(9, -18), 2), (pt(13.6, -13.6), 1.5), (pt(15.6, -7.6), 1)]), 0x3A4058); i.v("M6 -18 C5 -25 7.6 -28 10.4 -28 C13.6 -27.6 13.4 -21 12 -17.6 Z", [0x6FA8D6, 0x3E72A4]); i.f(ribbon([(pt(10.6, -25.6), 1.4), (pt(16, -22.6), 1), (pt(20.6, -22), 0.8)]), 0x6FA8D6); i.f(oval(11.4, -30.4, 2.1, 2.4), 0xC98F68); nonla(i, 11.4, -31.8, 1)
    }

    // MARK: Cà phê

    static let phinFrame = CGRect(x: -34, y: -40, width: 74, height: 44)
    static func phin(_ i: Ink) {
        i.f(oval(1, 0.4, 24, 1.8), 0x1A0C05, 0.35); i.v(oval(0, -0.6, 17, 2.2), [0xFDF8EE, 0xC9BCA4]); i.s(oval(0, -0.8, 13, 1.5), 0x3E6FA0, 0.5)
        let g = SVG.path("M-10 -21 L10 -21 L8.2 -2.4 C8 -1.4 7 -1 6 -1 L-6 -1 C-7 -1 -8 -1.4 -8.2 -2.4 Z"); i.f(g, 0xEAF4F2, 0.45)
        i.clip(g) { i.v(i.r(-11, -14.6, 22, 7), [0x5A2D14, 0x2A1208]); i.v(i.r(-11, -8.4, 22, 3), [0x7A4420, 0xEBD2A2]); i.v(i.r(-11, -6, 22, 6), [0xFBF0D2, 0xE5D0A0]); i.f(oval(0, -14.6, 10, 1), 0x8A5530); for q in 0..<7 { i.f(oval(-7 + Double(q) * 2.2, -14.4, 0.7, 0.35), 0xD9AE78, 0.9) }; i.f(i.r(-8, -20, 1.6, 18, 0.8), 0xFFFFFF, 0.75); i.f(i.r(5.8, -20, 0.8, 17, 0.4), 0xFFFFFF, 0.45) }
        i.s(g, 0xFFFFFF, 0.6, 0.85); i.s(oval(0, -21, 10, 1), 0xFFFFFF, 0.5, 0.8)
        i.v(i.r(-13, -23.6, 26, 1.8, 0.9), [0xF4F7F9, 0x8C959C]); for q in 0..<9 { i.f(oval(-9 + Double(q) * 2.25, -22.8, 0.3, 0.3), 0x4A5258) }
        i.v("M-8.4 -34 L8.4 -34 L7.6 -23.6 L-7.6 -23.6 Z", [0xE9EEF1, 0xFFFFFF, 0x7E888F], across: true); for q in 0..<4 { i.l(-8 + Double(q) * 0.1, -32 + Double(q) * 2.2, 8 - Double(q) * 0.1, -32 + Double(q) * 2.2, 0x59636A, 0.3, 0.7) }
        i.s("M8.2 -32 C13 -32 13 -26 7.9 -26", 0xAEB7BD, 1.1); i.v(i.r(-9.6, -35.6, 19.2, 1.9, 0.9), [0xFFFFFF, 0x8C959C]); i.f(oval(0, -36.6, 1.7, 1.4), 0x5E686F); i.f(oval(-0.5, -37, 0.5, 0.4), 0xFFFFFF)
        i.v("M13 -1.4 L30 -3.4 L30 -2.4 L13 -0.4 Z", [0xF4F7F9, 0x8C959C]); i.v(oval(32.4, -3.2, 3.4, 1.4), [0xFFFFFF, 0x9AA3AA]); i.v(i.r(-31, -4, 7, 4, 0.6), [0xFFFFFF, 0xDAD2C4]); i.v(i.r(-29, -7.4, 6, 3.8, 0.6), [0xFFFFFF, 0xDAD2C4])
    }
    static let paperFrame = CGRect(x: -30, y: -20, width: 62, height: 22)
    static func paper(_ i: Ink) { // báo gấp, kính, lọ hoa cúc
        i.v("M-28 0 L-26 -3.4 L14 -3.4 L16 0 Z", [0xF4EFE2, 0xD6CDB8]); i.s("M-26.6 -2.2 L15 -2.2 M-27.2 -1.1 L15.6 -1.1", 0x9A8F7A, 0.35); i.f("M-26 -3.4 L14 -3.4 L12.6 -4.6 L-24 -4.6 Z", 0xFBF8EF); i.text("TIN SÁNG", -6, -2.6, 2.6, 0x4A3A2A)
        i.s(oval(-12, -6.6, 3, 2.2), 0x2A1E18, 0.7); i.s(oval(-4.6, -6.6, 3, 2.2), 0x2A1E18, 0.7); i.f(oval(-12, -6.6, 3, 2.2), 0xCFE6EE, 0.45); i.f(oval(-4.6, -6.6, 3, 2.2), 0xCFE6EE, 0.45); i.s("M-9 -7 Q-8.3 -7.8 -7.6 -7 M-1.6 -7 L5 -5.4", 0x2A1E18, 0.6)
        i.v("M21 0 L20 -6 C20 -7 21.6 -7.4 21.6 -8.6 L26.4 -8.6 C26.4 -7.4 28 -7 28 -6 L27 0 Z", [0x7FB6C9, 0x3E7389]); for (x, y) in [(20.0, -13.0), (24, -15.6), (28, -12.6)] { i.s("M24 -8 Q\((x + 24) / 2) \(y + 5) \(x) \(y)", 0x4C8A44, 0.6); for q in 0..<10 { let a = Double(q) / 10 * 2 * .pi; i.f(oval(x + cos(a) * 1.9, y + sin(a) * 1.7, 0.9, 0.7), q % 2 == 0 ? 0xFFFFFF : 0xF2EDE0) }; i.f(oval(x, y, 1, 0.95), 0xF2B632) } }

    // MARK: Bể cá


    // MARK: Giáng sinh


    // MARK: Sa Pa

    static let stiltFrame = CGRect(x: -26, y: -32, width: 52, height: 36)
    static func stilt(_ i: Ink) {
        for x in [-15.0, -7, 1, 9, 15] { i.v(i.r(x - 0.7, -8, 1.4, 11), [0x7A5434, 0x3F2A1A]) }; i.l(-15, -4, 15, -4, 0x5A3E26, 0.6); for (x, c) in [(-11.0, UInt32(0x3A2E26)), (4, 0x6B4A30)] { i.f(oval(x, 0, 3, 2), c); i.f(oval(x + 2.8, -1, 1.2, 1.1), c) }
        i.v(i.r(-17, -17, 34, 9), [0xA87848, 0x7A5230]); for j in 0..<17 { i.l(-16.4 + Double(j) * 2.05, -17, -16.4 + Double(j) * 2.05, -8, 0x4E331C, 0.35) }; i.f(i.r(-19, -8.6, 38, 1.4), 0x8A6238); for j in 0..<13 { i.l(-18.4 + Double(j) * 3.05, -12, -18.4 + Double(j) * 3.05, -8.4, 0xC79A62, 0.4) }; i.l(-19, -12, 19, -12, 0xC79A62, 0.6)
        i.f(i.r(-3, -16, 5, 7.6), 0x2A1A10); for x in [-13.0, 7] { i.v(i.r(x, -15.6, 5, 3), [0xFFE3A0, 0xF0A848]) }
        let r = SVG.path("M-24 -14 C-19 -17 -13 -24 -10 -30 L10 -30 C13 -24 19 -17 24 -14 Z"); i.v(r, [0xB59B6A, 0x75603C]); i.clip(r) { for j in 0..<150 { let x = -24 + 48 * hash(j, 1), y = -31 + 16 * hash(j, 2); i.l(x, y, x + x * 0.05, y + 2.6, j % 2 == 0 ? 0xDCC592 : 0x4E3E25, 0.35, 0.65) } }; i.v(i.r(-11, -31.2, 22, 2, 1), [0xD9C08A, 0x8A7248])
        i.l(18, -8, 23, 3, 0x6B4A2E, 0.8); i.l(20.4, -8, 25.4, 3, 0x6B4A2E, 0.8); for j in 0..<5 { i.l(18.6 + Double(j), -6 + Double(j) * 2, 21 + Double(j), -6 + Double(j) * 2, 0x6B4A2E, 0.6) }
    }
    static let hmongFrame = CGRect(x: -9, y: -28, width: 18, height: 30)
    static func hmong(_ i: Ink, _ n: Int) { // áo chàm thêu, váy xếp, gùi
        i.v("M-6.6 -18.6 L-1.4 -18.6 L-2 -10.4 L-5.6 -10.4 Z", [0xC49A5C, 0x7D5A30]); for j in 0..<3 { i.l(-6.4, -17 + Double(j) * 2.4, -1.6, -17 + Double(j) * 2.4, 0x5A3E1E, 0.35) }; for j in 0..<5 { i.f(oval(-5.8 + Double(j) * 0.95, -19 - 0.8 * hash(j, n), 1, 0.9), [0x5CA04A, 0x7DBB55][j % 2]) }
        i.f(i.r(-1.9, -4, 1.6, 4), 0x1E2440); i.f(i.r(0.6, -4, 1.6, 4), 0x1E2440); i.f(oval(-0.8, -0.3, 1.5, 0.6), 0x3A2A20); i.f(oval(2, -0.3, 1.5, 0.6), 0x3A2A20)
        let sk = SVG.path("M-2.6 -11.6 L2.8 -11.6 L5 -3 L-4.6 -3 Z"); i.f(sk, 0x23305E); i.clip(sk) { for j in 0..<9 { i.l(-2.4 + Double(j) * 0.6, -12, -4.4 + Double(j) * 1.15, -3, 0x101836, 0.3) }; i.f(i.r(-6, -5.6, 12, 1), 0xE5383B); i.f(i.r(-6, -4.4, 12, 0.6), 0xF2C94C); i.f(i.r(-6, -7.2, 12, 0.6), 0x4FC0C8) }
        i.f("M-2.6 -18.6 C-2 -19.8 2 -19.8 2.6 -18.6 L2.8 -11 L-2.6 -11 Z", 0x2B3A70); i.f(i.r(-2.6, -12.4, 5.4, 1.2), 0xE5383B); i.s("M0 -19 L1.2 -12.4", 0xF2C94C, 0.6); i.f(ribbon([(pt(1.4, -18), 1), (pt(3.4, -15), 0.9), (pt(4.6, -13), 0.7)]), 0x2B3A70); i.f(oval(3.6, -14.8, 1, 0.5), 0xE5383B); i.s(oval(0.7, -18.6, 1.3, 0.9), 0xE3E9EE, 0.4)
        i.f(oval(0.5, -22, 2, 2.4), 0xD9A07A); i.f(oval(1.7, -22, 0.28, 0.35), 0x231711); i.f("M-2.2 -22.6 C-2.2 -27.4 3 -27.4 3 -23 C1.4 -24 -0.6 -23.8 -2.2 -22.6 Z", n % 2 == 0 ? 0xC2274E : 0x1E2440); i.s("M-2 -23.6 C-0.6 -24.8 1.6 -24.8 2.9 -23.8", 0xF2C94C, 0.5)
    }
}
