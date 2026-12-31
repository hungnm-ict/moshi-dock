import AppKit
import SwiftUI


extension Art {
    static let skyFrame = CGRect(x: -150, y: -46, width: 300, height: 48)
    static let l81Frame = CGRect(x: -22, y: -64, width: 44, height: 66)
    static func landmark(_ i: Ink) {
        for (x, h) in [(-19.0, 12.0), (-14.6, 15), (12, 14), (16, 10)] { i.v(i.r(x, -h, 4, h + 1), [0x8A6A92, 0x4E3A68]); var y = -h + 1.2; while y < -1 { for d in [0.6, 2.2] where hash(Int(x + d * 9) + 60, Int(-y * 4)) < 0.6 { i.f(i.r(x + d, y, 1, 0.9), 0xFFE0A0) }; y += 1.7 } }
        let T: [(Double, Double)] = [(-10, 20), (-7.8, 28), (-5.6, 36.6), (-3.4, 44), (-1.2, 51), (1, 47), (3.2, 40), (5.4, 31), (7.6, 23)]
        for (n, a) in T.enumerated() { let b = i.r(a.0, -a.1, 2.2, a.1 + 1); i.v(b, [0xD6EAF6, 0x7C9CC4, 0x5A5488], across: false); i.f(i.r(a.0, -a.1, 0.7, a.1 + 1), 0xFFE3BE, n > 4 ? 0.6 : 0.28); i.f(i.r(a.0 + 1.75, -a.1, 0.45, a.1 + 1), 0x2E2C5A, 0.55)
            var y = -a.1 + 1.2; while y < 0 { i.l(a.0 + 0.1, y, a.0 + 2.1, y, 0x35386A, 0.22, 0.7); if hash(n, Int(-y * 3)) < 0.45 { i.f(i.r(a.0 + 0.8, y + 0.25, 0.9, 0.7), 0xFFE7A8, 0.95) }; y += 1.25 }; i.f(i.r(a.0 - 0.1, -a.1 - 0.5, 2.4, 0.7), 0xF4F8FF) }
        i.v(i.r(-0.8, -55.4, 1.7, 4.6), [0xF4F8FF, 0x90A8D0]); i.l(0.05, -55, 0.05, -62, 0xF4F8FF, 0.7); i.v(i.r(-12, -4, 24, 5), [0xF2D6A8, 0xB88A72]); for j in 0..<10 { i.f(i.r(-11 + Double(j) * 2.3, -3.2, 1.5, 3), 0xFFF0C0) }
    }
    static let bitFrame = CGRect(x: -14, y: -56, width: 30, height: 58)
    static func bitexco(_ i: Ink) {
        let b = SVG.path("M-7 1 C-8.6 -16 -6.4 -36 1.6 -50 C5.6 -42 8.4 -20 7 1 Z"); i.v(b, [0xE4F4FA, 0x6FA3C6, 0x4A5C92]); i.clip(b) { var y = -50.0; while y < 0 { i.s("M-9 \(y + 2) Q0 \(y - 0.6) 9 \(y + 1.4)", 0x2E3F6E, 0.25, 0.7); if hash(Int(-y), 3) < 0.6 { i.f(i.r(-5 + 9 * hash(Int(-y), 4), y + 0.4, 2, 0.8), 0xFFE7A8, 0.9) }; y += 1.5 }; i.f("M2 -50 C7 -40 9 -18 8 1 L4 1 C5 -18 4.4 -38 2 -50 Z", 0xFFD9B0, 0.55); i.s("M1.6 -50 C-2.6 -36 -3.4 -16 -2.4 1", 0xFFFFFF, 0.5, 0.6) }
        i.v("M4.6 -35.4 L13.4 -36.2 C14.4 -36.2 14.4 -35 13.4 -34.8 L6 -33 Z", [0xF2F6FA, 0x7C8CB0]); i.f(oval(10, -36.2, 4.2, 0.9), 0xDCE6F0); i.f(oval(10, -36.3, 2.4, 0.5), 0x4F9A6A); i.l(1.6, -50, 1.6, -54.6, 0xE4F4FA, 0.6)
    }
    static let benFrame = CGRect(x: -48, y: -38, width: 96, height: 40)
    static func benThanh(_ i: Ink) {
        for d in [-1.0, 1] { i.at(0, 0, d, 1) { i.v(i.r(9, -13, 36, 14), [0xF6DFA6, 0xD9B26C]); for j in 0..<5 { let x = 11 + Double(j) * 6.8; i.f(i.r(x, -9.4, 4.8, 9.6), 0x5A3424); i.f(i.r(x, -9.4, 4.8, 2.2), [UInt32(0xD8473A), 0x3E8F8A, 0xF2B23C, 0x4F7AC0, 0xD8473A][j]); i.f(i.r(x + 0.6, -6.8, 3.6, 4), 0xFFD98A, 0.8) }
            let r = SVG.path("M7 -12.4 L10 -20 L42 -20 L47.6 -12.4 Z"); i.v(r, [0xD0694A, 0x8E3E2C]); i.clip(r) { for j in 0..<28 { i.l(8 + Double(j) * 1.5, -12, 10 + Double(j) * 1.3, -20, 0x6E2A1C, 0.3, 0.7) } }; i.f(i.r(9.6, -20.8, 33, 1.2), 0xF0A07A) } }
        i.v(i.r(-10, -27, 20, 28), [0xFFF0C6, 0xE0BC7A]); i.f(i.r(-11, -18.6, 22, 1.2), 0xFFF8E0); i.f(i.r(-11, -27.6, 22, 1.4), 0xFFF8E0); i.arch(-5, 0, 10, 12.6, 0x5A3424, frame: 0xC08A4A); i.f(i.r(-4, -5, 8, 5), 0xFFC86A, 0.75); i.text("CHỢ BẾN THÀNH", 0, -15.6, 2.1, 0xA8321F)
        i.f(oval(0, -22.8, 3.3, 3.3), 0xFFFFFF); i.s(oval(0, -22.8, 3.3, 3.3), 0x7A4A28, 0.8); for a in 0..<12 { let q = dir(Double(a) * .pi / 6); i.l(q.x * 2.4, -22.8 + q.y * 2.4, q.x * 2.9, -22.8 + q.y * 2.9, 0x333333, 0.3) }; i.l(0, -22.8, 0, -25, 0x222222, 0.5); i.l(0, -22.8, 1.6, -22, 0x222222, 0.5)
        i.v("M-12 -28 L-7 -33 L7 -33 L12 -28 Z", [0xD0694A, 0x8E3E2C]); i.v(i.r(-5, -35, 10, 2.2), [0xFFF0C6, 0xE0BC7A]); i.f("M-6 -35 L0 -37.8 L6 -35 Z", 0xB9523A)
    }
    static let ducFrame = CGRect(x: -22, y: -60, width: 70, height: 62)
    static func notreDame(_ i: Ink) {
        let br: [UInt32] = [0xD9785A, 0xA24A3A]
        i.v(i.r(14, -17, 32, 18), br); for j in 0..<5 { i.arch(17 + Double(j) * 5.8, -5, 3, 7.4, 0x4A2A3A, frame: 0xF2C8A8) }; i.v("M13 -16.6 L18 -23 L44 -23 L47 -16.6 Z", [0xB8705A, 0x7A3E34])
        i.v(i.r(-6, -26, 12, 27), br); i.f("M-7 -25.6 L0 -31.6 L7 -25.6 Z", 0xC4634A); i.s("M-7 -25.6 L0 -31.6 L7 -25.6", 0xF2D0B0, 0.7); i.f(oval(0, -18.6, 3.2, 3.2), 0x3E3A5A); for a in 0..<8 { let q = dir(Double(a) * .pi / 4) * 3; i.l(0, -18.6, q.x, -18.6 + q.y, 0xF2D0B0, 0.4) }; i.s(oval(0, -18.6, 3.2, 3.2), 0xF2D0B0, 0.8)
        for d in [-1.0, 1] { i.at(d * 11, 0) { i.v(i.r(-5.4, -36, 10.8, 37), br, across: true); for y in stride(from: -35.0, to: 0, by: 1.4) { i.l(-5.2, y, 5.2, y, 0x7A3428, 0.18, 0.6) }; for y in [-36.0, -25.4, -13] { i.f(i.r(-6, y - 0.6, 12, 1.2), 0xF0CDAA) }; for x in [-3.6, 0.8] { i.arch(x, -27, 2.8, 7, 0x3A2438, frame: 0xF0CDAA); i.arch(x, -15.4, 2.8, 6.4, 0x3A2438, frame: 0xF0CDAA) }
            i.v("M-5.6 -36.4 L0 -53 L5.6 -36.4 Z", [0xC8D2DC, 0x77839A]); i.l(-1.4, -37, 0, -52, 0x5A667E, 0.4); i.l(1.8, -37, 0, -52, 0xF2F6FA, 0.4); i.l(0, -52, 0, -58, 0xE8EEF4, 0.6); i.l(-1.4, -55.8, 1.4, -55.8, 0xE8EEF4, 0.6) } }
        i.arch(-3.2, 0, 6.4, 11, 0x3A2028, frame: 0xF2D0B0); for x in [-13.4, 8.6] { i.arch(x, 0, 4.8, 9, 0x3A2028, frame: 0xF2D0B0) }
    }
    static let metroFrame = CGRect(x: -2, y: -20, width: 66, height: 22)
    static func metro(_ i: Ink, head: Bool) {
        i.f(i.r(3, -2.4, 54, 2.4), 0x2A2C38); let b = SVG.path(head ? "M0 -2 L0 -16 C0 -17.4 1 -18 2.4 -18 L46 -18 C54 -18 59 -13 61.6 -6.4 C62.4 -4 61.6 -2 59 -2 Z" : "M0 -2 L0 -16 C0 -17.4 1 -18 2.4 -18 L58.6 -18 C60 -18 61 -17.4 61 -16 L61 -2 Z")
        i.v(b, [0xFFFFFF, 0xDDE4EE, 0xA8B4C8]); i.clip(b) { i.f(i.r(0, -5.4, 64, 1.8), 0x1F6FD0); i.f(i.r(0, -3.4, 64, 0.8), 0xF2B23C); i.f(i.r(0, -18, 64, 1.2), 0x8FA0B8); for j in 0..<(head ? 6 : 8) { let x = 2.6 + Double(j) * 7.2; if j % 3 == 1 { i.f(i.r(x, -14.6, 5.6, 12.6, 0.6), 0xC4D0E0); i.f(i.r(x + 0.6, -13.4, 2, 6, 0.4), 0x31506E); i.f(i.r(x + 3, -13.4, 2, 6, 0.4), 0x31506E); i.l(x + 2.8, -14.6, x + 2.8, -2, 0x7488A4, 0.3) } else { i.v(i.r(x, -13.8, 6, 6, 0.8), [0xFFF0C0, 0xF6C878]); if hash(j, head ? 3 : 8) < 0.7 { let q = x + 2 + 2 * hash(j, 5); i.f(oval(q, -9.4, 1.1, 1.8), [UInt32(0xD8474A), 0x2F8F83, 0x4F6FC0, 0x7E5BB8][j % 4]); i.f(oval(q, -11.8, 0.8, 0.9), 0x5A3A2A) } } }
            if head { i.v("M49 -15.6 C54 -14.6 57.6 -11.6 59.6 -7.6 L50 -7.6 Z", [0x3E5A7A, 0x18283E]); i.f("M51 -14.4 L54 -12.8 L52.4 -8.4 L51 -8.4 Z", 0xFFFFFF, 0.4) } }
        if head { i.f(oval(59.8, -4.6, 1.2, 0.9), 0xFFF6CC) }; i.s(b, 0x4A5A74, 0.4); i.f(i.r(12, -19.4, 12, 1.6, 0.5), 0x98A6BC); i.f(i.r(34, -19.4, 9, 1.6, 0.5), 0x98A6BC)
    }
    static let victory = CGRect(x: -34, y: -62, width: 68, height: 64)
    static func monument(_ i: Ink) {
        for (w, y, h) in [(62.0, 0.0, 5.0), (44, -5, 5), (27, -10, 5)] { i.v(SVG.path("M\(-w / 2) \(y) L\(-w / 2 + 2) \(y - h) L\(w / 2 - 2) \(y - h) L\(w / 2) \(y) Z"), [0xF0E6D0, 0xB4A688]); i.f(i.r(-w / 2 + 1.6, y - h - 0.6, w - 3.2, 1.1), 0xFFF9EA); for j in 0..<Int(w / 6) { i.l(-w / 2 + 3 + Double(j) * 6, y - h + 0.6, -w / 2 + 3 + Double(j) * 6, y, 0x9A8C6E, 0.25, 0.7) } }
        for j in 0..<16 { let x = -29 + Double(j) * 3.9; if abs(x) > 14 { bush(i, x, -4.6, 1.7, 80 + j, [0x3F7A3A, 0x5E9A48, j % 2 == 0 ? 0xE5483A : 0xF2C94C]) } }
        let dk: UInt32 = 0x5A3A20, md: UInt32 = 0x8E6236, li: UInt32 = 0xD6A466
        func limb(_ q: [(P, Double)], _ far: Bool = false) { i.f(ribbon(q.map { ($0.0, $0.1 + 0.35) }), 0x3A2412); i.f(ribbon(q), far ? dk : md); if !far { i.s(smooth(q.map { $0.0 + pt(-$0.1 * 0.4, -0.1) }, closed: false), li, 0.45, 0.8) } }
        func head(_ x: Double, _ y: Double, _ r: Double, _ far: Bool = false) { i.f(oval(x, y, r + 0.35, r * 1.15 + 0.35), 0x3A2412); i.f(oval(x, y, r, r * 1.15), far ? dk : md); i.f(oval(x - r * 0.35, y - r * 0.3, r * 0.45, r * 0.5), li); i.f("M\(x - r * 1.4) \(y - r * 0.35) Q\(x) \(y - r * 2) \(x + r * 1.4) \(y - r * 0.35) Z", dk) }
        i.at(0, -15.4) {
            limb([(pt(0.6, 0), 1.2), (pt(0.6, -6), 1.5), (pt(0.6, -12), 1.7)], true); limb([(pt(0.6, -11), 2.6), (pt(0.8, -19), 2.7)], true); head(0.7, -23.2, 1.9, true); i.l(3.4, -11, -3.6, -25, 0x3A2412, 0.9)
            limb([(pt(-9, 0), 1.2), (pt(-6.4, -6), 1.6), (pt(-4.4, -12), 2)]); limb([(pt(-1.6, 0), 1.2), (pt(-2.8, -6), 1.6), (pt(-4, -12), 2)]); limb([(pt(-4.2, -11), 2.7), (pt(-4.8, -15), 2.8), (pt(-5, -19), 2.9)]); head(-5, -23.4, 2)
            limb([(pt(-6.6, -19.6), 1.2), (pt(-9.8, -20), 1.1), (pt(-10.6, -23), 0.9)]); limb([(pt(-10.6, -22.6), 1.7), (pt(-10.8, -27.4), 1.6)]); head(-10.8, -30.4, 1.5); limb([(pt(-11.6, -27.6), 0.7), (pt(-13.6, -30.6), 0.6), (pt(-14.4, -33.6), 0.5)]); limb([(pt(-9.8, -27.6), 0.7), (pt(-7.8, -30), 0.6), (pt(-7.4, -32.6), 0.5)])
            for (x, y) in [(-14.4, -35.4), (-15.8, -34.4), (-13.2, -34.6), (-14.6, -33.8)] { i.f(oval(x, y, 1, 1), li) }
            limb([(pt(9.4, 0), 1.2), (pt(7.2, -6), 1.6), (pt(5, -12), 2)]); limb([(pt(3, 0), 1.2), (pt(4.2, -6), 1.6), (pt(4.8, -12), 2)]); limb([(pt(4.8, -11), 2.7), (pt(5.4, -15), 2.8), (pt(5.6, -19), 2.9)]); head(5, -23.4, 2)
            i.l(8.4, -14, 13.6, -43, 0x3A2412, 1.4); i.l(8.4, -14, 13.6, -43, li, 0.6)
            let fl = SVG.path("M13.8 -44.6 C9.6 -43.8 7.6 -40.4 3 -38.4 C-1.4 -36.6 -4.6 -36.4 -7 -33 C-3.6 -30.6 0.6 -31 4 -31.8 C7 -32.4 9 -31.4 11.2 -29.6 Z"); i.v(fl, [0xE2B070, 0x9A6A3A, 0x6A4424]); i.s(fl, 0x3A2412, 0.5); i.clip(fl) { for (a, b) in [(9.6, 8.0), (5.4, 4.4), (1, 0.4), (-3, -3)] { i.s("M\(a) -46 Q\(b - 1) -37 \(b + 1) -29", 0x5A3A20, 0.7, 0.6); i.s("M\(a + 1.2) -46 Q\(b + 0.2) -37 \(b + 2.2) -29", 0xF6D29A, 0.5, 0.6) } }
            limb([(pt(7.4, -19.4), 1.2), (pt(10.6, -21), 1.1), (pt(10.6, -26), 0.9)]); limb([(pt(3.6, -19), 1.1), (pt(6, -15.6), 1), (pt(9, -16.6), 0.8)])
        }
    }
    static let thoFrame = CGRect(x: -26, y: -30, width: 52, height: 32)
    static func tho(_ i: Ink, _ n: Int, _ st: Double) {
        for x in [-4.0, 14] { i.s(oval(x, -5.4, 5, 5), 0x2A221A, 1.2); for a in 0..<6 { let q = dir(Double(a) * .pi / 6) * 4.4; i.l(x - q.x, -5.4 - q.y, x + q.x, -5.4 + q.y, 0x9A8E78, 0.25) } }
        i.s("M-4 -5.4 L1 -12 L11 -12.4 L5 -5.4 Z M14 -5.4 L11 -15 L8 -16", 0x3E4A3A, 1); i.l(1, -11, -9, -17.4, 0x8A6A3E, 0.9)
        for (x, y, w, h, c) in [(-5.0, -13.4, 9.4, 9.0, UInt32(0x8E8452)), (5.4, -13.2, 9.4, 8.8, 0xA4925C), (-3.4, -20.4, 8, 7.4, 0xB09E68), (4.6, -20.6, 8.6, 7.8, 0x7E7A48), (1, -25.6, 8, 5.6, 0x9A8E5A)] { i.v(i.r(x, y, w, h, 2.4), [c, c &- 0x1E1E14]); i.s(i.r(x, y, w, h, 2.4), 0x4A4428, 0.4); i.l(x + w * 0.33, y, x + w * 0.33, y + h, 0xE0D2A0, 0.35, 0.8); i.l(x + 0.6, y + h * 0.5, x + w - 0.6, y + h * 0.5, 0xE0D2A0, 0.35, 0.8) }
        for (x, y) in [(-4.4, -22.0), (3, -26.6), (11, -21.6), (7, -25.6)] { bush(i, x, y + 1.4, 2.1, 30 + Int(x), [0x3F6B2E, 0x5A8A3C, 0x86B056]) }
        i.at(-15, 0) { person(i, [0x4F6B3E, 0x6B4A7E, 0x3E5A7A][n], 0x2E3426, hat: true, step: st) }; i.f(ribbon([(pt(-14.4, -17), 1.1), (pt(-11, -16.4), 0.9), (pt(-8.4, -17.2), 0.7)]), [0x4F6B3E, 0x6B4A7E, 0x3E5A7A][n])
    }
    static let gunFrame = CGRect(x: -26, y: -24, width: 60, height: 26)
    static func gun(_ i: Ink) {
        i.f("M-24 -0.4 L2 -8 L3 -5.6 L-22 1 Z", 0x4A5636); i.v("M2 -11.6 L29 -20.4 L29.8 -18 L3 -8 Z", [0x8A9A62, 0x4A5636]); i.f("M28.6 -21.2 L32 -21.6 L32.6 -18.8 L29.4 -17.4 Z", 0x3A442A); i.v("M-3 -12.4 L8 -14 L9 -11 L-2 -8 Z", [0x7A8A54, 0x3E4A2C])
        i.v("M4 -17 L10 -18.6 L12.4 -3.4 L5.6 -3.4 Z", [0x8A9A62, 0x55623C]); i.s("M4 -17 L10 -18.6 L12.4 -3.4 L5.6 -3.4 Z", 0x2E3820, 0.5); i.star(8, -11, 1.8, 0xF2C94C)
        i.f(oval(5, -5.4, 5.8, 5.8), 0x23261C); i.s(oval(5, -5.4, 4.2, 4.2), 0x7A8A54, 1); i.f(oval(5, -5.4, 1.5, 1.5), 0x8A9A62); for a in 0..<8 { let q = dir(Double(a) * .pi / 4) * 3.8; i.l(5, -5.4, 5 + q.x, -5.4 + q.y, 0x7A8A54, 0.7) }
    }
    static let ngoFrame = CGRect(x: -66, y: -52, width: 132, height: 54)
    static func ngoMon(_ i: Ink) {
        let y1: [UInt32] = [0xF6C04A, 0xB97A22], g1: [UInt32] = [0x5E9A72, 0x2E5E48], rd: UInt32 = 0xA8281F
        func columns(_ x: Double, _ w: Double, _ y: Double, _ h: Double, _ n: Int) { i.f(i.r(x, y - h, w, h), 0x4A1E22); for j in 0..<n - 1 { i.v(i.r(x + (Double(j) + 0.22) * w / Double(n - 1), y - h + 0.8, w / Double(n - 1) * 0.6, h - 0.8), [0xFFDF8E, 0xE58A3A]) }; for j in 0..<n { let q = x + Double(j) * w / Double(n - 1); i.v(i.r(q - 0.7, y - h, 1.4, h), [0xD8402F, rd]) }; for j in 0..<Int(w / 1.6) { i.l(x + Double(j) * 1.6, y - 1.9, x + Double(j) * 1.6, y, 0xF2C46A, 0.35) }; i.l(x, y - 2, x + w, y - 2, 0xF2C46A, 0.6) }
        let b = SVG.path("M-62 1 L-60 -15 L60 -15 L62 1 Z"); i.v(b, [0xC8AE96, 0x7E6258]); i.clip(b) { for r in 0..<9 { i.l(-62, -14 + Double(r) * 1.8, 62, -14 + Double(r) * 1.8, 0x5E463E, 0.25, 0.7); for j in 0..<36 { let x = -62 + Double(j) * 3.6 + (r % 2 == 0 ? 0 : 1.8); i.l(x, -14 + Double(r) * 1.8, x, -12.2 + Double(r) * 1.8, 0x5E463E, 0.22, 0.6) } }; i.age(CGRect(x: -62, y: -15, width: 124, height: 15), 90, 5, [0x4E4038, 0x7A8A5E], 0.24) }
        i.f(i.r(-61.4, -16.8, 122.8, 2), 0xE9D2A8); for j in 0..<40 { i.f(i.r(-60 + Double(j) * 3.05, -18.4, 1.9, 1.7), j % 2 == 0 ? 0xE0B04A : 0x4E8A6E) }
        for (x, w, h) in [(-5.0, 10.0, 11.4), (-19, 8, 10), (11, 8, 10)] { i.f(i.r(x - 1, -h - 1, w + 2, h + 1), 0xE9D2A8); i.f(i.r(x, -h, w, h + 1), 0x2E1A1E); i.v(i.r(x + 0.6, -h + 0.6, w - 1.2, h), [0xC23A24, 0x7A1C16]); i.l(x + w / 2, -h, x + w / 2, 0, 0x2E1A1E, 0.6); for r in 0..<3 { for q in 0..<4 { i.f(oval(x + 1.6 + Double(q) * (w - 3.2) / 3, -h + 2.4 + Double(r) * 2.4, 0.35, 0.35), 0xF2C94C) } } }; for x in [-42.0, 34] { i.arch(x, 0, 8, 10, 0x2E1A1E, frame: 0xE9D2A8) }
        for d in [-1.0, 1] { i.at(0, 0, d, 1) { columns(20, 30, -18.4, 7, 9); i.roof(35, -25, 35, 4, 15, 1.4, g1, ridge: 0xE9D2A8); columns(46, 13, -18.4, 8.6, 5); i.roof(52.5, -26.6, 19, 4, 5.6, 2, g1, ridge: 0xE9D2A8); columns(48, 9, -30.4, 4.4, 4); i.roof(52.5, -34.4, 15, 4.6, 3.4, 2, g1, ridge: 0xE9D2A8) } }
        columns(-20, 40, -18.4, 9, 10); i.roof(0, -27, 48, 5, 18, 2.4, y1, ridge: 0xFFF0C0); columns(-15, 30, -31.6, 6.4, 8); i.roof(0, -37.6, 38, 6.4, 13, 2.8, y1, ridge: 0xFFF0C0); i.f(oval(0, -45.6, 1.7, 1.7), 0xFF9A4A); for d in [-1.0, 1] { i.s("M\(d * 12) -44.4 C\(d * 9) -48 \(d * 6) -43.6 \(d * 2.6) -45.4", 0x4E8A6E, 1) }
    }
    static let thienFrame = CGRect(x: -20, y: -62, width: 40, height: 64)
    static func thienMu(_ i: Ink) {
        i.v(i.r(-17, -3, 34, 4), [0xC8B49A, 0x7E6A5A]); i.v(i.r(-14, -5, 28, 2.4), [0xD8C4AA, 0x8E7A68]); var y = -5.0
        for n in 0..<7 { let w = 21 - Double(n) * 1.9, h = 7.4 - Double(n) * 0.42; i.v(i.r(-w / 2, y - h, w, h), [0xE6C09A, 0xA8745E], across: true); i.f(i.r(w * 0.2, y - h, w * 0.3, h), 0x5A3A4A, 0.28); i.l(-w * 0.2, y - h, -w * 0.2, y, 0x7E5A4A, 0.35); i.l(w * 0.2, y - h, w * 0.2, y, 0x7E5A4A, 0.35); i.arch(-1.5, y - 1, 3, h * 0.68, 0x2E1A2A, frame: 0xF6DDB4); i.age(CGRect(x: -w / 2, y: y - h, width: w, height: h), 10, n * 7, [0x6E5A4A, 0x7A8A5E]); y -= h
            i.f(SVG.path("M\(-w / 2 - 1.6) \(y - 0.2) L\(-w / 2 + 0.6) \(y - 1.7) L\(w / 2 - 0.6) \(y - 1.7) L\(w / 2 + 1.6) \(y - 0.2) L\(w / 2) \(y + 0.8) L\(-w / 2) \(y + 0.8) Z"), 0x8A5A3E); i.l(-w / 2 - 1.4, y - 0.1, w / 2 + 1.4, y - 0.1, 0xE9B98A, 0.5); y -= 1.2 }
        i.v("M-3.4 \(y) Q-3 \(y - 3) 0 \(y - 3.6) Q3 \(y - 3) 3.4 \(y) Z", [0xE6C09A, 0x8A5A3E]); i.f(oval(0, y - 4.4, 1, 1.2), 0xF2C94C); i.l(0, y - 5, 0, y - 6.6, 0xF2C94C, 0.6)
    }
    static let spanW = 62.0
    static let spanFrame = CGRect(x: -3, y: -26, width: 68, height: 36)
    static func tyTop(_ x: Double) -> Double { let u = x / spanW; return -7 - 12.5 * sin(u * .pi) }
    static func truongTien(_ i: Ink) {
        i.v("M-3 -1 L3 -1 L4 9 L-4 9 Z", [0xB8AEC4, 0x5E5478]); i.v("M59 -1 L65 -1 L66 9 L58 9 Z", [0xB8AEC4, 0x5E5478])
        let W = spanW; func pts(_ o: Double) -> Path { Path { p in for j in 0...10 { let x = Double(j) * W / 10, q = pt(x, (j == 0 || j == 10) ? -2 : tyTop(x) + o); if j == 0 { p.move(to: q) } else { p.addLine(to: q) } } } }
        for j in 1..<10 { let x = Double(j) * W / 10; i.l(x + 1.6, tyTop(x) - 0.6, x + 1.6, -2.4, 0x7A7296, 0.6); i.l(x, tyTop(x), x, -2, 0xDDD8EA, 0.9); let n = j < 5 ? x + W / 10 : x - W / 10; if j != 5 { i.l(x, -2, n, tyTop(n), 0xC4BCDA, 0.7) } }
        i.s(pts(0).applying(.init(translationX: 1.6, y: -0.6)), 0x7A7296, 1); i.s(pts(0), 0x6E6690, 2); i.s(pts(0), 0xF2EEFA, 1.2)
        i.v(i.r(-1, -3, W + 2, 3, 0.4), [0xE4DEF0, 0x6E6690]); for j in 0..<21 { i.l(Double(j) * 3.1, -5.4, Double(j) * 3.1, -3, 0xF2EEFA, 0.35) }; i.l(0, -5.4, W, -5.4, 0xF2EEFA, 0.5)
    }
    static let rongFrame = CGRect(x: -36, y: -26, width: 74, height: 32)
    static func dragonBoat(_ i: Ink) {
        i.v("M-28 -3 C-24 3 22 3 28 -3 L24 -5.4 L-24 -5.4 Z", [0xC9382B, 0x6E1A1E]); i.s("M-27 -3.4 C-22 1 22 1 27 -3.4", 0xF2C94C, 0.7); for j in 0..<12 { i.s(Path { $0.addArc(center: pt(-20 + Double(j) * 3.6, -1.4), radius: 1.6, startAngle: .degrees(0), endAngle: .degrees(180), clockwise: false) }, 0xF2C94C, 0.4) }
        i.f(i.r(-17, -13.4, 34, 8.2), 0x5A1E24); for j in 0..<6 { i.v(i.r(-15.6 + Double(j) * 5.4, -12, 4, 5.6, 0.6), [0xFFE9A0, 0xFFB04A]) }; for j in 0..<7 { i.l(-16.4 + Double(j) * 5.4, -13.4, -16.4 + Double(j) * 5.4, -5.4, 0xD8402F, 1) }
        i.roof(0, -13, 42, 5.4, 14, 2, [0xF6C04A, 0xB4701E], ridge: 0xFFF0C0); for x in [-15.0, -7.5, 0, 7.5, 15] { i.f(oval(x, -10.8, 1, 1.3), 0xFF5A3A); i.f(oval(x, -10.8, 0.45, 0.7), 0xFFE9A0) }
        i.f(ribbon([(pt(23, -4), 3), (pt(28.6, -8), 2.7), (pt(28, -14), 2.2), (pt(31, -17.6), 1.9)]), 0x9A5A14); i.f(ribbon([(pt(23, -4.4), 2.4), (pt(28.4, -8.4), 2.2), (pt(27.6, -14), 1.7), (pt(30.6, -17.8), 1.5)]), 0xF6BE3E); for j in 0..<6 { let u = Double(j) / 5; i.f(poly([(26.4 - 1.2 * u + 0.4, -5.6 - 11 * u), (23 - 0.6 * u, -8.4 - 11 * u), (25.4 - 0.4 * u, -8.6 - 10.4 * u)]), 0xE5483A) }
        i.v("M28 -20.4 C30 -22.6 33.4 -22 34.6 -19.8 L37 -18.6 C37.6 -17.4 36.6 -16.6 35 -16.8 L32.6 -16.6 L36 -15 C35 -13.6 31.4 -13.8 29.6 -15.4 Z", [0xFFD96A, 0xD08A22]); i.f(oval(32, -19.6, 0.9, 0.9), 0xFFFFFF); i.f(oval(32.3, -19.6, 0.45, 0.5), 0x1A1A1A); i.s("M29.6 -21 C28 -23.6 26 -24 24.4 -23.4", 0xFFE9A0, 0.8); i.s("M36 -18.6 C38 -20 37.6 -22 36.4 -23", 0xE5483A, 0.5)
        i.f(ribbon([(pt(-23, -4.4), 2.4), (pt(-29, -7), 2), (pt(-29, -13), 1.4), (pt(-33, -17), 0.6)]), 0xF6BE3E); i.f("M-31 -15 C-35 -17 -35.6 -20.6 -34 -23 C-32.6 -20 -30.6 -20 -29.4 -22 C-28.6 -19 -29 -16.6 -31 -15 Z", 0xE5483A)
    }
    static let hoadang = CGRect(x: -7, y: -9, width: 14, height: 12)
    static func lotus(_ i: Ink, _ c: UInt32) { i.f(oval(0, 0.8, 5.6, 1.3), 0x2F6B52); i.v(i.r(-0.8, -6.6, 1.6, 6), [0xFFF6D0, 0xFFB84A]); for a in [-1.05, 1.05, -0.6, 0.6, 0] { i.at(0, 0.6, rot: a) { i.v("M0 0 C-2.6 -1.6 -2 -4.8 0 -6.4 C2 -4.8 2.6 -1.6 0 0 Z", [c, 0xFFF0F4]); i.s("M0 0 C-2.6 -1.6 -2 -4.8 0 -6.4 C2 -4.8 2.6 -1.6 0 0 Z", c, 0.3) } } }
    static let gaFrame = CGRect(x: -62, y: -42, width: 124, height: 44)
    static func gaDaLat(_ i: Ink) {
        i.v(i.r(-58, -2, 116, 3), [0xD0C4B0, 0x8E8272]); let wall: [UInt32] = [0xFBE08E, 0xE3B452]
        for d in [-1.0, 1] { i.at(0, 0, d, 1) { i.v(i.r(20, -12, 36, 11), wall); i.f(i.r(20, -4, 36, 3), 0xA8482E); for j in 0..<5 { let x = 23 + Double(j) * 6.6; i.f(i.r(x, -10, 4.4, 6.4), 0xFFFFFF); i.v(i.r(x + 0.5, -9.5, 3.4, 5.4), [0xBFE2EA, 0x5A8EA0]); i.l(x + 2.2, -9.5, x + 2.2, -4, 0xFFFFFF, 0.5) }
            let r = SVG.path("M18 -11 L22 -25 L46 -25 L60 -11 Z"); i.v(r, [0xC4633C, 0x7E3824]); i.clip(r) { for q in 0..<9 { i.l(16, -24 + Double(q) * 1.6, 62, -24 + Double(q) * 1.6, 0x5E2416, 0.3, 0.6) }; for q in 0..<30 { i.l(18 + Double(q) * 1.5, -11, 22 + Double(q) * 0.9, -25, 0xE59A6E, 0.25, 0.5) } }; i.f(i.r(21.4, -25.8, 25, 1.2), 0xE0A07A) } }
        i.v(i.r(-24, -16, 48, 15), wall); i.f(i.r(-24, -4.6, 48, 3.6), 0xA8482E); for j in 0..<7 { let x = -22.4 + Double(j) * 6.6; if j == 3 { i.f(i.r(x - 0.6, -13, 6.4, 12), 0x6E3420); i.f(i.r(x + 0.2, -12.2, 4.8, 7), 0xFFD98A) } else { i.f(i.r(x, -13, 5, 8.4), 0xFFFFFF); i.v(i.r(x + 0.5, -12.5, 4, 7.4), [0xBFE2EA, 0x5A8EA0]); i.l(x + 2.5, -12.5, x + 2.5, -5, 0xFFFFFF, 0.5) } }
        i.v("M-28 -15.4 L-24 -20 L24 -20 L28 -15.4 Z", [0xC4633C, 0x7E3824])
        for x in [-16.0, 0, 16] { let H = x == 0 ? 39.0 : 36; i.at(x, 0) { let g = SVG.path("M-8.6 -16 L-8.6 -22 L0 \(-H) L8.6 -22 L8.6 -16 Z"); i.v(g, wall); i.clip(g) { let cs: [UInt32] = [0xE5533A, 0x4F9AC4, 0xF2C94C, 0x5EAE72]; for r in 0..<5 { for q in 0..<5 { let X = -5 + Double(q) * 2.05, Y = -18.6 - Double(r) * 2.5; if abs(X + 0.9) < 6.6 - Double(r) * 1.1 { i.f(i.r(X, Y - 2.1, 1.7, 2.1), hash(r * 5 + q, Int(x) + 40) < 0.45 ? cs[(r + q) % 4] : 0xE8F6FA) } } } }
            i.s("M-10.4 -19.6 L0 \(-H - 0.8) L10.4 -19.6", 0x7E3824, 2.2); i.s("M-10.4 -20.2 L0 \(-H - 1.4) L10.4 -20.2", 0xD98A62, 0.7) } }
        i.f(i.r(-8.4, -19.4, 16.8, 3.6, 0.5), 0xFFF9EA); i.text("ĐÀ LẠT", 0, -17.6, 3.2, 0xA8321F)
    }
    static let conga = CGRect(x: -16, y: -62, width: 64, height: 64)
    static func rooster(_ i: Ink) {
        let w: [UInt32] = [0xF2B8A0, 0xC47E6E]
        i.v(i.r(8, -17, 34, 18), w); for j in 0..<5 { i.arch(11 + Double(j) * 6, -4, 3.2, 8, 0x4A4A6E, frame: 0xFFF0E0) }; i.v("M7 -16.6 L12 -25 L40 -25 L45 -16.6 Z", [0xB8664E, 0x74382E]); i.f(i.r(11.6, -25.8, 28.8, 1.2), 0xE0A08A)
        i.v(i.r(-9, -19, 18, 20), w, across: true); i.v(i.r(-7, -40, 14, 22), w, across: true); for x in [-7.8, 6] { i.f(i.r(x, -40, 1.8, 41), 0xFFDCC8, 0.7) }; for y in [-19.0, -30, -40] { i.f(i.r(-8.6, y - 0.7, 17.2, 1.4), 0xFFF0E0) }
        i.arch(-3.6, 0, 7.2, 10.6, 0x5A2E2A, frame: 0xFFF0E0); i.f(oval(0, -14.6, 2.2, 2.2), 0x4A5A8A); i.s(oval(0, -14.6, 2.2, 2.2), 0xFFF0E0, 0.7); for x in [-4.6, -1.3, 2] { i.arch(x, -20.4, 2.6, 7.6, 0x4A3A4A, frame: 0xFFF0E0); i.arch(x, -31.4, 2.6, 7, 0x4A3A4A, frame: 0xFFF0E0) }
        i.v("M-7.6 -40.6 L-4 -46 L4 -46 L7.6 -40.6 Z", [0xD8DEE6, 0x8A96A8]); i.v("M-4.4 -45.6 L0 -56 L4.4 -45.6 Z", [0xE6ECF2, 0x7E8CA2]); i.l(0, -56, 0, -59, 0x4A5264, 0.6); i.l(-1.4, -57.4, 1.4, -57.4, 0x4A5264, 0.5)
        i.f("M-2 -59.4 C-1.4 -60.4 0 -60 0.6 -60.4 C0.6 -61.6 1.6 -62 2 -61 L2.6 -60.6 L1.9 -60.2 C1.8 -59 0.4 -58.6 -0.6 -58.8 L-2.4 -60.6 Z", 0xE5533A)
    }
    static let thong = CGRect(x: -16, y: -56, width: 32, height: 58)
    static func pineTall(_ i: Ink, _ H: Double, _ s: Int) {
        let L = 3 * (hash(s, 1) - 0.5); i.v(ribbon([(pt(0, 1), 1.35), (pt(L * 0.4, -H * 0.5), 0.95), (pt(L, -H * 0.94), 0.45)]), [0xA87860, 0x5A3C30]); for j in 0..<8 { i.l(-0.7, -H * 0.05 * Double(j) - 1, 0.5, -H * 0.05 * Double(j) - 1.8, 0x4A2E24, 0.35) }
        for j in 0..<10 { let u = 0.36 + 0.6 * Double(j) / 9, x = L * u, y = -H * u, d = j % 2 == 0 ? 1.0 : -1, w = (12.5 - 9 * u) * (0.85 + 0.35 * hash(j, s)); i.l(x, y, x + d * w * 0.9, y - 2.2, 0x5A3C30, 0.6)
            for (z, c, o) in [(1.0, UInt32(0x1E4A3A), 0.8), (0.84, 0x2F6A4E, 0), (0.62, 0x4E8E68, -0.9), (0.36, 0x86BA88, -1.6)] { for n in 0..<6 { let q = pt(x + d * w * (0.08 + 0.17 * Double(n)), y - 1.8 - 1.4 * hash(n, j + s) + o), r = 2.5 * z * (0.8 + 0.4 * hash(n, j)); i.f(oval(q.x, q.y, r * 1.25, r * 0.62), c, 0.94); for a in 0..<5 { let e = pt(cos(.pi * (0.1 + 0.2 * Double(a))) * r * 1.7, -sin(.pi * (0.1 + 0.2 * Double(a))) * r); i.l(q.x, q.y, q.x + e.x, q.y + e.y, c, 0.4) } } } }
        for a in 0..<14 { let e = dir(Double(a) * .pi / 13) * 3.2; i.l(L, -H * 0.93, L + e.x, -H * 0.93 + e.y, a % 2 == 0 ? 0x4E8E68 : 0x86BA88, 0.6) }
    }
    static let villaFrame = CGRect(x: -22, y: -34, width: 44, height: 36)
    static func villa(_ i: Ink, _ n: Int) {
        let w: [UInt32] = [[0xFFF4DE, 0xE0C8A0], [0xF6D2C0, 0xD8A08C]][n % 2]
        i.v(i.r(-16, -14, 32, 15), w); i.v(i.r(-16, -4, 32, 5), [0xA89A8A, 0x7A6E62]); for j in 0..<22 { i.f(oval(-15 + 30 * hash(j, 3), -3.6 + 4 * hash(j, 4), 1.2, 0.9), 0xC4B8A8, 0.7) }
        let r = SVG.path("M-20 -13 L-13 -24 L16 -24 L20 -13 Z"); i.v(r, [0xB4583E, 0x74321F]); i.clip(r) { for q in 0..<8 { i.l(-20, -23 + Double(q) * 1.4, 20, -23 + Double(q) * 1.4, 0x561F12, 0.28, 0.7) } }; i.v("M-14 -12 L-14 -20 L-6.6 -29 L0.8 -20 L0.8 -12 Z", w); i.s("M-16 -18 L-6.6 -29.8 L2.8 -18", 0x74321F, 1.8); for x in [-12.0, -6.6, -1.4] { i.l(x, -13, x, -19, 0x7A4A30, 0.6) }; i.l(-14, -16.6, 0.8, -16.6, 0x7A4A30, 0.6)
        i.v(i.r(-9, -24, 4.8, 5, 0.4), [0xFFF0B8, 0xF6B85A]); i.s(i.r(-9, -24, 4.8, 5, 0.4), 0x7A4A30, 0.6); for x in [-11.4, 4, 10] { i.v(i.r(x, -11, 4.6, 6, 0.4), [0xFFF0B8, 0xF6B85A]); i.s(i.r(x, -11, 4.6, 6, 0.4), 0x7A4A30, 0.6); i.l(x + 2.3, -11, x + 2.3, -5, 0x7A4A30, 0.5) }; i.f(i.r(-4.6, -10, 4.6, 10.6), 0x6E3A22); i.v(i.r(9, -29, 3.6, 7), [0xB88A78, 0x7A5648]); for j in 0..<7 { hydrangea(i, -17 + Double(j) * 5.6, 0, 2, j + n * 9) }
    }
    static func hydrangea(_ i: Ink, _ x: Double, _ y: Double, _ r: Double, _ s: Int) {
        let cs: [[UInt32]] = [[0x7E8AE0, 0xA9B4F6, 0xDDE2FF], [0xB07ED8, 0xD0A6F0, 0xF2E0FF], [0xE087B8, 0xF4B2D4, 0xFFE4F0], [0x6FB0E0, 0xA0D2F4, 0xE2F4FF]], q = cs[Int(hash(s, 5) * 3.99)]
        for a in 0..<5 { let e = dir(Double(a) * 1.257 + 0.4) * (r * 1.25); i.f(oval(x + e.x, y - r * 0.8 + e.y * 0.7, r * 0.62, r * 0.42), a % 2 == 0 ? 0x3E7E4C : 0x57995A) }; i.f(oval(x, y - r, r, r * 0.94), q[0])
        for j in 0..<16 { let a = hash(j, s) * 2 * .pi, d = r * 0.86 * sqrt(hash(j, s + 1)), p = pt(x + cos(a) * d, y - r + sin(a) * d); i.f(oval(p.x, p.y, r * 0.26, r * 0.26), q[p.y < y - r ? 2 : 1], 0.95); i.f(oval(p.x, p.y, r * 0.08, r * 0.08), q[0]) }
    }
    static let steamFrame = CGRect(x: -4, y: -32, width: 66, height: 34)
    static let woodFrame = CGRect(x: -3, y: -28, width: 62, height: 30)
    static func woodCar(_ i: Ink, _ n: Int) {
        for x in [9.0, 15.6, 40, 46.6] { i.f(oval(x, -2.8, 2.8, 2.8), 0x16191C); i.f(oval(x, -2.8, 1.3, 1.3), 0x7A8288) }; i.f(i.r(-2, -6.6, 60, 1.8), 0x23201C); i.v(i.r(0, -21, 56, 15), n % 2 == 0 ? [0x8E4A30, 0x5E2A1C] : [0x3E6254, 0x23403A]); for j in 0..<19 { i.l(Double(j) * 3, -10.6, Double(j) * 3, -6.4, 0x2A140C, 0.3, 0.7) }; i.f(i.r(0, -11.4, 56, 0.9), 0xE0B45A)
        for j in 0..<7 { let x = 5.4 + Double(j) * 6.6; i.v(i.r(x, -19.4, 5, 7, 0.6), [0xFFF0B8, 0xF0B45A]); i.s(i.r(x, -19.4, 5, 7, 0.6), 0x2A140C, 0.5); if hash(j, n + 3) < 0.65 { i.f(oval(x + 2.5, -13.6, 1.4, 1.6), [UInt32(0xD8474A), 0x4F6FC0, 0xF2EDE0, 0x7E5BB8][j % 4]); i.f(oval(x + 2.5, -16, 1, 1.1), 0xD9A67E); i.f(oval(x + 2.4, -16.7, 1.1, 0.7), 0x2A1B14) } }
        i.v("M-2 -20.6 C0 -25.6 6 -26 10 -26 L46 -26 C50 -26 56 -25.6 58 -20.6 Z", [0xD8D2C4, 0x8E867A]); i.l(0, -21, 56, -21, 0xE0B45A, 0.6)
    }
}
