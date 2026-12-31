import SwiftUI

extension Art {
    static let vendorFrame = CGRect(x: -16, y: -28, width: 32, height: 30)
    static func vendor(_ i: Ink, _ st: Double = 1.2) {
        for d in [-11.0, 11] { i.l(d, -18, d - 3, -7, 0x8A6A42, 0.4); i.l(d, -18, d + 3, -7, 0x8A6A42, 0.4); i.v("M\(d - 4.6) -7 L\(d + 4.6) -7 C\(d + 4) -3.6 \(d + 2.6) -2.4 \(d) -2.4 C\(d - 2.6) -2.4 \(d - 4) -3.6 \(d - 4.6) -7 Z", [0xC9A063, 0x8D6636]); for n in 0..<7 { i.f(oval(d - 3.4 + Double(n) * 1.1, -7.4 - (n % 2 == 0 ? 0.8 : 0), 1.1, 1), d < 0 ? [0xF2A12E, 0xE2612D][n % 2] : [0x6DB548, 0xD63F5A][n % 2]) } }
        person(i, 0x7A4E9C, 0x26222B, hat: true, step: st); i.s("M-13 -17.4 Q0 -20.6 13 -17.4", 0xB98A4C, 0.9)
    }
    static let umbrellaFrame = CGRect(x: -10, y: -36, width: 24, height: 38)
    static func umbrella(_ i: Ink, _ col: UInt32, _ shirt: UInt32, _ st: Double = 1.4) {
        person(i, shirt, 0x2C3146, step: st, dress: shirt == 0xF7F3EE); i.f(ribbon([(pt(1, -16.6), 1), (pt(3.2, -17.6), 0.8), (pt(4.2, -19.6), 0.7)]), shirt); i.l(4.2, -18, 3, -33, 0x9AA2AE, 0.55)
        i.v("M-7.6 -26 C-6 -33.4 11 -34.6 13.4 -26.8 C11.6 -28 9.6 -27.8 8.2 -26.4 C6.6 -27.8 4.4 -27.8 3 -26.2 C1.4 -27.6 -0.8 -27.4 -2.2 -26 C-3.8 -27.2 -6 -27.2 -7.6 -26 Z", [col, col]); for x in [-2.2, 3, 8.2] { i.s("M3 -33 Q\((x + 3) / 2 + (x - 3) * 0.3) -31 \(x) -26.2", 0x000000, 0.35, 0.3) }; i.s("M-5.6 -28.4 C-3 -31.6 1 -32.4 4 -32.4", 0xFFFFFF, 0.6, 0.5); i.l(3, -33, 3, -34.6, 0x9AA2AE, 0.7)
    }
    static let egretFrame = CGRect(x: -11, y: -24, width: 26, height: 26)
    static func egret(_ i: Ink, fly: Double? = nil) {
        if let f = fly { let u = sin(f); i.f("M-10 -11 L-3 -12.6 L-3 -9.6 Z", 0x2A2A2A); i.f(oval(0, -11.4, 5.4, 2.2), 0xFFFFFF); i.f(ribbon([(pt(4, -11.6), 1.2), (pt(6.6, -13), 0.9), (pt(8, -13.2), 1)]), 0xFFFFFF); i.f("M8.6 -14 L13 -12.6 L8.6 -12.4 Z", 0xF2A93B); i.v("M-3 -11.6 C-4 \(-11.6 - 9 * u) -7 \(-11.6 - 11 * u) -10 \(-11.6 - 9 * u) C-6 \(-11.6 - 5 * u) 1 -11 3 -11.4 Z", [0xFFFFFF, 0xD5DEE4]); return }
        for x in [-0.4, 1.4] { i.l(x, -7, x + 0.3, 0, 0x2C2A28, 0.5); i.l(x + 0.3, 0, x + 1.8, 0, 0x2C2A28, 0.5) }
        i.v("M-8.6 -6.4 C-5 -11 2 -12.8 4.4 -9.6 C4.4 -6.4 0 -5.2 -8.6 -6.4 Z", [0xFFFFFF, 0xDCE4E8]); i.s("M-7.6 -6.6 C-4 -8.6 -1 -9 2 -8.4", 0xB9C6CE, 0.4)
        i.s(ribbonLine([pt(3.4, -9.4), pt(6, -12), pt(3.8, -15), pt(5, -18.4), pt(6.6, -19)]), 0xFFFFFF, 1.5); i.f(oval(6.6, -19, 1.7, 1.3), 0xFFFFFF); i.f("M8 -19.6 L13 -18.2 L8 -18.2 Z", 0xF2A93B); i.f(oval(7.2, -19.3, 0.3, 0.3), 0x1B1B1B); i.s("M5.4 -19.6 C3.6 -19.8 2.4 -18.6 1.8 -17.4", 0xFFFFFF, 0.4)
    }
    static func ribbonLine(_ p: [P]) -> Path { smooth(p, closed: false) }
}
