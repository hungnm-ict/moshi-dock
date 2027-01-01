import SwiftUI

extension Mural {
    static let wood: UInt32 = 0x2B1A12, son: UInt32 = 0xD24A30, leafy: UInt32 = 0x3F7D5A, hoe: UInt32 = 0xEBAA2E, diep: UInt32 = 0xFFF6DC
    static func cut(_ i: Ink, _ q: String, _ c: UInt32, _ w: Double = 0.9) { i.at(0.5, 0.4) { i.f(q, c) }; i.s(q, wood, w) }
    static func cut(_ i: Ink, _ q: Path, _ c: UInt32, _ w: Double = 0.9) { i.at(0.5, 0.4) { i.f(q, c) }; i.s(q, wood, w) }

    static let roosterFrame = CGRect(x: -46, y: -55, width: 70, height: 58)
    static func rooster(_ i: Ink) {
        for (n, q) in ["M-12 -20 C-26 -30 -30 -44 -20 -52 C-24 -40 -18 -30 -8 -24 Z", "M-13 -18 C-32 -24 -40 -36 -34 -48 C-32 -34 -24 -26 -10 -21 Z", "M-13 -16 C-30 -16 -42 -24 -42 -36 C-36 -26 -26 -20 -11 -18 Z"].enumerated() { cut(i, q, [leafy, son, hoe][n], 1) }
        for x in [-3.0, 4] { i.l(x, -9, x + 0.5, 0, 0xD98A1E, 1.8); i.l(x + 0.5, 0, x + 4.6, 0.4, 0xD98A1E, 1.2); i.l(x + 0.5, 0, x - 3, 0.4, 0xD98A1E, 1.2) }
        cut(i, "M-14 -18 C-14 -8 -4 -5 4 -8 C13 -11 15 -20 14 -30 C14 -36 12 -40 10 -42 L4 -40 C4 -32 0 -27 -5 -26 C-10 -25 -14 -23 -14 -18 Z", 0xF0B63A, 1.1)
        cut(i, "M4 -40 C2 -30 1 -26 -3 -22 C2 -23 3 -19 6 -19 C8 -22 11 -20 13 -22 C15 -28 13 -37 10 -42 Z", son); for j in 0..<4 { let q = Double(j); i.s("M\(5 + q * 1.7) -37 C\(4 + q * 2) -30 \(2 + q * 2.6) -26 \(1 + q * 3) -23", wood, 0.5) }
        cut(i, "M-10 -20 C-8 -26 2 -24 5 -17 C1 -11 -7 -11 -10 -14 Z", leafy); for j in 0..<3 { let q = Double(j) * 3.6; i.s("M\(-7 + q) -19 Q\(-4 + q) -16 \(-7 + q) -13", wood, 0.7) }
        cut(i, "M4 -42 C2 -48 5 -50 6 -47 C6 -52 10 -52 10 -48 C12 -51 14 -48 13 -43 Z", son, 0.8)
        cut(i, "M13 -42 L20 -39.6 L13 -38 Z", hoe, 0.7); cut(i, "M11 -38 C12 -33 15 -33 14.6 -37.6 Z", son, 0.7); i.f(oval(9.6, -41.4, 1.7, 1.7), diep); i.f(oval(10, -41.4, 0.9, 0.9), wood)
    }
    static func swirl(_ i: Ink, _ x: Double, _ y: Double, _ r: Double) {
        i.at(x, y, r / 6) { i.f(oval(0, 0, 6, 6), 0xFFF3D2); i.f("M0 -6 C8 -6 8 6 0 6 C4 5.4 4 0 0 0 C-4 0 -4 -5.4 0 -6 Z", leafy); i.s(oval(0, 0, 6, 6), wood, 0.9); i.s("M0 -6 C4 -5 4 0 0 0 C-4 0 -4 5 0 6", wood, 0.8); i.f(oval(0, -3, 1, 1), wood); i.f(oval(0, 3, 1, 1), son) }
    }
    static func pig(_ i: Ink, _ body: UInt32) {
        for x in [-15.0, -9, 10, 16] { cut(i, "M\(x - 2.6) -9 L\(x - 2) 0 L\(x + 2) 0 L\(x + 2.6) -9", body) }
        cut(i, "M-22 -16 C-22 -28 -10 -31 0 -28 C8 -31 18 -30 22 -24 L30 -21 C32 -18 31 -14 29 -13 C24 -11 21 -9 18 -7 C8 -2 -8 -2 -16 -6 C-21 -9 -22 -12 -22 -16 Z", body, 1.1)
        cut(i, "M14 -29 C10 -35 18 -37 21 -30 Z", hoe); i.s("M22 -21 Q24 -23 26 -20.6", wood, 0.9); i.s("M29 -20 C27.6 -18 27.6 -16 28.6 -13.6", wood, 0.7); i.s("M22 -13.6 Q25 -12 27 -14", wood, 0.7)
        i.s("M-22 -18 C-28 -18 -28 -24 -24 -24 C-21 -24 -22 -20 -25 -21", wood, 1); swirl(i, -10, -17, 5.6); swirl(i, 7, -17, 5.6); i.s("M-4 -28 C-6 -31 -2 -33 0 -30 C2 -33 6 -31 4 -28.6", wood, 0.8)
    }
    static func peony(_ i: Ink, _ c: UInt32) {
        for d in [-1.0, 1] { cut(i, "M0 2 C\(d * 8) 4 \(d * 14) -1 \(d * 17) -6 C\(d * 9) -7 \(d * 3) -4 0 2 Z", leafy, 0.8); i.s("M0 2 Q\(d * 8) -1 \(d * 15) -5", wood, 0.5) }
        for (r, n) in [(9.0, 8), (5.6, 6)] { for j in 0..<n { let a = Double(j) / Double(n) * 2 * .pi; cut(i, oval(cos(a) * r * 0.62, -8 + sin(a) * r * 0.62, r * 0.46, r * 0.46), r > 6 ? c : 0xF6C9A0, 0.7) } }
        cut(i, oval(0, -8, 2.2, 2.2), hoe, 0.7)
    }
    static func chick(_ i: Ink) {
        i.l(-0.6, -2, -0.8, 0.4, 0xD98A1E, 0.8); i.l(1, -2, 1.2, 0.4, 0xD98A1E, 0.8); cut(i, "M-4.4 -6.4 C-3.4 -4 -3 -1.4 0.4 -1.4 C3.6 -1.4 4.4 -4 3.6 -6.4 C1.4 -8 -1.6 -5 -4.4 -6.4 Z", 0xF6CF4A, 0.7)
        cut(i, oval(3.4, -8, 2.2, 2.1), 0xF6CF4A, 0.7); i.f(oval(4, -8.2, 0.45, 0.45), wood); i.f("M5.4 -8.4 L7.4 -7.6 L5.4 -7 Z", son)
    }
    static let catFrame = CGRect(x: -26, y: -42, width: 52, height: 45)
    static func cat(_ i: Ink, _ u: Double) {
        let wag = 3 * sin(u * 2 * .pi)
        let tail = "M-10 -3 C-24 -2 -24 \(-16 - wag) -18 \(-22 - wag)"; i.s(tail, wood, 5); i.s(tail, hoe, 3.2)
        cut(i, "M-13 0 C-18 -10 -13 -21 -4 -23 C5 -23 10 -12 10 0 Z", hoe, 1.1); cut(i, "M-4 -20 C1 -20 5 -12 4 -3 C0 -1 -4 -2 -5 -5 C-6 -11 -6 -16 -4 -20 Z", diep, 0.8)
        for (a, b) in [(-13.4, -14.0), (-14.4, -9.6), (-14.2, -5.4)] { i.s("M\(a) \(b) Q\(a + 4) \(b + 0.4) \(a + 6) \(b + 2)", leafy, 1.5) }
        for x in [-2.0, 6] { cut(i, oval(x, -1, 4, 2), diep, 0.8); i.l(x + 0.4, -1.6, x + 0.4, 0.4, wood, 0.4) }
        cut(i, "M6 -15 C10 -18 13 -17 17.4 -\(18.4 + wag * 0.3) C19.4 -17.6 19 -14.6 16.6 -14.4 C13 -13 10 -11 7 -10 Z", hoe)
        cut(i, "M-6 -31 L-5.6 -40 L-0.4 -35.4 L6.4 -35.4 L11.6 -40 L12 -31 C13.4 -24 9 -20.6 3 -20.6 C-3 -20.6 -7.4 -24 -6 -31 Z", hoe, 1.1)
        for x in [-1.4, 7.4] { cut(i, oval(x, -29.6, 2.4, 2.4), diep, 0.7); i.f(oval(x + 0.6, -29.4, 0.9, 1.7), wood) }
        i.f("M1.6 -26.6 L4.4 -26.6 L3 -25 Z", son); i.s("M3 -25 C2.4 -23.2 0.6 -23.2 -0.2 -24 M3 -25 C3.6 -23.2 5.4 -23.2 6.2 -24", wood, 0.6); for d in [-1.0, 1] { for q in 0..<3 { i.l(3 + d * 5, -25.4 + Double(q), 3 + d * 11, -27 + Double(q) * 1.9, wood, 0.35) } }
        i.s("M0.6 -35 L1.4 -32.4 M3 -35.4 L3 -32.4 M5.4 -35 L4.6 -32.4", leafy, 1)
    }
    enum Gear { case horn, bird, fish, flag, pole }
    static let mouseFrame = CGRect(x: -26, y: -36, width: 42, height: 39)
    static func mouse(_ i: Ink, _ fur: UInt32, _ coat: UInt32, _ gear: Gear, _ u: Double) {
        let s = sin(u * 2 * .pi) * 1.5
        i.s("M3.4 -3 C10 -1 12.6 -7 9.6 -12", wood, 1.7); i.s("M3.4 -3 C10 -1 12.6 -7 9.6 -12", fur, 0.8)
        for (a, d) in [(-1.6, s), (2, -s)] { i.l(a, -4, a - 0.6 + d, -0.2, wood, 2); i.l(a, -4, a - 0.6 + d, -0.4, fur, 1); i.l(a - 0.6 + d, 0, a - 2.4 + d, 0.2, wood, 1.1) }
        cut(i, "M-3.8 -3.6 C-4.8 -10 -2.8 -13.4 0.4 -13.4 C4.2 -13 5.8 -8 5 -3 C2 -2 -1.6 -2.2 -3.8 -3.6 Z", coat); i.l(-3.8, -6.6, 5, -6.4, wood, 0.5); i.l(-3.9, -5.6, 5, -5.4, diep, 0.6)
        cut(i, "M-10 -13.4 C-6 -18.8 0 -19.8 2.8 -15.8 C3.4 -12.4 -1 -11 -4 -11.6 C-6.6 -12 -9 -12.2 -10 -13.4 Z", fur); cut(i, oval(1.6, -18.4, 2.4, 2.4), fur, 0.8); i.f(oval(1.6, -18.2, 1.2, 1.2), son, 0.75); i.f(oval(-4.4, -15.2, 0.75, 0.75), wood); i.f(oval(-9.9, -13.5, 0.7, 0.6), wood)
        func arm(_ x: Double, _ y: Double) { i.s(Path { $0.move(to: pt(-0.6, -10.4)); $0.addLine(to: pt(x, y)) }, wood, 2.1); i.s(Path { $0.move(to: pt(-0.6, -10.4)); $0.addLine(to: pt(x, y)) }, coat, 1.1); i.f(oval(x, y, 0.9, 0.9), fur) }
        switch gear {
        case .horn: cut(i, "M-10 -13.6 L-19 -18.4 L-23.6 -24.6 L-25 -15.4 L-19.6 -16.4 L-10 -12.4 Z", hoe, 0.8); arm(-12, -13)
        case .bird: arm(-8, -8.4); i.f(i.r(-15, -8.4, 9, 1.4, 0.5), son); i.s(i.r(-15, -8.4, 9, 1.4, 0.5), wood, 0.6); cut(i, "M-17 -11.4 C-15.6 -14.6 -12 -14 -10.6 -12 L-6.4 -14 L-7.4 -10 C-9.4 -7.8 -14 -8 -15.4 -10 Z", leafy, 0.8); i.f(oval(-14.6, -11.8, 0.5, 0.5), diep)
        case .fish: arm(-8, -9.4); i.l(-14, -13, -6, -9, wood, 1); i.l(-13, -12.6, -13, -9.6, wood, 0.5); cut(i, "M-13 -10 C-16.4 -7 -16 -2.4 -13.4 -0.4 L-16 2 L-10.4 2 L-12.6 -0.4 C-10 -2.4 -9.6 -7 -13 -10 Z", son, 0.8); for q in 0..<3 { i.s("M\(-15) \(-6 + Double(q) * 2) q2 1.4 4 0", wood, 0.4) }; i.f(oval(-13.6, -7.8, 0.5, 0.5), diep)
        case .flag: arm(-5.6, -9); i.l(-6, -2, -6, -31, wood, 1.1); cut(i, "M-17 -27 C-13 -36 1 -36 5 -27 C2 -28.6 -1 -28.6 -3 -26.8 C-5 -28.4 -8 -28.4 -10 -26.8 C-12 -28.4 -15 -28.4 -17 -27 Z", son); i.s("M-6 -33.6 L-10 -27 M-6 -33.6 L-3 -27", wood, 0.5); for q in 0..<5 { i.l(-16 + Double(q) * 5, -26.4, -16 + Double(q) * 5, -23.6, hoe, 0.9) }
        case .pole: arm(-3.4, -13)
        }
    }
    static let groomFrame = CGRect(x: -30, y: -44, width: 62, height: 47)
    static func groom(_ i: Ink, _ u: Double) {
        let s = 2.2 * sin(u * 2 * .pi)
        i.s("M17 -19 C25 -20 26 -10 22 -4", wood, 4.4); i.s("M17 -19 C25 -20 26 -10 22 -4", leafy, 2.8)
        for (x, d) in [(-10.0, s), (-5, -s), (9, -s), (14, s)] { cut(i, "M\(x - 1.8) -12 L\(x - 1.4 + d) 0 L\(x + 2 + d) 0 L\(x + 2.4) -12", 0xC8583A, 0.8); i.f(i.r(x - 1.6 + d, -2, 3.8, 2.2, 0.4), wood) }
        cut(i, "M-14 -14 C-14 -20 -4 -22 4 -21 C12 -22 18 -21 18 -14 C16 -8 -10 -7 -14 -14 Z", 0xC8583A, 1.1)
        cut(i, "M-14 -13 C-19 -20 -18 -28 -15 -32 L-12 -36 L-11 -31.6 L-6 -30 C-5 -25 -6 -20 -4 -18 Z", 0xC8583A, 1.1); cut(i, "M-15 -32 C-20 -31 -26 -27 -27 -23.6 C-26 -21.4 -23 -21.8 -20 -23.6 L-13 -26 Z", 0xC8583A, 1); i.f(oval(-17.4, -28.6, 0.9, 0.9), wood)
        i.s("M-10.4 -31.6 C-6 -28 -4 -22 -4 -18", leafy, 2.4); i.s("M-26 -23 C-20 -20 -10 -20 -4 -19", hoe, 0.9)
        cut(i, "M-5 -21 L10 -21 L9 -13 L-3 -13 Z", hoe, 0.8); swirl(i, 3, -17, 2.8)
        i.at(2.4, -14.6) {
            cut(i, "M-4 -5 C-5 -12 -3 -14.6 0.6 -14.6 C4.6 -14 6 -9 5.4 -4.4 L-1 -3 L-3.4 2 L-6.6 1.4 Z", 0x3A6A9A); cut(i, "M-10 -14.6 C-6 -20 0 -21 2.8 -17 C3.4 -13.6 -1 -12.2 -4 -12.8 C-6.6 -13.2 -9 -13.4 -10 -14.6 Z", 0xD9C8A0); i.f(oval(-4.4, -16.4, 0.75, 0.75), wood)
            i.f("M-5.4 -18.4 L-4 -24 C-1 -26 3 -25 3.6 -21 L4 -17.4 Z", wood); i.f("M3.4 -21 C7 -23.6 11 -23 13 -21 C10 -19.6 6 -19.4 3.4 -19.6 Z", wood); i.f("M-5 -21 C-8 -23.4 -11 -23 -12.6 -21.4 C-10 -20 -7 -19.6 -4.6 -19.8 Z", wood); i.f(oval(-2, -21.4, 0.9, 0.9), hoe)
        }
    }
    static let chairFrame = CGRect(x: -40, y: -46, width: 82, height: 49)
    static func chair(_ i: Ink, _ u: Double) {
        for (x, c) in [(-27.0, leafy), (27, 0x3A6A9A)] { i.at(x + 2, -0.6) { mouse(i, 0xD9C8A0, c, .pole, u + (x > 0 ? 0.5 : 0)) } }
        i.l(-38, -13.4, 40, -13.4, wood, 2.6); i.l(-38, -13.4, 40, -13.4, 0xC98A3C, 1.4)
        cut(i, "M-13 -4 L-12 -27 L12 -27 L13 -4 Z", son, 1.1); cut(i, i.r(-8.6, -24, 17.2, 14, 2), diep, 0.8)
        i.at(1, -7.4, 0.86) { i.clip(i.r(-12, -19.6, 22, 17)) { cut(i, "M-5 0 C-6 -8 -3 -11.6 0.4 -11.6 C4.6 -11 6 -6 6 0 Z", 0xE58A9A); cut(i, "M-9 -13.4 C-6 -18 0 -18.8 2.8 -15.8 C3.4 -12.4 -1 -11 -4 -11.6 C-6 -12 -8 -12.2 -9 -13.4 Z", 0xF0DFB8); i.f(oval(-4, -15, 0.7, 0.7), wood); i.f("M-3 -17 C0 -20.4 5 -18 4.4 -11 L2.4 -13 Z", leafy) } }
        for q in 0..<6 { swirl(i, -10 + Double(q) * 4, -6.6, 1.5) }
        cut(i, "M-19 -26 C-14 -28 -10 -31 -7 -36 L7 -36 C10 -31 14 -28 19 -26 C20 -28 21 -28.6 22 -28.4 L20 -24 L-20 -24 L-22 -28.4 C-21 -28.6 -20 -28 -19 -26 Z", leafy, 1); cut(i, "M-4 -36 L0 -43 L4 -36 Z", hoe, 0.9); i.s("M-8 -34 L-13 -25 M0 -36 L0 -25 M8 -34 L13 -25", wood, 0.6); for x in [-17.0, 17] { i.l(x, -24, x, -18, wood, 0.6); cut(i, oval(x, -16.4, 1.9, 2.1), hoe, 0.7) }
    }
    static let carpFrame = CGRect(x: -34, y: -58, width: 74, height: 61)
    static func carp(_ i: Ink) {
        cut(i, oval(25, -46, 9, 9), hoe, 1); i.s(oval(25, -46, 6.8, 6.8), wood, 0.4); for j in 0..<3 { cut(i, "M\(10 + Double(j) * 9) -35.6 q3 -4 7 -1 q5 -2 6 2 l-14 0 Z", diep, 0.6) }
        for j in 0..<4 { let r = 26 - Double(j) * 5; i.s("M\(-r) 0 C\(-r * 0.6) \(-5 + Double(j)) \(r * 0.6) \(-5 + Double(j)) \(r) 0", [0x3A6A9A, wood, 0x3A6A9A, wood][j], 0.9) }
        cut(i, "M-7 -5 C-14 -4 -21 -8 -24 -14 C-17 -13 -13 -13 -9 -11 Z", son); cut(i, "M-5 -4 C-3 1 3 3 11 1 C7 -2 3 -6 -1 -8 Z", son)
        cut(i, "M-15 -27 C-23 -25 -27 -17 -25 -12 C-21 -16 -17 -17 -13 -17 Z", leafy); cut(i, "M1 -26 C8 -25 12 -19 11 -14 C7 -17 3 -17 0 -17 Z", leafy)
        let body = SVG.path("M-4 -3 C-16 -8 -18 -26 -8 -37 C-2 -44 8 -46 14 -41 C15 -36 10 -34 6 -31 C0 -24 3 -14 -1 -4 Z"); cut(i, body, 0xE58A4A, 1.2)
        i.clip(body) { for r in 0..<6 { for q in 0..<5 { let x = -16 + Double(q) * 4.6 + Double(r % 2) * 2.3, y = -31 + Double(r) * 4.6; i.f(oval(x, y, 2.5, 2.3), r % 2 == 0 ? son : hoe); i.s(oval(x, y, 2.5, 2.3), wood, 0.5) } } }
        i.s("M-9 -36 C-4 -34 0 -33 4 -30", wood, 0.9); i.f(oval(4.6, -40, 2.1, 2.1), diep); i.s(oval(4.6, -40, 2.1, 2.1), wood, 0.7); i.f(oval(5.2, -40.4, 1, 1), wood); i.s("M14 -41 C17 -43 19 -42 20 -40 M13.4 -38.6 C16 -37 17.6 -37 18.6 -35.6", wood, 0.7)
    }
    static func donghoSky(_ i: Ink, _ L: Double) {
        i.at(L * 0.072, 0, 1.04) { rooster(i) }; i.at(L * 0.94, 0, -1.02, 1.02) { rooster(i) }
        for (u, z, c) in [(0.196, 0.9, son), (0.628, 0.94, 0xE58A9A), (0.812, 0.8, hoe)] { i.at(L * u, -1.2, z) { peony(i, c) }; cut(i, oval(L * u, 0, 12 * z, 1.7), leafy, 0.6) }
        i.at(L * 0.868, 0) { carp(i) }
        i.l(L * 0.22, 0.4, L * 0.61, 0.4, wood, 0.8)
    }
    static func donghoGround(_ i: Ink, _ L: Double, _ H: Double) {
        i.v(i.r(-10, -1, L + 20, H + 5), [0xF8E9C6, 0xEDD8A8]); grain(i, i.r(0, 0, L, H), 0xFFFDF0, 0.12, 211) { _, _ in 0.8 }; grain(i, i.r(0, 0, L, H), 0xCDA968, 0.06, 217) { _, _ in 0.7 }
        for j in 0..<Int(L / 1.4) { let x = Double(j) * 1.4; i.l(x, 0, x + 2, H, 0xCDAA6A, 0.18, 0.4) }
        var x = -8.0
        while x < L + 20 { for (r, c) in [(11.0, son), (8, 0xF6E6C0), (5.6, leafy), (2.8, 0xF6E6C0)] { let p = Path { $0.addArc(center: pt(x, H + 2), radius: r, startAngle: .degrees(180), endAngle: .degrees(360), clockwise: false) }; i.f(p, c); i.s(p, wood, 0.6) }; x += 19 }
        i.l(-10, 3.4, L + 10, 3.4, wood, 0.8); i.l(-10, 5.8, L + 10, 5.8, son, 1.6)
    }

    static let keoFrame = CGRect(x: -32, y: -62, width: 64, height: 64)
    static func keo(_ i: Ink) {
        i.v(i.r(-25, -3, 50, 4, 0.6), [0xD9C8A6, 0x9C8966]); i.v(i.r(-22, -5, 44, 2.4, 0.4), [0xE6D6B4, 0xB09C78])
        func eave(_ y: Double, _ w: Double, _ h: Double) {
            let left = "M\(-w - 4) \(y - 4.6) C\(-w - 1) \(y - 0.4) \(-w + 4) \(y + 0.6) \(-w + 9) \(y + 0.4) L\(w - 9) \(y + 0.4) C\(w - 4) \(y + 0.6) \(w + 1) \(y - 0.4) \(w + 4) \(y - 4.6)"
            let p = SVG.path(left + " C\(w - 1) \(y - 3.4) \(w - 6) \(y - 5) \(w * 0.62) \(y - h) L\(-w * 0.62) \(y - h) C\(-w + 6) \(y - 5) \(-w + 1) \(y - 3.4) \(-w - 4) \(y - 4.6) Z")
            i.v(p, [0xB5603E, 0x7C3524]); i.clip(p) { var x = -w - 4; while x < w + 4 { i.l(x * 0.72, y - h, x, y + 1, 0x4E1E14, 0.35, 0.6); x += 1.7 }; for q in 1..<4 { let r = y - h * Double(q) / 4; i.l(-w - 4, r, w + 4, r, 0xE09A72, 0.25, 0.5) } }
            i.s(left, 0xF0B98A, 0.6); i.l(-w * 0.62, y - h, w * 0.62, y - h, 0x4E1E14, 1)
        }
        func brackets(_ y: Double, _ w: Double) { i.v(i.r(-w, y - 3.6, w * 2, 3.8), [0x4A2A18, 0x6E4326]); var x = -w + 1; while x < w { i.f("M\(x - 1.3) \(y - 3.4) L\(x + 1.3) \(y - 3.4) L\(x) \(y - 0.2) Z", 0xA8683C); x += 3 } }
        func hall(_ y: Double, _ H: Double, _ w: Double, _ n: Int) {
            i.v(i.r(-w, y - H, w * 2, H), [0x3A2014, 0x5A3420]); let c = w * 2 / Double(n)
            for j in 0..<n { let x = -w + Double(j) * c; i.v(i.r(x + 1, y - H + 1.2, c - 2, H - 3), [0x24120A, 0x7A4A28]); for q in 1..<4 { let r = x + 1 + (c - 2) * Double(q) / 4; i.l(r, y - H + 1.4, r, y - 2, 0xB4793F, 0.4, 0.8) } }
            for j in 0...n { i.v(i.r(-w + Double(j) * c - 0.8, y - H, 1.6, H), [0x9A5E34, 0x6B3D20]) }; i.f(i.r(-w, y - 1.8, w * 2, 1.8), 0x8A5230)
        }
        hall(-4, 14, 19, 5); i.f(i.r(-3.4, -15.4, 6.8, 11.4), 0x1A0D08); i.v("M-2 -14.6 C-2.2 -9.6 -2.8 -8 -3.2 -7 L3.2 -7 C2.8 -8 2.2 -9.6 2 -14.6 Z", [0xD9B45A, 0x8A6420])
        eave(-17, 27, 8); brackets(-24.6, 15.6); hall(-27.8, 6.4, 15, 5); eave(-33.6, 22, 7.4); brackets(-40.6, 12); hall(-43.6, 5, 11.4, 4); eave(-48, 17.6, 8.6)
        for d in [-1.0, 1] { i.v("M\(d * 10.8) -56.6 C\(d * 13) -58 \(d * 13.4) -60.6 \(d * 11.4) -61.6 C\(d * 11.6) -59.6 \(d * 10) -58.4 \(d * 8) -58 Z", [0xF0B98A, 0x9A4A30]) }
    }
    static func ricePlant(_ i: Ink, _ x: Double, _ y: Double, _ z: Double, _ s: Int) {
        i.at(x, y, z) {
            for j in 0..<7 {
                let a = (Double(j) - 3) * 1.5 + hash(j, s), H = 9 + 4 * hash(j, s + 1), d = hash(j, s + 2) > 0.45 ? 1.0 : -1
                i.s("M\(a * 0.4) 1 Q\(a) \(-H) \(a + d * 4.4) \(-H + 1.2)", j % 2 == 0 ? 0xB98F22 : 0xD9B23A, 0.6)
                for q in 0..<6 { let u = Double(q) / 5; i.f(oval(a + d * (1.2 + 4.4 * u), -H + 0.4 + 2.6 * u * u, 0.9, 0.62), q % 2 == 0 ? 0xF6CF4A : 0xE2A92C) }
            }
            i.s("M-1 1 Q-5 -5 -7.6 -6.4", 0x9DB23E, 0.7); i.s("M1 1 Q5 -6 8 -6.6", 0x86A038, 0.7)
        }
    }
    static func seaHut(_ i: Ink) {
        for x in [-8.0, -3, 3, 8] { i.l(x, -20, x * 1.12, 3, 0x5A3E2A, 0.9) }; i.l(-9, -9, 9, -15, 0x5A3E2A, 0.5); i.l(9, -9, -9, -15, 0x5A3E2A, 0.5)
        i.f(i.r(-11, -21, 22, 1.8), 0x7A5638); i.v(i.r(-7.6, -30, 15.2, 9.2), [0xA87A4C, 0x6B4A2E]); i.f(i.r(-2.4, -27.6, 4.8, 6.8), 0x2E1E16); for j in 0..<7 { let x = -7 + Double(j) * 2.3; i.l(x, -30, x, -21, 0x5A3E2A, 0.3, 0.7) }
        i.v("M-11 -29.4 L-6.4 -37 L6.4 -37 L11 -29.4 Z", [0xD9B878, 0x8E6C40]); for j in 0..<10 { i.l(-6 + Double(j) * 1.3, -37, -10.4 + Double(j) * 2.3, -29.4, 0x6B4E2C, 0.3, 0.7) }
        i.l(6, -9, 9.8, 2, 0x5A3E2A, 0.5); i.l(8, -20, 11.6, 2, 0x5A3E2A, 0.5); i.s("M-11 -20 L-20 2 M-11 -20 L-17 2 M-20 2 L-10 -8", 0x5A3E2A, 0.35, 0.8)
    }
    static func sedge(_ i: Ink, _ c: UInt32, _ H: Double) {
        for j in -7...7 { let q = Double(j), a = c == 0xF2E6C0 ? 0xD8C48A as UInt32 : c; i.l(q * 0.85, 0, q * 0.16, -H * 0.42, j % 3 == 0 ? 0xF2E6C0 : a, 0.85); i.s("M\(q * 0.16) \(-H * 0.42) Q\(q * 0.6) \(-H * 0.72) \(q * 1.45) \(-H + abs(q) * 0.5)", j % 3 == 1 ? 0xF2E6C0 : a, 0.85) }
        i.f(i.r(-1.7, -H * 0.46, 3.4, 1.7, 0.7), 0x7A3A1E)
    }
    static func mat(_ i: Ink) {
        for x in [-18.0, 18] { i.l(x, -28, x * 1.05, 1, 0x7A5638, 1.1) }; i.l(-20, -27, 20, -27, 0x7A5638, 1.2)
        i.v(i.r(-16, -26.6, 32, 23), [0xFBF0D0, 0xE6D09A]); i.s(i.r(-14.6, -25.2, 29.2, 20.2), 0xC8352E, 1.2); i.s(i.r(-12.6, -23.2, 25.2, 16.2), 0x2E7A4E, 0.6)
        for x in [-9.0, 9] { for j in 0..<6 { let a = Double(j) / 6 * 2 * .pi; i.f(oval(x + 2 * cos(a), -15.2 + 2 * sin(a), 1.2, 1.2), 0xC8352E) }; i.f(oval(x, -15.2, 1.2, 1.2), 0xF2B53A) }
        i.s("M-3.6 -20 L3.6 -20 M0 -21.6 L0 -18.4 M-3 -18.4 L3 -18.4 M-2 -16.8 L2 -16.8 L2 -14.6 L-2 -14.6 Z M-3.6 -12.8 L3.6 -12.8 M-2 -11.2 L2 -11.2 L2 -9 L-2 -9 Z", 0xC8352E, 0.8)
        var y = -26.0; while y < -4 { i.l(-16, y, 16, y, 0xA88A4A, 0.18, 0.5); y += 1.1 }
    }
    static func waterStage(_ i: Ink) {
        for x in [-33.0, -20, 20, 33] { i.v(i.r(x - 1.3, -23, 2.6, 26), [0xD8402E, 0x8A1E18]) }
        i.v(i.r(-32, -20, 64, 20), [0x5A1A16, 0x2E100E]); for q in 0..<22 { let x = -19 + Double(q) * 1.8; i.v(i.r(x, -20, 1.5, 21), q % 2 == 0 ? [0xE8553C, 0xB02A20] : [0x3F9A5A, 0x1F6A3C]) }; i.f(i.r(-32, -21.4, 64, 2.2), 0xF2C04A)
        for x in [-26.6, 26.6] { i.f(i.r(x - 5, -18, 10, 14), 0xF6DFA6); i.text(x < 0 ? "RỐI" : "NƯỚC", x, -11, x < 0 ? 4 : 3, 0xA8241C, .heavy) }
        func eave(_ y: Double, _ w: Double, _ h: Double) { let p = SVG.path("M\(-w - 6) \(y - 7) C\(-w - 2) \(y - 1) \(-w + 4) \(y) \(-w + 10) \(y) L\(w - 10) \(y) C\(w - 4) \(y) \(w + 2) \(y - 1) \(w + 6) \(y - 7) C\(w) \(y - 5) \(w - 7) \(y - 5) \(w * 0.7) \(y - h) L\(-w * 0.7) \(y - h) C\(-w + 7) \(y - 5) \(-w) \(y - 5) \(-w - 6) \(y - 7) Z"); i.v(p, [0xD06A3E, 0x8E3A24]); i.clip(p) { var x = -w; while x < w { i.l(x * 0.8, y - h, x, y + 1, 0x5A1E12, 0.35, 0.6); x += 2 } }; i.l(-w * 0.7, y - h, w * 0.7, y - h, 0xF2C04A, 0.9) }
        eave(-22, 38, 10); i.v(i.r(-17, -36, 34, 5), [0x8A2A1E, 0xC84A30]); eave(-35, 23, 9); for d in [-1.0, 1] { i.s("M\(d * 14) -44 C\(d * 9) -48 \(d * 6) -44 \(d * 3) -47", 0xF2C04A, 1.4) }; i.f(oval(0, -47.6, 2.4, 2.4), 0xF26A3A); i.f(oval(0, -47.6, 1.2, 1.2), 0xFFF0B0)
        for d in [-1.0, 1] { i.l(d * 43, 2, d * 43, -40, 0x7A5638, 0.9); for (n, c) in [0xE8402E as UInt32, 0xF2C04A, 0x3F9A5A].enumerated() { let y = -39 + Double(n) * 7; i.f("M\(d * 43) \(y) L\(d * 52) \(y + 3) L\(d * 43) \(y + 6) Z", c) } }
    }
    static let puppetFrame = CGRect(x: -20, y: -28, width: 42, height: 31)
    static func waterDragon(_ i: Ink) {
        let neck: [(CGPoint, Double)] = [(pt(-16, 2), 2.6), (pt(-15, -5), 3.2), (pt(-10, -8), 3.2), (pt(-6, -3), 3), (pt(-1, -2), 3), (pt(2, -9), 3.2), (pt(4, -17), 3)]
        i.f(ribbon(neck.map { ($0.0, $0.1 + 0.6) }), 0x8A4A10); i.f(ribbon(neck), 0xF6B72E)
        for (x, y) in [(-16.0, -3.0), (-13, -8), (-9, -7), (-5, -2.4), (0, -4), (3, -11), (4, -15)] { i.s("M\(x - 1.8) \(y) q1.8 1.8 3.6 0", 0xB06A14, 0.5); i.f("M\(x - 1.6) \(y - 2.6) L\(x - 2.8) \(y - 5) L\(x + 0.6) \(y - 3) Z", 0xE0402A) }
        i.f("M0 -20 C2 -26 8 -26.6 11 -23.6 L18 -21.6 L17 -19 L11 -18.4 L16 -15.4 L14.6 -13.6 L7 -14 C2 -14 -1 -16 0 -20 Z", 0xF6B72E); i.s("M0 -20 C2 -26 8 -26.6 11 -23.6 L18 -21.6 L17 -19 L11 -18.4 L16 -15.4 L14.6 -13.6 L7 -14", 0x8A4A10, 0.6); i.f("M11 -18.6 L16.6 -19 L15.4 -15.8 Z", 0xC8281E)
        for (a, b) in [(-5.0, -25.0), (-6, -20), (-4, -15)] { i.s("M1 -20 Q-2 \(b + 1) \(a) \(b)", 0xE0402A, 1.6) }; i.s("M5 -25 L2 -28 M8 -25 L7 -28", 0x3F9A5A, 1.2); i.f(oval(8, -21.8, 1.4, 1.4), 0xFFFFFF); i.f(oval(8.5, -21.8, 0.7, 0.7), 0x14100C)
    }
    static func teu(_ i: Ink) {
        i.f("M-7 0 C-8 -5 -5 -7 0 -7 C5 -7 8 -5 7 0 Z", 0xD8342A); i.v(oval(0, -10, 5.6, 5.4), [0xF6B890, 0xD98A64]); i.f("M-5.8 -13 C-6.6 -9 -6 -6 -5 -5 L-2.6 -6 L-2.4 -14.6 Z M5.8 -13 C6.6 -9 6 -6 5 -5 L2.6 -6 L2.4 -14.6 Z", 0x2E8A54); i.f(oval(0, -8.6, 0.6, 0.6), 0x8A4A30)
        i.f(ribbon([(pt(4.6, -13), 1.5), (pt(9, -14), 1.3), (pt(11, -19), 1.1)]), 0xEBA47C); i.f(ribbon([(pt(-4.6, -13), 1.5), (pt(-8.6, -10), 1.3), (pt(-9, -6), 1.1)]), 0xEBA47C); i.f(oval(11.2, -19.6, 1.5, 1.5), 0xEBA47C)
        i.v(oval(0, -19, 5.4, 5), [0xF9C6A0, 0xE59A74]); for x in [-2.0, 2] { i.f(oval(x, -19.6, 0.7, 0.9), 0x14100C); i.f(oval(x * 1.6, -17.4, 1.2, 0.8), 0xF0705A, 0.6) }; i.s("M-2.4 -17 Q0 -14.8 2.4 -17", 0xB01E1A, 1.1); for x in [-3.6, 0, 3.6] { i.f(oval(x, -23.6 - (x == 0 ? 0.8 : 0), 1.6, 1.5), 0x14100C) }
    }
    static func cheo(_ i: Ink, _ robe: UInt32, _ sash: UInt32) {
        Art.person(i, robe, 0x231B22, skin: 0xF0BC92, dress: true); i.l(-2.6, -12, 2.8, -12, sash, 1.4); i.s("M1 -12 Q2.4 -7 1.6 -3", sash, 1.1); i.s("M-2.4 -21 C-2.4 -25.4 3 -25.4 2.8 -22.4", 0x14100C, 1.5)
        i.at(3.6, -12.4, 1, rot: 0.3) { let fan = Path { p in p.move(to: pt(0, 0)); p.addArc(center: pt(0, 0), radius: 8.6, startAngle: .degrees(-100), endAngle: .degrees(20), clockwise: false); p.closeSubpath() }; i.f(fan, 0xF6E6B0); for j in 0..<7 { let a = (-100 + Double(j) * 20) * .pi / 180; i.l(0, 0, 8.6 * cos(a), 8.6 * sin(a), 0xC8352E, 0.45) } }
    }
    static func thaibinhSky(_ i: Ink, _ L: Double) {
        let sea = L * 0.79
        if Tone.air == nil { i.clip(i.r(sea - 10, -64, L, 64.4)) { i.glow(L * 0.893, 0, 50, 0xFFC888, 0.7); i.v(oval(L * 0.893, 0, 21, 21), [0xFFE9A8, 0xFF9A5E]) } }
        for (u, H, s) in [(0.685, 34.0, 3), (0.703, 44, 8), (0.722, 38, 5), (0.741, 29, 11)] { i.at(L * u, 1) { Art.pineTall(i, H, s) } }
        for j in 0..<40 { let u = Double(j) / 39, x = 24 + u * (L * 0.46 - 24), e = min(1, u * 5) * min(1, (1 - u) * 6); Art.bush(i, x, 1, (6 + 6 * hash(j, 3)) * max(0.25, e), j, [0x5E8A5A, 0x7FA86E, 0xA8C88E]) }
        for (u, H, s) in [(0.055, 40.0, 3), (0.088, 48, 6), (0.232, 44, 8)] { Art.bamboo(i, u * L, H, s) }
        i.at(L * 0.155, 0.5, 1.02) { keo(i) }
        for j in 0..<Int(L * 0.36 / 12) { let x = 26 + Double(j) * 12 + 4 * hash(j, 1); if abs(x - L * 0.155) > 27 { ricePlant(i, x, 2, 0.85 + 0.3 * hash(j, 2), j) } }
        i.at(L * 0.292, 1.5, 0.95) { Art.planter(i, 0x7A4E9C) }; i.at(L * 0.327, 1.5, 0.95) { Art.planter(i, 0xC2505A) }
        for (n, c) in [0xE0402E as UInt32, 0xF2B53A, 0x3F9A4E, 0xF2E6C0, 0xB0408A, 0xE0402E, 0xF2B53A].enumerated() { i.at(L * 0.362 + Double(n) * 9.6, 1 + Double(n % 2) * 1.4, 0.96 + 0.16 * hash(n, 5)) { sedge(i, c, 25) } }
        i.at(L * 0.45, 0.6, 1.02) { mat(i) }
        i.at(L * 0.53, 0.4) { waterStage(i) }
        i.at(L * 0.61, 1, 1.05) { cheo(i, 0xE8507A, 0x3FB06A) }; i.at(L * 0.637, 1, -1.05, 1.05) { cheo(i, 0x7A4EB8, 0xF2C04A) }
        for (u, z) in [(0.826, 0.94), (0.958, 0.74)] { i.at(L * u, 0, z) { seaHut(i) } }
        i.at(L * 0.866, 0.5, 0.9) { i.f("M-15 -4 C-8 0 8 0 15 -5 L11 1 L-11 1 Z", 0x5A3426); i.s("M-15 -4 C-8 0 8 0 15 -5", 0xD9A05A, 0.6); i.at(2, -1.6, 0.8) { Art.person(i, 0x3A5A8A, 0x26222B, hat: true) }; i.l(8, -17, -1, 1, 0x5A3426, 0.6) }
        if Tone.dark > 0.3 { Tone.light { thaibinhLamps(i, L, Tone.dark) } }
    }
    private static func lantern(_ i: Ink, _ x: Double, _ y: Double, _ r: Double, _ a: Double, _ c: UInt32 = 0xFF7A3C) { i.f(oval(x, y, r, r * 1.15), c, a); i.f(oval(x, y, r * 0.5, r * 0.7), 0xFFF0B8, a) }
    private static func thaibinhLamps(_ i: Ink, _ L: Double, _ a: Double) {
        i.at(L * 0.155, 0.5, 1.02) {
            for (y, high, half, n) in [(-7.0, 10.4, 19.0, 5), (-29.4, 3.8, 15, 5), (-45, 2.6, 11.4, 4)] {
                let c = half * 2 / Double(n)
                for j in 0..<n { let x = -half + Double(j) * c, isBell = n == 5 && half == 19 && j == 2; i.v(i.r(x + 1.2, y - high, c - 2.4, high), [0xFFDC8C, 0xF2923A], [isBell ? 0.3 * a : 0.9 * a, isBell ? 0.3 * a : 0.9 * a]); if !isBell { for q in 1..<3 { let r = x + 1.2 + (c - 2.4) * Double(q) / 3; i.l(r, y - high, r, y, 0x5A3018, 0.35, 0.8 * a) } } }
            }
            for (x, y) in [(28.0, -18.6), (23, -35.4), (18.6, -50)] { for d in [-1.0, 1] { i.l(x * d, y - 2.6, x * d, y, 0x3A2014, 0.3, a); lantern(i, x * d, y + 0.8, 1.5, a) } }
        }
        i.at(L * 0.45, 0.6, 1.02) { for d in [-1.0, 1] { lantern(i, 19.6 * d, -24, 1.7, a) } }
        i.at(L * 0.53, 0.4) {
            i.v(i.r(-19, -19.4, 38, 19.4), [0xFFD27A, 0xF0803A], [0.5 * a, 0.16 * a])
            for (x, t) in [(-26.6, "RỐI"), (26.6, "NƯỚC")] { i.f(i.r(x - 5, -18, 10, 14), 0xFFE2A0, 0.95 * a); i.text(t, x, -11, x < 0 ? 4 : 3, 0xA8241C, .heavy) }
            for x in [-38.0, -14, -5, 5, 14, 38] { lantern(i, x, abs(x) > 30 ? -23 : -17.6, 1.9, a) }
            for x in [-9.0, 0, 9] { lantern(i, x, -33.4, 1.3, a, 0xFFB84A) }
        }
        for u in [0.592, 0.655] { i.at(L * u, 1) { i.l(0, 0, 0, -24, 0x3A2A24, 0.9, a); i.l(0, -23.6, 3.4, -23.6, 0x3A2A24, 0.7, a); lantern(i, 3.4, -20.6, 2.2, a) } }
        for (u, z) in [(0.826, 0.94), (0.958, 0.74)] { i.at(L * u, 0, z) { i.v(i.r(-2.4, -27.6, 4.8, 6.8), [0xFFE09A, 0xF49A44], [a, a]); lantern(i, 9, -25.6, 1.6, a, 0xFFB84A) } }
        i.at(L * 0.866, 0.5, 0.9) { i.l(13.4, -4, 13.4, -10, 0x3A2A24, 0.5, a); lantern(i, 13.4, -8.6, 1.5, a, 0xFFC45A) }
    }
    static func thaibinhGround(_ i: Ink, _ L: Double, _ H: Double) {
        let sea = L * 0.79, a = L * 0.495, b = L * 0.566
        i.v(i.r(-10, -1, L + 20, H + 5), [0xE8BE4A, 0xB98A24])
        for r in 0..<9 {
            let y = 3 + pow(Double(r) / 9, 1.35) * H; i.f(swell(sea, y, H, 1.4, 170 + Double(r) * 20, Double(r)), [0xF2CE5C, 0xDDAE38, 0xE9BF48, 0xCF9E2E][r % 4], 0.85)
            for j in 0..<Int(sea / 5) { let x = Double(j) * 5 + 4 * hash(j, r), l = 2.4 + Double(r) * 0.55; i.l(x, y + l * 1.4, x + (hash(j, r + 9) - 0.5) * 3, y + l * 0.2, hash(j, r + 4) > 0.5 ? 0xFFE58A : 0xA87A1E, 0.5, 0.75) }
        }
        var pond = Path(); pond.move(to: pt(a - 12, -1)); pond.addCurve(to: pt(a - 30, H + 4), control1: pt(a + 6, H * 0.3), control2: pt(a - 34, H * 0.6)); pond.addLine(to: pt(b + 26, H + 4)); pond.addCurve(to: pt(b + 10, -1), control1: pt(b + 34, H * 0.6), control2: pt(b - 6, H * 0.4)); pond.closeSubpath()
        i.s(pond, 0x8A6A3A, 5); i.s(pond, 0x9CC25A, 2.4); i.v(pond, [0x5FA88A, 0x2F7F74, 0x1C5A5C])
        i.clip(pond) { for j in 0..<44 { let y = 2 + H * hash(j, 221), x = a - 34 + (b - a + 70) * hash(j, 222); i.l(x, y, x + 6 + 14 * hash(j, 223), y, j % 3 == 0 ? 0xFFD98A : 0xD8F6E4, 0.5, 0.42) }; for (x, y) in [(a + 4, 24.0), (b + 6, 18), (b - 14, 44), (a - 10, 50)] { i.f(oval(x, y, 6, 2.4), 0x3F9A4E); i.f(oval(x + 1, y - 2, 2.2, 1.8), 0xF58AB0) } }
        var sand = Path(); sand.move(to: pt(sea - 26, -1)); sand.addCurve(to: pt(sea - 66, H + 4), control1: pt(sea - 14, H * 0.4), control2: pt(sea - 70, H * 0.5)); sand.addLine(to: pt(sea + 30, H + 4)); sand.addLine(to: pt(sea + 30, -1)); sand.closeSubpath()
        i.s(sand, 0x8FA85A, 2.4); i.v(sand, [0xF8E6BC, 0xEACB92]); i.clip(sand) { for j in 0..<60 { i.f(oval(sea - 66 + 90 * hash(j, 241), H * hash(j, 243), 0.6 + 0.8 * hash(j, 245), 0.6), j % 4 == 0 ? 0xFFFFFF : 0xB98E54, 0.6) } }
        var beach = Path(); beach.move(to: pt(sea + 10, -1)); beach.addCurve(to: pt(sea - 26, H + 4), control1: pt(sea + 18, H * 0.4), control2: pt(sea - 26, H * 0.5)); beach.addLine(to: pt(L + 10, H + 4)); beach.addLine(to: pt(L + 10, -1)); beach.closeSubpath()
        i.s(beach, 0xF6E2B4, 9); i.v(beach, [0xFFD9B8, 0xF4A79A, 0x9C86B8, 0x5E6EA8])
        i.clip(beach) { if Tone.air == nil { i.glow(L * 0.893, 2, 58, 0xFFF3C8, 0.95) }; for j in 0..<70 { let y = 2 + H * pow(hash(j, 3), 1.2), x = sea - 20 + (L - sea + 30) * hash(j, 4); i.l(x, y, x + 8 + 26 * hash(j, 5), y, 0xFFFFFF, 0.5, 0.42) } }
        i.s("M\(sea + 10) -1 C\(sea + 18) \(H * 0.4) \(sea - 26) \(H * 0.5) \(sea - 26) \(H + 4)", 0xFFFFFF, 1.6, 0.8)
        guard Tone.dark > 0.3 else { return }
        Tone.light {
            let n = Tone.dark
            i.clip(pond) { i.glow(L * 0.53, 0, 44, 0xFFA850, 0.5 * n); for (j, x) in [-14.0, -5, 5, 14].enumerated() { for q in 0..<5 { i.l(L * 0.53 + x - 2.4 + hash(q, j), 4 + Double(q) * 5, L * 0.53 + x + 2.4 - hash(j, q), 4 + Double(q) * 5, 0xFFC870, 0.9, (0.6 - 0.1 * Double(q)) * n) } } }
            i.clip(beach) { for (u, z) in [(0.826, 1.0), (0.876, 0.8), (0.958, 0.8)] { for q in 0..<5 { i.l(L * u - 3 * z + 2 * hash(q, 7), 3 + Double(q) * 4, L * u + 3 * z - hash(q, 9), 3 + Double(q) * 4, 0xFFC870, 0.8, (0.55 - 0.1 * Double(q)) * n) } } }
            for j in 0..<30 { let x = 20 + (sea - 60) * hash(j, 301), y = 4 + (H - 10) * hash(j, 303); if x < a - 34 || x > b + 34 { i.f(oval(x, y, 0.75, 0.75), 0xF4F58A, 0.9 * n) } }
        }
    }
}

extension Stage {
    func thaibinh() {
        for d in [-1.0, 1] {
            let x = X(0.53) + d * 15 * k, l = art("rong", Mural.puppetFrame, x - d * 34 * k, top + 1.5 * k, 0.86) { Mural.waterDragon($0) }
            l.transform = CATransform3DMakeScale(d < 0 ? 1 : -1, 1, 1)
            sampled(l, "position.y", 6.4, off: d < 0 ? 0 : 0.5, 24) { self.top + (2.5 + 5 * (0.5 + 0.5 * cos($0 * 4 * .pi))) * self.k }
            let a = self.k
            puffs(6, x - d * 20 * a, top - 13 * a, 1.5, 0xE6FBFF, 1.1 * a, 0.7 * a, 0.95, 1) { u in CGPoint(x: d * 17 * a * u, y: (-16 * u + 26 * u * u) * a) }
        }
        let l = art("teu", Mural.puppetFrame, X(0.53), top + 2 * k, 0.9) { Mural.teu($0) }
        sampled(l, "position.y", 5, 24) { self.top + (1.5 + 2.4 * sin($0 * 4 * .pi)) * self.k }; sampled(l, "transform.rotation.z", 5, 16) { 0.13 * sin($0 * 2 * .pi) }
    }
}
