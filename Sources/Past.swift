import AppKit
import SwiftUI

enum Hat { case none, feather, dau, khan, canh, vua, helm, vanh, non, tuft }

enum Arm { case none, spear, axe, shield, bow, sword, pole, parasol, torch }

extension Ink {
    func hat(_ h: Hat, _ x: Double, _ y: Double, _ z: Double = 1) {
        at(x, y, z) {
            switch h {
            case .none: break
            case .feather:
                for (j, a) in [-1.2, -0.8, -0.4, 0, 0.4].enumerated() {
                    at(-0.2, -1.2, 1, rot: a) {
                        v("M-0.7 0 C-1.6 -4 -1.2 -8 0 -10.4 C1.2 -8 1.6 -4 0.7 0 Z", j % 2 == 0 ? [0xFFF8E0, 0xE2B86C] : [0xF0D296, 0xB47A38])
                        f(oval(0, -8, 0.7, 1.3), 0xB8402A); l(0, 0, 0, -9, 0x7A4E22, 0.25)
                    }
                }
                f("M-2.7 -0.6 C-1.6 -2.7 1.8 -2.7 2.7 -0.8 L2.6 0.3 C1 -0.8 -1.2 -0.8 -2.6 0.4 Z", 0xB8402A); for j in 0..<4 { f(oval(-1.5 + Double(j), -1.4, 0.28, 0.28), 0xFFDF8A) }
            case .dau:
                v("M-4.6 -0.5 L-0.6 -4.6 L0.6 -4.6 L4.6 -0.5 C2 0.5 -2 0.5 -4.6 -0.5 Z", [0xF6D98A, 0xAE7430]); for d in [-2.4, 0, 2.4] { l(d * 0.2, -4.4, d, 0, 0x7A4E22, 0.25, 0.7) }
                f("M0 -4.6 C-1.6 -6.4 1.6 -6.8 0.8 -4.8 C2.8 -4.8 3 -3 2.6 -1.8 C1.8 -3 0.8 -3.6 0 -4 Z", 0xE0352B)
            case .khan:
                v("M-2.7 0.2 C-3.4 -4 2.8 -4.2 2.7 -0.9 C1 -1.5 -1 -0.9 -2.7 0.2 Z", [0xF0483A, 0xB81E1C]); f("M-2.2 -0.8 L-5.4 0.9 L-4.4 -1.2 L-6 -2.2 L-2.4 -2 Z", 0xD8322A)
            case .canh:
                v("M-2.8 -0.4 C-3 -3.2 -2 -5.2 -0.8 -5.2 L-0.4 -3.6 L1.4 -3.4 C2.7 -2.8 2.9 -1.4 2.7 -0.4 Z", [0x3A3448, 0x15121C]); f(r(-7.6, -2.3, 5, 1.1, 0.5), 0x1B1722); f(r(2.4, -2.3, 5, 1.1, 0.5), 0x1B1722)
                for d in [-1.0, 1] { l(d * 3, -1.8, d * 7, -1.8, 0xF2C94C, 0.25, 0.9) }; f(oval(1, -2.4, 0.6, 0.6), 0xF2C94C)
            case .vua:
                v("M-2.9 -0.3 C-3 -3 -2 -5.6 0 -6.2 C2 -5.6 3 -3 2.9 -0.3 Z", [0xFFE68A, 0xC9861E]); f(r(-3.1, -1.4, 6.2, 1.4, 0.4), 0xB3261E); for j in 0..<4 { f(oval(-2 + Double(j) * 1.35, -0.7, 0.36, 0.36), 0xFFF2B0) }
                for d in [-1.0, 0, 1] { f(poly([(d * 2 - 0.5, -4.4), (d * 2.3, -7.6 + abs(d)), (d * 2 + 0.5, -4.4)]), 0xF6C23E) }; f(oval(0, -3.4, 0.8, 0.9), 0xE0352B)
            case .helm:
                v("M-2.9 0 C-3 -4.4 3 -4.4 2.9 -0.2 L2.9 0.4 L1.6 -0.5 L-1.4 -0.5 L-2.9 1.6 Z", [0xDDE3EA, 0x6E7A88]); l(0, -3.3, 0, -5.4, 0xC9A050, 0.6); f("M0 -5.6 C-2.6 -7.4 -4.8 -5.6 -5.2 -2.8 C-3.6 -4.2 -1.6 -4.6 0 -4.4 Z", 0x2E4A7A)
            case .vanh:
                f(oval(-1.6, 1.2, 1.5, 2.4), 0x1E1512); for j in 0..<3 { s("M\(-3.2 + 0.3 * Double(j)) \(-0.7 - Double(j)) C-1.6 \(-2.6 - Double(j)) 1.6 \(-2.6 - Double(j)) \(3.2 - 0.3 * Double(j)) \(-0.9 - Double(j))", [0xE8A92E, 0xFFD96A, 0xFFF0B0][j], 1.1) }; f(oval(0.6, -3.6, 0.7, 0.8), 0xE0352B)
            case .non: Art.nonla(self, 0, -1, 1)
            case .tuft: f("M-0.8 -2 C-1.6 -4.6 1.6 -4.8 1 -2 Z", 0x231711); l(-0.9, -2.4, 1.1, -2.4, 0xD8322A, 0.5)
            }
        }
    }
    func arm(_ a: Arm, _ x: Double, _ y: Double) {
        at(x, y) {
            switch a {
            case .none: break
            case .spear: l(0, 10, 0.6, -23, 0x7A5230, 0.8); l(-0.1, 10, 0.5, -23, 0xB98A54, 0.3); f(poly([(-0.6, -22.6), (0.7, -28.4), (1.8, -22.6), (0.6, -21.8)]), 0xDDE5EC); l(0.65, -27, 0.6, -22.4, 0x7E8A98, 0.3); f("M-0.4 -22 C-2 -20 -1.4 -18.6 -0.6 -17.6 L1.4 -18 C2 -20 1.6 -21.4 1.4 -22 Z", 0xD8322A)
            case .axe: l(0, 5, 0.6, -13, 0x7A5230, 0.9); v("M0.4 -13.6 L4 -15.6 C5.6 -12.6 5 -9.6 3.4 -7.8 L0.3 -10.8 Z", [0xD9B45E, 0x7E6430]); s("M4 -15.6 C5.6 -12.6 5 -9.6 3.4 -7.8", 0xFFE9A8, 0.4)
            case .shield: v(r(-1.8, -7.6, 5, 11.4, 1.4), [0xB4713A, 0x6E3E1E]); s(r(-1.8, -7.6, 5, 11.4, 1.4), 0xF0C04A, 0.5); f(oval(0.7, -1.9, 1.5, 1.7), 0xF0C04A); f(oval(0.7, -1.9, 0.7, 0.8), 0xB3261E)
            case .bow: s("M0 -7.6 C4.4 -4.6 4.4 3.6 0 6.6", 0x8A5A2E, 0.9); l(0, -7.6, 0, 6.6, 0xF6EEDC, 0.25); l(-3, -0.5, 5.4, -0.5, 0x6E4A2C, 0.45); f(poly([(5, -1.2), (6.8, -0.5), (5, 0.2)]), 0xE6EBF0)
            case .sword: l(-1, 1.4, 0, 0, 0x6E3E1E, 1); s("M0.2 -0.4 C3 -4 5 -8 5.6 -12", 0xE8EEF4, 1); s("M0.6 -0.8 C3.3 -4.4 5.2 -8.4 5.7 -11.8", 0x8E9AA8, 0.3); l(-0.6, -0.9, 1.2, 0.5, 0xF2C94C, 0.7)
            case .pole: l(0, 10, 0, -27, 0x7A4A24, 0.8); f(poly([(-0.7, -27), (0, -29.6), (0.7, -27)]), 0xF2C94C)
            case .parasol:
                l(0, 10, 0, -27, 0x9A2A1E, 0.8); v("M-8.4 -22.6 C-7 -28.6 7 -28.6 8.4 -22.6 Z", [0xFFE07A, 0xE09A26]); f(r(-8.4, -22.8, 16.8, 3.2, 0.4), 0xF6B93A); for j in 0..<9 { l(-7.6 + Double(j) * 1.9, -22.6, -7.6 + Double(j) * 1.9, -19.4, 0xB3261E, 0.35) }; l(-8.4, -22.6, 8.4, -22.6, 0xFFF2B0, 0.4); f(oval(0, -27.6, 0.9, 1), 0xE0352B)
            case .torch: l(0, 4, 0.8, -9, 0x6E4A2C, 0.9); f(oval(0.9, -9.6, 1.3, 1.3), 0x3A2418)
            }
        }
    }
}

extension Art {
    static func bricks(_ i: Ink, _ p: Path, _ cs: [UInt32], _ s: Int, row: Double = 1.5, _ joint: UInt32 = 0x4A2014, across: Bool = true) {
        let b = p.boundingRect; i.v(p, cs, across: across)
        i.clip(p) {
            var y = b.minY, n = 0
            while y < b.maxY {
                i.l(b.minX, y, b.maxX, y, joint, 0.22, 0.4); var x = b.minX + (n % 2 == 0 ? 0 : 1.6), q = 0
                while x < b.maxX { i.l(x, y, x, y + row, joint, 0.2, 0.35); if hash(q, n + s) < 0.28 { i.f(i.r(x + 0.1, y + 0.1, 3, row - 0.2), hash(q, n + s + 9) < 0.5 ? 0xFFC890 : 0x2E100A, 0.18) }; x += 3.2; q += 1 }
                y += row; n += 1
            }
        }
    }
    static let troopFrame = CGRect(x: -15, y: -44, width: 32, height: 46)
    static func troop(_ i: Ink, _ shirt: UInt32, _ pants: UInt32, _ h: Hat, _ a: Arm, step: Double = 1, skin: UInt32 = 0xC98F68, dress: Bool = false, belt: UInt32? = 0xB3261E) {
        let x = 2.9 - step; if a == .spear || a == .pole || a == .parasol { i.arm(a, x + 0.2, -10) }
        person(i, shirt, pants, step: step, skin: skin, dress: dress)
        if let belt { i.f(i.r(-2.8, -12, 5.6, 1.4), belt); i.f(i.r(-0.4, -11.4, 1.2, 4), belt) }
        i.hat(h, 0.3, -22.6); if a != .spear && a != .pole && a != .parasol { i.arm(a, x + 0.4, -10.2) }; i.f(oval(x, -10, 0.9, 0.9), skin)
    }
    static let kidFrame = CGRect(x: -7, y: -18, width: 14, height: 20)
    static func kid(_ i: Ink, _ n: Int, _ st: Double) {
        let sk: UInt32 = [0xE8B48C, 0xD9A07A, 0xF0C4A0][n % 3], c: UInt32 = [0xE0483A, 0xF2B43C, 0x3E9A8E, 0xE87AA4][n % 4]
        for d in [-1.0, 1] { i.f(ribbon([(pt(d * 0.8, -5), 1.1), (pt(d * 0.9 + d * st * 0.6, -2.6), 0.9), (pt(d * 0.9 + d * st, -0.6), 0.8)]), sk) }
        i.f(oval(0, -6.4, 2.4, 2.8), sk); i.f("M-1.8 -8.4 L1.8 -8.4 L2.4 -5 C1 -3.6 -1 -3.6 -2.4 -5 Z", c); i.f(ribbon([(pt(1, -8), 0.8), (pt(2.6, -7.4 - st), 0.7), (pt(3.8, -8.6 - st), 0.6)]), sk); i.f(ribbon([(pt(-1, -8), 0.8), (pt(-2.6, -6.6 + st), 0.7), (pt(-3.4, -6 + st), 0.6)]), sk)
        i.f(oval(0, -12, 3, 2.9), sk); i.f("M-1 -14.6 C-1.6 -17 1.8 -17.2 1.2 -14.6 Z", 0x231711); for d in [-2.8, 2.7] { i.f(oval(d, -12.9, 0.6, 0.8), 0x231711) }
        i.f(oval(0.7, -12, 0.35, 0.45), 0x231711); i.f(oval(2.1, -12, 0.35, 0.45), 0x231711); i.s("M0.9 -10.7 Q1.5 -10.1 2.1 -10.7", 0x8A3A2A, 0.35); i.f(oval(0, -11, 0.5, 0.35), 0xF08A7A, 0.6)
    }
    static func seat(_ i: Ink, _ shirt: UInt32, _ pants: UInt32, _ h: Hat, _ a: Arm = .none, skin: UInt32 = 0xD9A07A, legs: Bool = true, belt: UInt32 = 0xF2C94C) {
        if a == .spear || a == .parasol || a == .pole { i.at(0, 0, 0.9) { i.arm(a, 3.2, -4) } }
        if legs { i.f(ribbon([(pt(0, -1), 2), (pt(2.8, 1.4), 1.6), (pt(2.4, 5.6), 1.1)]), pants); i.f(oval(3, 6.4, 1.6, 0.8), 0x2B211B) }
        let b = "M-3 -7.2 C-2.5 -9.6 2.5 -9.6 3 -7.2 L2.9 0.4 L-2.9 0.4 Z"; i.v(b, [shirt, shirt]); i.clip(SVG.path(b)) { i.f(i.r(-3.2, -10, 2.2, 12), 0x000000, 0.14) }; i.f(i.r(-2.9, -1.8, 5.8, 1.4), belt)
        i.f(i.r(-0.7, -10.2, 1.6, 2), skin); i.f(oval(0.3, -11.8, 2.15, 2.5), skin); i.f("M-2.3 -10.8 C-3 -14.8 2 -15.4 2.4 -12.8 C1 -13.2 0 -12.8 -0.6 -11.8 L-0.9 -10 Z", 0x231711); i.f(oval(1.5, -11.8, 0.28, 0.35), 0x231711); i.hat(h, 0.3, -12.8)
        i.f(ribbon([(pt(0, -7.2), 1.2), (pt(1.4, -4.4), 1), (pt(3.2, -4), 0.8)]), shirt); if a != .spear && a != .parasol && a != .pole { i.arm(a, 3.4, -4.2) }; i.f(oval(3.4, -4, 0.85, 0.85), skin)
    }
    static let lacFrame = CGRect(x: -23, y: -17, width: 52, height: 34)
    static func lac(_ i: Ink, _ f: Double, _ c: UInt32, _ line: UInt32) {
        func wing(_ x: Double, _ a: Double) { let tip = -13 * f; i.f("M\(x + 5) -1 L\(x - 3) -1 L\(x - 9) \(tip) C\(x - 4) \(tip * 0.86) \(x + 1) \(tip * 0.6) \(x + 5) -1 Z", c, a); for j in 1..<4 { let u = Double(j) / 4; i.l(x + 4 - 6 * u, -1, x + 2 - 10 * u, tip * (0.55 + 0.35 * u), line, 0.35, a) } }
        wing(3, 0.72); i.f("M-7 0 L-21 -4.4 L-18.6 0 L-21 4.4 L-7 1.6 Z", c); for y in [-2.4, 0, 2.4] { i.l(-8, 0.6, -19, y, line, 0.35) }
        i.f("M-8 1 C-4 -2.8 4 -3 8.4 -1.2 C4 2.4 -3 3 -8 1 Z", c); i.f(ribbon([(pt(7, -0.6), 1.5), (pt(11, -1.4), 1), (pt(15, -2), 1.5)]), c); i.f(poly([(15, -3.2), (27, -1.4), (15, -0.9)]), c); i.f("M15.6 -3.2 C12 -7.4 7 -7.2 4.4 -6 C8 -5.4 11 -4 12.6 -2 Z", c)
        i.f(oval(15, -2.2, 0.55, 0.55), line); i.l(-6, 0.4, 6, -0.4, line, 0.35); wing(0, 1)
    }
    static let faceFrame = CGRect(x: -52, y: -52, width: 104, height: 104)
    static func drumFace(_ i: Ink) {
        let g: UInt32 = 0xFFE09A, d: UInt32 = 0x2E2A16; i.f(oval(0, 0, 50.6, 50.6), 0x3A3018); i.f(oval(0, 0, 50, 50), 0xAE8238); i.glow(0, 0, 50, 0xDDAE56, 0.8); i.age(CGRect(x: -38, y: -38, width: 76, height: 76), 90, 4, [0x4E8A72, 0x6EA088, 0x5E4A1E], 0.16)
        for (R, a) in [(48.6, 1.0), (45, 0.9), (33.4, 0.9), (30, 0.9), (20.6, 0.9), (17.4, 0.9), (13.4, 0.9)] { i.s(oval(0, 0, R, R), d, 1, 0.6); i.s(oval(0, 0, R, R), g, 0.5, a) }
        func ring(_ n: Int, _ f: (Int, Double) -> Void) { for j in 0..<n { i.at(0, 0, 1, rot: Double(j) * 2 * .pi / Double(n)) { f(j, 0) } } }
        ring(120) { _, _ in i.l(0, -45.6, 0, -48, g, 0.4) }; ring(76) { _, _ in i.l(0, -30.6, 0, -32.8, g, 0.4) }; ring(34) { _, _ in i.s(oval(0, -19, 1.05, 1.05), g, 0.35); i.f(oval(0, -19, 0.35, 0.35), g) }; ring(14) { _, _ in i.l(-2.4, -13, 0, -9.4, g, 0.35); i.l(2.4, -13, 0, -9.4, g, 0.35) }
        ring(14) { _, _ in i.v("M-1.9 -5 L0 -13 L1.9 -5 L0 0 Z", [0xFFF6D0, 0xF0C25A]) }; i.v(oval(0, 0, 5, 5), [0xFFF6D0, 0xE8B84C]); i.s(oval(0, 0, 3, 3), 0x9A7434, 0.4)
        ring(16) { j, _ in if j % 4 == 3 { i.at(0, -36.4, 0.17) { i.cast("deer", 40, foot: 0, tone: 0xFFE09A) } } else { i.at(0, -39, 0.34) { Art.lac(i, 0.8, g, 0x5A4420) } } }
        ring(18) { j, _ in if j % 6 == 0 { i.at(0, -22, 0.17) { i.f("M-26 -30 C-14 -21 14 -21 26 -30 L18 -13 L-18 -13 Z", g); i.l(-14, -13, -14, 0, g, 2.4); i.l(14, -13, 14, 0, g, 2.4) } } else { i.f(ribbon([(pt(0, -26.4), 0.75), (pt(0.2, -24.4), 0.85), (pt(-0.6, -22), 0.4)]), g); i.l(0, -24.2, 1.2, -22, g, 0.6); i.l(0, -26, 1.8, -25.4, g, 0.5); i.f(oval(0.2, -27.2, 0.65, 0.65), g); for a in [-0.9, -0.3, 0.3] { i.at(0, -27.4, 1, rot: a) { i.l(0, 0, 0, -2.4, g, 0.45) } } } }
        i.s(oval(0, 0, 50, 50), 0xFFF0C0, 0.8, 0.8)
    }
    static let drumFrame = CGRect(x: -15, y: -25, width: 30, height: 27)
    static func drum(_ i: Ink) {
        let p = SVG.path("M-11.6 -21 C-13.6 -18 -13.4 -14.4 -9.4 -12.4 C-8.4 -8 -9 -4 -12.4 1 L12.4 1 C9 -4 8.4 -8 9.4 -12.4 C13.4 -14.4 13.6 -18 11.6 -21 Z"); i.v(p, [0x8A6A30, 0xE6BC62, 0xA07C38, 0x5E4A22], across: true)
        i.clip(p) { i.age(CGRect(x: -13, y: -21, width: 26, height: 22), 34, 8, [0x4E8A72, 0x6EA088], 0.28); for y in [-19.4, -15.4, -12.4, -10.8, -3.4, -1.8] { i.s("M-14 \(y) Q0 \(y + 1.8) 14 \(y)", 0x4A3A18, 0.45, 0.8); i.s("M-14 \(y + 0.5) Q0 \(y + 2.3) 14 \(y + 0.5)", 0xFFE9A8, 0.3, 0.8) }; for j in 0..<5 { i.at(-9.6 + Double(j) * 4.8, -16 + 1.4 * (1 - abs(Double(j) - 2) / 2), 0.13) { Art.lac(i, 0.8, 0xFFE9A8, 0x5A4420) } }; for j in 0..<14 { i.l(-9 + Double(j) * 1.4, -9.4, -9 + Double(j) * 1.4, -4, 0x4A3A18, 0.25, 0.6) } }
        i.v(oval(0, -21, 11.6, 2.5), [0xFFE09A, 0xC0903C]); i.s(oval(0, -21, 11.6, 2.5), 0x5A4420, 0.4); i.s(oval(0, -21, 7, 1.5), 0x5A4420, 0.3); i.f(oval(0, -21, 2.4, 0.6), 0xFFF6D0); for d in [-1.0, 1] { i.s("M\(d * 11.6) -14.6 C\(d * 14.6) -14 \(d * 13.6) -9.6 \(d * 9.4) -10", 0xC0903C, 1) }
    }
    static let sanFrame = CGRect(x: -30, y: -42, width: 60, height: 44)
    static func san(_ i: Ink, _ n: Int) {
        for x in [-15.0, -7.5, 0, 7.5, 15] { i.v(i.r(x - 0.7, -9, 1.4, 10), [0x8A5E36, 0x4E3220]) }; i.v(i.r(-18, -10, 36, 2), [0xB98A54, 0x6E4A2C]); let w = i.r(-13.6, -19, 27.2, 9.2); i.v(w, [0xD8B07A, 0x9A6E3E]); i.clip(w) { for j in 0..<18 { i.l(-14 + Double(j) * 1.6, -20, -14 + Double(j) * 1.6, -9, 0x5E4024, 0.25, 0.7) }; for y in [-16.0, -13] { i.l(-14, y, 14, y, 0x5E4024, 0.3, 0.6) } }
        i.f(i.r(-3, -17.4, 6, 7.6), 0x3A2214); i.f(oval(0, -11.4, 2.4, 1.6), 0xFFA84A, 0.5); i.l(2, 0.4, 7, -9.6, 0x8A5E36, 1); i.l(4.6, 0.4, 9.6, -9.6, 0x8A5E36, 1); for j in 0..<5 { let u = Double(j) / 5 + 0.1; i.l(2 + 5 * u, 0.4 - 10 * u, 4.6 + 5 * u, 0.4 - 10 * u, 0xC89A60, 0.6) }
        let r = SVG.path("M-28 -38 C-16 -27 16 -27 28 -38 C24 -28 21 -21 18.4 -14.4 L-18.4 -14.4 C-21 -21 -24 -28 -28 -38 Z"); i.v(r, n % 2 == 0 ? [0xE8C478, 0xA87A3A, 0x7A5226] : [0xD8AE6A, 0x96682E, 0x664420])
        i.clip(r) { for j in 0..<34 { let u = Double(j) / 33 * 2 - 1; i.l(u * 27, -38, u * 18.4, -14, 0x5E3E1C, 0.35, 0.55) }; for q in 0..<4 { let y = -27.0 + Double(q) * 3.4; i.s("M-28 \(y - 6) C-14 \(y + 2) 14 \(y + 2) 28 \(y - 6)", 0xFFE6A8, 0.35, 0.5) } }
        i.s("M-28 -38 C-16 -27 16 -27 28 -38", 0x5E3E1C, 1.4); i.s("M-28 -38.4 C-16 -27.4 16 -27.4 28 -38.4", 0xF2D08A, 0.5); i.at(0, -31.6, 0.26) { Art.lac(i, 1, 0xF6E0A8, 0x7A5226) }
    }
    static let pirogueFrame = CGRect(x: -36, y: -32, width: 74, height: 40)
    static func pirogue(_ i: Ink, _ st: Double) {
        for (n, x) in [-17.0, -9, -1, 7, 15].enumerated() { let s = st * (n % 2 == 0 ? 1 : 0.7); i.at(x, -5.4, 0.72) { if n == 2 { Art.troopTop(i, 0x9A4A2A, .feather, .axe) } else { Art.troopTop(i, 0xB8743E, .feather, n == 4 ? .spear : .none) } }; if n != 2 && n != 4 { i.l(x + 2, -9, x - 3 - 3 * s, 4, 0xA87844, 0.6); i.f(oval(x - 3.4 - 3 * s, 4.4, 0.8, 1.8), 0xC89A60) } }
        let h = SVG.path("M-31 -13 C-29 -6 -24 -4.4 -18 -4.4 L18 -4.4 C24 -4.4 28 -7 30 -12 C30 -4 25 2.4 17 3.6 L-18 3.6 C-26 2.6 -31 -4 -31 -13 Z"); i.v(h, [0xB4743A, 0x6A3E20, 0x3E2414]); i.clip(h) { for j in 0..<20 { let x = -26 + Double(j) * 2.8; i.s("M\(x) -3.4 L\(x + 1.4) 0.4 L\(x + 2.8) -3.4", 0xF2C878, 0.4, 0.8) }; i.s("M-31 0.8 C-14 2.6 14 2.6 31 0", 0xF2C878, 0.4, 0.6) }
        i.f("M30 -12 C31 -17 34 -17.6 36.6 -15 L37.6 -13.4 L33.6 -13.2 C32.6 -11.6 31 -10.6 29.6 -10 Z", 0xD8923E); i.f(oval(33.4, -15, 0.55, 0.55), 0x2A1810); i.f("M-31 -13 C-34 -18 -33 -22 -29 -24 C-31 -20 -29.4 -17 -28.6 -13 Z", 0xD8923E); i.l(-31.6, -15, -30, -22, 0xFFE0A0, 0.4)
    }
    static func troopTop(_ i: Ink, _ shirt: UInt32, _ h: Hat, _ a: Arm) { seat(i, shirt, shirt, h, a, skin: 0xC98F68, legs: false) }
    static let eggFrame = CGRect(x: -30, y: -34, width: 60, height: 36)
    static func eggs(_ i: Ink) {
        i.v("M-28 1 C-26 -6 -20 -7 -15 -8 L15 -8 C20 -7 26 -6 28 1 Z", [0x9AA89A, 0x55685E]); for j in 0..<12 { bush(i, -26 + 52 * hash(j, 3), 0.6 - 4 * hash(j, 4), 1.6, 70 + j, [0x3E7A4A, 0x5E9A56, 0x9AC878]) }
        i.v("M-17 -8 C-22 -15 -19 -27 -8 -31 C-3 -33 4 -33 9 -31 C19 -27 22 -15 17 -8 Z", [0xFFF1D0, 0xF6BE8A]); var n = 0
        for (q, m) in [(0, 7), (1, 6), (2, 6), (3, 5), (4, 3)] { for j in 0..<m { let x = (Double(j) - Double(m - 1) / 2) * 4.7, y = -10.4 - Double(q) * 4.5; i.at(x, y, 1, rot: (hash(n, 5) - 0.5) * 0.7) { i.v(oval(0, 0, 2.5, 3.1), [0xFFFDF4, 0xF2CE9E]); i.f(oval(-0.8, -1.1, 0.7, 0.9), 0xFFFFFF, 0.9); i.s(oval(0, 0, 2.5, 3.1), 0xC08A5A, 0.25, 0.7) }; n += 1 } }
        i.s("M-17 -8 C-22 -15 -19 -27 -8 -31 C-3 -33 4 -33 9 -31 C19 -27 22 -15 17 -8", 0xFFFFFF, 0.7, 0.75); for (a, d) in [(-19.0, -1.0), (19, 1)] { i.v("M\(a) -7 C\(a - d * 1) -12 \(a + d * 6) -13 \(a + d * 7) -17 C\(a + d * 9) -11 \(a + d * 5) -7 \(a) -7 Z", [0xFFB6C8, 0xE8809A]) }
    }
    static let auFrame = CGRect(x: -22, y: -42, width: 40, height: 44)
    static func auCo(_ i: Ink) {
        i.s("M-1 -24 C-10 -30 -16 -26 -20 -32 M-1 -20 C-12 -20 -14 -12 -21 -14", 0xFFD0DC, 2.4, 0.9); i.s("M-1 -24 C-10 -30 -16 -26 -20 -32", 0xFFFFFF, 0.6, 0.9)
        i.v("M-3.4 -21 C-4 -13 -8 -5 -11 0.6 C-4 2 5 2 8 0.6 C5 -6 4 -13 3.4 -21 Z", [0xFFFDF8, 0xFFC4D2]); for x in [-6.0, -2.6, 1, 4] { i.s("M\(x * 0.3) -18 C\(x * 0.5) -10 \(x * 0.9) -5 \(x) 0.4", 0xE89AB0, 0.35, 0.8) }; i.f(i.r(-3.3, -17, 6.6, 1.8), 0xE0A03A); i.f(ribbon([(pt(0.4, -21), 1.4), (pt(5, -18.6), 1.4), (pt(9, -21.4), 1)]), 0xFFE4EA); i.f(oval(9.6, -21.8, 0.9, 0.8), 0xF2C8A8)
        i.f("M-2.6 -29 C-6 -24 -5 -16 -3.4 -14 C-1.8 -18 -1 -22 0 -25 Z", 0x1E1512); i.f(i.r(-0.8, -23.6, 1.7, 2.6), 0xF2C8A8); i.f(oval(0.3, -26, 2.4, 2.8), 0xF6D2B4); i.f("M-2.6 -25 C-3.4 -30.6 3 -30.6 2.7 -27 C1 -27.8 -0.6 -27 -1.4 -24.6 Z", 0x1E1512); i.f(oval(1.6, -26, 0.3, 0.4), 0x231711); i.f(oval(1.4, -24.8, 0.6, 0.35), 0xF08A9A, 0.7); i.at(0.2, -27, 0.86) { i.hat(.feather, 0, 0) }
    }
    static let longFrame = CGRect(x: -16, y: -46, width: 36, height: 48)
    static func longQuan(_ i: Ink) {
        i.v("M-3 -23 C-8 -16 -12 -6 -14 0.6 L-1 0.6 L2 -22 Z", [0x2A8AA0, 0x0E3E5E]); i.s("M-3 -23 C-8 -16 -12 -6 -14 0.6", 0xF2C94C, 0.6); i.at(1, 0, 1.14) { troop(i, 0x1E6E86, 0xC98F68, .feather, .spear, step: 0.7, skin: 0xC98F68, belt: 0xF2C94C); for r in 0..<3 { for q in 0..<4 { i.s(Path { $0.addArc(center: pt(-1.7 + Double(q) * 1.2, -17 + Double(r) * 1.7), radius: 0.7, startAngle: .degrees(0), endAngle: .degrees(180), clockwise: false) }, 0xF6D97A, 0.3) } } }
    }
    static let lyHead = CGRect(x: -26, y: -26, width: 60, height: 42)
    static func dragonLy(_ i: Ink, _ cs: [UInt32], _ fin: [UInt32], _ line: UInt32) {
        for q in ["M4 -5 C-6 -10 -14 -9 -23 -17 C-19 -6 -9 0 1 1 Z", "M3 0 C-8 -2 -14 1 -24 -4 C-18 5 -8 7 2 5 Z", "M4 4 C-4 6 -10 10 -19 9 C-12 15 -2 13 6 8 Z"] { i.v(q, fin); i.s(q, line, 0.4, 0.8) }
        i.v("M2 2 C8 8 16 11 24 9.4 C27 8.6 28 6.8 26.6 5.6 C20 6.6 12 4 7 -1 Z", [cs[1], cs[2]]); i.s("M2 2 C8 8 16 11 24 9.4 C27 8.6 28 6.8 26.6 5.6", line, 0.5); i.f("M8 0 C13 4 20 6 26 5.4 L27 1 L12 -2 Z", 0xA8241E); i.v("M11 2 C16 3 22 3.6 29 1.6 C27 5 18 6 11 2 Z", [0xFF8A6A, 0xE0402E])
        let h = "M-3 5 C-7 -4 -2 -11 7 -10.6 C12 -10.4 15 -7 20 -6.6 C25 -6.6 29 -5.4 29.6 -2.4 C30 0 27 1.6 24 1.2 C17 1.6 11 0 6 4 Z"; i.v(h, cs); i.s(h, line, 0.5)
        i.v("M27 -5 C26 -10 31 -12 28 -18 C27 -20 29 -23 32 -24 C31 -19 34 -15 32 -9 C31 -6 30 -5 28 -4 Z", fin); i.s("M27 -5 C26 -10 31 -12 28 -18 C27 -20 29 -23 32 -24", line, 0.4); i.v("M3 -10 C0 -17 -7 -19 -13 -18 C-8 -16 -5 -13 -3 -7 Z", [0xFFF6D8, 0xC99A4A]); i.s("M3 -10 C0 -17 -7 -19 -13 -18 C-8 -16 -5 -13 -3 -7", line, 0.4)
        for x in [13.0, 17, 21, 25] { i.f(poly([(x, 0.8), (x + 1.8, 0.9), (x + 0.8, 4)]), 0xFFFDF0) }; i.f(poly([(24, 6), (25.8, 5.7), (25.2, 2.6)]), 0xFFFDF0); i.f(oval(26.4, -3.6, 0.9, 0.7), line)
        i.f(oval(10, -5.6, 2.6, 2.4), 0xFFFFFF); i.s(oval(10, -5.6, 2.6, 2.4), line, 0.4); i.f(oval(10.8, -5.4, 1.3, 1.4), 0x14100E); i.f(oval(10.3, -6, 0.5, 0.5), 0xFFFFFF); i.s("M6.6 -8.6 C9 -10.6 12 -10 14 -8", fin[0], 1.3); for q in ["M27 -1 C32 0 32 6 29 9", "M20 1 C22 8 18 12 15 14"] { i.s(q, line, 1.1, 0.8); i.s(q, fin[0], 0.7) }
        for j in 0..<4 { i.f(oval(0.6 + Double(j) * 1.4, -2 + Double(j % 2) * 2.4, 0.8, 0.7), 0xFFFFFF, 0.4) }
    }
    static let giongFrame = CGRect(x: -40, y: -62, width: 76, height: 68)
    static func giong(_ i: Ink) {
        i.cast("horse", 46, foot: 1.2, tone: 0xB4C2D2); for (x, y) in [(-12.0, -31.0), (-8, -26), (6, -19), (12, -21)] { i.f(oval(x, y, 0.6, 0.6), 0xFFE9A8) }; i.f("M-6 -29 L10 -28 L12 -14 L8 -17 L4 -13.6 L0 -17 L-5 -14.6 L-7 -18 Z", 0xB3261E); i.s("M-6 -29 L10 -28 L12 -14 L8 -17 L4 -13.6 L0 -17 L-5 -14.6 L-7 -18 Z", 0xF2C94C, 0.7)
        i.at(3, -28, -1.34, 1.34) { seat(i, 0x7E8C9C, 0x5A6674, .tuft, skin: 0xE0A880); for r in 0..<4 { for q in 0..<4 { i.f(oval(-2 + Double(q) * 1.35 + (r % 2 == 0 ? 0 : 0.6), -7.4 + Double(r) * 1.6, 0.6, 0.5), 0xD6DEE8, 0.85) } }; i.f("M-3 -8 C-8 -6 -10 0 -12 3 C-7 3 -4 1 -2.6 -1 Z", 0xE0352B) }
        i.at(-3, -34, 1, rot: -0.62) { for (d, H) in [(-1.6, 21.0), (0.4, 25), (2.2, 20)] { i.l(0, 6, d * 1.6, -H, 0xD9A92E, 1.5); i.l(-0.3, 6, d * 1.6 - 0.3, -H, 0xFFE68A, 0.45); for j in 0..<6 { let y = 3 - Double(j) * 4.4; i.l(d * 0.2 * Double(j) - 0.9, y, d * 0.2 * Double(j) + 0.9, y, 0x8A6418, 0.4) }; for j in 0..<9 { let y = -H + Double(j) * 2.2, s = j % 2 == 0 ? 1.0 : -1; i.f("M\(d * 1.5) \(y) Q\(d * 1.5 + s * 4) \(y - 3.4) \(d * 1.5 + s * 7.4) \(y - 0.6) Q\(d * 1.5 + s * 3.6) \(y + 0.8) \(d * 1.5) \(y) Z", [0x5E9A3A, 0x8ABF4A, 0x3E7A30][j % 3]) } } }
    }
    static let treFrame = CGRect(x: -26, y: -62, width: 52, height: 64)
    static func tre(_ i: Ink, _ H: Double, _ s: Int, _ gold: Bool) {
        let lf: [UInt32] = gold ? [0xA8B83A, 0xD8CC4E, 0x7E9A32] : [0x2F7038, 0x4E9444, 0x86BE58]
        for j in 0..<8 { let u = (Double(j) - 3.5) / 3.5, h = H * (0.74 + 0.26 * hash(j, s)), b = u * 5, tx = u * 15 + 4 * (hash(j, s + 3) - 0.5); let p = Path { $0.move(to: pt(b, 1)); $0.addQuadCurve(to: pt(tx, -h), control: pt(b * 0.8, -h * 0.66)) }
            i.s(p, gold ? 0x9A6E1A : 0x3E6A2A, 1.7); i.s(p, gold ? 0xF2CC4A : 0x8ABF4E, 1.1); for q in 1..<8 { let v = Double(q) / 8, w = 1 - v, X = w * w * b + 2 * w * v * b * 0.8 + v * v * tx, Y = w * w + 2 * w * v * (-h * 0.66) - v * v * h; i.l(X - 0.8, Y, X + 0.8, Y, gold ? 0x7A5410 : 0x2F5420, 0.4)
                if q > 2 { for d in [-1.0, 1] { let L = 5 + 4 * hash(q + j * 9, s), a = d * (0.4 + 0.5 * hash(q, j + s)); i.at(X, Y, 1, rot: a) { i.f("M0 0 Q\(d * L * 0.5) -2.4 \(d * L) 0.8 Q\(d * L * 0.45) 1 0 0 Z", lf[(q + j) % 3]) } } } } }
    }
    static let potFrame = CGRect(x: -9, y: -15, width: 18, height: 17)
    static func pot(_ i: Ink) { i.glow(0, -1, 8, 0xFF8A2A, 0.7); i.f("M-3 0.6 C-4 -2 -1 -2.6 -1.6 -5 C1 -3.6 0.6 -2.4 2 -3.6 C3.6 -1.6 3.4 0 2.6 0.6 Z", 0xFF9A3A); i.f("M-1.4 0.6 C-1.6 -1 0 -1.4 0 -2.8 C1.4 -1.4 1.6 -0.4 1.2 0.6 Z", 0xFFE79A); for d in [-1.0, 1] { i.l(d * 5, 1, d * 4, -4.4, 0x3A3230, 0.9) }; i.v("M-6 -10 C-7.6 -5 -4 -3.6 0 -3.6 C4 -3.6 7.6 -5 6 -10 Z", [0x6A5A50, 0x2E2624]); i.v(oval(0, -10, 6, 1.8), [0xFFFFFF, 0xE8E2D0]); i.f("M-5 -10 C-4 -13.4 4 -13.4 5 -10 Z", 0xFFFDF4); for j in 0..<7 { i.f(oval(-3.4 + Double(j) * 1.1, -11 - 0.8 * hash(j, 2), 0.35, 0.22), 0xD8CEB0) } }
    static let loaFrame = CGRect(x: -112, y: -58, width: 224, height: 60)
    static func coLoa(_ i: Ink) {
        func tower(_ x: Double, _ y: Double, _ z: Double) { i.at(x, y, z) { for d in [-3.6, 3.6] { i.l(d, 1, d * 0.8, -12, 0x5E3E1C, 1) }; i.l(-3.6, -1, 3, -11, 0x7A5226, 0.5); i.l(3.6, -1, -3, -11, 0x7A5226, 0.5); i.v(i.r(-5, -15, 10, 4), [0xC89A60, 0x7A5226]); i.v("M-9 -23 C-5 -19 5 -19 9 -23 L6.4 -14.6 L-6.4 -14.6 Z", [0xE0B468, 0x8A5E2E]); i.s("M-9 -23 C-5 -19 5 -19 9 -23", 0x5E3E1C, 0.7) } }
        for (n, q) in [(108.0, 90.0, 0.0, 14.0), (76, 60, 13, 26), (46, 33, 25, 36)].enumerated() {
            let p = SVG.path("M\(-q.0) \(1 - q.2) L\(-q.1) \(-q.3) L\(q.1) \(-q.3) L\(q.0) \(1 - q.2) Z"); i.v(p, [0xC8925A, 0x7E4E30]); i.clip(p) { for j in 0..<5 { let y = -q.2 - Double(j) * 2.6; i.s("M\(-q.0) \(y) C-40 \(y - 1.4) 40 \(y + 1.2) \(q.0) \(y)", 0x5A3420, 0.35, 0.6) }; i.age(CGRect(x: -q.0, y: -q.3, width: q.0 * 2, height: q.3 - q.2), 80, n + 3, [0x5A3420, 0xE8BC84, 0x6E8A3E], 0.3) }
            for j in 0..<Int(q.1 * 0.62) { let x = -q.1 + 1 + Double(j) * (q.1 * 2 - 2) / Double(Int(q.1 * 0.62) - 1); i.f(poly([(x - 0.8, -q.3 + 0.6), (x - 0.8, -q.3 - 3.2), (x, -q.3 - 4.6), (x + 0.8, -q.3 - 3.2), (x + 0.8, -q.3 + 0.6)]), j % 2 == 0 ? 0x9A6A38 : 0x7A5028) }; i.l(-q.1, -q.3 - 1.4, q.1, -q.3 - 1.4, 0x4E3018, 0.5)
            for j in 0..<Int(q.0 / 5) { let x = -q.0 + q.0 * 2 * hash(j, n + 40); i.f(oval(x, 0.6 - q.2, 1.8 + 2 * hash(j, 6), 1.1), j % 2 == 0 ? 0x5E8A3A : 0x86AE4E) }
        }
        for (x, y, z) in [(-30.0, 1.0, 1.3), (22, -12, 1.0), (-8, -24.4, 0.8)] { i.at(x, y, z) { i.f(i.r(-5, -12, 10, 12), 0x5A3420); i.arch(-3.4, 0, 6.8, 10.4, 0x2A1810, frame: 0xE8BC84); i.f(i.r(-6.4, -13.6, 12.8, 2), 0x9A6A38) } }
        for (x, y, z) in [(-84.0, -13.6, 0.9), (84, -13.6, 0.9), (-55, -25.6, 0.8), (55, -25.6, 0.8)] { tower(x, y, z) }
        i.at(4, -35.6, 0.62) { i.v(i.r(-26, -5, 52, 5), [0xB4743A, 0x6A3E20]); for j in 0..<7 { i.v(i.r(-22 + Double(j) * 7, -15, 1.6, 10), [0xD8402F, 0x8A1E18]) }; i.f(i.r(-21, -14.6, 42, 4), 0x3A1E14, 0.7); i.v("M-34 -33 C-18 -24 18 -24 34 -33 C30 -25 27 -19 25 -14 L-25 -14 C-27 -19 -30 -25 -34 -33 Z", [0xF0CC7A, 0xA8763A]); for j in 0..<30 { let u = Double(j) / 29 * 2 - 1; i.l(u * 32, -31 + 5 * (1 - u * u), u * 24, -14, 0x5E3E1C, 0.35, 0.5) }; i.s("M-34 -33 C-18 -24 18 -24 34 -33", 0x7A1E14, 1.4); i.at(0, -30, 0.4) { Art.lac(i, 1, 0xFFE9A8, 0x7A5226) } }
    }
    static let noFrame = CGRect(x: -24, y: -32, width: 50, height: 34)
    static func no(_ i: Ink, _ loaded: Bool) {
        for (a, b) in [(-9.0, -13.0), (7, 12)] { i.l((a + b) / 2 * 0.6, -13, b, 1, 0x5E3A1E, 1.8); i.l((a + b) / 2 * 0.6, -13, a * 0.6, 1, 0x7A5028, 1.5) }; i.l(-10, -4, 9, -4, 0x5E3A1E, 1)
        i.at(0, -15, 1, rot: -0.22) { i.v(i.r(-17, -2, 33, 4, 1), [0xB87A40, 0x5E3A1E]); i.f(i.r(-17, -2, 33, 0.8, 0.4), 0xE8BC7A); i.s("M9 -14 C17 -9 17 9 9 14", 0x3E2414, 2.6); i.s("M9 -14 C17 -9 17 9 9 14", 0xD89A4A, 1.4); for y in [-14.0, 14] { i.f(oval(9, y, 1.2, 1.2), 0xF2C94C) }
            i.s(loaded ? "M9 -14 L-9 -0.6 L9 14" : "M9 -14 L8.6 0 L9 14", 0xFFF6E0, 0.45); if loaded { for y in [-1.8, -0.8, 0.2] { i.l(-9, y - 0.6, 18, y - 0.6, 0x7A5028, 0.45); i.f(poly([(17.4, y - 1.4), (21, y - 0.6), (17.4, y + 0.2)]), 0xE0B45A) } }
            i.v("M-11 -2 C-13 -6 -9 -8 -7 -5.6 C-8.6 -5.4 -8.6 -3.4 -7 -2 Z", [0xFFE68A, 0xD0922A]); i.v(i.r(-10, 1.4, 4, 5, 1), [0xF2C94C, 0xA87420]) }
    }
    static let voiFrame = CGRect(x: -34, y: -74, width: 68, height: 78)
    static func voi(_ i: Ink, _ cloth: UInt32, _ trim: UInt32, tone: UInt32? = nil, _ rider: (Ink) -> Void) {
        i.cast("elephant", 50, foot: 6.8, tone: tone, 0.55); let c = SVG.path("M-4 -36 L17 -36 L19 -17 L15.6 -19.4 L12 -15.6 L8 -19.4 L4 -15.6 L0 -19.4 L-4 -16 Z"); i.v(c, [cloth, cloth]); i.clip(c) { i.f(i.r(-6, -22, 30, 8), 0x000000, 0.14); for r in 0..<2 { for q in 0..<4 { let x = -0.6 + Double(q) * 5.4, y = -31.6 + Double(r) * 7; i.s(oval(x, y, 2, 2), trim, 0.5); i.f(oval(x, y, 0.8, 0.8), trim) } } }; i.s(c, trim, 0.9)
        for (x, y) in [(-4.0, -15.4), (4, -15), (12, -15)] { i.f(oval(x, y, 0.8, 1), trim) }; i.v(i.r(-3.4, -39, 18, 3.6, 1.4), [0xB3261E, 0x6E1414]); i.l(-3.4, -39, 14.6, -39, trim, 0.7)
        i.at(4, -39, -1.12, 1.12) { rider(i) }; i.s("M-11 -34 C-15 -35 -18 -33 -20 -29", trim, 1); i.f(oval(-15.4, -34, 1.4, 1.4), trim); i.f(oval(-15.4, -34, 0.6, 0.6), 0xE0352B)
    }
    static let warDrum = CGRect(x: -14, y: -30, width: 28, height: 32)
    static func trong(_ i: Ink) { for d in [-1.0, 1] { i.l(d * 10, 1, d * 6, -24, 0x5E2A16, 1.6) }; i.l(-9, -3, 9, -3, 0x5E2A16, 1.4); i.v("M-9 -24 C-12.6 -20 -12.6 -11 -9 -7 L9 -7 C12.6 -11 12.6 -20 9 -24 Z", [0xE0402E, 0x7E1614], across: false); i.v(oval(0, -15.5, 8, 8.4), [0xFFF2D8, 0xE0BC8A]); i.s(oval(0, -15.5, 8, 8.4), 0xF2C94C, 1.1); for j in 0..<16 { let a = Double(j) / 16 * 2 * .pi; i.f(oval(cos(a) * 8, -15.5 + sin(a) * 8.4, 0.45, 0.45), 0x5E2A16) }; i.s(oval(0, -15.5, 3.4, 3.6), 0xB3261E, 0.5); i.f(oval(0, -15.5, 1.2, 1.3), 0xB3261E) }
    static let lauFrame = CGRect(x: -48, y: -64, width: 96, height: 76)
    static func lau(_ i: Ink, _ torn: Bool) {
        func sail(_ x: Double, _ y0: Double, _ y1: Double, _ w: Double) {
            i.v(i.r(x - 0.9, y0 - 4, 1.8, y1 - y0 + 14), [0x7A5030, 0x3E2616]); let p = SVG.path("M\(x - w * 0.8) \(y0 + 2) L\(x + w * 0.8) \(y0) C\(x + w * 1.24) \(y0 + 8) \(x + w * 1.2) \(y1 - 6) \(x + w) \(y1) L\(x - w) \(y1) C\(x - w * 0.86) \(y1 - 8) \(x - w * 0.84) \(y0 + 10) \(x - w * 0.8) \(y0 + 2) Z")
            i.v(p, [0xE2D0A8, 0xA8885A], across: true); i.clip(p) { var y = y0 + 4; while y < y1 { i.l(x - w * 1.3, y, x + w * 1.3, y - 1, 0x5E4426, 0.7, 0.8); i.f(i.r(x - w * 1.3, y, w * 2.6, 1.6), 0x3E2A14, 0.14); y += 5 }; if torn { i.c.setBlendMode(.clear); i.f(poly([(x + w * 0.1, y0 + 6), (x + w * 0.6, y0 + 13), (x + w * 0.2, y0 + 20), (x - w * 0.1, y0 + 14)]), 0); i.f(poly([(x - w * 0.7, y1 - 9), (x - w * 0.2, y1 - 12), (x - w * 0.4, y1 + 1)]), 0); i.c.setBlendMode(.normal) } }
        }
        sail(12, -58, -22, 13); sail(-20, -50, -30, 8)
        i.v(i.r(-34, -21, 52, 10), [0x9A6A40, 0x54341E]); for j in 0..<9 { i.f(i.r(-32 + Double(j) * 5.6, -18.4, 3, 4.4, 0.5), 0x24140C); i.l(-33.6 + Double(j) * 5.6, -21, -33.6 + Double(j) * 5.6, -11, 0x3E2414, 0.5) }
        i.roof(-8, -21, 60, 4.6, 24, 1.6, [0x5E7480, 0x2E3E4A], ridge: 0xB8C8D0); i.v(i.r(-26, -31, 28, 6), [0x9A6A40, 0x54341E]); for j in 0..<5 { i.f(i.r(-24 + Double(j) * 5.4, -29.6, 3, 3.6, 0.4), 0x24140C) }; i.roof(-12, -31, 36, 4.4, 12, 1.8, [0x5E7480, 0x2E3E4A], ridge: 0xB8C8D0)
        for (x, y) in [(-30.0, -25.4), (22, -11), (29, -11)] { i.at(x, y, 0.5) { troopTop(i, 0x4A5E78, .helm, .spear) } }
        let h = SVG.path("M-46 -17 L-38 -15 L-36 -11 C-18 -8.6 14 -8.6 30 -11 L45 -17 C44 -7 38 5 29 9 L-30 9 C-40 5 -46 -6 -46 -17 Z"); i.v(h, [0x8A5A34, 0x4E2E1A, 0x24140C]); i.clip(h) { for j in 0..<6 { let y = -8 + Double(j) * 3; i.s("M-46 \(y - 5) C-20 \(y) 16 \(y) 46 \(y - 5.6)", 0x1A0E08, 0.45, 0.8) }; i.s("M-46 -13 C-20 -7.4 16 -7.4 45 -13.6", 0xD0A05E, 0.9) }
        for j in 0..<10 { let x = -30 + Double(j) * 6.4; i.v(oval(x, -8.2, 2.5, 2.5), j % 2 == 0 ? [0x5E86A8, 0x2A4660] : [0x9AA8B4, 0x55636E]); i.s(oval(x, -8.2, 2.5, 2.5), 0xD8C08A, 0.4); i.f(oval(x, -8.2, 0.8, 0.8), 0xD8C08A) }; i.f(oval(38, -9, 2.2, 1.6), 0xF2EAD8); i.f(oval(38.6, -9, 1, 1), 0x14100E)
    }
    static let nheFrame = CGRect(x: -28, y: -34, width: 58, height: 42)
    static func nhe(_ i: Ink, _ st: Double) {
        for (n, x) in [-16.0, -8, 1, 10, 17].enumerated() { let bow = n == 2 || n == 4; i.at(x, -3.4, 0.74) { troopTop(i, [0xA8402E, 0x7A4A2A, 0x9A3A2A, 0x6E4426, 0xB04A30][n], n % 2 == 0 ? .khan : .tuft, bow ? .bow : .none) }; if !bow { i.l(x + 2.4, -7, x - 3 - 3.4 * st, 4, 0xB98A54, 0.6); i.f(oval(x - 3.4 - 3.4 * st, 4.4, 0.8, 1.9), 0xD8AE74) } }
        i.l(-22, -4, -22, -27, 0x7A5028, 0.7); let h = SVG.path("M-27 -8 C-20 -3 18 -3 28 -9 C26 -1 20 3.4 13 3.8 L-15 3.8 C-22 3 -26 -2 -27 -8 Z"); i.v(h, [0xC08A50, 0x7A4A28, 0x42281A]); i.clip(h) { for y in [-2.0, 0.2, 2.2] { i.s("M-28 \(y - 4) C-14 \(y) 14 \(y) 28 \(y - 5)", 0x3A2012, 0.35, 0.8) } }; i.s("M-27 -8 C-20 -3 18 -3 28 -9", 0xF0CC8A, 0.7); i.f(oval(22, -4, 1.2, 0.9), 0xFFF6E0); i.f(oval(22.4, -4, 0.55, 0.55), 0x14100E)
    }
    static let cocFrame = CGRect(x: -5, y: -30, width: 10, height: 56)
    static func coc(_ i: Ink, _ s: Int) { let p = SVG.path("M-2.6 26 L-2.3 -17 L0 -28 L2.3 -17 L2.6 26 Z"); i.v(p, [0x5E4630, 0xA88458, 0x4A3422], across: true); i.clip(p) { for j in 0..<14 { let y = -16 + 40 * hash(j, s), x = -2 + 4 * hash(j, s + 1); i.l(x, y, x, y + 5, 0x2E1E12, 0.3, 0.7) }; i.f(i.r(-3, 0, 6, 26), 0x2E5A4A, 0.35); i.v(i.r(-3, -29, 6, 13), [0xE0E8EE, 0x7A8894]) }; i.l(-2.4, -16, 2.4, -16, 0x3E4A54, 0.8); i.l(-0.6, -25, -1.2, -17, 0xFFFFFF, 0.5, 0.8) }
    static let motCot = CGRect(x: -24, y: -50, width: 48, height: 52)
    static func lienHoa(_ i: Ink) {
        i.v("M-13 1 C-12 -2 12 -2 13 1 Z", [0xD8CDB4, 0x8E8268]); i.v(i.r(-3, -17, 6, 18), [0xB8AE9A, 0xE8E0CC, 0x9A8E78], across: true); for y in [-12.0, -7, -3] { i.l(-3, y, 3, y, 0x7A6E58, 0.3, 0.6) }
        for d in [-1.0, 1] { i.s("M\(d * 2.6) -9 Q\(d * 6) -14 \(d * 13) -17", 0x7A3A1E, 1.4); i.s("M\(d * 2.6) -12.6 Q\(d * 5) -15.4 \(d * 8) -17", 0x9A4A26, 1) }
        for d in [-1.0, 1] { for (j, q) in [(15.0, 1.15), (10.4, 0.8), (5.6, 0.42)].enumerated() { i.at(d * q.0 * 0.62, -16.4, 1, rot: d * q.1) { i.v("M-3 0 C-3.6 -4 -1.6 -7 0 -8.4 C1.6 -7 3.6 -4 3 0 Z", j % 2 == 0 ? [0xFFC4D4, 0xF08AA8] : [0xFFE2EA, 0xF4A0B8]) } } }; i.v("M-2.8 -16 C-3.4 -20 -1.4 -22.6 0 -24 C1.4 -22.6 3.4 -20 2.8 -16 Z", [0xFFF0F4, 0xF6AEC2])
        i.v(i.r(-14, -21, 28, 2.6, 0.5), [0xB4562E, 0x6E2A16]); for j in 0..<11 { i.l(-13 + Double(j) * 2.6, -24, -13 + Double(j) * 2.6, -21, 0xB3261E, 0.5) }; i.l(-13.6, -24, 13.6, -24, 0xD8402F, 0.8)
        i.f(i.r(-10, -32, 20, 11), 0x5E1E16); for j in 0..<3 { i.v(i.r(-8.4 + Double(j) * 6, -30.6, 4.6, 7.4, 0.4), [0xFFE9A0, 0xF0A040]); i.l(-6.1 + Double(j) * 6, -30.6, -6.1 + Double(j) * 6, -23.2, 0x7A2A1A, 0.4) }; for x in [-10.0, -3.2, 2.8, 9] { i.v(i.r(x - 0.4, -32, 1.4, 11), [0xE0483A, 0x8A1E18]) }
        i.roof(0, -31.6, 44, 12, 5, 5, [0xC8683A, 0x7A3420], ridge: 0xF0C890); i.v("M-2 -44 C-2.6 -46.4 -0.8 -47 0 -49 C0.8 -47 2.6 -46.4 2 -44 Z", [0xFFE9A0, 0xE09A2E]); for d in [-1.0, 1] { i.s("M\(d * 5) -43.6 C\(d * 4.4) -47 \(d * 2.4) -44.4 \(d * 1.8) -46", 0xF0C890, 0.8) }
    }
    static let baoThien = CGRect(x: -13, y: -64, width: 26, height: 66)
    static func thapBao(_ i: Ink) {
        i.v(i.r(-11, -3, 22, 4), [0xD8C8A8, 0x8E7A5E]); var y = -3.0
        for n in 0..<12 { let w = 15 - Double(n) * 0.92, h = 3.9 - Double(n) * 0.1; i.v(i.r(-w / 2, y - h, w, h), [0xE8A878, 0xA8603E], across: true); i.arch(-1.1, y, 2.2, h * 0.86, 0x5A2418, frame: 0xFFDDB0); y -= h; i.f(SVG.path("M\(-w / 2 - 1.8) \(y - 0.7) L\(-w / 2) \(y + 0.5) L\(w / 2) \(y + 0.5) L\(w / 2 + 1.8) \(y - 0.7) L\(w / 2 - 0.6) \(y - 0.8) L\(-w / 2 + 0.6) \(y - 0.8) Z"), 0x7A3A24); i.l(-w / 2 - 1.4, y - 0.5, w / 2 + 1.4, y - 0.5, 0xFFD0A0, 0.35); y -= 0.6 }
        i.v("M-1.6 \(y) L0 \(y - 6) L1.6 \(y) Z", [0xFFE9A0, 0xC98A2A]); i.f(oval(0, y - 6.4, 0.9, 0.9), 0xFFF2B0)
    }
    static let dienFrame = CGRect(x: -56, y: -46, width: 112, height: 48)
    static func dienLy(_ i: Ink) {
        i.v(i.r(-50, -5, 100, 6), [0xE0D2B4, 0x9A8A6A]); i.v(i.r(-46, -8, 92, 3.4), [0xEADEC4, 0xA8987A]); for j in 0..<16 { i.s("M\(-45 + Double(j) * 6) -1 Q\(-42 + Double(j) * 6) -4.6 \(-39 + Double(j) * 6) -1", 0xA8764E, 0.5) }; i.v("M-8 1 L-6 -8 L6 -8 L8 1 Z", [0xF2E6CC, 0xB8A484]); for r in 0..<5 { i.l(-7.6, 0.4 - Double(r) * 1.7, 7.6, 0.4 - Double(r) * 1.7, 0x8E7A58, 0.35) }
        i.f(i.r(-40, -18, 80, 10), 0x5E1E16); for j in 0..<10 { i.v(i.r(-38.6 + Double(j) * 7.9, -16.6, 5.6, 8.4), j % 3 == 1 ? [0xFFE9A0, 0xF0A848] : [0xB8482E, 0x7A2A1C]) }; for j in 0..<11 { i.v(i.r(-40.4 + Double(j) * 7.9, -18, 1.8, 10), [0xE8503E, 0x8A1E18]) }
        i.roof(0, -17.4, 100, 8, 36, 3.6, [0xCC6C3E, 0x7E3822], ridge: 0xF2CC96); i.f(i.r(-30, -28.6, 60, 4), 0x6E261A); for j in 0..<13 { i.l(-28 + Double(j) * 4.7, -28.6, -28 + Double(j) * 4.7, -25, 0xE8B45A, 0.6) }; i.roof(0, -28, 76, 9, 24, 4.4, [0xCC6C3E, 0x7E3822], ridge: 0xF2CC96)
        for d in [-1.0, 1] { i.at(d * 24, -37, d, 1) { i.v("M0 0 C-2 -4 1 -8 5 -8 C3 -6 4 -4 3 0 Z", [0xF6D8A0, 0xC07A48]) } }; i.v("M-3 -37 C-4.6 -41 -1.6 -43 0 -45.6 C1.6 -43 4.6 -41 3 -37 Z", [0xF6D8A0, 0xC88450]); i.f(oval(0, -39.6, 1, 1.2), 0xFFF2B0)
    }
    static let gach: [UInt32] = [0xE08A52, 0xC26838, 0x8E4224]
    private static func chamTier(_ i: Ink, _ y: Double, _ w: Double, _ h: Double, _ s: Int, corner: Double) {
        bricks(i, i.r(-w / 2, y - h, w, h), gach, s); let n = max(3, Int(w / 5)); for j in 0..<n { let x = -w / 2 + (Double(j) + 0.5) * w / Double(n); i.f(i.r(x - 0.9, y - h + 1, 1.8, h - 1), 0xF0A068, 0.45); i.l(x + 0.9, y - h + 1, x + 0.9, y, 0x5A2414, 0.35, 0.8) }
        for (j, e) in [0.6, 1.4, 2.2].enumerated() { i.v(i.r(-w / 2 - e, y - h - Double(j) * 0.9 - 0.9, w + e * 2, 0.95), [0xF0A872, 0x9A4C2A]) }
        if corner > 0 { for d in [-1.0, 1] { i.at(d * (w / 2 - 0.6), y - h - 2.6, corner) { i.v("M-3 0 L-2.6 -5 L-3.2 -5.6 L-1.8 -9 L-2 -9.6 L0 -13.6 L2 -9.6 L1.8 -9 L3.2 -5.6 L2.6 -5 L3 0 Z", gach, across: true); for q in [-5.2, -9.2] { i.l(-3, q, 3, q, 0x5A2414, 0.5, 0.7) }; i.f(i.r(-0.8, -4.4, 1.6, 3), 0x5A2414, 0.7) } } }
    }
    private static func chamDoor(_ i: Ink, _ y: Double, _ w: Double, _ h: Double) { i.v("M\(-w * 0.9) \(y) L\(-w * 0.9) \(y - h * 0.7) L\(-w * 1.15) \(y - h * 0.74) C\(-w * 0.9) \(y - h * 1.1) \(-w * 0.3) \(y - h * 1.2) 0 \(y - h * 1.55) C\(w * 0.3) \(y - h * 1.2) \(w * 0.9) \(y - h * 1.1) \(w * 1.15) \(y - h * 0.74) L\(w * 0.9) \(y - h * 0.7) L\(w * 0.9) \(y) Z", [0xF2A870, 0xA85430]); i.arch(-w / 2, y, w, h, 0x2A120C, frame: 0xFFC890); i.f(oval(0, y - h * 1.14, w * 0.2, w * 0.24), 0xD8C8A8) }
    static let chamFrame = CGRect(x: -32, y: -64, width: 64, height: 66)
    static func chamMain(_ i: Ink) {
        bricks(i, i.r(-23, -4, 46, 5), [0xB86038, 0x7A3820], 3); bricks(i, i.r(-9, -3, 18, 4), [0xD0784A, 0x9A4C2A], 5); chamTier(i, -4, 32, 20, 7, corner: 0.86); chamTier(i, -26.6, 22, 9, 17, corner: 0.62); chamTier(i, -38.2, 15, 6.4, 27, corner: 0.42); chamTier(i, -47.2, 9, 4, 37, corner: 0)
        i.v("M-4 -53.8 C-4.4 -57 -1.4 -58.6 0 -62 C1.4 -58.6 4.4 -57 4 -53.8 Z", [0xF0A872, 0x9A4C2A]); chamDoor(i, -4, 7, 11); for (y, z) in [(-27.0, 4.0), (-38.6, 2.8)] { i.arch(-z / 2, y, z, z * 1.6, 0x4A1E12, frame: 0xFFC890) }
        i.age(CGRect(x: -16, y: -26, width: 32, height: 22), 34, 5, [0x5A2414, 0x7A8A4E, 0xF6C08A], 0.24); bush(i, -10, -28, 1.4, 5, [0x5E7A3A, 0x86A04E, 0xB8C870]); bush(i, 7.6, -39.6, 1, 8, [0x5E7A3A, 0x86A04E, 0xB8C870])
    }
    static func chamFire(_ i: Ink) {
        bricks(i, i.r(-20, -3, 40, 4), [0xB86038, 0x7A3820], 9); chamTier(i, -3, 32, 13, 47, corner: 0.5); bricks(i, i.r(-14, -24.4, 28, 6), gach, 57); let p = SVG.path("M-15 -24 L-16.6 -37 C-8 -32.4 8 -32.4 16.6 -37 L15 -24 Z"); bricks(i, p, [0xE89258, 0xB05C32, 0x86401F], 61); i.s("M-16.6 -37 C-8 -32.4 8 -32.4 16.6 -37", 0xFFC890, 1); for d in [-1.0, 1] { i.s("M\(d * 16.4) -36.8 C\(d * 18) -39 \(d * 17) -41 \(d * 15) -41", 0xD88048, 1.2) }
        for j in 0..<7 { i.f(i.r(-12.8 + Double(j) * 3.9, -23.4, 2, 4), 0x5A2414, 0.4) }; chamDoor(i, -3, 5, 8.4); i.glow(0, -5, 6, 0xFFB04A, 0.7); i.age(CGRect(x: -15, y: -34, width: 30, height: 30), 26, 15, [0x5A2414, 0x7A8A4E], 0.22)
    }
    static func chamGate(_ i: Ink) { bricks(i, i.r(-13, -3, 26, 4), [0xB86038, 0x7A3820], 19); chamTier(i, -3, 18, 12, 67, corner: 0.56); chamTier(i, -17.6, 12, 6, 77, corner: 0.42); chamTier(i, -26.2, 7.4, 3.6, 87, corner: 0); i.v("M-3 -32.4 C-3.4 -35 -1 -36.4 0 -39 C1 -36.4 3.4 -35 3 -32.4 Z", [0xF0A872, 0x9A4C2A]); chamDoor(i, -3, 5, 8.6) }
    static let apsaraFrame = CGRect(x: -15, y: -38, width: 30, height: 40)
    static func apsara(_ i: Ink, _ a: Double) {
        let sk: UInt32 = 0xD89A6E, gd: UInt32 = 0xFFD96A
        i.f(ribbon([(pt(-1.4, -12), 2.1), (pt(-4.6, -6.6), 1.6), (pt(-3.6 - a, -0.8), 0.9)]), sk); i.f(ribbon([(pt(1.4, -12), 2.1), (pt(5, -7.4), 1.6), (pt(3.6 - a, -0.8), 0.9)]), sk); for x in [-3.6 - a, 3.6 - a] { i.f(oval(x + 0.7, -0.5, 1.5, 0.6), sk); i.l(x - 1, -1.8, x + 1, -1.8, gd, 0.6) }
        i.v("M-3 -14.4 L3 -14.4 C4.8 -11 5.8 -8.6 6 -6.4 C3 -7.4 1.6 -8.6 0 -9.6 C-1.6 -8.6 -3 -7.4 -6 -6.4 C-5.8 -8.6 -4.8 -11 -3 -14.4 Z", [0xF04A3A, 0xA81E1E]); i.s("M-6 -6.4 C-3 -7.4 -1.6 -8.6 0 -9.6 C1.6 -8.6 3 -7.4 6 -6.4", gd, 0.6); i.v("M-1 -14 L1 -14 L1.6 -4 L-1.6 -4 Z", [0xFFE07A, 0xD89A2A]); i.f(i.r(-3.2, -15, 6.4, 1.3, 0.4), gd)
        i.f(ribbon([(pt(0.2, -14.6), 1.9), (pt(0, -17.4), 1.7), (pt(0, -20), 2.3)]), sk); i.v("M-2.8 -21.4 L2.8 -21.4 L2.6 -18.4 C1 -17.6 -1 -17.6 -2.6 -18.4 Z", [0xF04A3A, 0xB3261E]); i.l(-2.7, -18.3, 2.7, -18.3, gd, 0.5); i.s("M-1.8 -21.6 Q0 -19.8 1.8 -21.6", gd, 0.6)
        for d in [-1.0, 1] { let u = d * a, e = pt(d * 6.6, -19.6 - 2.6 * u), q = pt(d * (7.6 + 1.4 * abs(a)), -24.6 - 4 * u + (u < 0 ? 7 : 0)); i.f(ribbon([(pt(d * 2.4, -21), 1), (e, 0.8), (q, 0.6)]), sk); i.f(ribbon([(q, 0.7), (q + pt(d * 1.2, -1.2), 0.5), (q + pt(d * 2.8, -0.4), 0.3)]), sk); i.f(oval(e.x, e.y, 0.95, 0.95), gd); i.f(oval(q.x, q.y, 0.7, 0.7), gd) }
        i.f(i.r(-0.7, -23.4, 1.5, 2), sk); i.f("M-2.2 -27 C-3 -23 -2.6 -21.6 -1.4 -22 Z", 0x1E1512); i.f(oval(0, -25.4, 2.1, 2.4), 0xE4AA7E); for x in [-0.6, 1] { i.f(oval(x, -25.4, 0.28, 0.34), 0x231711) }; i.s("M-0.3 -24.1 Q0.3 -23.7 0.9 -24.1", 0xB3261E, 0.35)
        i.v("M-2.7 -26.2 C-3 -30 -1.6 -33 0 -37 C1.6 -33 3 -30 2.7 -26.2 C1 -27.4 -1 -27.4 -2.7 -26.2 Z", [0xFFE68A, 0xE8583A, 0xB3261E]); for y in [-28.4, -31, -33.4] { i.s("M\(-2 * (37 + y) / 9) \(y) Q0 \(y - 0.9) \(2 * (37 + y) / 9) \(y)", gd, 0.45) }; for d in [-2.4, 2.4] { i.f(oval(d, -25, 0.55, 1), gd) }
    }
    static let ginangFrame = CGRect(x: -16, y: -24, width: 34, height: 26)
    static func ginang(_ i: Ink, _ st: Double) {
        i.f(ribbon([(pt(-4, -2.4), 2.6), (pt(2, -1.8), 2), (pt(6, -1.4), 1.2)]), 0xF6F0E4); i.at(-3, -3.2) { seat(i, 0xF8F4EA, 0xF6F0E4, .none, skin: 0xB87E56, legs: false, belt: 0xC2302A); i.f("M-2.7 -11.8 C-3.4 -16 2.8 -16 2.7 -12.8 C1 -13.4 -1 -12.8 -2.7 -11.8 Z", 0xFFFDF6); i.l(-2.6, -12.6, 2.6, -13.6, 0xC2302A, 0.6); i.f("M-2.4 -13 L-5.4 -8.6 L-3.6 -9 L-2 -11.6 Z", 0xC2302A) }
        i.at(5.4, -5, 1, rot: -0.24) { i.v("M-9 -3 C-5 -4.6 4 -4.6 8 -3.4 L8 3.4 C4 4.6 -5 4.6 -9 3 Z", [0xC87A44, 0x6E3418]); for j in 0..<6 { i.s("M\(-8 + Double(j) * 2.8) -3.4 L\(-6.6 + Double(j) * 2.8) 3.6 L\(-5.2 + Double(j) * 2.8) -3.6", 0xF6E2B8, 0.35) }; i.v(oval(-9, 0, 1.3, 3.1), [0xFFF6E0, 0xD8B88A]); i.v(oval(8, 0, 1.3, 3.5), [0xFFF6E0, 0xD8B88A]) }
        i.f(ribbon([(pt(-1.6, -10), 1.1), (pt(-3.4, -7.4 - st), 0.9), (pt(-4, -4.6 - 2 * st), 0.8)]), 0xF8F4EA); i.f(ribbon([(pt(-2, -10), 1.1), (pt(5, -11 + st), 0.9), (pt(12, -9 + 2 * st), 0.8)]), 0xF8F4EA); i.f(oval(12.6, -8.8 + 2 * st, 0.9, 0.9), 0xB87E56)
    }
    static let xrFrame = CGRect(x: -14, y: -26, width: 28, height: 28)
    static func cactus(_ i: Ink, _ s: Int) { for j in 0..<4 { let x = -7 + Double(j) * 4.6, h = 9 + 14 * hash(j, s); i.v(i.r(x - 1.5, -h, 3, h + 1, 1.5), [0x8AB86A, 0x3E7A4A], across: true); i.l(x, -h + 1, x, 0, 0xC8E09A, 0.35); if h > 13 { i.s("M\(x) \(-h * 0.5) C\(x + 4) \(-h * 0.5) \(x + 3.6) \(-h * 0.6) \(x + 3.6) \(-h * 0.84)", 0x5E9A56, 1.8) }; for q in 0..<Int(h / 2.4) { for d in [-1.6, 1.6] { i.f(oval(x + d, -1 - Double(q) * 2.4, 0.3, 0.3), 0xFFF6D0) } }; if j % 2 == 0 { i.f(oval(x, -h, 1.3, 0.9), 0xF05A7A) } } }
    static let mocFrame = CGRect(x: -24, y: -32, width: 50, height: 34)
    static func moc(_ i: Ink, _ st: Double) {
        for (n, x) in [-15.0, -5, 5, 14].enumerated() { i.at(x, 0, 0.92) { troop(i, 0x7A3A24, 0x2E2430, .khan, .none, step: (n % 2 == 0 ? 1 : -1) * st, belt: 0xE8A92E) } }; let p = i.r(-20, -18.6, 42, 13, 2.4); i.v(p, [0xF2D27A, 0xB8863A]); i.clip(p) { for j in 0..<90 { let x = -20 + 42 * hash(j, 3), y = -19 + 14 * hash(j, 4); i.l(x, y, x + 1.6 * (hash(j, 5) - 0.5), y + 3.2, j % 3 == 0 ? 0xFFF0B0 : 0x8A5E1E, 0.35, 0.8) } }; for x in [-15.0, -4, 7, 17] { i.f(i.r(x - 0.8, -19, 1.7, 13.8, 0.5), 0x6E4420); i.l(x - 0.4, -18.6, x - 0.4, -5.6, 0xC89A5A, 0.3) }; i.s(p, 0x7A5018, 0.5)
    }
    static let donFrame = CGRect(x: -50, y: -50, width: 100, height: 52)
    static func don(_ i: Ink) {
        for (x, z) in [(-34.0, 1.0), (33, 1.0)] { i.at(x, 0, z) { for d in [-1.0, 1] { i.l(d * 7, 1, d * 5, -32, 0x3E2414, 1.6) }; i.l(-6, -10, 5.6, -28, 0x5A3820, 0.7); i.l(6, -10, -5.6, -28, 0x5A3820, 0.7); i.v(i.r(-8, -35, 16, 6), [0x7A4E2C, 0x3E2414]); for j in 0..<5 { i.l(-7 + Double(j) * 3.5, -35, -7 + Double(j) * 3.5, -29, 0x24140C, 0.4) }; i.roof(0, -39, 24, 8, 2, 2, [0x5E4A44, 0x2A1E1E], ridge: 0xA88A70); i.at(1, -34.6, 0.6) { troopTop(i, 0x3E4E6A, .dau, .spear) } } }
        let p = SVG.path("M-49 1 L-42 -13 L42 -13 L49 1 Z"); i.v(p, [0x8A5E40, 0x42281E]); i.clip(p) { i.age(CGRect(x: -48, y: -13, width: 96, height: 14), 60, 6, [0x24140C, 0xB88A5E, 0x4E5A2E], 0.3) }; for j in 0..<30 { let x = -41 + Double(j) * 2.83; i.v(poly([(x - 1, -11), (x - 1, -19), (x, -21.6), (x + 1, -19), (x + 1, -11)]), [0xA87A4A, 0x54341C]) }; i.l(-42, -15, 42, -15, 0x3E2414, 0.8)
        i.v(i.r(-9, -23, 18, 24), [0x7A4E2C, 0x3E2414]); i.f(i.r(-6.4, -17, 12.8, 18), 0x1E100A); for x in [-5.0, -1.8, 1.4, 4.6] { i.f(i.r(x - 1.2, -16, 2.6, 17), 0x5E3A20) }; i.l(-6, -9, 6, -9, 0x24140C, 0.9); i.roof(0, -22, 30, 7, 7, 2.6, [0x5E4A44, 0x2A1E1E], ridge: 0xA88A70)
    }
    static let thaiFrame = CGRect(x: -84, y: -50, width: 168, height: 52)
    static func thaiHoa(_ i: Ink) {
        let yl: [UInt32] = [0xFFD05A, 0xC47A1C]
        i.v(i.r(-80, -3.4, 160, 4.4), [0xC8BCA8, 0x847666]); i.v(i.r(-76, -6.6, 152, 3.4), [0xDED2BC, 0x9A8C78]); for x in [-36.0, 0, 36] { i.v("M\(x - 7) 1 L\(x - 5.6) -6.6 L\(x + 5.6) -6.6 L\(x + 7) 1 Z", [0xF0E6D2, 0xB0A28C]); for r in 0..<4 { i.l(x - 6.6, 0 - Double(r) * 1.7, x + 6.6, 0 - Double(r) * 1.7, 0x7A6C58, 0.35) } }
        i.f(i.r(-68, -18, 136, 11.6), 0x4A1512); let n = 18; for j in 0..<n - 1 { let x = -68 + (Double(j) + 0.26) * 136 / Double(n - 1); i.v(i.r(x, -15.4, 5.4, 9), j % 4 == 2 ? [0xFFE9A0, 0xF0A040] : [0xB8322A, 0x6E1814]); i.l(x + 2.7, -15.4, x + 2.7, -6.4, 0x3A0E0C, 0.35); i.f(i.r(x, -17.6, 5.4, 1.5), 0xE8B04A) }; for j in 0..<n { let x = -68 + Double(j) * 136 / Double(n - 1); i.v(i.r(x - 0.9, -18, 1.8, 11.6), [0xF05A44, 0x9A1E18]); i.f(i.r(x - 1.3, -7.2, 2.6, 1), 0xE0D2BC) }
        i.roof(0, -17.6, 162, 8.6, 62, 2.6, yl, ridge: 0xFFF2C0); i.f(i.r(-56, -29.6, 112, 4.2), 0x7A1814); for j in 0..<27 { i.f(i.r(-55 + Double(j) * 4.16, -29, 2.9, 2.9), [0xF2C94C, 0x3E8A6E, 0xE8603A][j % 3]) }; i.roof(0, -29.4, 128, 9.4, 46, 3.2, yl, ridge: 0xFFF2C0)
        i.f(i.r(-46, -40.6, 92, 2.4, 0.6), 0xF6D27A); for j in 0..<22 { i.f(i.r(-45 + Double(j) * 4.14, -40.2, 2.9, 1.5), [0x3E8A6E, 0xD8402F, 0x3A6EA8][j % 3]) }
        i.f(oval(0, -44, 2.4, 2.4), 0xFF6A3A); i.f(oval(0, -44, 1.3, 1.3), 0xFFF0B0); for d in [-1.0, 1] { i.at(0, 0, d, 1) { i.s("M36 -40.6 C31 -47 28 -41 23 -44 C18 -47.4 15 -41.4 10 -44 L5.6 -44.6", 0x2E7A5E, 1.7); i.s("M36 -40.8 C31 -47.2 28 -41.2 23 -44.2 C18 -47.6 15 -41.6 10 -44.2", 0xBCE8B8, 0.5); i.f("M5 -43.4 L4.6 -46 L8.4 -47.4 L10.4 -44.4 Z", 0x2E7A5E); i.s("M46 -40.6 C49 -44 47 -46.6 44.6 -46", 0xE8603A, 1.2); i.s("M64 -29.4 C67 -32 66 -35 63.6 -34.6", 0x2E7A5E, 1.2) } }
    }
    static let vuaFrame = CGRect(x: -20, y: -50, width: 40, height: 52)
    static func vua(_ i: Ink) {
        i.v(i.r(-17, -4, 34, 5), [0xE0483A, 0x8A1A16]); i.v(i.r(-13, -7.4, 26, 3.6), [0xF05A44, 0x9A1E18]); for y in [-4.0, -7.4] { i.l(-17 + (y < -5 ? 4 : 0), y, 17 - (y < -5 ? 4 : 0), y, 0xFFDC7A, 0.7) }; for x in [-15.0, 15] { i.l(x, -4, x, -44, 0xB3261E, 1.2); i.l(x - 0.3, -4, x - 0.3, -44, 0xFFB08A, 0.3) }
        i.v("M-19 -42 C-12 -49 12 -49 19 -42 L18 -38 L-18 -38 Z", [0xFFE07A, 0xD8901E]); for j in 0..<13 { let x = -17.4 + Double(j) * 2.9; i.f(poly([(x - 1.4, -38.4), (x + 1.4, -38.4), (x, -35.4)]), j % 2 == 0 ? 0xD8322A : 0x2E7A5E) }; i.f(oval(0, -47.4, 1.5, 1.6), 0xFF6A3A)
        i.v("M-10 -7 L-9 -26 C-8 -31 8 -31 9 -26 L10 -7 Z", [0xFFD96A, 0xB4741A]); i.f("M-6.6 -8 L-6 -25 C-5 -28 5 -28 6 -25 L6.6 -8 Z", 0xA81E1A); for d in [-1.0, 1] { i.s("M\(d * 9) -26 C\(d * 12) -29 \(d * 11) -32 \(d * 8.4) -31", 0xFFD96A, 1.3); i.s("M\(d * 6) -14 C\(d * 11) -15 \(d * 12) -13 \(d * 11.6) -8", 0xF2C24A, 1.6) }
        i.v("M-4 -21 C-7 -17 -8 -12 -9 -5.6 C-4 -4 4 -4 9 -5.6 C8 -12 7 -17 4 -21 Z", [0xFFD83A, 0xE09A1A]); for (j, q) in ["M-9 -5.6 C-4 -4 4 -4 9 -5.6 L8.6 -8 C4 -6.6 -4 -6.6 -8.6 -8 Z"].enumerated() where j == 0 { i.f(q, 0x2E6EA0); for m in 0..<7 { i.s(Path { $0.addArc(center: pt(-7.2 + Double(m) * 2.4, -5), radius: 1.2, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false) }, 0xFFF0C0, 0.35) } }
        for d in [-1.0, 1] { i.v("M\(d * 3.4) -20.6 C\(d * 7.6) -19 \(d * 8.6) -15 \(d * 8) -11.6 L\(d * 1) -11 L\(d * 1.6) -14.4 Z", [0xFFE04A, 0xE8A622]); i.l(d * 8, -11.8, d * 1, -11.2, 0xD8322A, 0.6) }; i.f(oval(0, -11.4, 1.6, 1), 0xE8B48C); i.s("M-2.6 -17 C-1 -19.4 1.6 -19 2 -17.2 C2.4 -15.2 -0.6 -15 -0.2 -16.8", 0xC2302A, 0.7)
        i.f(oval(0, -24, 2.4, 2.7), 0xE8B48C); for x in [-0.9, 0.9] { i.f(oval(x, -24, 0.3, 0.38), 0x231711) }; i.s("M-1 -22.6 Q0 -22 1 -22.6", 0x8A3A2A, 0.35); i.l(0, -21.6, 0, -20.4, 0x231711, 0.5); i.hat(.vua, 0, -24.8, 1.02)
    }
    static let quanFrame = CGRect(x: -16, y: -34, width: 34, height: 36)
    static func quan(_ i: Ink, _ c: UInt32, _ dk: UInt32, _ b: Double) {
        i.v("M-3 -14 C-4.6 -9 -5.4 -4 -5.6 0.4 L5 0.4 C4.8 -4 4 -9 3.4 -14 Z", [c, dk]); i.f(oval(4, 0.2, 2, 0.8), 0x1E1512); for (j, q) in [UInt32(0x3E8AC0), 0xF2C94C, 0xE0483A].enumerated() { i.l(-5.5 + 0.1 * Double(j), -0.6 - Double(j) * 0.9, 4.9 - 0.1 * Double(j), -0.6 - Double(j) * 0.9, q, 0.7) }
        i.at(0, -13.4, 1, rot: b * 1.15) { i.v("M-3.4 1 C-4 -4 -3 -8 0 -8.4 C3 -8 4 -4 3.4 1 Z", [c, c]); i.f("M-3.4 1 C-4 -4 -3 -8 -1 -8.3 L-1.8 1 Z", 0x000000, 0.16); i.v(i.r(-0.4, -6.6, 3.8, 4, 0.4), [0xFFE07A, 0xD8963A]); i.f(oval(1.5, -4.6, 1, 1), 0xD8402F); i.l(-3.4, 0.2, 3.4, 0.2, 0xF2C94C, 0.8)
            i.f(i.r(-0.6, -9.6, 1.6, 2), 0xE0AE84); i.f(oval(0.4, -11.6, 2.2, 2.5), 0xE0AE84); i.f(oval(1.6, -11.6, 0.28, 0.35), 0x231711); i.s("M1.4 -9.8 L1.8 -8", 0x4A4048, 0.5); i.hat(.canh, 0.3, -12.4, 0.95) }
        let s = sin(b * 1.15), k = cos(b * 1.15), sh = pt(5.6 * s, -13.4 - 5.6 * k), hd = pt(6.4 + 3 * s, -14 + 4 * b); i.f(ribbon([(sh, 1.7), (lerp(sh, hd, 0.55) + pt(0, 1.6), 2.1), (hd, 1.7)]), c); i.l(hd.x, hd.y + 1.4, hd.x + 0.6, hd.y - 8, 0xFFF6E0, 1.1); i.f(oval(hd.x + 0.2, hd.y, 0.9, 0.9), 0xE0AE84)
    }
    static let dinhFrame = CGRect(x: -10, y: -18, width: 20, height: 20)
    static func dinh(_ i: Ink) { for x in [-5.0, 0, 5] { i.v(ribbon([(pt(x * 0.8, -6), 1.3), (pt(x, -3), 1), (pt(x * 1.06, 0.4), 1.2)]), [0x8A7A4A, 0x4A4028]) }; for d in [-1.0, 1] { i.s("M\(d * 5) -13 L\(d * 5.6) -17 L\(d * 3) -17 L\(d * 3) -13.4", 0x7A6A3E, 1.1) }; i.v("M-7.4 -13 C-9 -8 -5 -4.4 0 -4.4 C5 -4.4 9 -8 7.4 -13 Z", [0xB89E5E, 0x6E5E36, 0x443A22]); i.v(i.r(-7.8, -14, 15.6, 1.7, 0.6), [0xD8C080, 0x7A6A3E]); for j in 0..<5 { i.f(oval(-4.8 + Double(j) * 2.4, -9.2, 0.8, 0.8), 0xE8D08A, 0.8) }; i.age(CGRect(x: -6, y: -12, width: 12, height: 7), 12, 3, [0x5E9A82], 0.4) }
}
