import AppKit
import SwiftUI

// Mảnh hình cho Cyberpunk, Đế chế, Thảo nguyên, Khủng long, Không gian.

extension Art {
    /// Thú và vật Fluent Emoji: khung vuông cạnh 40, chân ở y = 0.
    static let castFrame = CGRect(x: -22, y: -44, width: 44, height: 48)
    static func cast(_ i: Ink, _ n: String, hue: Double = 0) { i.cast(n, 40, foot: 2.4, hue: hue) }

    // MARK: Cyberpunk


    // MARK: Đế chế

    static func stones(_ i: Ink, _ p: Path, _ cs: [UInt32], _ s: Int) {
        let b = p.boundingRect; i.v(p, cs); i.clip(p) { var y = b.minY, r = 0; while y < b.maxY { var x = b.minX - 3 + (r % 2 == 0 ? 0 : 2); var q = 0; while x < b.maxX { let W = 3 + 2.4 * hash(q, r + s); let z = hash(q + 3, r * 7 + s); i.f(i.r(x + 0.15, y + 0.15, W - 0.3, 2.3, 0.5), z < 0.4 ? 0xFFF4DA : 0x4A3E30, z < 0.4 ? 0.16 : 0.13); x += W; q += 1 }; i.l(b.minX, y, b.maxX, y, 0x3E3428, 0.3, 0.45); y += 2.6; r += 1 } }
    }
    static func crenel(_ i: Ink, _ x: Double, _ y: Double, _ w: Double, _ c: UInt32) { let n = max(2, Int(w / 3.4)), q = w / (Double(n) * 2 - 1); for j in 0..<n { i.f(i.r(x + Double(j) * 2 * q, y - 2.6, q, 2.8), c) }; i.f(i.r(x, y - 0.6, w, 1.2), c) }
    static func mine(_ i: Ink, gold: Bool) {
        for (n, q) in [(-10.0, 9.0, 8.0), (6, 11, 10), (-1, 13, 12.6), (13, 7, 5.6)].enumerated() { let p = SVG.path("M\(q.0 - q.1 * 0.6) 1 L\(q.0 - q.1 * 0.5) \(-q.2 * 0.55) L\(q.0 - q.1 * 0.1) \(-q.2) L\(q.0 + q.1 * 0.35) \(-q.2 * 0.75) L\(q.0 + q.1 * 0.6) 1 Z"); i.v(p, gold ? [0xD8C49A, 0x8A7448] : [0xD8D4CC, 0x86807A]); i.f(poly([(q.0 - q.1 * 0.1, -q.2), (q.0 + q.1 * 0.35, -q.2 * 0.75), (q.0 + q.1 * 0.1, -q.2 * 0.3)]), 0xFFFFFF, 0.25); i.s(p, 0x4A3E30, 0.4, 0.7)
            for j in 0..<7 { let x = q.0 + (hash(j, n) - 0.5) * q.1 * 0.8, y = -q.2 * 0.7 * hash(j, n + 4); if gold { i.f(poly([(x - 1.2, y), (x, y - 1.6), (x + 1.2, y), (x, y + 0.9)]), 0xFFD23A); i.f(poly([(x - 1.2, y), (x, y - 1.6), (x, y + 0.2)]), 0xFFF3B0) } else { i.l(x, y, x + 1.6, y - 0.6, 0x5E5850, 0.4) } } }
    }
    static func keep(_ i: Ink) {
        let st: [UInt32] = [0xC8C0B4, 0x7E766C]
        stones(i, i.r(-26, -20, 52, 21), st, 21); crenel(i, -26, -20, 52, 0xD8D0C4); stones(i, i.r(-12, -40, 24, 41), st, 31); crenel(i, -13.4, -40, 26.8, 0xD8D0C4); for x in [-29.0, 29] { stones(i, i.r(x - 6, -30, 12, 31), st, Int(x) + 60); crenel(i, x - 7, -30, 14, 0xD8D0C4); i.arch(x - 1.2, -18, 2.4, 5.6, 0x2A2018) }
        for x in [-7.0, 0, 7] { i.arch(x - 1.3, -28, 2.6, 6, 0xFFC86A, frame: 0x4A4238) }; i.arch(-5, 1, 10, 13, 0x2A2018, frame: 0xD8D0C4); for x in stride(from: -4.0, to: 5, by: 1.8) { i.l(x, 0, x, -10.6, 0x5A5248, 0.6) }; for y in stride(from: -9.0, to: 0, by: 2) { i.l(-4.6, y, 4.6, y, 0x5A5248, 0.6) }; i.l(0, -42, 0, -55, 0x5A3A22, 0.9)
        for j in 0..<6 { bush(i, -24 + Double(j) * 9.6, 0.4, 1.7, 90 + j) }
    }

    // MARK: Thảo nguyên


    // MARK: Khủng long


    // MARK: Không gian

}
