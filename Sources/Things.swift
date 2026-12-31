import AppKit
import SwiftUI


extension Art {
    static let junkFrame = CGRect(x: -26, y: -46, width: 52, height: 54)
    static func junk(_ i: Ink, lantern: Bool) {
        func sail(_ mx: Double, _ top: Double, _ foot: Double, _ back: Double, _ front: Double, _ a: UInt32, _ b: UInt32) {
            let n = 6; var L: [P] = [], R: [P] = []
            for j in 0...n { let u = Double(j) / Double(n), y = top + (foot - top) * u; L.append(pt(mx - back * (0.34 + 0.66 * sin(min(1, u * 1.15) * .pi / 2)), y + 2.4 * (1 - u))); R.append(pt(mx + front * (0.2 + 0.8 * sin(min(1, u * 1.1) * .pi / 2)), y - 1.6 * u)) }
            var p = Path(); p.move(to: L[0]); p.addLine(to: R[0]); for j in 1...n { p.addQuadCurve(to: R[j], control: lerp(R[j - 1], R[j], 0.5) + pt(1.5, 0.2)) }; p.addLine(to: L[n]); for j in stride(from: n - 1, through: 0, by: -1) { p.addQuadCurve(to: L[j], control: lerp(L[j + 1], L[j], 0.5) + pt(-1.4, 0.4)) }; p.closeSubpath()
            i.v(p, [a, b], across: true)
            i.clip(p) { for j in 0..<n { let q = Path { $0.move(to: L[j]); $0.addLine(to: R[j]); $0.addLine(to: R[j + 1]); $0.addLine(to: L[j + 1]); $0.closeSubpath() }; i.v(q, [0xFFD9A0, 0x3A0F0A], [0.22, 0.24]) }; for j in 0..<4 { let x = mx - back + (back + front) * (Double(j) + 0.7) / 4.4; i.l(x, top - 2, x - 1, foot + 2, 0x5A1D12, 0.25, 0.5) }; i.f(i.r(mx - back * 0.62, foot - 13, 4, 3.4), 0xE08A5A, 0.8); i.s(i.r(mx - back * 0.62, foot - 13, 4, 3.4), 0x6E2A18, 0.25) }
            for j in 0...n { i.l(L[j].x - 0.6, L[j].y, R[j].x + 0.6, R[j].y, 0x4A2114, 0.6) }
        }
        i.v(i.r(-3.6, -45, 1.3, 42), [0x8A5A38, 0x4A2C1A]); i.v(i.r(12.4, -33, 1.1, 30), [0x8A5A38, 0x4A2C1A]); i.v(i.r(-17.4, -27, 0.9, 24), [0x8A5A38, 0x4A2C1A])
        i.l(-3, -44, 21, -5, 0x3E2A1E, 0.3, 0.8); i.l(-3, -44, -22, -8, 0x3E2A1E, 0.3, 0.8)
        i.v("M-3 -45.4 C0 -46.6 2 -44.4 5 -45.4 L5 -42.4 C2 -41.4 0 -43.6 -3 -42.4 Z", [0xE0352B, 0xB7211C]); i.f(oval(1, -43.9, 0.75, 0.75), 0xFFD84A)
        sail(-17, -25, -9, 5, 4.4, 0xB4532F, 0x8A3820); sail(-3, -41, -8, 11, 9, 0xD07040, 0x9C4326); sail(13, -30, -8, 5.4, 6.4, 0xC0603A, 0x8F3C22)
        let hull = SVG.path("M-24 -9.6 L-21.4 -9.8 L-20.6 -5.4 C-10 -2.4 8 -2.6 17 -5 L24.6 -8.6 C24 -3 20.4 2.4 15 4.6 L-15 4.6 C-20 3 -23.4 -3 -24 -9.6 Z"); i.v(hull, [0x8A5532, 0x5A3420, 0x35201A])
        i.clip(hull) { for j in 0..<5 { let y = -4.4 + Double(j) * 1.8; i.s("M-25 \(y - 2) C-10 \(y + 1.6) 8 \(y + 1.4) 26 \(y - 2.4)", 0x24140D, 0.35, 0.75) }; i.s("M-25 -5 C-10 -1 8 -1.2 26 -6.4", 0xD9A466, 0.9); for j in 0..<16 { i.f(oval(-20 + Double(j) * 2.7, -0.4 + 0.8 * abs(Double(j) - 8) * -0.12, 0.22, 0.22), 0xC79A66, 0.7) } }
        i.f(oval(19.4, -4, 1.7, 1.2), 0xF7EFE0); i.f(oval(19.8, -4, 0.75, 0.75), 0x1A1210); i.s(oval(19.4, -4, 1.7, 1.2), 0xB3261E, 0.35)
        i.v("M-15 -4 L-15 -8 C-13 -11 -7 -11 -5.6 -8 L-5.6 -4 Z", [0xC9A063, 0x7D592F]); for j in 0..<5 { i.l(-14 + Double(j) * 1.9, -9.6, -14 + Double(j) * 1.9, -4, 0x5E4122, 0.3) }; i.f("M-9.6 -4 L-9.6 -7.6 C-9 -8.6 -7.4 -8.6 -6.8 -7.6 L-6.8 -4 Z", 0x2A1810)
        i.at(-19, -6, 0.42) { person(i, 0x4E3A6E, 0x1E1B22, hat: true) }; i.l(-18.2, -10, -25, 4, 0x6B4A2E, 0.6); i.at(5.6, -3.4, 0.4) { person(i, 0xE9E2D2, 0x2A2630, hat: true) }
        for (x, y) in [(2.0, -4.0), (9.4, -4.2)] { i.v(i.r(x - 1.3, y - 2, 2.6, 2.6, 0.6), [0xB0703E, 0x6B3D1E]) }
        if lantern { for (x, y) in [(-22.0, -13.0), (21, -11.4)] { i.glow(x, y, 7, 0xFFB44A, 0.8); i.f(oval(x, y, 1.3, 1.6), 0xFFE3A1); i.s(oval(x, y, 1.3, 1.6), 0xC2402C, 0.5) } }
    }
    static let sampanFrame = CGRect(x: -20, y: -20, width: 42, height: 24)
    static func sampan(_ i: Ink, lantern: Bool) {
        i.at(-9.4, -2.6, 0.6) { person(i, 0x3E6E7C, 0x232029, hat: true) }; i.l(-6.6, -11, -14, 3, 0xA87B4C, 0.6)
        i.v("M-3 -2.6 L-2 -7 C1 -9.6 7 -9.6 9.6 -7 L10.6 -2.6 Z", [0xC49A5C, 0x7D5A30]); for j in 0..<7 { i.s("M\(-2 + Double(j) * 1.9) -2.8 L\(-1.4 + Double(j) * 1.75) -8", 0x5A3E1E, 0.3, 0.8) }
        let h = SVG.path("M-19 -5.4 C-10 -1.8 10 -1.8 20 -5.8 C18 -0.6 13 2 7 2 L-7 2 C-13 2 -17.6 -0.4 -19 -5.4 Z"); i.v(h, [0x7A5234, 0x33211A]); i.s("M-19 -5.4 C-10 -1.8 10 -1.8 20 -5.8", 0xC99B63, 0.6); i.clip(h) { i.s("M-18 -2.6 C-8 0.6 8 0.6 18 -2.8", 0x1E120D, 0.35) }
        if lantern { i.glow(14, -7, 6, 0xFFB44A, 0.85); i.f(oval(14, -6.6, 0.9, 1.1), 0xFFE9B5) }
    }
    static let karstFrame = CGRect(x: -120, y: -54, width: 240, height: 58)
    static func karst(_ i: Ink, _ s: Int, far: [UInt32], near: [UInt32], leaf: [UInt32], lit: Bool) {
        func rock(_ x: Double, _ W: Double, _ H: Double, _ q: Int, _ cs: [UInt32], _ detail: Bool) {
            var l: [P] = [pt(x - W, 3)], r: [P] = []; for j in 1...6 { let u = Double(j) / 7, w = W * pow(1 - pow(u, 2.6), 0.6); l.append(pt(x - w * (0.92 + 0.16 * hash(j, q)), -H * u)); r.append(pt(x + w * (0.9 + 0.18 * hash(j, q + 1)), -H * u)) }
            let p = smooth(l + [pt(x + W * 0.1 * (hash(0, q) - 0.5), -H)] + r.reversed() + [pt(x + W, 3)]); i.v(p, cs)
            guard detail else { return }
            i.clip(p) {
                i.v(i.r(x + W * 0.1, -H, W * 1.2, H + 4), [0x000000, 0x000000], [0.2, 0.05])
                for j in 0..<Int(W * 1.6) { let a = x - W + 2 * W * hash(j, q + 2), y = -H * (0.15 + 0.8 * hash(j, q + 3)), L = 3 + 7 * hash(j, q + 4); i.s(Path { $0.move(to: pt(a, y)); $0.addQuadCurve(to: pt(a + 1.4 * (hash(j, q + 5) - 0.5), y + L), control: pt(a + 1, y + L * 0.5)) }, j % 3 == 0 ? 0xFFFFFF : 0x14222A, 0.45, j % 3 == 0 ? 0.3 : 0.28) }
                for j in 0..<Int(W * 3) { let a = x - W + 2 * W * hash(j, q + 6), y = -H * pow(hash(j, q + 7), 0.6) * 0.98; i.f(oval(a, y, 1.7, 1.2), leaf[j % 3], 0.9) }
                i.f(i.r(x - W, -1.4, W * 2, 5), 0x0E1A20, 0.35) }
        }
        rock(-62, 26, 30, s, far, false); rock(-30, 20, 40, s + 11, far, false); rock(48, 24, 36, s + 22, far, false); rock(84, 22, 22, s + 33, far, false)
        rock(-44, 21, 27, s + 44, near, true); rock(-12, 17, 48, s + 55, near, true); rock(14, 14, 33, s + 66, near, true); rock(62, 19, 28, s + 77, near, true)
        for (x, c) in [(30.0, UInt32(0x9C5A3A)), (40, 0x4E7E8E), (-88, 0x9C5A3A), (-79, 0x7A6A4A)] { i.f(i.r(x - 4, -5, 8, 5), 0xC9B08A); i.f("M\(x - 5.4) -4.6 L\(x) -9 L\(x + 5.4) -4.6 Z", c); i.f(i.r(x - 1.2, -3.8, 2.4, 2.4), lit ? 0xFFD98A : 0x3B2A1E); if lit { i.glow(x, -2.6, 6, 0xFFC25A, 0.5) }; i.f(i.r(x - 5, -0.4, 10, 0.9), 0x5A4330); for d in [-3.4, 3.4] { i.l(x + d, 0, x + d, 3, 0x5A4330, 0.6) } }
    }
    static let shopFrame = CGRect(x: -2, y: -60, width: 34, height: 62)
    static func shop(_ i: Ink, _ n: Int) {
        let H = [46.0, 38, 54, 42, 50, 36][n], wall: UInt32 = [0x5B6C8C, 0x7A5A6E, 0x4B6470, 0x7C6A54, 0x565A86, 0x5E7468][n], neon: UInt32 = [0xFF5FA2, 0x4FE3F0, 0xFFC24B, 0x9D8CFF, 0x6BF0A8, 0xFF7A59][n], W = 28.0
        i.v(i.r(0, -H, W, H + 1), [wall, 0x232A3C]); i.f(i.r(W - 3, -H, 3, H), 0x0C101C, 0.35)
        i.f(i.r(-0.6, -H - 1, W + 1.2, 1.8), 0x8893A8); if n % 2 == 0 { i.v(i.r(5, -H - 6.4, 8, 4, 1.6), [0xD5DCE6, 0x7D8799]); for x in [6.0, 11.6] { i.l(x, -H - 2.4, x, -H - 1, 0x3B4458, 0.6) } } else { i.v(i.r(12, -H - 6, 12, 5), [0x3C465E, 0x2A3246]); i.f(i.r(14, -H - 4.8, 3, 3.8), 0xFFDf9A); i.f(i.r(11, -H - 7, 14, 1.2), 0x8A4A3C) }
        i.l(22, -H - 1, 22, -H - 9, 0x9AA4B6, 0.4); for j in 0..<3 { i.l(20 + Double(j) * 0.4, -H - 8.6 + Double(j) * 1.5, 24 - Double(j) * 0.4, -H - 8.6 + Double(j) * 1.5, 0x9AA4B6, 0.35) }
        var y = -H + 4, f = 0; while y < -20 {
            for j in 0..<2 { let x = 3 + Double(j) * 12.4, on = hash(f * 2 + j, n) < 0.62; i.v(i.r(x, y, 9.4, 7.6, 0.4), on ? [0xFFE9A8, 0xF2A94C] : [0x2B3854, 0x18203A]); if on { i.glow(x + 4.7, y + 4, 8, 0xFFC66A, 0.25); if hash(f, n + j) < 0.6 { i.f(i.r(x, y, 2.4, 7.6), 0xC9574C, 0.85) } else { i.f(oval(x + 6, y + 4, 1.1, 1.3), 0x3A2230); i.f(i.r(x + 4.6, y + 5.2, 3, 2.4, 0.8), 0x3A2230) } }; i.l(x + 4.7, y, x + 4.7, y + 7.6, 0x131A2B, 0.6); i.s(i.r(x, y, 9.4, 7.6, 0.4), 0x9AA6BC, 0.5) }
            i.f(i.r(1, y + 8, W - 2, 0.9), 0xA8B2C6); for q in 0..<14 { i.l(1.6 + Double(q) * 1.9, y + 5, 1.6 + Double(q) * 1.9, y + 8, 0xC9D2E2, 0.3, 0.8) }; i.l(1, y + 5, W - 1, y + 5, 0xC9D2E2, 0.45)
            if (f + n) % 2 == 0 { i.v(i.r(21, y + 9.4, 5, 3, 0.4), [0xD8DEE8, 0x8A94A6]); i.s(oval(23.4, y + 10.9, 1, 1), 0x4A5468, 0.35) } else { for q in 0..<4 { bush(i, 3 + Double(q) * 2.4, y + 8, 1.5, q + f, [0x23573A, 0x34794A, 0x5BA765]) } }
            y += 13.4; f += 1 }
        i.f(i.r(1.6, -10.6, W - 3.2, 11), 0x141A2A); i.v(i.r(2.4, -9.8, W - 4.8, 9.6), [0xFFE2A0, 0xD98A3E]); i.glow(W / 2, -4, 18, 0xFFC25A, 0.45)
        switch n % 3 { case 0: for q in 0..<3 { i.f(i.r(4 + Double(q) * 7, -3.6, 5, 0.7), 0xB7352C); i.l(5 + Double(q) * 7, -3, 5 + Double(q) * 7, 0, 0x7A1E1A, 0.5); i.l(8 + Double(q) * 7, -3, 8 + Double(q) * 7, 0, 0x7A1E1A, 0.5) }; i.at(11, 0, 0.42) { person(i, 0x3E7FB0, 0x26222B) }
        case 1: for r in 0..<3 { for q in 0..<9 { i.f(i.r(3.6 + Double(q) * 2.4, -8.6 + Double(r) * 2.7, 1.8, 2, 0.3), [0xD8474A, 0x2F8F83, 0xF2C230, 0x7E5BB8, 0xFFFFFF][(q * 3 + r * 2) % 5]) } }
        default: i.at(8, 0, 0.42) { person(i, 0xF7F3EE, 0x26222B, dress: true) }; i.at(19, 0, 0.42) { person(i, 0xC9574C, 0x2C3146) } }
        let aw = SVG.path("M0 -12.6 L28 -12.6 L30.6 -9 L-2 -9 Z"); i.f(aw, 0xE8ECF2); i.clip(aw) { for q in 0..<7 { i.f("M\(Double(q) * 4) -12.6 L\(Double(q) * 4 + 2) -12.6 L\(Double(q) * 4.66 + 0.4) -9 L\(Double(q) * 4.66 - 2) -9 Z", neon, 0.95) } }
        let t = ["PHỞ", "CÀ PHÊ", "HỦ TIẾU", "TIỆM VẢI", "BÁNH MÌ", "NHÀ SÁCH"][n], bw = t.count > 5 ? 25.0 : 20
        i.f(i.r(W / 2 - bw / 2, -17.6, bw, 5.4, 1.2), 0x10131F); i.glow(W / 2, -15, 15, neon, 0.55); i.s(i.r(W / 2 - bw / 2, -17.6, bw, 5.4, 1.2), neon, 0.7); i.text(t, W / 2, -14.95, 4.4, neon == 0x9D8CFF ? 0xE2DBFF : 0xFFFFFF)
        i.f(i.r(27, -34, 4, 13, 0.8), 0x10131F); i.s(i.r(27, -34, 4, 13, 0.8), neon, 0.6); i.glow(29, -27.5, 9, neon, 0.5); for q in 0..<4 { i.f(oval(29, -32 + Double(q) * 3, 0.9, 0.9), neon) }
    }
    static func pole(_ i: Ink) {
        i.v(i.r(-1, -52, 2, 53), [0x8A8F98, 0x4A4F5A]); for y in [-48.0, -43] { i.f(i.r(-7, y, 14, 1.2), 0x5A5F6A); for x in [-6.0, -3, 3, 6] { i.f(i.r(x - 0.5, y - 1.8, 1, 1.8), 0xD5DAE2) } }; i.s(oval(2.6, -38, 3, 2.4), 0x14161C, 0.8); i.s(oval(2.2, -37.4, 2.2, 2.9), 0x14161C, 0.7); i.f(i.r(-4, -34, 4, 5, 0.4), 0x9AA0AC)
        i.s("M0 -50 C6 -53 10 -51 12 -47", 0x8A8F98, 0.9); i.f("M10 -47.6 L14.4 -47.6 L13.4 -46 L11 -46 Z", 0xD5DAE2) }
    static let bikeFrame = CGRect(x: -6, y: -40, width: 50, height: 42)
    static func bike(_ i: Ink, _ n: Int, dry: Bool = false) {
        let body: UInt32 = [0xC9302C, 0x1F7A5A, 0x2A5DA8][n], coat: [UInt32] = [[0xFFD94F, 0xE3A71C], [0x57C3E6, 0x2F86B8], [0xF08AB0, 0xC4527F]][n]
        for x in [7.5, 33.5] { i.f(oval(x, -5.4, 5.4, 5.4), 0x14161B); i.f(oval(x, -5.4, 4.2, 4.2), 0x3A414E); i.s(oval(x, -5.4, 4.2, 4.2), 0xC2CAD6, 0.55) }
        i.s("M31 -20 L33.5 -5.4", 0xB9C2CE, 1.3); i.s("M29.6 -8.6 C30 -12 37 -12 38.4 -8.4", body, 1.6); i.s("M8 -5.4 L17 -7.6", 0xAAB3C0, 1.6)
        i.v("M2 -4.6 L16 -5.4 L16 -3.6 L2 -2.6 C1 -2.8 1 -4.4 2 -4.6 Z", [0xE5EBF2, 0x7C8594]); i.v(i.r(15, -9.4, 7, 5.6, 1.4), [0x9BA5B2, 0x4E5663]); for q in 0..<4 { i.l(15.6, -8.4 + Double(q) * 1.2, 21, -8.4 + Double(q) * 1.2, 0x343B47, 0.35) }
        i.v("M27.4 -21.4 C31 -21 32 -17 30.8 -13 C29.6 -9 27 -7.4 23 -7.4 L20 -7.4 C24 -10 26 -15 27.4 -21.4 Z", [body, 0x4A1414]); i.s("M28.4 -20 C29.6 -16 28.4 -11.4 24.4 -8.6", 0xFFFFFF, 0.6, 0.6)
        i.v("M3 -13.6 C8 -15.4 16 -14.6 21 -10.6 L19 -8.4 L8 -8.6 C5 -9.4 3.4 -11.4 3 -13.6 Z", [body, 0x4A1414]); i.f("M2 -15.6 C7 -17.4 14 -16.8 19 -14 L18.4 -12.2 L4 -13.4 Z", 0x1D2027); i.f(i.r(1.2, -12.4, 2.4, 1.8, 0.6), 0xFF4A3A)
        i.s("M31 -20 L28.4 -23.4 L25.4 -22.8", 0x2A2E37, 1); i.v(oval(31.8, -20.6, 1.9, 1.8), [0xFFFFFF, 0xFFE9A0]); i.s(oval(31.8, -20.6, 1.9, 1.8), 0x7C8594, 0.4); i.s("M28.6 -23.4 L27.6 -27", 0x7C8594, 0.5); i.f(oval(27.4, -27.6, 1.3, 0.9), 0xAAB3C0)
        if n == 1 { i.v(i.r(-3, -28, 11.4, 12.4, 1), [0x2FA36A, 0x1B6B45]); i.s(i.r(-3, -28, 11.4, 12.4, 1), 0x0F4029, 0.5); i.f(oval(2.7, -21.8, 3, 3), 0xFFFFFF); i.f("M1 -23.4 L4.6 -21.8 L1 -20.2 L2 -21.8 Z", 0x1B6B45) }
        i.f(ribbon([(pt(13, -15.6), 2.4), (pt(20.4, -14.8), 2), (pt(21.6, -9.6), 1.4)]), 0x2C3550); i.f("M20.4 -9.6 L25.4 -9.2 L25.4 -7.8 L20.2 -7.8 Z", 0x1A1C22)
        i.f(ribbon([(pt(16, -25), 1.8), (pt(21.6, -22.4), 1.5), (pt(25.8, -22.8), 1)]), coat[1]); i.f(oval(26, -22.8, 1, 1), 0xD9A07A)
        if dry { let q: [UInt32] = [[0xF7F3EE, 0xC4CCD8], [0x34B070, 0x1B6B45], [0xF2B8C8, 0xC8768E]][n]; i.v(ribbon([(pt(12.6, -15.6), 3), (pt(13.6, -21), 3.3), (pt(15.6, -27), 3)]), q); i.f(ribbon([(pt(16, -26), 1.7), (pt(21.4, -22.6), 1.4), (pt(25.4, -22.9), 0.9)]), q[1]); if n == 2 { i.f("M12.6 -31 C10.4 -28 10.6 -23.6 11.8 -20.8 L14.4 -23 L15.4 -29 Z", 0x241610) } } else {
        i.v("M13.4 -29.4 C18 -30.4 20 -26 21.4 -20.4 L24.4 -13.6 L15 -11 C11 -9.6 3 -9.8 -1 -12.4 C3 -14.6 5 -17 7 -21 C8.4 -25 10 -28.6 13.4 -29.4 Z", coat); i.s("M13 -28 C11 -22 8 -15.4 3 -11.6 M16.6 -27 C16.6 -21 15 -15 12.4 -10.6 M18.6 -24 C20 -19 20.4 -15.4 19.8 -12.6", 0x000000, 0.5, 0.18); i.s("M12 -28.4 C9.6 -26 8 -21.6 6 -18.4", 0xFFFFFF, 0.6, 0.55) }
        i.f(oval(17, -31.4, 2.6, 2.9), 0xD9A07A); i.f(oval(18.8, -31.4, 0.35, 0.45), 0x231711); i.f(i.r(16.6, -30.6, 3.4, 2, 0.7), 0xE9F1F7)
        i.v("M12.8 -31.4 C12.4 -36.8 20.4 -37.6 20.8 -32.4 L22 -32 L20.4 -31.6 C17.6 -32.2 15.4 -31.8 14.6 -29.8 Z", [[0x3C8CE0, 0x1F559C], [0xF2F4F7, 0xAAB3C0], [0xF2554A, 0xA8241F]][n]); i.s("M14.4 -34.8 C15.6 -36 17.4 -36 18.6 -35.2", 0xFFFFFF, 0.5, 0.7)
    }
    static let cartFrame = CGRect(x: -20, y: -38, width: 42, height: 40)
    static func cart(_ i: Ink) {
        i.at(-12.6, 0, 0.9) { person(i, 0xE28A3A, 0x2C3146, hat: true) }; i.glow(3, -17, 20, 0xFFC25A, 0.4); i.l(3, -10, 3, -34, 0x9AA4B6, 0.8)
        i.v("M-15 -27 C-11 -36 17 -36 21 -27 Z", [0xE8483E, 0xB0261F]); for (a, b) in [(-9.0, -3.0), (3, 9)] { i.v("M3 -34 L\(a) -27 L\(b) -27 Z", [0xFFFFFF, 0xE6E0D6]) }; for q in 0..<9 { i.f(oval(-13 + Double(q) * 4, -27, 2, 1.2), q % 2 == 0 ? 0xE8483E : 0xFFFFFF) }
        i.f(i.r(-6, -19, 20, 7, 0.6), 0xD8F0F6, 0.5); i.s(i.r(-6, -19, 20, 7, 0.6), 0x9AA4B6, 0.5); for q in 0..<8 { i.v(ribbon([(pt(-4 + Double(q) * 2.3, -14), 1.3), (pt(-2 + Double(q) * 2.3, -15.4), 1.3)]), [0xF2BE6C, 0xB8742C]) }
        i.v(i.r(-7, -12, 22, 9, 1), [0xF2C230, 0xCC8F1C]); i.text("BÁNH MÌ", 4, -7.6, 4, 0xB3261E); for x in [-2.0, 10] { i.f(oval(x, -2.2, 2.4, 2.4), 0x1A1D24); i.s(oval(x, -2.2, 1.5, 1.5), 0xAEB8C6, 0.5) }; i.f(oval(3, -21, 1.2, 1.3), 0xFFF6DC); i.glow(3, -21, 6, 0xFFE9A8, 0.9)
    }
    static let fishFrame = CGRect(x: -14, y: -13, width: 30, height: 26)
    static func fish(_ i: Ink, _ n: Int) {
        let P: [(UInt32, UInt32, UInt32)] = [(0xFFA63D, 0xF0641E, 0xFFE0A8), (0xFFFBF2, 0xEDE2D2, 0xFFFFFF), (0xFFD25E, 0xF09A24, 0xFFF2C4), (0x3F57A8, 0x232B5C, 0x7FA0F0), (0xF2664A, 0xB8322A, 0xFFC2A8), (0xF2F2E2, 0xC9CDC4, 0xFFFFFF)][n...n].first.map { [$0] } ?? [], (a, b, hi) = P[0]
        let tall = n == 5
        i.v(tall ? "M5 -5 C1 -14 -6 -13 -8 -11 C-6 -8 -6 -5 -5 -2 Z" : "M5 -5 C2 -10.4 -4 -11 -8 -8.4 C-7 -6 -6.4 -4 -6 -2.6 Z", [hi, b]); for q in 0..<6 { i.l(3.4 - Double(q) * 1.7, -4.6, 1.6 - Double(q) * 1.6, -8.4 - (tall ? 1.6 : 0), 0xFFFFFF, 0.25, 0.6) }
        i.v(tall ? "M2 5 C0 13 -6 12.6 -7.6 10.6 C-6 8 -5.6 4 -5 2 Z" : "M0 5 C-1 8.4 -4 9 -6.4 7.8 C-6 6 -5.6 4.4 -5.4 3 Z", [b, hi])
        let h = tall ? 1.35 : n == 3 ? 0.88 : 1.0, body = SVG.path("M12.4 0.4 C10.6 -4.4 5 -6.2 -0.4 -5.6 C-5.4 -5 -8.4 -2.4 -10.4 0 C-8.4 2.6 -5.4 5.4 0 5.8 C5.4 6 10.8 4.6 12.4 0.4 Z").applying(.init(scaleX: 1, y: h)); i.v(body, [a, a, hi])
        i.clip(body) {
            switch n { case 1: for (x, y, r) in [(4.0, -4.0, 4.4), (-4, -3, 3.4), (9, 1, 2)] { i.f(oval(x, y, r, r * 0.8), 0xF0562A) }; i.f(oval(-1, -5, 2, 1.4), 0x2A2222); case 5: for (x, w) in [(6.8, 1.3), (1.4, 1.6), (-4.6, 1.4)] { i.s("M\(x) -9 Q\(x + 1) 0 \(x - 0.6) 9", 0x2B2F38, w) }; case 4: i.f(i.r(-12, 0.4, 20, 9), 0xFFE6D6, 0.65); default: break }
            for r in -4...4 { for q in 0..<9 { let x = -9 + Double(q) * 1.8 + (r % 2 == 0 ? 0 : 0.9), y = Double(r) * 1.35; if x < 5.6 { i.s(Path { $0.addArc(center: pt(x, y), radius: 0.95, startAngle: .degrees(-70), endAngle: .degrees(70), clockwise: false) }, b, 0.28, 0.75) } } }
            i.v(i.r(-12, -9, 26, 6), [0xFFFFFF, 0xFFFFFF], [0.4, 0]); i.v(i.r(-12, 2, 26, 7), [0x000000, 0x000000], [0, 0.22]); i.s("M6.6 -4.6 C5 -1.6 5 2 6.8 4.8", b, 0.6, 0.9) }
        i.s(body, b, 0.35, 0.8); i.f(oval(9, -1.2, 1.55, 1.55), 0xFFFFFF); i.f(oval(9.2, -1.2, 1, 1), 0x15110F); i.f(oval(9.6, -1.6, 0.35, 0.35), 0xFFFFFF); i.s("M12.2 1 C11.4 1.8 10.8 1.9 10.2 1.7", b, 0.5)
    }
    static let reefFrame = CGRect(x: -60, y: -44, width: 120, height: 48)
    static func reef(_ i: Ink, _ s: Int) {
        for (x, w, h) in [(-20.0, 17.0, 17.0), (2, 14, 25), (18, 13, 13)] { let p = smooth([pt(x - w, 3), pt(x - w * 0.9, -h * 0.5), pt(x - w * 0.3, -h * 0.96), pt(x + w * 0.3, -h), pt(x + w * 0.85, -h * 0.5), pt(x + w, 3)]); i.v(p, [0x8C9AA0, 0x46565E]); i.clip(p) { for j in 0..<26 { let a = x - w + 2 * w * hash(j, s), y = -h * hash(j, s + 1); i.f(oval(a, y, 2.2, 1), j % 2 == 0 ? 0xB4C2C4 : 0x34444C, 0.4) }; for j in 0..<30 { i.f(oval(x - w + 2 * w * hash(j, s + 3), -h * (0.8 + 0.2 * hash(j, s + 4)), 1.7, 1), 0x5C9A5E, 0.9) } } }
        func branch(_ a: P, _ d: Double, _ L: Double, _ w: Double, _ c: UInt32, _ n: Int, _ q: Int) { let e = a + dir(d) * L; i.l(a.x, a.y, e.x, e.y, c, w); i.f(oval(e.x, e.y, w * 0.6, w * 0.6), c); if n > 0 { branch(e, d + 0.35 + 0.3 * hash(n, q), L * 0.74, w * 0.78, c, n - 1, q + 1); branch(e, d - 0.35 - 0.3 * hash(n, q + 1), L * 0.74, w * 0.78, c, n - 1, q + 2) } }
        branch(pt(-34, 2), 1.7, 8.4, 2.2, 0xF07A8A, 3, s); branch(pt(36, 2), 1.45, 7.4, 2, 0xF2A24C, 3, s + 5); branch(pt(6, -23), 1.6, 4, 1.2, 0xC47FE0, 2, s + 9)
        for j in 0..<7 { let x = -8 + Double(j) * 1.5; i.v(i.r(x, -7 - 4 * hash(j, s), 1.2, 8, 0.6), [0xFFE08A, 0xD98A3A]) }
        i.v("M46 2 C44 -3 48 -7 52 -6 C56 -5.6 57 -1 55 2 Z", [0xF6D3B4, 0xC98A66]); for j in 0..<5 { i.s("M\(47 + Double(j) * 1.9) 1.6 Q\(49 + Double(j) * 0.8) -3 51.6 -5.6", 0x9A5E40, 0.35) }
        i.f(smooth((0..<10).map { let a = Double($0) / 10 * 2 * .pi - 1.57, r = $0 % 2 == 0 ? 4.0 : 1.7; return pt(-50 + cos(a) * r, -0.6 + sin(a) * r * 0.62) }), 0xF2704A)
    }
    static let pineFrame = CGRect(x: -20, y: -54, width: 40, height: 56)
    static func pine(_ i: Ink, _ s: Int) {
        i.v(i.r(-1.8, -6, 3.6, 7), [0x7A5136, 0x4A2E1C])
        for r in stride(from: 5, through: 0, by: -1) { let u = Double(r) / 6, y = -4 - 40 * (1 - u) * 0.86 + 0, W = 4.4 + 13.6 * u; _ = y
            let yb = -5 - (5 - Double(r)) * 7.2, yt = yb - 12; var p = Path(); p.move(to: pt(0, yt)); p.addQuadCurve(to: pt(W, yb), control: pt(W * 0.28, yb - 5)); let n = 6; for j in 0..<n { let x1 = W - 2 * W * Double(j + 1) / Double(n), m = (W - 2 * W * Double(j) / Double(n) + x1) / 2; p.addQuadCurve(to: pt(x1, yb), control: pt(m, yb + 2.6)) }; p.addQuadCurve(to: pt(0, yt), control: pt(-W * 0.28, yb - 5)); p.closeSubpath()
            i.v(p, [0x3E9560, 0x1B5638]); i.clip(p) { for j in 0..<44 { let x = W * (hash(j, s + r) * 2 - 1), yy = yt + 12 * hash(j, s + r + 9); i.l(x, yy, x + x * 0.09, yy + 2, j % 2 == 0 ? 0x6CC088 : 0x123F28, 0.35, 0.7) } }
            for d in [-1.0, 1] { i.f(ribbon([(pt(d * W * 0.98, yb - 0.4), 0.5), (pt(d * W * 0.62, yb - 3), 1.2), (pt(d * W * 0.24, yb - 6.6), 0.4)]), 0xFFFFFF, 0.92) } }
        for r in 0..<5 { let y = -7 - Double(r) * 7.2, W = 13.4 - Double(r) * 2.5; i.s("M\(-W) \(y - 1) Q0 \(y + 3) \(W) \(y - 3)", 0xF2C94C, 0.55); for j in 0..<3 { let x = W * (-0.7 + 0.7 * Double(j)) + (r % 2 == 0 ? 0 : 1.6), c: UInt32 = [0xE5383B, 0xF2C94C, 0x4FA3E0, 0xF078A8][(j + r + s) % 4]; i.f(oval(x, y + 1, 1.3, 1.3), c); i.f(oval(x - 0.4, y + 0.6, 0.4, 0.4), 0xFFFFFF, 0.9) } }
        i.glow(0, -50, 8, 0xFFD15C, 0.75); i.f(poly((0..<10).map { let a = Double($0) / 10 * 2 * .pi - 1.5708, r = $0 % 2 == 0 ? 3.1 : 1.3; return (cos(a) * r, -50 + sin(a) * r) }), 0xFFD84A)
    }
    static let cabinFrame = CGRect(x: -34, y: -46, width: 68, height: 48)
    static func cabin(_ i: Ink) {
        i.v(i.r(12, -40, 6, 16), [0xA0523C, 0x6E3426]); i.f(i.r(11, -41.4, 8, 2.4, 1), 0xFFFFFF)
        for j in 0..<7 { i.v(i.r(-22, -18.4 + Double(j) * 2.7, 44, 2.7, 1.2), [0xB27A4A, 0x7A4A28]) }; for j in 0..<7 { for x in [-22.0, 22] { i.f(oval(x, -17 + Double(j) * 2.7, 1.5, 1.3), 0xD9A873); i.s(oval(x, -17 + Double(j) * 2.7, 0.7, 0.6), 0x7A4A28, 0.3) } }
        i.v("M-22 -18 L0 -36 L22 -18 Z", [0xA66C3E, 0x7A4A28]); i.f(oval(0, -24, 3, 3), 0xFFE08A); i.s(oval(0, -24, 3, 3), 0x5A3218, 0.8); i.l(-3, -24, 3, -24, 0x5A3218, 0.5); i.l(0, -27, 0, -21, 0x5A3218, 0.5)
        for x in [-15.0, 11] { i.glow(x + 3, -10, 12, 0xFFCF6E, 0.6); i.v(i.r(x - 2, -14, 8, 7.4, 0.5), [0xFFF0B0, 0xF7B84A]); i.s(i.r(x - 2, -14, 8, 7.4, 0.5), 0x5A3218, 0.8); i.l(x + 2, -14, x + 2, -6.6, 0x5A3218, 0.6); i.l(x - 2, -10.4, x + 6, -10.4, 0x5A3218, 0.6); i.f(i.r(x - 2.6, -6.6, 9.2, 1.4, 0.6), 0xFFFFFF) }
        i.v(i.r(-4, -13.4, 8, 14, 0.8), [0xC2362F, 0x861F1D]); i.f(oval(2.4, -6, 0.5, 0.5), 0xF2C94C); i.s(oval(0, -9, 2.1, 2.1), 0x2F845B, 1.3); i.f(oval(0, -6.9, 0.8, 0.6), 0xF2C94C)
        i.v("M-29 -14.6 C-28 -18 -4 -38 0 -39.4 C4 -38 28 -18 29 -14.6 C27 -13 25.6 -14.6 24 -16.6 C20 -14.4 18.6 -19 15 -21 C12 -22 11 -26 7 -27 L0 -33 L-7 -27 C-10 -25 -12 -22 -15 -20.6 C-18 -19.6 -20 -15 -24 -16.6 C-25.6 -14.6 -27 -13 -29 -14.6 Z", [0xFFFFFF, 0xD3E2EE]); for (x, y) in [(-24.0, -15.0), (-16, -20), (16, -20), (24, -15)] { i.v("M\(x - 0.7) \(y) L\(x + 0.7) \(y) L\(x) \(y + 4) Z", [0xE8F4FC, 0xB4D2E6]) }
    }
    static let snowmanFrame = CGRect(x: -14, y: -34, width: 28, height: 36)
    static func snowman(_ i: Ink) {
        for (y, r) in [(-6.0, 7.6), (-16.4, 5.6), (-24.6, 4.3)] { let p = oval(0, y, r, r * 0.95); i.v(p, [0xFFFFFF, 0xC9DAE8]); i.clip(p) { i.s(p, 0x8FAEC6, 1, 0.5) } }
        i.s("M-5 -17 L-11 -21.6 M-9 -20 L-11.4 -19 M5 -17 L11 -20 M9.4 -19.2 L11 -17.4", 0x6B4A30, 0.8); for y in [-18.4, -15.4, -7.6] { i.f(oval(0.8, y, 0.65, 0.65), 0x24262B) }
        i.v("M-4.6 -21.6 C-2 -19.8 2 -19.8 4.6 -21.6 L4.4 -19.6 C2 -18.2 -2 -18.2 -4.4 -19.6 Z", [0xE5383B, 0xA81F24]); i.v("M2 -19.4 L4.6 -19.8 L5.6 -12.4 L3 -12 Z", [0xE5383B, 0xA81F24]); i.l(3.2, -14.6, 5.2, -14.8, 0xFFFFFF, 0.6)
        for x in [-1.0, 1.9] { i.f(oval(x, -25.8, 0.6, 0.7), 0x24262B) }; i.v("M0.6 -24.6 L6.6 -23.8 L0.6 -23.2 Z", [0xFFA64A, 0xE2701E]); i.s("M-1.4 -22.4 C-0.4 -21.8 1.4 -21.8 2.4 -22.6", 0x24262B, 0.45); nonla(i, 0, -27.6, 1.25)
    }
    static let giftFrame = CGRect(x: -14, y: -16, width: 28, height: 18)
    static func gifts(_ i: Ink) { for (x, w, h, a, b) in [(-11.0, 10.0, 8.0, UInt32(0x2F845B), UInt32(0xF2C94C)), (-2, 12, 11, 0xE5383B, 0xFFFFFF), (5, 7, 5.4, 0x4FA3E0, 0xF2C94C)] { i.v(i.r(x, -h, w, h + 0.6, 0.5), [a, a]); i.f(i.r(x + w * 0.6, -h, w * 0.4, h + 0.6), 0x000000, 0.12); i.f(i.r(x + w / 2 - 0.8, -h, 1.6, h + 0.6), b); i.f(i.r(x, -h * 0.55, w, 1.4), b); i.s(oval(x + w / 2 - 1.7, -h - 1.2, 1.7, 1.1), b, 0.8); i.s(oval(x + w / 2 + 1.7, -h - 1.2, 1.7, 1.1), b, 0.8) } }
    static let oldFrame = CGRect(x: -4, y: -56, width: 60, height: 58)
    static func oldHouse(_ i: Ink, _ n: Int) {
        let W = [46.0, 38, 50, 42, 40][n], H = [26.0, 32, 22, 34, 28][n], wall: [UInt32] = [[0xF2C45A, 0xD99A36], [0xE9A94A, 0xC47E2C], [0xF5D27A, 0xDBA848], [0x8FB4A0, 0x5E8A78], [0xE2935A, 0xB8683A]][n]
        i.v(i.r(0, -H, W, H + 1), wall); for j in 0..<9 { i.f(oval(W * hash(j, n), -H * hash(j, n + 9), 2.6, 1.2), 0x7A5A2E, 0.28) }; i.f(i.r(0, -2, W, 3), 0x6E5038)
        let mid = W / 2; i.f(i.r(mid - 9, -13, 18, 14), 0x4A2A1A); i.v(i.r(mid - 3, -12, 6, 12), [0xFFE28A, 0xF0A040]); for x in [mid - 8, mid - 5.4, mid + 3.2, mid + 5.8] { i.f(i.r(x, -12, 2.2, 12), 0x8A5230); i.f(i.r(x + 0.4, -10.8, 1.4, 3), 0x5A3018) }; for x in [mid - 6, mid + 6] { i.f(oval(x, -14.4, 1.2, 1.2), 0xC2362F) }
        for x in [3.0, W - 8] where W > 40 { i.f(i.r(x, -11, 5, 6), 0x5A3018); i.f(i.r(x + 0.7, -10.4, 3.6, 4.8), 0xFFD978); i.l(x + 2.5, -10.4, x + 2.5, -5.6, 0x5A3018, 0.7) }
        func roof(_ y: Double, _ e: Double, _ h: Double) { let p = SVG.path("M\(-e) \(y) C\(e) \(y - 1.4) \(e + 1) \(y - h) \(e + 2) \(y - h) L\(W - e - 2) \(y - h) C\(W - e - 1) \(y - h) \(W - e) \(y - 1.4) \(W + e) \(y) L\(W + e) \(y + 1.4) L\(-e) \(y + 1.4) Z"); i.v(p, [0xB4573C, 0x7A3626]); i.clip(p) { var x = -e; while x < W + e { i.l(x, y - h, x, y + 1, 0x5A2418, 0.8); i.l(x + 1.3, y - h, x + 1.3, y + 1, 0xD98A62, 0.6); x += 2.6 }; i.f(i.r(-e, y + 0.4, W + e * 2, 1.2), 0x4A1E14); for j in 0..<5 { i.f(oval(W * hash(j, n + 30), y - h * hash(j, n + 31), 2, 0.9), 0x6E8A4A, 0.8) } }; i.f(i.r(e, y - h - 1, W - e * 2, 1.7), 0xD9A07A) }
        roof(-15.4, 3, 4.4)
        if H > 24 { let c = Int((W - 8) / 10); for j in 0..<c { let x = 5 + Double(j) * (W - 10) / Double(c); i.f(i.r(x, -H + 3, 6.4, 8), 0x5A3018); i.v(i.r(x + 1.2, -H + 3.8, 4, 6.4), hash(j, n) < 0.75 ? [0xFFF0A8, 0xF7B84A] : [0x4A5A70, 0x2E3A50]); i.f(i.r(x - 1.4, -H + 3, 2, 8), 0x3F7A66); i.f(i.r(x + 5.8, -H + 3, 2, 8), 0x3F7A66) }; i.f(i.r(1, -20.4, W - 2, 0.9), 0x7A4A28); var x = 2.0; while x < W - 1 { i.f(i.r(x, -22.6, 0.8, 2.6), 0x7A4A28); x += 2 } }
        roof(-H, 3, 7)
        if n % 2 == 0 { for j in 0..<34 { let a = hash(j, n + 50), x = W - 2 - 13 * a * hash(j, n + 51), y = -17 + 9 * hash(j, n + 52) - 6 * (1 - a); i.f(oval(x, y, 1.3, 1.1), [0xE84A9A, 0xF58AC0, 0x4F8A44][j % 3]) } }
    }
    static let lanternFrame = CGRect(x: -6, y: -4, width: 12, height: 20)
    static func lantern(_ i: Ink, _ c: UInt32) { i.l(0, -3, 0, 2, 0x3A2418, 0.6); i.f(i.r(-2, 1.4, 4, 1.4), 0xF2C94C); i.v(oval(0, 6.6, 4.8, 4.4), [c, c]); i.f(oval(0, 6.6, 1.6, 4), 0xFFF2B0, 0.75); i.s(oval(0, 6.6, 3.2, 4.4), 0xFFFFFF, 0.4, 0.4); i.f(i.r(-2, 10.4, 4, 1.4), 0xF2C94C); i.l(0, 11.6, 0, 15.4, 0xE5383B, 1) }
    static let cityFrame = CGRect(x: -150, y: -58, width: 300, height: 60)
    static let sontraFrame = CGRect(x: -150, y: -46, width: 300, height: 48)
    static func sontra(_ i: Ink) {
        let p = smooth([pt(-150, 2), pt(-120, -8), pt(-84, -19), pt(-52, -24), pt(-18, -36), pt(14, -31), pt(44, -33), pt(78, -20), pt(112, -13), pt(150, 2)]); i.v(p, [0x3B4A86, 0x1A2250]); i.clip(p) { for j in 0..<340 { let x = -150 + 300 * hash(j, 1), y = -36 * hash(j, 2); i.f(oval(x, y, 2.4, 1.3), j % 2 == 0 ? 0x4C609C : 0x141B42, 0.5) }; for j in 0..<16 { let u = Double(j) / 16; i.f(oval(-110 + 220 * u, -7 - 9 * sin(u * 5), 0.6, 0.6), 0xFFE3A0) } }
        i.at(60, -24, 0.62) { i.glow(0, -9, 18, 0xCFE4FF, 0.55); i.v("M-3 0 C-4 -8 -3 -14 0 -15 C3 -14 4 -8 3 0 Z", [0xFFFFFF, 0xB9C9E8]); i.f(oval(0, -16.6, 1.8, 2.2), 0xFFFFFF); i.f("M-2.6 -14 C-2.8 -20.6 2.8 -20.6 2.6 -14 L1.6 -15 C1.6 -19 -1.6 -19 -1.6 -15 Z", 0xE2ECFA); i.f(i.r(-4, 0, 8, 2.4, 0.6), 0xB9C9E8) }
    }
    static let cruiseFrame = CGRect(x: -34, y: -24, width: 68, height: 30)
    static func cruise(_ i: Ink) {
        i.v("M-31 -5 L32 -5 C31 0 28 4 23 4 L-25 4 C-29 3 -31 0 -31 -5 Z", [0xF7F9FC, 0x8E9BC4]); i.f("M-31 -3.4 L31.8 -3.4 L31.4 -2 L-30.8 -2 Z", 0xE5383B)
        i.v(i.r(-26, -12, 46, 7.4, 0.8), [0xEEF2FA, 0xB4BEDC]); i.v(i.r(-21, -18.4, 33, 6.6, 0.8), [0xEEF2FA, 0xB4BEDC]); for j in 0..<10 { i.v(i.r(-24 + Double(j) * 4.3, -10.6, 3.2, 3.8, 0.4), [0xFFF2B8, 0xFFB84A]); if hash(j, 3) < 0.6 { i.f(oval(-22.4 + Double(j) * 4.3, -8.4, 0.8, 0.9), 0x4A2A3A); i.f(i.r(-23.4 + Double(j) * 4.3, -7.8, 2, 1), 0x4A2A3A) } }; for j in 0..<7 { i.v(i.r(-19 + Double(j) * 4.3, -17.2, 3.2, 3.4, 0.4), [0xFFF2B8, 0xFFB84A]) }
        i.f(i.r(-23, -20, 38, 1.7, 0.8), 0xF24A7A); i.v("M20 -12 L26 -8 L26 -5 L20 -5 Z", [0xCFE4FF, 0x5A78B0]); for j in 0..<16 { i.f(oval(-22 + Double(j) * 2.4, -20.8, 0.7, 0.7), [0xFFD84A, 0x6BF0A8, 0xFF7ABF, 0x6BE4F0][j % 4]) }; i.l(-15, -20, -15, -24, 0xB4BEDC, 0.5); i.f("M-15 -24 L-10.6 -22.8 L-15 -21.6 Z", 0xE5383B)
    }
    static let dragonFrame = CGRect(x: -52, y: -38, width: 104, height: 64)
    static func dragonHead(_ i: Ink) {
        let G: [UInt32] = [0xFFF0A8, 0xFFC63E, 0xE88A1C], D: UInt32 = 0x7A3A0C
        for (j, q) in [("M8 -10 C18 -20 30 -22 46 -34 C42 -22 36 -14 24 -8 Z"), ("M10 -4 C22 -12 34 -12 50 -20 C44 -8 34 -2 22 0 Z"), ("M10 3 C22 -3 34 -1 48 -6 C42 5 30 9 18 8 Z"), ("M8 9 C18 6 28 9 40 8 C32 17 20 18 12 15 Z"), ("M4 -14 C10 -24 18 -28 28 -37 C27 -26 22 -18 14 -11 Z")].enumerated() { i.v(q, j % 2 == 0 ? [0xFFD860, 0xE8791A] : [0xFFB83A, 0xC95A14]); i.s(q, D, 0.7); i.s(["M12 -11 C22 -17 32 -21 41 -29", "M14 -4 C26 -9 36 -11 45 -16", "M14 4 C24 1 34 2 43 -2", "M12 11 C20 10 28 12 35 11", "M8 -15 C13 -22 19 -26 25 -33"][j], 0xFFF6C8, 0.7, 0.9) }
        i.v("M12 6 C2 14 -14 17 -29 12.6 C-34 11 -36.6 7 -35 3.6 L-30 5.4 C-20 8.4 -8 6.4 2 0 Z", [G[1], G[2]]); i.s("M12 6 C2 14 -14 17 -29 12.6 C-34 11 -36.6 7 -35 3.6 L-30 5.4 C-20 8.4 -8 6.4 2 0 Z", D, 0.8)
        i.f("M-31 5 C-20 8.6 -8 6.6 3 0 L4 -4 C-6 -3 -20 -2.6 -34 -4 Z", 0x9A1E16); i.v("M-27 3.6 C-18 0.6 -8 1.6 0 -0.6 C-6 5.6 -18 7.6 -27 3.6 Z", [0xFF7A5A, 0xC9302A]); i.s("M-31 13 C-33 17 -32 20 -29 22 M-26 14 C-27 18 -25 21 -22 22 M-20 15 C-20 19 -18 21 -15 21", 0xFFC63E, 1.3)
        let u = SVG.path("M14 2 C6 -4 -6 -4 -18 -4 C-28 -4 -36 -4.6 -42 -7 C-47 -9.4 -48.6 -15 -45 -18.6 C-42 -21.4 -37.6 -20.6 -35.6 -17.8 C-30 -18.4 -24 -21 -18 -24.6 C-8 -29 8 -24 14 -12 C17 -6 17 -1 14 2 Z"); i.v(u, G)
        i.clip(u) { for r in 0..<5 { for q in 0..<5 { let x = 12 - Double(q) * 4.2 - Double(r % 2) * 2, y = -20 + Double(r) * 4.4; if x > -6 { i.f(oval(x, y, 2.4, 2.2), 0xE88A1C, 0.55); i.s(oval(x, y, 2.4, 2.2), D, 0.35, 0.8); i.f(oval(x - 0.6, y - 0.7, 0.8, 0.6), 0xFFF6C8, 0.9) } } }; i.s("M-34 -16 C-26 -14.6 -18 -16 -12 -19", D, 0.7, 0.6); i.s("M-38 -8.4 C-28 -6 -14 -7 -4 -7.4", 0xFFF6C8, 0.9, 0.8) }
        i.s(u, D, 0.9)
        for j in 0..<8 { let x = -39 + Double(j) * 4.4; i.f("M\(x) -5.6 L\(x + 3.4) -5 L\(x + 1.6) \(j == 1 ? 3 : -0.4) Z", 0xFFFDF0); i.s("M\(x) -5.6 L\(x + 1.6) \(j == 1 ? 3 : -0.4) L\(x + 3.4) -5", D, 0.35) }; for j in 0..<6 { let x = -31 + Double(j) * 4.6; i.f("M\(x) 6 L\(x + 3) 6.8 L\(x + 1.4) 2 Z", 0xFFFDF0); i.s("M\(x) 6 L\(x + 1.4) 2 L\(x + 3) 6.8", D, 0.35) }
        i.f(oval(-42.4, -14.6, 1.9, 1.5), 0x5A2408); i.s("M-46 -17 C-45 -23 -39 -24 -37 -20", 0xFFE68A, 1.6); i.s("M-46 -17 C-45 -23 -39 -24 -37 -20", D, 0.35)
        for q in ["M-43 -10 C-52 -8 -51 2 -45 3 C-42 3.4 -41 0 -43.4 -0.6", "M-39 -9 C-45 -2 -43 7 -38 9"] { i.s(q, D, 1.9); i.s(q, 0xFFD860, 1.2) }
        i.at(-15, -14, 1.05) { i.f("M0 6 C-8 1.4 -7.4 -6 -3.4 -6 C-1.4 -6 0 -4.4 0 -3 C0 -4.4 1.4 -6 3.4 -6 C7.4 -6 8 1.4 0 6 Z", 0xFFFFFF); i.s("M0 6 C-8 1.4 -7.4 -6 -3.4 -6 C-1.4 -6 0 -4.4 0 -3 C0 -4.4 1.4 -6 3.4 -6 C7.4 -6 8 1.4 0 6 Z", 0xC9302A, 1); i.f(oval(-1, -0.8, 2.2, 2.5), 0x14100E); i.f(oval(-1.8, -1.8, 0.8, 0.8), 0xFFFFFF) }
        i.v("M-24 -20 C-18 -30 -8 -30 0 -36 C-1 -27 -6 -22 -14 -21 Z", [0xFFF0A8, 0xE8791A]); i.s("M-24 -20 C-18 -30 -8 -30 0 -36 C-1 -27 -6 -22 -14 -21 Z", D, 0.6)
        i.v("M2 -24 C6 -32 14 -33 20 -30 C16 -29 11 -26 9 -19 Z", [0xFFF9DC, 0xD9A05A]); i.s("M2 -24 C6 -32 14 -33 20 -30 C16 -29 11 -26 9 -19 Z", D, 0.6); i.s(oval(6, -4, 5, 5.4), D, 0.6); i.v(oval(6, -4, 4.4, 4.8), [0xFFE68A, 0xE8791A]); i.s("M6 -4 C8 -7 3 -8 3 -4 C3 0 9 1 9.4 -3.6", D, 0.7)
    }
}
