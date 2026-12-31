import SwiftUI

extension Mural {
    static func litchi(_ i: Ink, _ x: Double, _ y: Double, _ r: Double) {
        i.f(oval(x, y, r, r * 1.05), 0x93161F)
        i.f(oval(x - 0.1 * r, y - 0.12 * r, r * 0.86, r * 0.88), 0xC9282F)
        i.f(oval(x - 0.2 * r, y - 0.24 * r, r * 0.58, r * 0.58), 0xE5524A)
        if r > 2.2 {
            for j in 0..<9 { let a = Double(j) * 2.4, d = r * (0.32 + 0.055 * Double(j)); i.f(oval(x + cos(a) * d, y + sin(a) * d, r * 0.1, r * 0.1), 0x7A0F18, 0.5) }
        }
        i.f(oval(x - 0.34 * r, y - 0.44 * r, r * 0.2, r * 0.14), 0xFFE2D8, 0.95)
    }
    static func leaf(_ i: Ink, _ x: Double, _ y: Double, _ long: Double, _ angle: Double, _ tone: Int) {
        let wide = long * 0.24, tones: [[UInt32]] = [[0x6DB552, 0x2F7437], [0x4C9A45, 0x1F5A2D], [0x8CC860, 0x3F8A3E]]
        i.at(x, y, rot: angle) {
            i.v("M0 0 C\(long * 0.28) \(-wide) \(long * 0.72) \(-wide * 0.9) \(long) 0 C\(long * 0.72) \(wide * 0.9) \(long * 0.28) \(wide) 0 0 Z", tones[tone % 3])
            i.l(0, 0, long * 0.9, 0, 0xC4E59C, 0.4, 0.7)
        }
    }
    static func bunch(_ i: Ink, _ x: Double, _ y: Double, _ r: Double, _ s: Int) {
        for (j, a) in [2.6, 0.5, 2.1, 1.0].enumerated() { leaf(i, x, y, r * 4.4, a, j + s) }
        let spots: [(Double, Double)] = [(-1.7, 1.5), (0.1, 1.2), (1.8, 1.6), (-2.5, 3.1), (-0.8, 2.9), (1.0, 3.0), (2.6, 3.2), (-1.6, 4.6), (0.2, 4.7), (1.9, 4.6), (-0.5, 6.2), (1.0, 6.1)]
        for (j, p) in spots.enumerated() {
            i.l(x, y, x + p.0 * r * 0.8, y + p.1 * r * 0.8, 0x6B4A2C, 0.5)
            let jitter = 0.3 * (hash(j, s) - 0.5)
            litchi(i, x + (p.0 + jitter) * r, y + p.1 * r * 0.92, r)
        }
    }
    static func litchiBranch(_ i: Ink) {
        let bark: [UInt32] = [0x8A6547, 0x4B3220]
        i.v(ribbon([(pt(9, 2), 6), (pt(18, -19), 4.8), (pt(40, -36), 3.6), (pt(72, -43), 2.6), (pt(104, -39), 1.7), (pt(128, -29), 0.9)]), bark)
        i.v(ribbon([(pt(40, -36), 2.4), (pt(52, -48), 1.6), (pt(66, -55), 0.8)]), bark)
        i.v(ribbon([(pt(18, -19), 2.6), (pt(12, -34), 1.8), (pt(14, -48), 0.9)]), bark)
        let leaves: [(Double, Double, Double)] = [
            (14, -46, -1.9), (14, -48, -0.9), (12, -36, -2.8), (14, -38, -0.4), (30, -30, -2.2), (34, -33, -1.4), (52, -48, -2.3), (60, -52, -0.7),
            (66, -55, 0.1), (58, -51, 0.6), (72, -43, -1.2), (82, -43, -0.7), (90, -42, -1.6), (100, -40, -0.6), (108, -38, -1.0), (116, -35, -0.2),
            (128, -29, 0.3), (126, -30, 1.0), (122, -32, -0.7), (46, -38, 0.4), (78, -43, 0.9), (104, -39, 1.7)]
        for (j, q) in leaves.enumerated() { leaf(i, q.0, q.1, 13 + 4 * hash(j, 3), q.2, j) }
        let bunches: [(Double, Double, Double)] = [(28, -29, 3), (54, -40, 3.7), (84, -42, 3.9), (112, -36, 3.2)]
        for (j, q) in bunches.enumerated() { bunch(i, q.0, q.1, q.2, j * 7) }
    }
    static func lychee(_ i: Ink, _ x: Double, _ y: Double, _ r: Double, _ s: Int) {
        i.at(x, y) {
            i.v(ribbon([(pt(0, 1), r * 0.18), (pt(0.4, -r * 0.6), r * 0.1)]), [0x7A5A3E, 0x47321F])
            i.f(oval(0, 0.6, r * 0.95, r * 0.13), 0x0F3018, 0.35)
            for (n, c) in [UInt32(0x1F5229), 0x2F7336, 0x4E9A43].enumerated() {
                let e = Double(n) * 0.13, q = r * (0.33 - e * 0.5)
                for j in 0..<13 {
                    let a = Double(j) / 12 * .pi, cx = cos(a) * r * (0.72 - e) - e * r * 0.3, cy = -r * 0.42 - sin(a) * r * (0.55 - e * 0.4) - e * r * 0.55
                    i.f(oval(cx, cy, q, q * 0.86), c)
                }
                i.f(oval(-e * r * 0.3, -r * (0.62 + e * 0.6), r * (0.68 - e), r * (0.46 - e * 0.7)), c)
            }
            let n = r > 11 ? 9 : 6, z = r > 11 ? 1.5 : 1.0, cluster: [(Double, Double)] = [(-0.9, 0), (0.9, 0.1), (0, 1.2), (-1.7, 1.3), (1.7, 1.4), (0, 2.6)]
            for j in 0..<n {
                let a = (Double(j) + 0.6 * hash(j, s)) / Double(n) * 2 * .pi, d = j % 3 == 0 ? 0.28 : 0.74
                let cx = cos(a) * d * r * 0.86, cy = -r * 0.6 + sin(a) * d * r * 0.44
                for p in cluster { litchi(i, cx + p.0 * z, cy + p.1 * z, z * 0.95) }
            }
        }
    }
    static func noodleRack(_ i: Ink, _ z: Double) {
        i.at(0, 0, z) {
            for x in [-10.0, 9.0] { i.l(x, -4, x + 1, 1, 0x8A6232, 1); i.l(x + 4, -15, x + 6, 1, 0x6E4C26, 0.9) }
            let sheet = SVG.path("M-13 -3.6 L-8 -16 L16 -16 L11 -3.6 Z")
            i.v(sheet, [0xFFFDF2, 0xEADBB2])
            i.clip(sheet) {
                for j in 0..<26 { let x = -14 + Double(j) * 1.2; i.l(x, -3, x + 5, -16.6, j % 2 == 0 ? 0xFFFFFF : 0xD8C38E, 0.5, 0.9) }
                for x in [-6.4, 0.2, 6.8] { i.l(x, -3, x + 5, -16.6, 0xB98B4A, 0.8) }
            }
            i.s(sheet, 0xA87A3C, 1)
        }
    }
    static func welcomeGate(_ i: Ink) {
        for d in [-1.0, 1] {
            i.v(i.r(d * 25 - 3, -30, 6, 31, 0.6), [0xF4E6C4, 0xC4A671])
            i.v(i.r(d * 25 - 4.2, -3, 8.4, 4, 0.6), [0xD8CDB4, 0x93866C])
            i.f(i.r(d * 25 - 1.6, -20, 3.2, 14, 0.4), 0xB3382C)
        }
        i.v(i.r(-29, -34, 58, 11, 1), [0xD23B2E, 0x99211C]); i.s(i.r(-28, -33, 56, 9, 0.8), 0xF6CF72, 0.6)
        i.text("BẮC GIANG", 0, -28.6, 7.6, 0xFFE9A6, .heavy)
        roof(i, -34.4, 34, 6.4, [0xB05A3C, 0x6E2F22], 0xF0C987)
        litchi(i, -2.4, -43, 2.6); litchi(i, 2.4, -43, 2.6); litchi(i, 0, -46.6, 2.6); leaf(i, 0.4, -48, 6, -0.6, 0)
    }
    static let cableStart = pt(-104, -20), cableEnd = pt(-10, -51)
    static func tayYenTu(_ i: Ink) {
        let massif = SVG.path("M-150 1 C-118 -8 -96 -20 -74 -26 C-62 -30 -56 -28 -46 -36 C-34 -46 -22 -45 -12 -50 C-4 -53 6 -53 12 -50 C22 -44 30 -45 42 -36 C60 -26 72 -27 90 -18 C112 -10 128 -5 150 1 Z")
        i.v(massif, [0x4F8A9C, 0x7DB5AE, 0xA9D0B4])
        i.clip(massif) {
            i.f("M12 -54 L20 -36 L10 -22 L28 -8 L22 2 L160 2 L90 -20 L42 -38 Z", 0x2F6678, 0.35)
            i.f("M-46 -38 L-40 -24 L-54 -12 L-44 2 L-14 2 L-24 -18 L-14 -34 Z", 0x2F6678, 0.22)
            for j in 0..<70 { let x = -130 + 260 * hash(j, 71), y = -2 - 44 * hash(j, 72); i.f("M\(x - 1.5) \(y + 2) L\(x) \(y - 2.6) L\(x + 1.5) \(y + 2) Z", 0x2B6A58, 0.5) }
        }
        i.at(1, -51.6, 0.62) {
            i.v(i.r(-9, -2, 18, 3, 0.4), [0xD9C9A2, 0x9C8558]); i.v(i.r(-6, -9, 12, 7.4), [0xE8B25A, 0x9A6424]); i.f(i.r(-1.6, -7, 3.2, 5.4), 0x5A3412)
            roof(i, -8.4, 11, 5, [0xD9963E, 0x8A5420], 0xFFE2A0); i.f(oval(0, -14.6, 1.3, 1.5), 0xFFE2A0)
        }
        i.s("M\(cableStart.x) \(cableStart.y) Q-52 -30 \(cableEnd.x) \(cableEnd.y)", 0x33464E, 0.6)
        i.at(cableStart.x, cableStart.y + 4) {
            i.v(i.r(-7, -6, 14, 9, 0.6), [0xF2E3C2, 0xBFA477]); roof(i, -6, 11, 4, [0xB05A3C, 0x6E2F22], 0xF0C987)
            i.v(i.r(-5, 3, 2, 14), [0x8FA0A0, 0x5E7272]); i.v(i.r(3, 3, 2, 14), [0x8FA0A0, 0x5E7272])
        }
    }
    static func cablePoint(_ u: Double) -> CGPoint {
        let v = 1 - u, a = v * v, b = 2 * u * v, c = u * u
        return pt(a * cableStart.x - b * 52 + c * cableEnd.x, a * cableStart.y - b * 30 + c * cableEnd.y)
    }
    static let gondolaFrame = CGRect(x: -6, y: -2, width: 12, height: 13)
    static func gondola(_ i: Ink, _ color: UInt32) {
        i.l(0, 0, 0, 3.4, 0x33464E, 0.7); i.f(oval(0, 0, 0.9, 0.6), 0x33464E)
        i.v(i.r(-4, 3, 8, 6.6, 1.8), [color, color]); i.v(i.r(-3.2, 4, 6.4, 2.8, 0.8), [0xEAF8FC, 0xA8D4E2]); i.l(0, 4, 0, 6.8, color, 0.6)
    }
    static let quanhoFrame = CGRect(x: -28, y: -26, width: 56, height: 30)
    private static func singer(_ i: Ink, _ x: Double, _ robe: [UInt32], _ sash: UInt32) {
        i.at(x, -3) {
            i.v("M-1.7 -9.6 C-2.6 -5 -3.6 -2 -4 1 L4 1 C3.6 -2 2.6 -5 1.7 -9.6 Z", robe); i.f(i.r(-1.9, -7, 3.8, 1.1), sash); i.l(0.7, -6, 1.8, 0.6, sash, 0.9)
            i.f(oval(0, -11.8, 1.7, 2), 0xF0C8A0); i.f("M-1.8 -12.2 Q0 -15 1.8 -12.2 L1.7 -13.2 Q0 -15.4 -1.7 -13.2 Z", 0x1E1A1C)
            i.f(oval(0, -14.2, 5.6, 1.5), 0xE9D3A0); i.f(oval(0, -14.6, 5.4, 1.2), 0xFFF3D2); i.f(oval(0, -15, 1.9, 0.6), 0xD9BC7E)
            for d in [-1.0, 1] { i.l(d * 4.6, -14, d * 4.2, -8.6, 0xD8404A, 0.5) }
        }
    }
    static func quanho(_ i: Ink) {
        i.at(13, -3) {
            i.v("M-1.9 -9.6 L-3.2 1 L3.2 1 L1.9 -9.6 Z", [0x3A3358, 0x1F1B34]); i.f(oval(0, -11.6, 1.7, 1.9), 0xE8BC92); i.f("M-1.9 -12 Q0 -15.4 1.9 -12 Z", 0x17141A)
            i.l(2.4, -7, 2.4, -20, 0x5A3A20, 0.7); i.f("M-5 -17 Q2.4 -26 9.8 -17 Q6.4 -18.4 2.4 -17.2 Q-1.6 -18.4 -5 -17 Z", 0x2A2430); i.s("M-5 -17 Q2.4 -26 9.8 -17", 0x5E5468, 0.5)
        }
        singer(i, -9, [0xE05A8C, 0xA82F60], 0x5FC06A); singer(i, 1.4, [0xF0A83C, 0xB06A1C], 0xD8404A)
        i.v("M-26 -7 C-18 -1.4 18 -1.4 26 -7 L21.6 0.6 C13 3.4 -13 3.4 -21.6 0.6 Z", [0x9C6234, 0x55301A]); i.s("M-26 -7 C-18 -1.4 18 -1.4 26 -7", 0xE0B070, 0.7)
        i.f(oval(0, 2.6, 22, 0.8), 0xFFFFFF, 0.3)
    }
    static func hen(_ i: Ink, _ s: Int) {
        let isLeft = s % 2 == 0, isPecking = s % 3 == 0
        i.at(0, 0, isLeft ? -1.1 : 1.1, 1.1) {
            for x in [-0.6, 0.8] { i.l(x, -1.6, x, 0.6, 0xE0A030, 0.5) }
            i.f("M-2 -3.4 C-4.6 -4 -5.6 -7 -4.6 -8.4 C-4 -6 -2.4 -5.6 -0.6 -5 Z", 0x24382E); i.v(oval(0, -3.4, 3, 2.1), [0xC8662C, 0x8A3A1A])
            let hx = isPecking ? 3.4 : 2.6, hy = isPecking ? -1.6 : -6.6
            i.v(ribbon([(pt(1.6, -4), 2.2), (pt(hx, hy), 1.4)]), [0xE08A3A, 0xB05422]); i.f(oval(hx, hy, 1.1, 1), 0xD8742E)
            i.f(oval(hx, hy - 1.1, 0.8, 0.5), 0xD8303A); i.f(poly([(hx + 0.8, hy - 0.3), (hx + 2, hy + 0.2), (hx + 0.8, hy + 0.4)]), 0xF2B33A)
        }
    }
    static func river(_ i: Ink, _ a: Double, _ b: Double) {
        i.v("M\(a) 1 C\(a + 26) -5 \(a + 44) -8 \(a + 74) -8 L\(b - 74) -8 C\(b - 44) -8 \(b - 26) -5 \(b) 1 Z", [0xD9F1E6, 0x7CC4BC, 0x4B9C9C])
        for j in 0..<Int((b - a) / 9) { let x = a + 30 + (b - a - 78) * hash(j, 81), y = -6.6 + 6 * hash(j, 82); i.f(i.r(x, y, 6 + 14 * hash(j, 83), 0.6, 0.3), 0xFFFFFF, 0.5) }
    }
    static let peak = 0.655
    static func bacgiangSky(_ i: Ink, _ L: Double) {
        i.v(range(L, 40, 0.8), [0x9CC6C6, 0xC2DCCB])
        i.at(L * peak, 1) { tayYenTu(i) }
        i.v(range(L, 21, 1.7), [0x5C9F6A, 0x8CBF72])
        river(i, L * peak - 118, L * peak + 104)
        let taken: [(Double, Double)] = [(0.07, 66), (0.2, 62), (0.325, 58), (0.45, 38), (peak, 128), (0.815, 48), (0.93, 66)], n = Int(L / 26)
        for j in 0..<n {
            let x = L * (Double(j) + 0.5) / Double(n), r = 10 + 6 * hash(j, 3)
            if !taken.contains(where: { abs(x - $0.0 * L) < $0.1 + r * 0.4 }) { lychee(i, x, 0.6 - 2 * hash(j, 6), r, j) }
        }
        let trees: [(Double, Double, Int)] = [(0.262, 19, 42), (0.388, 20, 43), (0.506, 18, 44), (0.768, 19, 46), (0.868, 18, 47)]
        for (u, r, s) in trees { lychee(i, u * L, 1, r, s) }
        i.at(L * 0.2, -5) { for d in [-30.0, -6, 18] { i.at(d, 0) { noodleRack(i, 0.8) } } }
        i.at(L * 0.2, 0.6) { for d in [-42.0, -14, 14] { i.at(d, 0) { noodleRack(i, 1.05) } } }
        i.at(L * 0.325, 1, 0.98) { pagoda(i) }
        i.at(L * 0.45, 1) { welcomeGate(i) }
        i.at(L * 0.815, 1, 0.92) { Art.farm(i) }
        for (j, d) in [-62.0, -52, -44, 38, 48].enumerated() { i.at(L * 0.815 + d, 0.4) { hen(i, j) } }
        litchiBranch(i); i.at(L, 0, -1, 1) { litchiBranch(i) }
    }
    static func bacgiangStill(_ i: Ink) {
        for (n, u) in [0.2, 0.5, 0.8].enumerated() { let p = cablePoint(u); i.at(p.x, p.y + 1, 0.8) { gondola(i, [0xE5483A, 0xF5B83D, 0x3E7FD0][n]) } }
        i.at(-14, -2.4, 0.86) { quanho(i) }
    }
}
