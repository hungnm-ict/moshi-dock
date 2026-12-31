import AppKit
import SwiftUI

enum Mural {
    static let cities: [ThemeID] = [.bacgiang, .tokyo, .singapore, .london, .thuonghai]
    static let games: [ThemeID] = [.hamquy, .luuday, .anhhung, .longdat, .khoivuong]
    static let ids = Set(cities + games)
    private static let focus: [ThemeID: Double] = [.bacgiang: 0.3, .tokyo: 0.36, .singapore: 0.42, .london: 0.36, .thuonghai: 0.62, .hamquy: 0.5, .luuday: 0.42, .anhhung: 0.3, .longdat: 0.3, .khoivuong: 0.32]

    static func span(_ L: Double) -> Double { max(L, 980) }
    static func shift(_ id: ThemeID, _ L: Double) -> Double { (span(L) - L) * (focus[id] ?? 0.5) }

    static func sky(_ id: ThemeID, _ i: Ink, _ L: Double) {
        switch id {
        case .bacgiang: bacgiangSky(i, L)
        case .tokyo: tokyoSky(i, L)
        case .singapore: singaporeSky(i, L)
        case .london: londonSky(i, L)
        case .thuonghai: thuonghaiSky(i, L)
        case .hamquy: hamquySky(i, L)
        case .luuday: luudaySky(i, L)
        case .anhhung: anhhungSky(i, L)
        case .longdat: longdatSky(i, L)
        case .khoivuong: khoivuongSky(i, L)
        default: break
        }
    }
    static func ground(_ id: ThemeID, _ i: Ink, _ L: Double, _ H: Double) {
        switch id {
        case .bacgiang: bacgiangGround(i, L, H)
        case .tokyo: tokyoGround(i, L, H)
        case .singapore: water(i, L, H, [0x2C93A6, 0x176A84, 0x0C4560], [0xBFF0F0, 0xFFE0A0], 5)
        case .london: water(i, L, H, [0x7D8C99, 0x566676, 0x35424F], [0xE4ECF0, 0xF3D9A4], 9)
        case .thuonghai: water(i, L, H, [0x3B2F78, 0x231F56, 0x121233], [0xFF6FB4, 0x62D9FF, 0xFFC861], 13)
        case .hamquy: hamquyGround(i, L, H)
        case .luuday: luudayGround(i, L, H)
        case .anhhung: anhhungGround(i, L, H)
        case .longdat: longdatGround(i, L, H)
        case .khoivuong: khoivuongGround(i, L, H)
        default: break
        }
    }
    static func rim(_ id: ThemeID) -> (UInt32, Double, Double) {
        switch id {
        case .hamquy: (0x7A3A22, 0.8, 1.2)
        case .luuday: (0xA88A52, 0.75, 1.2)
        case .anhhung, .longdat, .khoivuong: (0x1A1410, 0.45, 1.2)
        default: (0xFFFFFF, 0.22, 1)
        }
    }

    static func range(_ L: Double, _ H: Double, _ s: Double, ends: Double = 170) -> Path {
        var p = Path(); p.move(to: pt(16, 1)); var x = 16.0
        while x <= L - 16 {
            let e = min(1, min(x - 16, L - 16 - x) / ends), smooth = e * e * (3 - 2 * e)
            p.addLine(to: pt(x, 1 - H * smooth * (0.56 + 0.26 * sin(x * 0.0105 * s + s * 3) + 0.13 * sin(x * 0.027 * s + s) + 0.05 * sin(x * 0.071 * s)))); x += 3
        }
        p.addLine(to: pt(L - 16, 1)); p.closeSubpath(); return p
    }
    static func taper(_ x: Double, _ L: Double, _ m: Double = 150) -> Double { let e = min(1, max(0, min(x - 20, L - 20 - x)) / m); return 0.35 + 0.65 * e }

    static func water(_ i: Ink, _ L: Double, _ H: Double, _ cs: [UInt32], _ lights: [UInt32], _ s: Int) {
        i.v(i.r(0, 0, L, H), cs)
        for j in 0..<Int(L / 26) {
            let x = L * hash(j, s), c = lights[j % lights.count], n = 3 + Int(4 * hash(j, s + 1))
            for q in 0..<n { let W = (9 + 12 * hash(q, j + s)) * (1 - Double(q) / Double(n + 2)); i.f(i.r(x - W / 2 + 3 * (hash(q, j) - 0.5), 2 + Double(q) * 4.2, W, 0.9, 0.45), c, 0.34 * (1 - Double(q) / Double(n))) }
        }
        for j in 0..<Int(L / 13) { let W = 14 + 40 * hash(j, s + 5), y = 5 + pow(hash(j, s + 6), 0.9) * (H - 8); i.f(i.r(L * hash(j, s + 7), y, W, 0.6, 0.3), 0xFFFFFF, 0.1) }
    }
    static func windows(_ i: Ink, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ dx: Double, _ dy: Double, _ ww: Double, _ wh: Double, _ cs: [UInt32], _ p: Double, _ s: Int, _ a: Double = 0.9) {
        let nx = max(1, Int(w / dx)), pad = (w - Double(nx) * dx + dx - ww) / 2; var yy = y, r = 0
        while yy + wh <= y + h { for q in 0..<nx where hash(q + r * 31, s) < p { i.f(i.r(x + pad + Double(q) * dx, yy, ww, wh), cs[Int(hash(q + r * 17, s + 3) * Double(cs.count))], a) }; yy += dy; r += 1 }
    }
    static func block(_ i: Ink, _ x: Double, _ w: Double, _ H: Double, _ cs: [UInt32], _ win: [UInt32], _ p: Double, _ s: Int, top: Int = 0) {
        let q: Path = switch top {
        case 1: SVG.path("M\(x) 1 L\(x) \(-H + w * 0.35) L\(x + w) \(-H) L\(x + w) 1 Z")
        case 2: SVG.path("M\(x) 1 L\(x) \(-H + 4) L\(x + w * 0.2) \(-H + 4) L\(x + w * 0.2) \(-H) L\(x + w * 0.8) \(-H) L\(x + w * 0.8) \(-H + 4) L\(x + w) \(-H + 4) L\(x + w) 1 Z")
        case 3: SVG.path("M\(x) 1 L\(x) \(-H + 3) Q\(x + w / 2) \(-H - 3) \(x + w) \(-H + 3) L\(x + w) 1 Z")
        default: i.r(x, -H, w, H + 1, 0.6)
        }
        i.v(q, cs)
        i.clip(q) { i.f(i.r(x + w * 0.72, -H - 4, w * 0.28, H + 6), 0x000000, 0.12); windows(i, x + 0.6, -H + 5, w - 1.2, H - 6, 2.7, 3.1, 1.3, 1.5, win, p, s) }
    }
    static func blossom(_ i: Ink, _ x: Double, _ H: Double, _ s: Int, _ cs: [UInt32]) {
        i.at(x, 0) {
            let bark: [UInt32] = [0x6B4A3E, 0x3C2822], lean = (hash(s, 1) - 0.5) * 5
            i.v(ribbon([(pt(0, 1), 2.4), (pt(lean * 0.4, -H * 0.3), 1.6), (pt(lean, -H * 0.6), 0.9)]), bark)
            for d in [-1.0, 1] { i.v(ribbon([(pt(lean * 0.4, -H * 0.32), 1.1), (pt(d * H * 0.2, -H * 0.55), 0.8), (pt(d * H * 0.34, -H * 0.72), 0.4)]), bark) }
            for (n, c) in cs.enumerated() { for j in 0..<34 {
                let a = hash(j, s * 7 + n) * 2 * .pi, d = sqrt(hash(j, s * 7 + n + 50)), lift = Double(n) * 0.035
                i.f(oval(lean + cos(a) * d * H * 0.46, -H * (0.68 + lift) + sin(a) * d * H * 0.25, 2.3 - Double(n) * 0.35, 1.9 - Double(n) * 0.3), c, 0.92)
            } }
        }
    }
    static func roof(_ i: Ink, _ y: Double, _ half: Double, _ rise: Double, _ cs: [UInt32], _ edge: UInt32) {
        i.v("M\(-half) \(y - 1.4) C\(-half * 0.72) \(y + 0.4) \(-half * 0.5) \(y - rise * 0.4) \(-half * 0.42) \(y - rise) L\(half * 0.42) \(y - rise) C\(half * 0.5) \(y - rise * 0.4) \(half * 0.72) \(y + 0.4) \(half) \(y - 1.4) L\(half * 0.9) \(y + 1.2) L\(-half * 0.9) \(y + 1.2) Z", cs)
        i.s("M\(-half) \(y - 1.4) L\(-half * 0.9) \(y + 1.2) L\(half * 0.9) \(y + 1.2) L\(half) \(y - 1.4)", edge, 0.5, 0.8)
        i.l(-half * 0.42, y - rise, half * 0.42, y - rise, edge, 0.8)
    }

    static func lychee(_ i: Ink, _ x: Double, _ y: Double, _ r: Double, _ s: Int) {
        i.at(x, y) {
            i.v(ribbon([(pt(0, 1), r * 0.16), (pt(0.4, -r * 0.6), r * 0.1)]), [0x7A5A3E, 0x47321F])
            i.f(oval(0, 0.6, r * 0.95, r * 0.13), 0x0F3018, 0.35)
            for (n, c) in [UInt32(0x24592F), 0x357A39, 0x57A047].enumerated() { let e = Double(n) * 0.13
                for j in 0..<13 { let a = Double(j) / 12 * .pi, q = r * (0.33 - e * 0.5); i.f(oval(cos(a) * r * (0.72 - e) - e * r * 0.3, -r * 0.42 - sin(a) * r * (0.55 - e * 0.4) - e * r * 0.55, q, q * 0.86), c) }
                i.f(oval(-e * r * 0.3, -r * (0.62 + e * 0.6), r * (0.68 - e), r * (0.46 - e * 0.7)), c)
            }
            for j in 0..<Int(6 + r * 0.6) { let a = hash(j, s) * 2 * .pi, d = sqrt(hash(j, s + 30)), cx = cos(a) * d * r * 0.8, cy = -r * 0.62 + sin(a) * d * r * 0.4, z = 0.62 + r * 0.026
                for (dx, dy) in [(0.0, 0.0), (1.1, 0.5), (-0.9, 0.7), (0.1, 1.4)] { i.f(oval(cx + dx * z, cy + dy * z, z * 0.82, z * 0.82), 0xC0282C); i.f(oval(cx + (dx - 0.25) * z, cy + (dy - 0.25) * z, z * 0.34, z * 0.34), 0xF58A72) } }
        }
    }
    static let pagodaFrame = CGRect(x: -52, y: -46, width: 104, height: 48)
    static func pagoda(_ i: Ink) {
        let tile: [UInt32] = [0xA8553A, 0x6E2F22], edge: UInt32 = 0xF0C987, wall: [UInt32] = [0xF2DFB6, 0xC9A873]
        i.v(i.r(-46, -3, 92, 4, 0.6), [0xCFC6B2, 0x8F8672])
        for d in [-1.0, 1] { i.at(d * 33, -3) { i.v(i.r(-9, -9, 18, 9.4), wall); for x in [-7.0, -2.4, 2.4, 7] { i.f(i.r(x - 0.6, -9, 1.2, 9), 0x7A3424) }; i.f(i.r(-1.8, -6.6, 3.6, 6.6), 0x4A2418); roof(i, -9, 13.5, 7, tile, edge) } }
        i.at(0, -3) {
            i.v(i.r(-15, -12, 30, 12.4), wall); for x in stride(from: -14.0, through: 14, by: 5.6) { i.f(i.r(x - 0.8, -12, 1.6, 12), 0x7A3424) }; i.f(i.r(-3, -8.6, 6, 8.8), 0x4A2418); i.f(i.r(-2.2, -8, 4.4, 1.4), 0xE8B95A)
            roof(i, -12, 21, 7.4, tile, edge); i.v(i.r(-8.4, -24.4, 16.8, 5.4), wall); for x in [-6.6, -2.2, 2.2, 6.6] { i.f(i.r(x - 0.6, -24.4, 1.2, 5.4), 0x7A3424) }
            roof(i, -24.2, 14, 8.6, tile, edge); i.f(oval(0, -34.4, 1.5, 1.7), 0xF2C35A); i.s("M-5.6 -32.8 Q-7 -35.4 -4 -35.6 M5.6 -32.8 Q7 -35.4 4 -35.6", 0xF2C35A, 0.8)
        }
    }
    static let motoFrame = CGRect(x: -17, y: -26, width: 34, height: 28)
    static func lycheeMoto(_ i: Ink, _ shirt: UInt32) {
        for x in [-8.4, 8.6] { i.f(oval(x, -3.6, 3.7, 3.7), 0x1D1E20); i.f(oval(x, -3.6, 2.2, 2.2), 0xA7ADB3); i.f(oval(x, -3.6, 0.8, 0.8), 0x3A3D42) }
        i.v("M-10 -7 L-1 -8.6 L4 -6.4 L7 -13 L8.6 -13 L7.4 -5 L2 -3.4 L-6 -3.6 Z", [0x3E7FC4, 0x214E86]); i.l(7.6, -13, 5.2, -14.4, 0x2A2C30, 0.8); i.f(oval(8.8, -11.6, 1, 1.1), 0xFFF0B8)
        i.v(ribbon([(pt(-1.4, -8.6), 2.2), (pt(-0.8, -13), 2.4), (pt(-0.4, -15.6), 1.7)]), [shirt, shirt]); i.f(ribbon([(pt(-1.4, -9), 1.5), (pt(3, -8), 1.2), (pt(3.4, -3.8), 0.9)]), 0x34445A); i.f(ribbon([(pt(-0.2, -14.6), 0.9), (pt(3, -12.6), 0.7), (pt(5.4, -14), 0.6)]), 0xD9A07A)
        i.f(oval(0.4, -18, 1.7, 1.9), 0xD9A07A); Art.nonla(i, 0.2, -19.4, 0.72)
        i.v("M-14 -14.4 L-4.4 -14.4 L-5.2 -5 L-13 -5 Z", [0xD8AE6A, 0x9A713C]); for j in 0..<4 { i.l(-13.6 + Double(j) * 0.2, -12.4 + Double(j) * 2.2, -4.7 - Double(j) * 0.2, -12.4 + Double(j) * 2.2, 0x6E4C24, 0.35, 0.8) }
        for j in 0..<26 { i.f(oval(-9.2 + (hash(j, 3) - 0.5) * 10.4, -15.2 - hash(j, 4) * 3.6 * (1 - pow(abs(hash(j, 3) - 0.5) * 2, 2)), 1.05, 1.05), [0xB92328, 0xD8393A, 0xE8604F][j % 3]) }
        for j in 0..<6 { i.f(oval(-13 + Double(j) * 1.6, -15.4 - hash(j, 9) * 2.4, 1.2, 0.5), 0x4F9A45) }
    }
    static func bacgiangSky(_ i: Ink, _ L: Double) {
        i.v(range(L, 50, 0.72), [0x8FB7B4, 0xB9D4C2]); i.v(range(L, 36, 1.25), [0x5F9A86, 0x8DBB8E]); i.v(range(L, 21, 2.0), [0x3F7F52, 0x6BA557])
        for j in 0..<Int(L / 30) { let x = 40 + (L - 80) * (Double(j) + hash(j, 2) * 0.8) / Double(Int(L / 30)); lychee(i, x, 0.6 - 2.4 * hash(j, 6), (6.4 + 3 * hash(j, 3)) * taper(x, L), j) }
        for (u, r, s) in [(0.07, 15.0, 41), (0.135, 18, 42), (0.40, 17, 43), (0.455, 14, 44), (0.63, 16, 45), (0.70, 19, 46), (0.86, 17, 47), (0.925, 14, 48)] { lychee(i, u * L, 1, r, s) }
        i.at(L * 0.27, 1) { pagoda(i) }
        i.at(L * 0.785, 1, 0.92) { Art.farm(i) }
    }
    static func bacgiangGround(_ i: Ink, _ L: Double, _ H: Double) {
        i.v(i.r(0, 0, L, H), [0x5D9A4C, 0x3B7A40, 0x235433])
        for r in 0..<5 { let y = 9 + Double(r) * (H - 6) / 5, q = 4.4 + Double(r) * 0.9; var p = Path(); p.move(to: pt(0, y)); var x = 0.0; while x <= L { p.addLine(to: pt(x, y + 1.6 * sin(x * 0.012 + Double(r)))); x += 6 }; i.s(p, 0xD9B277, 1.1, 0.22)
            x = hash(r, 1) * 14; while x < L { i.f(oval(x, y + 3.6 + 1.6 * sin(x * 0.012 + Double(r)), q * 1.15, q * 0.72), 0x1E4F2B, 0.3); i.f(oval(x - 0.6, y + 2.8 + 1.6 * sin(x * 0.012 + Double(r)), q, q * 0.6), 0x6CAE52, 0.3); x += q * 3 } }
    }

    static func tokyoTower(_ i: Ink) {
        let red: UInt32 = 0xE4472E, white: UInt32 = 0xFFF4E8
        i.glow(0, -28, 34, 0xFF8A4A, 0.28)
        func half(_ y: Double) -> Double { let u = -y / 58; return 0.7 + 10.6 * pow(1 - min(1, u * 1.02), 2.1) }
        for d in [-1.0, 1] { var p = Path(), y = 1.0; p.move(to: pt(d * half(0), 1)); while y > -50 { p.addLine(to: pt(d * half(y), y)); y -= 2 }; i.s(p, red, 1.5) }
        var y = 0.0, r = 0; while y > -44 { let a = half(y), step = 2.4 + a * 0.42, b = half(y - step); let c = r % 5 == 3 ? white : red; i.l(-a, y, b, y - step, c, 0.55); i.l(a, y, -b, y - step, c, 0.55); i.l(-a, y, a, y, c, 0.6); y -= step; r += 1 }
        i.f("M-6.6 1 Q0 -9 6.6 1 L5 1 Q0 -6.4 -5 1 Z", red)
        i.v(i.r(-5.4, -23.6, 10.8, 4, 0.6), [0xFFF4E8, 0xE0C4B0]); i.f(i.r(-5, -22.4, 10, 1.3), 0xFFC861); i.v(i.r(-2.4, -42, 4.8, 2.4, 0.5), [0xFFF4E8, 0xE0C4B0]); i.l(0, -44, 0, -60, white, 0.9); i.l(0, -48, 0, -52, red, 1.1); i.l(0, -56, 0, -60, red, 0.8)
    }
    static func skytree(_ i: Ink) {
        i.v("M-4.4 1 L-1.8 -40 L1.8 -40 L4.4 1 Z", [0xF2F6FF, 0x9AA8D8]); for j in 0..<12 { let y = -Double(j) * 3.3, a = 4.4 - 2.6 * Double(j) / 12; i.l(-a, y, a * 0.9, y - 3.3, 0x7B8AC4, 0.35, 0.8); i.l(a, y, -a * 0.9, y - 3.3, 0x7B8AC4, 0.35, 0.8) }
        i.v("M-4.6 -36 L-3.4 -32.6 L3.4 -32.6 L4.6 -36 Z", [0xFFFFFF, 0xAEBBE6]); i.v("M-3.4 -45 L-2.6 -42 L2.6 -42 L3.4 -45 Z", [0xFFFFFF, 0xAEBBE6]); i.f(i.r(-4, -35.4, 8, 0.8), 0x8AF0FF); i.f(i.r(-3, -44.4, 6, 0.7), 0x8AF0FF); i.l(0, -42, 0, -61, 0xF2F6FF, 1.1)
    }
    static func torii(_ i: Ink) {
        let c: [UInt32] = [0xF05A3A, 0xB4301E]; i.v("M-9.4 1 L-8.2 -18 L-6 -18 L-6.6 1 Z", c); i.v("M9.4 1 L8.2 -18 L6 -18 L6.6 1 Z", c); i.v(i.r(-10.6, -14.6, 21.2, 1.8), c); i.v("M-14 -21.6 Q0 -18.4 14 -21.6 L13 -17.6 Q0 -16.2 -13 -17.6 Z", [0x3A2430, 0x20141C]); i.v("M-13 -18.4 Q0 -16.6 13 -18.4 L12.4 -16.6 Q0 -15.2 -12.4 -16.6 Z", c); i.f(i.r(-1.4, -17, 2.8, 3.4), 0xF2C35A); i.f(i.r(-10, -1.4, 4, 2.4), 0x3A2430); i.f(i.r(6, -1.4, 4, 2.4), 0x3A2430)
    }
    static func fivestorey(_ i: Ink) {
        i.f(i.r(-10, -2, 20, 3), 0x5A4A5E)
        for j in 0..<5 { let y = -2 - Double(j) * 8, W = 7.4 - Double(j) * 0.9; i.v(i.r(-W, y - 5.4, W * 2, 5.6), [0xE0503A, 0x9C2A22]); windows(i, -W + 0.6, y - 4.2, W * 2 - 1.2, 3.4, 2.6, 9, 1.3, 2.4, [0xFFE0A0], 1, j); roof(i, y - 5, W + 5.4, 3.4, [0x4E4A78, 0x2A2850], 0xE8C9A0) }
        i.l(0, -44, 0, -52, 0xF2C35A, 0.9); for j in 0..<4 { i.l(-1.2, -45.6 - Double(j) * 1.4, 1.2, -45.6 - Double(j) * 1.4, 0xF2C35A, 0.5) }
    }
    static let bulletFrame = CGRect(x: -188, y: -14, width: 192, height: 16)
    static func bullet(_ i: Ink) {
        for n in 0..<4 { i.at(-46 * Double(n), 0) {
            let p = n == 0 ? SVG.path("M-45 -1 L-45 -12.4 L-22 -12.4 C-12 -12.4 -4 -6.6 0.6 -2.6 C1.4 -1.8 0.8 -1 -0.4 -1 Z") : i.r(-45, -12.4, 44.4, 11.4, 0.6)
            i.v(p, [0xFFFFFF, 0xF0F3F8, 0xB9C2D2]); i.clip(p) { i.f(i.r(-46, -5.4, 48, 1.7), 0x2456B8); i.f(i.r(-46, -3.2, 48, 0.6), 0x2456B8); for q in 0..<(n == 0 ? 5 : 10) { i.f(i.r(-43 + Double(q) * 4.3, -9.8, 2.7, 2.5, 0.6), 0x243A5E); i.f(i.r(-43 + Double(q) * 4.3, -9.8, 2.7, 1, 0.5), 0x9AC8F0, 0.7) } }
            if n == 0 { i.f("M-14.4 -10.8 L-9 -8.8 L-12 -8 L-15.4 -9 Z", 0x243A5E); i.f(oval(-4, -4.4, 1.1, 0.7), 0xFFF4B0) }; i.f(i.r(-41, -1.4, 10, 1.6, 0.6), 0x3A4256); i.f(i.r(-14, -1.4, 9, 1.6, 0.6), 0x3A4256)
        } }
    }
    static func tokyoSky(_ i: Ink, _ L: Double) {
        i.f(oval(L * 0.345, -33, 27, 27), 0xFF7A66, 0.9)
        i.at(L * 0.3, 1, 1.12) {
            let f = SVG.path("M-104 0 C-62 -7 -34 -30 -13 -46 C-9 -48 -5 -46.6 -2 -47.4 C3 -48.4 8 -48 12 -46 C34 -30 62 -7 104 0 Z"); i.v(f, [0x8E88C8, 0x9F8AC0, 0xD9A4BE])
            i.clip(f) { i.f("M-40 -50 L40 -50 L30 -31 L24 -35 L18 -26 L11 -34 L4 -24 L-3 -34 L-10 -27 L-16 -35 L-24 -27 L-30 -31 Z", 0xFFFFFF, 0.96); i.f("M12 -48 L40 -26 L30 -31 L24 -35 L18 -26 L13 -34 Z", 0xC9CBF0, 0.7) }
        }
        var x = 26.0, n = 0; while x < L - 42 { let w = 10 + 9 * hash(n, 1), H = (12 + 22 * hash(n, 2)) * taper(x, L); block(i, x, w, H, [[0x6A62A6, 0x3A3570], [0x574F92, 0x2F2B60], [0x7C6CAE, 0x433A78]][n % 3], [0xFFE3A0, 0xFFC6D6, 0xBDEBFF], 0.5, n, top: n % 4); if n % 5 == 2 { i.l(x + w / 2, -H, x + w / 2, -H - 5, 0x7C6CAE, 0.6); i.f(oval(x + w / 2, -H - 5, 0.8, 0.8), 0xFF5A5A) }; x += w + 0.6 + 4 * hash(n, 3); n += 1 }
        i.at(L * 0.565, 1) { tokyoTower(i) }; i.at(L * 0.82, 1) { skytree(i) }; i.at(L * 0.7, 1, 1.02) { fivestorey(i) }; i.at(L * 0.16, 1) { torii(i) }
        let pink: [UInt32] = [0xE07FA2, 0xF5A6BF, 0xFFD3DF]; for (u, H, s) in [(0.06, 24.0, 3), (0.115, 30, 4), (0.205, 26, 5), (0.45, 25, 6), (0.485, 20, 7), (0.65, 28, 8), (0.75, 24, 9), (0.89, 30, 10), (0.945, 23, 11)] { blossom(i, L * u, H, s, pink) }
        i.v(i.r(24, -1.6, L - 48, 3, 1), [0xC9C4DC, 0x7A749E])
    }
    static func tokyoGround(_ i: Ink, _ L: Double, _ H: Double) {
        i.v(i.r(0, 0, L, H), [0x4B437E, 0x2E2C5C, 0x1A1B3E]); let q = 15.0; var y = 8.0, r = 0
        while y < H + q { var x = r % 2 == 0 ? 0 : q; while x < L + q { for z in 1...3 { i.s(Path { $0.addArc(center: pt(x, y + q * 0.6), radius: q * Double(z) / 3, startAngle: .degrees(180), endAngle: .degrees(360), clockwise: false) }, 0xF5B8D0, 0.6, 0.11) }; x += q * 2 }; y += q * 0.62; r += 1 }
    }

    static func sands(_ i: Ink) {
        for d in [-24.0, 0, 24] { i.at(d, 0) { let p = SVG.path("M-8.6 1 L-4.6 -39 L5.6 -39 L7.4 1 Z"); i.v(p, [0xF6EFE0, 0xBFC6C4]); i.clip(p) { for j in 0..<13 { i.f(i.r(-10, -37.6 + Double(j) * 3, 20, 1.5), 0x4F8C9E, 0.75) }; i.l(0.2, -39, -0.8, 1, 0xF6EFE0, 1.3); i.f("M-0.8 1 L-4 -12 L-8.6 1 Z", 0x2F5F70, 0.7) } } }
        i.v("M-41 -43.6 C-36 -39 -30 -38.4 -20 -38.4 L28 -38.4 C36 -38.8 43 -41 48 -45.4 L46 -45.8 C30 -43.4 -26 -43.2 -41 -43.6 Z", [0xFFFFFF, 0xB6C0C2])
        for j in 0..<14 { i.f(oval(-32 + Double(j) * 5.2, -44.8, 2.2, 1.7), j % 2 == 0 ? 0x3E8C54 : 0x62AE5E) }; i.l(-38, -42.4, 42, -43, 0x5FE0F0, 0.6)
    }
    static func supertree(_ i: Ink, _ H: Double, _ s: Int) {
        i.glow(0, -H, H * 0.55, 0xE08AF0, 0.22); i.v("M-2.6 1 C-1.6 \(-H * 0.4) -1.8 \(-H * 0.6) -3 \(-H * 0.74) L3 \(-H * 0.74) C1.8 \(-H * 0.6) 1.6 \(-H * 0.4) 2.6 1 Z", [0x9A4C94, 0x3F7A4A])
        for j in 0..<11 { let a = (Double(j) - 5) / 5, x = a * H * 0.42; i.s("M\(a * 2.2) \(-H * 0.62) Q\(a * H * 0.16) \(-H * 0.86) \(x) \(-H * (1.0 - 0.06 * a * a))", j % 2 == 0 ? 0xC86AC8 : 0x8E5AC0, 0.6) }
        i.s("M\(-H * 0.42) \(-H * 0.94) Q0 \(-H * 1.07) \(H * 0.42) \(-H * 0.94)", 0xF2A8F0, 0.9); i.s("M\(-H * 0.27) \(-H * 0.88) Q0 \(-H * 0.97) \(H * 0.27) \(-H * 0.88)", 0xE08AF0, 0.5)
        for j in 0..<22 { i.f(oval((hash(j, s) - 0.5) * 4, -H * 0.7 * hash(j, s + 1), 0.9, 0.9), j % 3 == 0 ? 0xF29AD0 : 0x5FB65A) }
    }
    static let merlionFrame = CGRect(x: -12, y: -34, width: 26, height: 36)
    static func merlion(_ i: Ink) {
        let c: [UInt32] = [0xFFFFFF, 0xD3DAD8]; i.v(i.r(-8, -3.6, 15, 4.6, 0.8), [0xDCE4E2, 0x94A6A8]); i.v("M-5 -3.4 C-9.4 -9 -8.4 -17 -4.6 -21 L3.4 -20 C5.6 -14 4.6 -8 1.4 -3.4 Z", c)
        for r in 0..<5 { for q in 0..<4 { i.s("M\(-6 + Double(q) * 2.6 + Double(r % 2)) \(-6 - Double(r) * 2.8) q1.2 1.8 2.4 0", 0x9FB0B2, 0.4) } }; i.v("M-5.6 -4 C-11 -4.6 -11.6 -9 -10 -12.6 C-8.6 -9.4 -7.6 -8.4 -5.4 -7 Z", c)
        for j in 0..<9 { let a = 0.7 + Double(j) * 0.5; i.f(oval(-1.6 + cos(a) * 5.4, -25 - sin(a) * 5, 2.4, 2.6), j % 2 == 0 ? 0xE4EAE8 : 0xF7FAF9) }
        i.v(oval(-0.4, -25, 5.2, 5.4), c); i.f(poly([(2.4, -26.6), (6.6, -24.6), (5.8, -22.8), (2, -21.6)]), 0xEEF3F1); i.f(oval(2.2, -26.6, 0.7, 0.8), 0x3C4E54); i.f(poly([(3.6, -23.8), (6, -23.6), (3.8, -22.4)]), 0x58707A); i.f(oval(-3.4, -29.4, 1.3, 1.5), 0xE4EAE8)
    }
    static let flyerFrame = CGRect(x: -23, y: -23, width: 46, height: 46)
    static func wheel(_ i: Ink, _ R: Double, _ rim: UInt32, _ spoke: UInt32, _ cab: [UInt32], _ n: Int) {
        i.s(oval(0, 0, R, R), rim, 1.1); i.s(oval(0, 0, R - 2.2, R - 2.2), rim, 0.5, 0.8); for j in 0..<n { let a = Double(j) / Double(n) * 2 * .pi; i.l(0, 0, cos(a) * R, sin(a) * R, spoke, 0.28, 0.8); i.f(oval(cos(a) * (R + 1.1), sin(a) * (R + 1.1), 1.35, 1.35), cab[j % cab.count]) }; i.f(oval(0, 0, 1.7, 1.7), rim)
    }
    static func lotusMuseum(_ i: Ink) {
        for (a, l) in [(-1.25, 17.0), (-0.85, 20), (-0.42, 22), (0, 23), (0.42, 22), (0.85, 20), (1.25, 17)] { let x = sin(a) * l, y = -cos(a) * l * 0.9; i.v("M\(-2 + a * 3) 1 Q\(x * 0.4 - 3.4) \(y * 0.4) \(x - 1.6) \(y) L\(x + 1.6) \(y) Q\(x * 0.4 + 3.4) \(y * 0.4) \(2 + a * 3) 1 Z", [0xFFFFFF, 0xC2D0D2]); i.f(oval(x, y, 1.6, 0.7), 0x3F7C90) }
    }
    static func singaporeSky(_ i: Ink, _ L: Double) {
        i.v(range(L, 17, 1.7), [0x4F9A78, 0x2F7360])
        let glass: [[UInt32]] = [[0x9CD0D8, 0x3F7F94], [0xBBDCDc, 0x5A93A0], [0x7FB6CC, 0x2F6A88], [0xD6E2DC, 0x7FA6A6]]
        for (a, b, m) in [(0.075, 0.27, 44.0), (0.66, 0.79, 38)] { var x = L * a, n = Int(a * 100); while x < L * b { let u = (x - L * a) / (L * (b - a)), w = 9 + 8 * hash(n, 4), H = m * (0.35 + 0.65 * sin(u * .pi)) * (0.72 + 0.42 * hash(n, 5)); block(i, x, w, H, glass[n % 4], [0xF6FBF4, 0xFFE9B0], 0.62, n, top: n % 4); x += w + 0.8; n += 1 } }
        i.at(L * 0.46, 1, 1.08) { sands(i) }; i.at(L * 0.565, 1) { lotusMuseum(i) }
        i.s("M\(L * 0.85 - 9) 1 L\(L * 0.85) -26 L\(L * 0.85 + 9) 1", 0xE8F0EE, 1.4)
        for (u, H, s) in [(0.325, 40.0, 1), (0.352, 30, 2), (0.3, 27, 3), (0.375, 22, 4), (0.61, 26, 5), (0.625, 34, 6)] { i.at(L * u, 1) { supertree(i, H, s) } }
        for (u, H, d) in [(0.055, 27.0, 3.0), (0.285, 22, -3), (0.545, 22, 2), (0.645, 26, -3), (0.805, 26, 3), (0.9, 28, -2), (0.94, 22, 3)] { i.at(L * u, 1) { Art.palm(i, H, d) } }
        for j in 0..<Int(L / 13) { let x = 28 + (L - 56) * Double(j) / Double(Int(L / 13)); Art.bush(i, x, 0.6, 2.6 + 1.6 * hash(j, 8), j) }
        i.at(L * 0.71, 0) { merlion(i) }
        i.v(i.r(24, -1.4, L - 48, 2.8, 1), [0xF0EBDD, 0xA8B4AE])
    }

    static func bigBen(_ i: Ink) {
        let st: [UInt32] = [0xE8C88A, 0xA9824C]; i.v(i.r(-5, -38, 10, 39), st); for x in [-4.4, -2.2, 0, 2.2, 4.4] { i.l(x, -37, x, 1, 0x7E5E34, 0.4, 0.7) }; for j in 0..<6 { i.l(-5, -4 - Double(j) * 5.4, 5, -4 - Double(j) * 5.4, 0x7E5E34, 0.5, 0.7) }
        i.v(i.r(-6.4, -47, 12.8, 10.4, 0.4), st); i.f(oval(0, -41.8, 4, 4), 0x5C4526); i.f(oval(0, -41.8, 3.5, 3.5), 0xFFF9E2); for j in 0..<12 { let a = Double(j) / 12 * 2 * .pi; i.l(cos(a) * 2.8, -41.8 + sin(a) * 2.8, cos(a) * 3.3, -41.8 + sin(a) * 3.3, 0x3A2E1E, 0.35) }; i.l(0, -41.8, 0, -44.4, 0x3A2E1E, 0.5); i.l(0, -41.8, 1.8, -40.8, 0x3A2E1E, 0.6)
        i.v("M-6.6 -47 L-3.6 -52 L3.6 -52 L6.6 -47 Z", [0x5E7378, 0x35484E]); i.v(i.r(-3.2, -54.4, 6.4, 2.6), st); i.v("M-3.8 -54.4 L0 -62 L3.8 -54.4 Z", [0x5E7378, 0x35484E]); i.l(0, -61, 0, -63.4, 0xF2C35A, 0.7); for d in [-1.0, 1] { i.v("M\(d * 6.4 - 0.7) -46.6 L\(d * 6.4) -51 L\(d * 6.4 + 0.7) -46.6 Z", st) }
    }
    static func parliament(_ i: Ink) {
        let st: [UInt32] = [0xDDBB7E, 0x9C7643]; i.v(i.r(-58, -17, 116, 18), st); for j in 0..<29 { let x = -56 + Double(j) * 4; i.arch(x - 0.9, -9, 1.8, 5, 0x5A4426); i.f(i.r(x - 0.9, -6.6, 1.8, 5, 0.3), 0x5A4426); i.l(x + 2, -17, x + 2, 1, 0x7E5E34, 0.4, 0.7); i.v("M\(x + 1.3) -16.6 L\(x + 2) -20.6 L\(x + 2.7) -16.6 Z", st) }
        i.v("M-58 -17 L-55 -21 L55 -21 L58 -17 Z", [0x5E7378, 0x42565C]); i.at(-49, 0) { i.v(i.r(-7, -34, 14, 35), st); for x in [-4.0, 0, 4] { i.arch(x - 1, -18, 2, 11, 0x5A4426); i.f(i.r(x - 1, -14, 2, 10, 0.3), 0x5A4426) }; for d in [-6.4, 6.4] { i.v("M\(d - 1.1) -33 L\(d) -41 L\(d + 1.1) -33 Z", st) }; i.l(0, -34, 0, -45, 0x5A4426, 0.6); i.f("M0 -45 L6.4 -44 L6 -41.4 L0 -41.8 Z", 0x2A4A9C); i.l(0, -43.3, 6, -42.8, 0xFFFFFF, 0.9); i.l(0, -43.3, 6, -42.8, 0xD8322E, 0.45); i.l(2.8, -44.6, 2.8, -41.6, 0xD8322E, 0.6) }
        i.at(4, 0) { i.v(i.r(-4, -28, 8, 12), st); i.v("M-4.6 -28 L0 -41 L4.6 -28 Z", [0x5E7378, 0x35484E]) }
    }
    static func towerBridge(_ i: Ink) {
        let st: [UInt32] = [0xE6DCC4, 0x9E947E], blue: UInt32 = 0x5FA3CC
        i.s("M-27 -29 Q-44 -8 -66 -5", blue, 1.6); i.s("M27 -29 Q44 -8 66 -5", blue, 1.6); for j in 0..<8 { let u = Double(j + 1) / 9, y = -29 + 24.6 * (2 * u - u * u); for d in [-1.0, 1] { i.l(d * (27 + 39 * u), y, d * (27 + 39 * u), -3, 0xBFDCEA, 0.5) } }
        i.f(i.r(-66, -3.6, 132, 2.2), blue); i.f(i.r(-66, -1.6, 132, 0.8), 0xE8F2F6); i.f(i.r(-27, -30, 54, 1.8), blue); i.f(i.r(-27, -26.4, 54, 1.4), blue); for j in 0..<10 { i.l(-20 + Double(j) * 4.4, -28.6, -17.8 + Double(j) * 4.4, -26.2, 0xE8F2F6, 0.5) }
        for x in [-22.0, 22] { i.at(x, 0) { i.v(i.r(-8.4, -1.6, 16.8, 2.8, 0.8), [0xB4A98E, 0x7E745C]); i.v(i.r(-6, -36, 12, 36.4), st); i.arch(-3.4, -3.4, 6.8, 9.4, 0x5F5A4C); for y in [-19.0, -26, -32.6] { for q in [-3.2, 0, 3.2] { i.f(i.r(q - 0.8, y, 1.6, 3.4, 0.6), 0x5F5A4C) } }; i.l(-6, -21.4, 6, -21.4, 0xFFFFFF, 0.5, 0.7); i.v("M-5 -36 L0 -49 L5 -36 Z", [0x6E8088, 0x44565E]); for d in [-5.4, 5.4] { i.v(i.r(d - 1.3, -39, 2.6, 5), st); i.v("M\(d - 1.5) -39 L\(d) -45 L\(d + 1.5) -39 Z", [0x6E8088, 0x44565E]) }; i.f(oval(0, -49.4, 0.8, 0.8), 0xF2C35A) } }
    }
    static func stPaul(_ i: Ink) {
        let st: [UInt32] = [0xEFEADD, 0xAAA898]; i.v(i.r(-22, -12, 44, 13), st); for j in 0..<10 { i.arch(-20 + Double(j) * 4.2, -2, 2, 6, 0x6E7278) }; for d in [-1.0, 1] { i.v(i.r(d * 18 - 3, -22, 6, 11), st); i.v("M\(d * 18 - 3.2) -22 Q\(d * 18) -30 \(d * 18 + 3.2) -22 Z", [0x9FB0B4, 0x6E8084]) }; i.v("M-9 -12 L0 -17 L9 -12 Z", st)
        i.v(i.r(-9, -25, 18, 9), st); for j in 0..<8 { i.l(-8 + Double(j) * 2.3, -24, -8 + Double(j) * 2.3, -17, 0x7E8280, 0.6) }; i.v("M-9.4 -25 C-9 -40 9 -40 9.4 -25 Z", [0xB9C8CA, 0x72868C]); for x in [-5.0, 0, 5] { i.s("M\(x) -25 Q\(x * 0.9) -32 \(x * 0.3) -36", 0x5E7278, 0.4) }; i.v(i.r(-1.6, -41, 3.2, 5), st); i.l(0, -41, 0, -46, 0xF2C35A, 0.8); i.l(-1.3, -44.4, 1.3, -44.4, 0xF2C35A, 0.6)
    }
    static let busFrame = CGRect(x: -17, y: -24, width: 34, height: 26)
    static func bus(_ i: Ink) {
        i.v(i.r(-15.6, -21.6, 31.2, 19, 2.2), [0xF0443A, 0xD02A24, 0xA41A1A]); for y in [-19.4, -11.4] { for q in 0..<6 { i.v(i.r(-13.6 + Double(q) * 4.5, y, 3.8, 4.4, 0.5), [0xE8F6FF, 0x7FA6BC]) }; i.v(i.r(13.4, y, 2.2, 4.4, 0.5), [0xE8F6FF, 0x7FA6BC]) }; i.f(i.r(-15.6, -13.6, 31.2, 1), 0xFFE9C8); i.f(i.r(-10, -14.4, 17, 2.4, 0.4), 0x1E2126); i.f(i.r(-8.6, -13.7, 14.2, 1, 0.3), 0xFFD66A, 0.85)
        for x in [-9.4, 9] { i.f(oval(x, -2.6, 3, 3), 0x1B1C1F); i.f(oval(x, -2.6, 1.5, 1.5), 0xB9BEC4) }; i.f(oval(15.2, -5, 0.8, 1), 0xFFF4B0); i.l(-15, -21, 15, -21, 0xFFFFFF, 0.5, 0.6)
    }
    static let cabFrame = CGRect(x: -13, y: -14, width: 26, height: 16)
    static func cab(_ i: Ink) { i.v("M-11.6 -3 L-11.6 -7 C-10 -8 -8 -8 -6.6 -8.2 C-5 -12 -3 -12.4 0 -12.4 C4 -12.4 5 -11 6.4 -8 C9 -7.8 11.4 -7.4 11.8 -5 L11.8 -3 Z", [0x3A3D44, 0x15161A]); i.v("M-5.4 -8.2 C-4.2 -11 -3 -11.4 -0.6 -11.4 L-0.6 -8.2 Z", [0xDCEBF4, 0x87A2B4]); i.v("M0.4 -11.4 C3 -11.4 4 -10.4 5 -8.2 L0.4 -8.2 Z", [0xDCEBF4, 0x87A2B4]); i.f(i.r(-2, -13.6, 4, 1.4, 0.4), 0xFFC24A); for x in [-7.0, 7] { i.f(oval(x, -2.6, 2.5, 2.5), 0x0E0F11); i.f(oval(x, -2.6, 1.2, 1.2), 0xB9BEC4) }; i.f(oval(11.2, -5.6, 0.8, 0.8), 0xFFF4B0) }
    static func phoneBox(_ i: Ink) { i.v(i.r(-3.4, -15, 6.8, 16, 0.5), [0xE8392F, 0xA81C1C]); i.v("M-3.8 -14.6 Q0 -18.4 3.8 -14.6 Z", [0xF0443A, 0xB42220]); i.f(i.r(-2.8, -14, 5.6, 1.3), 0xFFF6E0); for q in 0..<4 { for z in 0..<3 { i.f(i.r(-2.6 + Double(z) * 1.8, -11.8 + Double(q) * 2.7, 1.5, 2.2), 0xDCEEF4) } } }
    static func londonSky(_ i: Ink, _ L: Double) {
        var x = 28.0, n = 0; while x < L - 44 { let w = 9 + 10 * hash(n, 21), H = (9 + 14 * hash(n, 22)) * taper(x, L); block(i, x, w, H, [[0xA9B6C0, 0x6F7F8C], [0xC2B8AE, 0x857A72], [0x9AA8B6, 0x5F6F7E], [0xB08A78, 0x78584A]][n % 4], [0xFFF0C0, 0xE8F2F6], 0.5, n + 60, top: n % 3); if n % 3 == 0 { i.f(i.r(x + w * 0.3, -H - 2.6, 2.4, 3), 0x8A5A48) }; x += w + 0.6; n += 1 }
        i.at(L * 0.545, 0) { i.v("M-8.6 1 L-0.8 -58 L0.2 -53 L1 -60 L8.6 1 Z", [0xE8F4FA, 0x9CC0D2, 0x6F97AC]); i.l(-0.4, -52, -2.6, 1, 0xFFFFFF, 0.6, 0.7); for j in 0..<13 { let y = -4 - Double(j) * 3.8, a = 8 * (1 + y / 60); i.l(-a, y, a, y, 0x4F7E96, 0.3, 0.6) } }
        i.at(L * 0.6, 0) { i.v("M-6 1 C-9 -16 -5 -34 0 -38 C5 -34 9 -16 6 1 Z", [0xBFE0E4, 0x4F8494]); for j in -3...3 { i.s("M\(Double(j) * 2) 1 Q\(Double(j) * 3 + 4) -18 0 -38", 0x24505E, 0.4, 0.8) } }
        i.at(L * 0.435, 1, 0.98) { stPaul(i) }; i.at(L * 0.18, 1) { parliament(i) }; i.at(L * 0.18 + 66, 1) { bigBen(i) }; i.at(L * 0.755, 1, 1.05) { towerBridge(i) }
        i.s("M\(L * 0.335 - 10) 1 L\(L * 0.335) -29 L\(L * 0.335 + 10) 1", 0xEAF1F5, 1.3)
        for (u, H, s) in [(0.075, 22.0, 5), (0.1, 17, 6), (0.375, 19, 7), (0.49, 17, 8), (0.64, 18, 9), (0.88, 22, 11), (0.915, 17, 12)] { Art.tree(i, L * u, H, s, [0x4A6B3C, 0x6A8A4A, 0x98AC5E]) }
        for u in [0.385, 0.505, 0.655] { i.at(L * u, 0) { phoneBox(i) } }; for u in [0.29, 0.41, 0.47, 0.58, 0.67, 0.86] { i.at(L * u, 0, 0.42) { Art.lamp(i) } }
        i.v(i.r(24, -1.6, L - 48, 3.4, 1), [0xE4DFD2, 0x8E8A80]); for j in 0..<Int((L - 60) / 6) { i.l(30 + Double(j) * 6, -1.2, 30 + Double(j) * 6, 1.4, 0x6E6A60, 0.3, 0.6) }
    }

    static func pearl(_ i: Ink) {
        i.glow(0, -30, 36, 0xFF5FA8, 0.35); for d in [-1.0, 1] { i.v("M\(d * 11 - 0.8) 1 L\(d * 2 - 0.8) -14 L\(d * 2 + 0.8) -14 L\(d * 11 + 0.8) 1 Z", [0xE8DCF2, 0x8E84B8]) }
        for x in [-2.4, 0, 2.4] { i.v(i.r(x - 0.8, -44, 1.6, 45), [0xF2E8F8, 0x9E92C4]) }
        for (y, r) in [(-14.0, 6.8), (-39, 4.6), (-48.4, 2)] { i.v(oval(0, y, r, r), [0xFFB6D8, 0xF0468E, 0x8A1E62]); i.clip(oval(0, y, r, r)) { for q in -4...4 { i.l(-8, y + Double(q) * r * 0.24, 8, y + Double(q) * r * 0.24, 0xFFE6F2, 0.3, 0.6) } }; i.f(oval(-r * 0.36, y - r * 0.4, r * 0.24, r * 0.2), 0xFFFFFF, 0.9) }
        for y in [-22.0, -26, -30] { i.f(oval(0, y, 1.7, 1.5), 0x62D9FF) }; i.l(0, -50, 0, -62, 0xF2E8F8, 0.9)
    }
    static func bund(_ i: Ink, _ w: Double, _ H: Double, _ s: Int) {
        let st: [UInt32] = [0xFFDFA0, 0xC98A4E]; i.v(i.r(0, -H, w, H + 1), st); i.f(i.r(-0.8, -H - 1.2, w + 1.6, 1.6), 0xFFEBC0); i.f(i.r(0, -5.4, w, 0.7), 0x8A5A34, 0.6)
        let n = max(2, Int(w / 4)); for q in 0..<n { let x = (Double(q) + 0.5) * w / Double(n); i.arch(x - 0.9, 0, 1.8, 4, 0x6E3E24); var y = -H + 2.4; while y < -8 { i.f(i.r(x - 0.8, y, 1.6, 2.4), 0xFFF6CC); y += 4 } }
        if s % 4 == 0 { i.v(i.r(w / 2 - 3, -H - 8, 6, 7), st); i.f(oval(w / 2, -H - 5, 1.8, 1.8), 0xFFF9E2); i.s(oval(w / 2, -H - 5, 1.8, 1.8), 0x6E3E24, 0.4); i.v("M\(w / 2 - 3.6) \(-H - 8) L\(w / 2) \(-H - 13.4) L\(w / 2 + 3.6) \(-H - 8) Z", [0x4FA08E, 0x2A6A60]) }
        if s % 4 == 2 { i.v("M\(w / 2 - 5) \(-H - 1) C\(w / 2 - 5) \(-H - 9) \(w / 2 + 5) \(-H - 9) \(w / 2 + 5) \(-H - 1) Z", [0xFFF0C8, 0xC99A5E]); i.l(w / 2, -H - 7, w / 2, -H - 11, 0xF2C35A, 0.7) }
        if s % 4 == 3 { i.v("M\(w / 2 - 4) \(-H) L\(w / 2) \(-H - 10) L\(w / 2 + 4) \(-H) Z", [0x4FA08E, 0x2A6A60]) }
    }
    static let junkFrame = CGRect(x: -22, y: -28, width: 44, height: 32)
    static func junk(_ i: Ink) {
        i.v("M-18 -4 L18 -5.6 L13 2 L-13 2 Z", [0x9A5A34, 0x4A2618]); i.l(-17, -3.4, 17, -4.8, 0xF2C35A, 0.6); for (x, H, W) in [(-7.0, 17.0, 9.0), (5, 22, 12)] { i.l(x, -4, x, -H - 4.6, 0x4A2618, 0.9); i.v("M\(x - W * 0.45) -6 L\(x - W * 0.3) \(-H - 2) L\(x + W * 0.2) \(-H - 4) Q\(x + W * 0.72) \(-H * 0.6) \(x + W * 0.55) -6 Z", [0xF0523C, 0xA82424]); for q in 1..<5 { let y = -6 - Double(q) * (H - 3) / 5; i.l(x - W * 0.42, y, x + W * 0.55, y - 0.8, 0x6A1616, 0.4) } }
        i.v(i.r(-14, -8, 6, 4), [0xC98A4E, 0x7A4426]); for x in [-12.0, 12, 15] { i.glow(x, -6.6, 5, 0xFFC861, 0.6); i.f(oval(x, -6.6, 1, 1.2), 0xFF6A3C) }
    }
    static func thuonghaiSky(_ i: Ink, _ L: Double) {
        var x = L * 0.43, n = 0; while x < L - 46 { let w = 9 + 8 * hash(n, 31), u = (x - L * 0.43) / (L * 0.57), H = (15 + 20 * hash(n, 32)) * (0.45 + 0.55 * sin(min(1, u * 1.05) * .pi)); block(i, x, w, H, [[0x5A4AA0, 0x2A2360], [0x3E5AA8, 0x1E2A62], [0x6E4A9C, 0x35235E]][n % 3], [0xFFE3A0, 0x8AE8FF, 0xFF9ACB], 0.6, n + 90, top: n % 4); if n % 3 == 1 { i.f(i.r(x, -H, w, 0.8), [0xFF5FA8, 0x62D9FF, 0xFFC861][n % 9 / 3]) }; x += w + 0.7; n += 1 }
        x = 34; n = 0; while x < L * 0.4 { let w = 17 + 13 * hash(n, 35), H = (13 + 8 * hash(n, 36)) * taper(x, L * 2, 90); i.at(x, 0) { bund(i, w, H, n) }; x += w + 1.4; n += 1 }
        i.at(L * 0.565, 0) { pearl(i) }
        i.at(L * 0.665, 0) { let p = SVG.path("M-7 1 C-8 -20 -7 -46 -2 -61 C1.6 -63 4 -60 4.6 -57 C7.6 -40 8 -16 7 1 Z"); i.glow(0, -34, 30, 0x62D9FF, 0.25); i.v(p, [0xD2F2FF, 0x5F9AD8, 0x2C3F8E]); i.clip(p) { for j in 0..<22 { i.s("M-9 \(-Double(j) * 2.9) Q0 \(-Double(j) * 2.9 + 1.4) 9 \(-Double(j) * 2.9 - 1)", 0xEAFBFF, 0.35, 0.55) }; i.s("M-3 1 C2 -18 -5 -40 2 -62", 0xFFFFFF, 1, 0.8) } }
        i.at(L * 0.705, 0) { let p = SVG.path("M-6.4 1 L-5.4 -54 L5.4 -54 L6.4 1 Z"); i.v(p, [0xB6C6F8, 0x4A5CB4, 0x272C6C]); i.clip(p) { windows(i, -6, -44, 12, 44, 2, 2.6, 1.3, 1.1, [0xEAF4FF, 0xFFE3A0], 0.7, 8) }; i.f("M-3 -52 L3 -52 L2.2 -46 L-2.2 -46 Z", 0x1A1A48) }
        i.at(L * 0.742, 0) { for j in 0..<6 { let W = 6.6 - Double(j) * 0.8, y = -Double(j) * 7.4; i.v(i.r(-W, y - 7.8, W * 2, 8.8), [0xFFE7B0, 0xB98A5E]); windows(i, -W, y - 7, W * 2, 6.6, 1.9, 2.4, 1, 1.2, [0xFFFBE8], 0.8, j); i.f(i.r(-W - 0.8, y - 8.4, W * 2 + 1.6, 1), 0xFFF3CC) }; i.v("M-2 -45 L0 -56 L2 -45 Z", [0xFFF3CC, 0xD8A868]) }
        for j in 0..<Int(L / 11) { let q = 26 + (L - 52) * Double(j) / Double(Int(L / 11)); Art.bush(i, q, 0.6, 1.9 + hash(j, 5), j, [0x24486A, 0x2E6A78, 0x4E9A8C]) }
        i.v(i.r(24, -1.2, L - 48, 2.6, 1), [0xFFD9A0, 0x8A5A8E])
    }
}

extension Art {
    static func wide(_ g: GraphicsContext, _ key: String, _ frame: CGRect, _ x: Double, _ y: Double, _ z: Double, keep: Bool, _ paint: (Ink) -> Void) {
        if keep { put(g, key, frame, x, y, z, paint); return }
        let img = Image(decorative: once(frame, z * 2, paint), scale: 1)
        g.scoped { l in l.translateBy(x: x, y: y); l.scaleBy(x: z, y: z); l.draw(img, in: frame) }
    }
}

extension Pen {
    func mural(_ id: ThemeID) {
        let L = w / k, H = h / k, V = Mural.span(L), d = Mural.shift(id, L), tag = "\(id.rawValue)\(Int(L))-\(Int(H))", r = Mural.rim(id)
        inside { l in Art.wide(l, tag + "in", CGRect(x: d, y: 0, width: L, height: H), -d * k, top, k, keep: small) { Mural.ground(id, $0, V, H) } }
        rim(r.0, r.1, r.2)
        if live, id == .singapore || id == .london {
            let isLondon = id == .london, u = isLondon ? 0.335 : 0.85
            g.withCGContext { c in
                c.translateBy(x: (u * V - d) * k, y: top - (isLondon ? 30 : 27) * k); c.scaleBy(x: k, y: k)
                if isLondon { Mural.wheel(Ink(c: c), 24, 0xFFFFFF, 0xDCE6EC, [0xCFE4F0, 0x8FB4CC], 32) } else { Mural.wheel(Ink(c: c), 21, 0xF4FAFA, 0xDCE8EA, [0x4FA0B8, 0xE8F4F6], 28) }
            }
        }
        Art.wide(g, tag + "up", CGRect(x: d, y: -64, width: L, height: 67), -d * k, top, k, keep: small) { Mural.sky(id, $0, V) }
    }

    func thanchi() {
        let L = w / k, H = h / k, V = Mural.span(L), d = (V - L) * 0.62, tag = "thanchi\(Int(L))-\(Int(H))"
        inside { l in Art.wide(l, tag + "in", CGRect(x: d, y: 0, width: L, height: H), -d * k, top, k, keep: small) { Sketch.shade($0, V, H) } }
        rim(0x4A4742, 0.55, 0.9)
        Art.wide(g, tag + "up", CGRect(x: d, y: -64, width: L, height: 67), -d * k, top, k, keep: small) { Sketch.scene($0, V) }
    }
}

enum Sketch {
    static let lead: UInt32 = 0x3B3936, paper: UInt32 = 0xFBF8F1

    static func stroke(_ i: Ink, _ p: [CGPoint], _ w: Double, _ a: Double, _ s: Int) {
        guard p.count > 1 else { return }
        for pass in 0..<2 {
            let o = pass == 0 ? 0.0 : 0.5; var q = Path()
            for (n, z) in p.enumerated() { let j = pt(z.x + (hash(n / 3, s + pass) - 0.5) * o * 1.6, z.y + (hash(n / 3, s + pass + 9) - 0.5) * o * 1.6); if n == 0 { q.move(to: j) } else { q.addLine(to: j) } }
            i.s(q, lead, pass == 0 ? w : w * 0.55, pass == 0 ? a : a * 0.45)
        }
    }
    static func mark(_ i: Ink, _ x: Double, _ y: Double, _ x2: Double, _ y2: Double, _ w: Double, _ a: Double) {
        let b = (x2 - x) * 0.06, m = pt((x + x2) / 2 - (y2 - y) * 0.05, (y + y2) / 2 + b)
        i.f(ribbon([(pt(x, y), w * 0.25), (m, w * 0.5), (pt(x2, y2), w * 0.08)]), lead, a)
    }
    static func hatch(_ i: Ink, _ p: Path, _ gap: Double, _ slope: Double, _ w: Double, _ a: Double, _ s: Int) {
        let b = p.boundingRect; i.clip(p) { var x = b.minX - b.height * slope, n = 0; while x < b.maxX { let o = (hash(n, s) - 0.5) * gap * 0.5; mark(i, x + o, b.maxY, x + o + b.height * slope, b.minY, w, a * (0.7 + 0.5 * hash(n, s + 1))); x += gap; n += 1 } }
    }
    static func shape(_ i: Ink, _ p: [CGPoint], _ s: Int, _ w: Double = 0.75, close: Bool = true) {
        var q = Path(); q.addLines(p); q.closeSubpath(); i.f(q, paper); stroke(i, close ? p + [p[0]] : p, w, 0.85, s)
    }

    static func shade(_ i: Ink, _ L: Double, _ H: Double) {
        i.v(i.r(0, 0, L, H), [0xFCFAF4, 0xF7F3EA, 0xEFE9DD])
        for row in 0..<3 { var x = -12.0, n = 0; while x < L { let len = (11 + 9 * hash(n, row)) * (1 - Double(row) * 0.16), y = H + 3 - Double(row) * 8, a = 0.2 - Double(row) * 0.06; mark(i, x, y, x + len * 0.72, y - len, 0.75, a * (0.65 + 0.7 * hash(n, row + 5))); x += 2.5 + 0.9 * hash(n, row + 8); n += 1 } }
        for side in [0, 1] { for n in 0..<26 { let u = Double(n) / 26, x = side == 0 ? u * 46 : L - u * 46, y = 6 + 60 * hash(n, side + 3); mark(i, x - 5, y + 7, x + 5, y - 7, 0.7, 0.13 * (1 - u)) } }
    }
    static func hills(_ L: Double, _ a: Double, _ b: Double, _ H: Double, _ s: Double) -> [CGPoint] {
        var p: [CGPoint] = []; var x = a; while x <= b { let u = (x - a) / (b - a), e = pow(sin(u * .pi), 0.8); p.append(pt(x, 1 - H * e * (0.72 + 0.2 * sin(x * 0.021 * s + s) + 0.08 * sin(x * 0.067 * s)))); x += 3 }; return p
    }
    static func ridge(_ i: Ink, _ p: [CGPoint], _ s: Int, _ gap: Double, _ a: Double) {
        var q = Path(); q.addLines(p); q.closeSubpath(); i.f(q, paper); var m = Path(); m.addLines(p.enumerated().filter { sin(Double($0.offset) * 0.19 + Double(s)) > -0.3 }.map(\.element)); m.closeSubpath()
        hatch(i, q, gap, 0.7, 0.62, a, s); stroke(i, p, 0.85, 0.9, s)
    }
    static func crown(_ cx: Double, _ cy: Double, _ rx: Double, _ ry: Double, _ n: Int, _ s: Int) -> [CGPoint] {
        var p: [CGPoint] = []; let turn = hash(s, 5) * 2
        for j in 0..<n {
            let a = turn + Double(j) / Double(n) * 2 * .pi, b = turn + Double(j + 1) / Double(n) * 2 * .pi, m = (a + b) / 2, out = 1.3 + 0.16 * hash(j, s)
            let ax = cos(a) * rx, ay = sin(a) * ry, bx = cos(b) * rx, by = sin(b) * ry, mx = cos(m) * rx * out, my = sin(m) * ry * out
            for q in 0..<7 { let t = Double(q) / 7, r = 1 - t; p.append(pt(cx + r * r * ax + 2 * r * t * mx + t * t * bx, cy + r * r * ay + 2 * r * t * my + t * t * by)) }
        }
        return p
    }
    static func tree(_ i: Ink, _ x: Double, _ H: Double, _ s: Int) {
        i.at(x, 0) {
            let rx = H * 0.31, ry = H * 0.29, cy = -H * 0.66
            shape(i, [pt(-1.9, 1), pt(-0.9, -H * 0.2), pt(-0.7, -H * 0.5), pt(0.8, -H * 0.5), pt(1, -H * 0.2), pt(2, 1)], s, 0.55)
            for j in 0..<4 { mark(i, 0.1, -Double(j) * H * 0.1, 1.3, -Double(j) * H * 0.1 - 1.8, 0.45, 0.6) }
            let p = crown(0, cy, rx, ry, 9, s); shape(i, p, s, 0.62); var q = Path(); q.addLines(p); q.closeSubpath()
            i.clip(q) { hatch(i, q, 2, 0.8, 0.45, 0.24, s); hatch(i, oval(rx * 0.42, cy + ry * 0.42, rx * 0.9, ry * 0.85), 1.25, 0.8, 0.55, 0.55, s + 2) }
            for (cx, y, r) in [(-0.42, -0.28, 0.3), (0.16, -0.46, 0.26), (-0.1, 0.18, 0.3)] { var c: [CGPoint] = []; for j in 0...8 { let a = Double.pi * (1.05 + 0.95 * Double(j) / 8); c.append(pt(cx * rx + cos(a) * r * rx, cy + y * ry + sin(a) * r * ry)) }; stroke(i, c, 0.45, 0.6, s) }
            mark(i, -H * 0.3, 0.8, H * 0.5, 0.2, 0.7, 0.5)
        }
    }
    static func pine(_ i: Ink, _ x: Double, _ H: Double, _ s: Int) {
        i.at(x, 0) {
            shape(i, [pt(-1, 1), pt(-0.8, -H * 0.2), pt(0.8, -H * 0.2), pt(1, 1)], s, 0.5)
            for t in 0..<4 {
                let base = -H * (0.14 + 0.19 * Double(t)), top = base - H * (0.34 - 0.02 * Double(t)), W = H * (0.27 - 0.052 * Double(t)); var p: [CGPoint] = [pt(0, top)]
                for (u, v) in [(0.42, 0.45), (0.38, 0.52), (1, 1), (0.66, 0.93), (0.5, 1.06), (0.2, 0.96), (0, 1.08), (-0.24, 0.96), (-0.5, 1.06), (-0.7, 0.93), (-1, 1), (-0.38, 0.52), (-0.42, 0.45)] { p.append(pt(u * W, top + (base - top) * v)) }
                shape(i, p, s + t, 0.55); var q = Path(); q.addLines(p); q.closeSubpath()
                i.clip(q) { hatch(i, q, 1.9, 0.5, 0.42, 0.3, s + t); hatch(i, box(W * 0.1, top, W, base - top + 2), 1.15, 0.5, 0.5, 0.55, s + t + 4) }
            }
        }
    }
    static func house(_ i: Ink, _ x: Double, _ s: Int) {
        i.at(x, 0) {
            shape(i, [pt(-11, 1), pt(-11, -11), pt(5, -11), pt(5, 1)], s); shape(i, [pt(5, 1), pt(5, -11), pt(10.4, -18.6), pt(16, -11), pt(16, 1)], s + 1); shape(i, [pt(-13, -10.6), pt(-7, -19.4), pt(10.4, -19.4), pt(4.6, -10.6)], s + 2)
            var r = Path(); r.addLines([pt(-13, -10.6), pt(-7, -19.4), pt(10.4, -19.4), pt(4.6, -10.6)]); r.closeSubpath(); hatch(i, r, 1.5, 0.66, 0.6, 0.55, s); hatch(i, i.r(5, -11, 11, 12), 1.9, 0.8, 0.5, 0.34, s + 5)
            shape(i, [pt(-8.4, -8), pt(-4.4, -8), pt(-4.4, -4), pt(-8.4, -4)], s + 3, 0.55); stroke(i, [pt(-6.4, -8), pt(-6.4, -4)], 0.4, 0.8, s); shape(i, [pt(-1.4, 1), pt(-1.4, -7), pt(2.4, -7), pt(2.4, 1)], s + 4, 0.55); shape(i, [pt(-3, -19.4), pt(-3, -24), pt(-0.2, -24), pt(-0.2, -19.4)], s + 6, 0.6)
            for j in 0..<3 {
                let d = Double(j); var smoke: [CGPoint] = []
                for n in 0...8 { let q = Double(n), sx = -1.6 + d * 1.6 + 1.4 * sin(q * 0.8 + d), sy = -26 - q * 1.4 - d * 3; smoke.append(pt(sx, sy)) }
                stroke(i, smoke, 0.45, 0.5 - d * 0.12, s + j)
            }
        }
    }
    static func boat(_ i: Ink, _ x: Double) {
        i.at(x, 0) { shape(i, [pt(-0.4, -5), pt(-0.4, -30), pt(-13, -6.4)], 71); shape(i, [pt(0.8, -5), pt(0.8, -27), pt(10.6, -7)], 72); var q = Path(); q.addLines([pt(0.8, -5), pt(0.8, -27), pt(10.6, -7)]); q.closeSubpath(); hatch(i, q, 1.7, 0.5, 0.5, 0.4, 73); shape(i, [pt(-15, -4.4), pt(14, -4.4), pt(9.6, 1), pt(-10.6, 1)], 74); hatch(i, SVG.path("M-15 -4.4 L14 -4.4 L9.6 1 L-10.6 1 Z"), 1.5, 0.7, 0.6, 0.6, 75) }
    }
    static func cloud(_ i: Ink, _ x: Double, _ y: Double, _ z: Double, _ s: Int) {
        var p: [CGPoint] = [pt(x - 15 * z, y - 1)]
        for q in 1..<44 { let u = -15 + 30 * Double(q) / 44; var top = 1.2; for (cx, r) in [(-9.6, 5.4), (-1.5, 9), (8, 6.2)] { let d = u - cx; if abs(d) < r { top = max(top, (r * r - d * d).squareRoot() + 1) } }; p.append(pt(x + u * z, y - top * z)) }
        p.append(pt(x + 15 * z, y - 1)); p.append(pt(x + 12 * z, y)); p.append(pt(x - 12 * z, y)); shape(i, p, s, 0.55)
        for j in 0..<5 { mark(i, x + (-9 + Double(j) * 4) * z, y - 0.8, x + (-6.4 + Double(j) * 4) * z, y - 3.8 * z, 0.5, 0.35) }
    }
    static func pencil(_ i: Ink) {
        i.f(oval(0, 1.2, 62, 1.3), 0x1C1A17, 0.28)
        i.f(i.r(-48, -7.6, 84, 2.5), 0xF7C650); i.f(i.r(-48, -5.2, 84, 3), 0xE9A92C); i.f(i.r(-48, -2.4, 84, 2.4), 0xB97C16); i.f(i.r(-48, -7.6, 84, 0.7), 0xFFE9A6)
        i.v("M36 -7.6 C38 -6.8 37.2 -5.6 36 -5.1 C38.4 -4.4 38 -3 36 -2.3 C37.6 -1.6 37.2 -0.6 36 0 L56 -3 Q58 -3.8 56 -4.6 Z", [0xF6DDB4, 0xDDB47C]); i.l(38, -5, 54, -4.2, 0xC2935A, 0.3, 0.7); i.l(38, -2.4, 54, -3.4, 0xC2935A, 0.3, 0.7); i.v("M50.6 -5.5 L58.6 -3.8 L50.6 -2.1 C51.6 -3.4 51.4 -4.4 50.6 -5.5 Z", [0x5A5752, 0x201F1D]); i.f(oval(53.4, -4.5, 1.4, 0.3), 0xB8B4AE, 0.8)
        i.v(i.r(-57, -7.9, 9.4, 8.2, 0.4), [0xF6F8FA, 0xB4BBC2, 0x767E87]); for x in [-55.6, -54, -50.6, -49] { i.v(i.r(x, -7.9, 0.7, 8.2), [0xD9DFE4, 0x565E66]) }
        i.v("M-57 -7.5 L-63 -7.5 C-66 -7.2 -66 -0.4 -63 -0.1 L-57 -0.1 Z", [0xF7B0AC, 0xE27F80, 0xB4565C]); i.f(oval(-61.4, -6.1, 2.4, 0.6), 0xFFE3DF, 0.8); i.text("MOSHI  2B", -14, -3.8, 2.7, 0x7A4E08, .heavy)
    }
    static func shaving(_ i: Ink, _ x: Double, _ z: Double) {
        i.at(x, 0, z) { i.v("M-5 1 C-7 -4 -2 -8 3 -6.4 C6.4 -5 6 -0.6 3 1 C4 -2 2.6 -4 0 -4 C-3 -4 -4 -1.4 -2.4 1 Z", [0xF6DDB4, 0xD9AE74]); i.s("M-5 1 C-7 -4 -2 -8 3 -6.4 C6.4 -5 6 -0.6 3 1", 0xE9A92C, 0.8) }
    }
    static func scene(_ i: Ink, _ L: Double) {
        ridge(i, hills(L, L * 0.6, L * 0.965, 30, 1.2), 14, 2.9, 0.26)
        ridge(i, hills(L, L * 0.06, L * 0.4, 42, 0.9), 11, 2.7, 0.34); ridge(i, hills(L, L * 0.2, L * 0.56, 30, 1.5), 12, 2.3, 0.42); ridge(i, hills(L, L * 0.035, L * 0.27, 19, 2.1), 13, 2, 0.46)
        cloud(i, L * 0.145, -46, 0.95, 31); cloud(i, L * 0.41, -44, 0.8, 33); cloud(i, L * 0.7, -42, 1.05, 35); cloud(i, L * 0.885, -46, 0.8, 37); for (u, y) in [(0.3, -52.0), (0.318, -48), (0.335, -53)] { let x = L * u; stroke(i, [pt(x - 3.4, y - 1.6), pt(x - 1.4, y - 2.2), pt(x, y), pt(x + 1.4, y - 2.2), pt(x + 3.4, y - 1.4)], 0.6, 0.8, 3) }
        for (u, H, s) in [(0.085, 23.0, 1), (0.107, 31, 2), (0.225, 25, 3), (0.335, 30, 4), (0.475, 23, 6), (0.905, 28, 8)] { tree(i, L * u, H, s) }
        for (u, H, s) in [(0.052, 19.0, 41), (0.124, 22, 42), (0.241, 30, 43), (0.293, 24, 44), (0.352, 21, 45), (0.366, 29, 46), (0.492, 19, 47), (0.655, 26, 48), (0.67, 19, 49), (0.865, 22, 50), (0.88, 31, 51), (0.93, 18, 52)] { pine(i, L * u, H, s) }
        house(i, L * 0.27, 20); boat(i, L * 0.55); for (a, b, s) in [(0.51, 0.6, 81), (0.585, 0.625, 82)] { stroke(i, (0...30).map { let u = Double($0) / 30; return pt(L * (a + (b - a) * u), -0.6 + 0.7 * sin(u * 28)) }, 0.55, 0.7, s) }
        i.at(L * 0.75, 0) { pencil(i) }; shaving(i, L * 0.75 + 78, 0.9); shaving(i, L * 0.75 + 90, 0.62)
    }
}
