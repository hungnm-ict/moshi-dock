import SwiftUI

extension Mural {
    static let treeMid = -7.0
    static let treeSize = 56.0

    private static func treeHue(_ a: Double) -> UInt32 {
        let t = a / .pi
        return t < 0.33 ? 0x5AD86A : t < 0.67 ? 0x5AA8FF : 0xFF5A4A
    }
    private static func treePoint(_ a: Double, _ r: Double) -> CGPoint { pt(cos(a) * r, treeMid - sin(a) * r) }

    static func exileCenter(_ i: Ink, _ m: Double) {
        i.at(m, 0) { passiveTree(i) }
        i.at(m - 112, 0) { mapDevice(i) }
        i.at(m, 0) { currency(i) }
    }

    private static func passiveTree(_ i: Ink) {
        let R = treeSize, dome = SVG.path("M\(-R - 2) 1 L\(-R - 2) \(treeMid) C\(-R - 2) \(treeMid - R * 0.58) \(-R * 0.58) \(treeMid - R) 0 \(treeMid - R) C\(R * 0.58) \(treeMid - R) \(R + 2) \(treeMid - R * 0.58) \(R + 2) \(treeMid) L\(R + 2) 1 Z")
        i.glow(0, treeMid, R * 1.35, 0xE8B45A, 0.32); i.v(dome, [0x1A2028, 0x0A0D12])
        i.clip(dome) {
            i.glow(-R * 0.62, treeMid, R * 0.62, 0xE83A2A, 0.34); i.glow(R * 0.62, treeMid, R * 0.62, 0x2FC85A, 0.3); i.glow(0, treeMid - R * 0.62, R * 0.6, 0x2F7FF0, 0.42)
            for (n, r) in [9.0, 17, 26, 35, 44, 51].enumerated() {
                let count = [6, 9, 14, 18, 24, 28][n]
                for j in 0..<count where hash(j, n + 3) > 0.16 {
                    let a = Double(j) / Double(count) * .pi * 1.16 - 0.25, b = Double(j + 1) / Double(count) * .pi * 1.16 - 0.25
                    var p = Path(); p.move(to: treePoint(a, r)); p.addQuadCurve(to: treePoint(b, r), control: treePoint((a + b) / 2, r * 1.015)); i.s(p, 0x9A7A46, 0.55, 0.85)
                }
                for j in 0...count {
                    let a = Double(j) / Double(count) * .pi * 1.16 - 0.25, big = (j + n) % 5 == 0, next = [17.0, 26, 35, 44, 51, 51][n]
                    if n < 5, hash(j, n + 11) > 0.42 { let p = treePoint(a, r), q = treePoint(a + 0.05 * (hash(j, n) - 0.5), next); i.l(p.x, p.y, q.x, q.y, 0x9A7A46, 0.5, 0.75) }
                    let z = treePoint(a, r), size = big ? 2.1 : 1.05
                    i.f(oval(z.x, z.y, size + 0.7, size + 0.7), 0xC8A05A); i.f(oval(z.x, z.y, size, size), big ? treeHue(min(.pi, max(0, a))) : 0x3A3224)
                }
            }
            for (n, line) in treeRoutes.enumerated() {
                var p = Path(); for (q, s) in line.enumerated() { let z = treePoint(s.0, s.1); if q == 0 { p.move(to: z) } else { p.addLine(to: z) } }
                let c = [0xFF8A6A, 0x9AD0FF, 0x9AF0A0][n] as UInt32
                i.s(p, c, 2.6, 0.3); i.s(p, 0xFFE9A8, 1)
                for (q, s) in line.enumerated() { let z = treePoint(s.0, s.1), big = q == line.count - 1; if big { i.glow(z.x, z.y, 8, c, 0.8) }; i.f(oval(z.x, z.y, big ? 3.2 : 1.5, big ? 3.2 : 1.5), 0xFFE9A8); i.f(oval(z.x, z.y, big ? 2.2 : 0.8, big ? 2.2 : 0.8), c) }
            }
        }
        i.glow(0, treeMid, 12, 0xFFD88A, 0.8); i.f(oval(0, treeMid, 6, 6), 0x2A1E10); i.s(oval(0, treeMid, 6, 6), 0xF0C878, 1.2); i.f(oval(0, treeMid, 3.2, 3.2), 0xFFF0C8)
        i.s(dome, 0xC8A05A, 1.3); i.s(dome, 0xFFE9B0, 0.4, 0.8)
    }

    static let treeRoutes: [[(Double, Double)]] = [
        [(2.4, 6), (2.5, 17), (2.72, 26), (2.5, 35), (2.62, 44), (2.82, 44)],
        [(1.5, 6), (1.72, 17), (1.55, 26), (1.72, 35), (1.5, 44), (1.32, 49)],
        [(0.8, 6), (0.72, 17), (0.5, 26), (0.66, 35), (0.42, 35), (0.32, 45)],
    ]

    static let gates: [Double] = [-46, -31, -17, 17, 31, 46]
    private static func mapDevice(_ i: Ink) {
        let stone: [UInt32] = [0xA89C84, 0x443C30]
        for (n, x) in gates.enumerated() { i.at(x, n == 2 || n == 3 ? -22 : n == 1 || n == 4 ? -19 : -15, n == 2 || n == 3 ? 1.1 : 0.95) { gate(i) } }
        i.v("M-22 1 L-18 -4 L18 -4 L22 1 Z", stone); i.v("M-14 -3.6 L-11 -8.6 L11 -8.6 L14 -3.6 Z", stone)
        i.f(oval(0, -9, 12.4, 3), 0x2E281E); i.s(oval(0, -9, 12.4, 3), 0xD8B46A, 1); i.f(oval(0, -9.2, 8.4, 1.9), 0x3AC8F0); i.f(oval(0, -9.4, 4.4, 1), 0xF0FFFF)
        for a in 0..<4 { i.f(i.r(-15 + Double(a) * 9, -2.8, 3, 1.6, 0.4), 0xE8C478) }
        i.v(i.r(-3.4, -21, 6.8, 11), [0x9AF4FF, 0x5AD0FF], [0, 0.6]); i.at(0, -19, rot: 0.1) { i.f(i.r(-4.4, -3.2, 8.8, 6.4, 0.6), 0xE8D8AE); i.s("M-3 -1 Q-1 -2.4 0 0 Q1.4 2 3 0.4", 0x9A3A24, 0.6); i.s(i.r(-4.4, -3.2, 8.8, 6.4, 0.6), 0x7A5A34, 0.5) }
    }
    private static func gate(_ i: Ink) {
        i.glow(0, 0, 21, 0x3A9AFF, 0.45); i.f(oval(0, 0, 6.4, 14.4), 0x123A8A); i.v(oval(0, 0, 5.4, 13.2), [0xD8F4FF, 0x4AA4FF, 0x1A3EA8]); i.f(oval(0, 0.4, 3, 8.6), 0x0E1E5A, 0.8); i.f(oval(0, 0.6, 1.2, 4), 0xE8FBFF); i.s(oval(0, 0, 6, 14), 0xBFE6FF, 0.6)
    }

    static func coinFace(_ i: Ink, _ r: Double, _ cs: [UInt32], _ kind: Int) {
        i.glow(0, 0, r * 2, cs[1], 0.5); i.f(oval(0, 0, r + 0.9, r + 0.9), 0x1A120A); i.v(oval(0, 0, r, r), cs)
        for a in 0..<12 where kind != 3 { let t = Double(a) * .pi / 6; i.f(oval(cos(t) * r * 0.9, sin(t) * r * 0.9, r * 0.13, r * 0.13), cs[0]) }
        if kind == 3 {
            i.s(oval(0, 0, r * 0.94, r * 0.94), 0xE8C478, r * 0.24); i.v(oval(0, 0, r * 0.74, r * 0.74), [0xF4FFFF, 0x8AC8E0, 0x3A6A8A]); i.s("M\(-r * 0.4) \(r * 0.2) L\(r * 0.2) \(-r * 0.45) M\(-r * 0.1) \(r * 0.36) L\(r * 0.4) \(-r * 0.2)", 0xFFFFFF, r * 0.1, 0.9); return
        }
        i.v("M\(-r * 0.5) \(-r * 0.3) C\(-r * 0.5) \(-r * 0.8) \(r * 0.5) \(-r * 0.8) \(r * 0.5) \(-r * 0.3) C\(r * 0.5) \(r * 0.3) \(r * 0.24) \(r * 0.72) 0 \(r * 0.74) C\(-r * 0.24) \(r * 0.72) \(-r * 0.5) \(r * 0.3) \(-r * 0.5) \(-r * 0.3) Z", [cs[0], cs[1]])
        for d in [-1.0, 1] { i.f(oval(d * r * 0.22, -r * 0.12, r * 0.13, r * 0.09), 0x2A1808); i.l(d * r * 0.08, -r * 0.3, d * r * 0.4, -r * 0.34, cs[2], r * 0.08) }
        i.l(0, -r * 0.1, 0, r * 0.18, cs[2], r * 0.09)
        if kind == 0 { i.f(oval(0, r * 0.42, r * 0.18, r * 0.16), 0x2A1808) } else { i.l(-r * 0.18, r * 0.4, r * 0.18, r * 0.4, 0x2A1808, r * 0.08) }
        if kind == 2 { for a in 0..<7 { let t = Double.pi * (1.15 + 0.7 * Double(a) / 6); i.l(cos(t) * r * 0.62, sin(t) * r * 0.62, cos(t) * r * 1.16, sin(t) * r * 1.16, cs[0], r * 0.13) } }
    }

    private static func currency(_ i: Ink) {
        for (n, d) in drops.enumerated() {
            i.v(i.r(d.x - 2.2, -62, 4.4, 58), [d.beam, d.beam], [0, 0.6]); i.v(i.r(d.x - 0.6, -62, 1.2, 58), [0xFFFFFF, 0xFFFFFF], [0, 0.8]); i.glow(d.x, 0, 12, d.beam, 0.6)
            let w = d.wide, y = d.label
            i.f(i.r(d.x - w / 2 - 0.6, y - 4.4, w + 1.2, 8.8), d.edge); i.f(i.r(d.x - w / 2, y - 3.8, w, 7.6), d.fill); i.text(d.name, d.x, y, 5.4, d.ink, .semibold)
            i.v("M\(d.x - 9) 1 L\(d.x - 6) -2.6 L\(d.x + 6) -2.6 L\(d.x + 9) 1 Z", n % 2 == 0 ? [0x72827E, 0x2C3836] : [0x64726E, 0x26302E])
        }
    }
    struct Drop { var x: Double, name: String, wide: Double, label: Double, fill: UInt32, ink: UInt32, edge: UInt32, beam: UInt32, coin: [UInt32], kind: Int }
    static let drops: [Drop] = [
        Drop(x: 76, name: "Chaos Orb", wide: 31, label: -27, fill: 0xE8C478, ink: 0x1A120A, edge: 0x1A120A, beam: 0xFFC84A, coin: [0xF8E0A0, 0xC8923A, 0x5A3410], kind: 0),
        Drop(x: 101, name: "Exalted Orb", wide: 35, label: -39, fill: 0xF07A2A, ink: 0xFFFFFF, edge: 0xFFFFFF, beam: 0xFF8A3A, coin: [0xFFF0B8, 0xE8B43A, 0x7A4A10], kind: 1),
        Drop(x: 126, name: "Divine Orb", wide: 32, label: -27, fill: 0xFFFFFF, ink: 0xD81E1E, edge: 0xD81E1E, beam: 0xFF4A3A, coin: [0xFFE4C0, 0xD88A4A, 0x6A3418], kind: 2),
        Drop(x: 153, name: "Mirror of Kalandra", wide: 52, label: -51, fill: 0x101820, ink: 0x8AF0FF, edge: 0x8AF0FF, beam: 0x6AE8FF, coin: [0xE8FBFF, 0x8AC8E0, 0x3A6A8A], kind: 3),
    ]

    static let exileCast: [Actor] = drops.enumerated().map { n, d in
        Actor(key: "drop\(d.kind)", x: d.x, y: -11.5, frame: CGRect(x: -18, y: -18, width: 36, height: 36), off: Double(n) * 0.27, move: .bob(2.2, 3.2)) { i, _ in coinFace(i, 7.6, d.coin, d.kind) }
    }

    static func exileWeb(_ i: Ink, _ L: Double, _ H: Double) {
        let n = Int(L / 21)
        func node(_ j: Int, _ r: Int) -> CGPoint { pt(12 + Double(j) * 21 + 9 * (hash(j, r + 30) - 0.5), 13 + Double(r) * (H - 22) / 2 + 7 * (hash(j, r + 40) - 0.5)) }
        for j in 0..<n { for r in 0..<3 {
            let a = node(j, r)
            if j + 1 < n, hash(j, r + 50) > 0.25 { let b = node(j + 1, r); i.l(a.x, a.y, b.x, b.y, 0xC8A05A, 0.7, 0.5) }
            if r < 2, hash(j, r + 60) > 0.45 { let b = node(j, r + 1); i.l(a.x, a.y, b.x, b.y, 0xC8A05A, 0.7, 0.5) }
        } }
        for j in 0..<n { for r in 0..<3 {
            let a = node(j, r), big = (j + r * 2) % 6 == 0, c: UInt32 = [0xFF5A4A, 0x5AA8FF, 0x5AD86A][j * 3 / max(1, n)]
            if big { i.glow(a.x, a.y, 9, c, 0.4) }
            i.f(oval(a.x, a.y, big ? 3.6 : 1.9, big ? 3.6 : 1.9), 0xC8A05A, 0.85); i.f(oval(a.x, a.y, big ? 2.6 : 1.2, big ? 2.6 : 1.2), big ? c : 0x1C2827)
        } }
    }
}

extension Stage {
    func exile() {
        let m = X(0.5)
        for (n, x) in Mural.gates.enumerated() { pulse(m + (x - 112) * k, top - (n == 2 || n == 3 ? 22 : n == 1 || n == 4 ? 19 : 15) * k, 17, 0x7AC8FF, 0.05, 0.7, 2.8, Double(n) * 0.17) }
        pulse(m - 112 * k, top - 10 * k, 20, 0x6AE0FF, 0.15, 0.75, 3.6, flat: 0.5)
        for (n, line) in Mural.treeRoutes.enumerated() {
            let c = [0xFF7A5A, 0x7AC0FF, 0x7AF08A][n] as UInt32, points = line.map { CGPoint(x: m + cos($0.0) * $0.1 * k, y: top + (Mural.treeMid - sin($0.0) * $0.1) * k) }
            let l = sprite("spark\(n)", scaled(CGRect(x: -6, y: -6, width: 12, height: 12), k), points[0].x, points[0].y) { g, _ in g.fill(oval(0, 0, 6 * self.k, 6 * self.k), with: .radialGradient(Gradient(colors: [.white, Color(hex: c, 0.8), Color(hex: c, 0)]), center: .zero, startRadius: 0, endRadius: 6 * self.k)) }
            loop(l, "position", 5, off: Double(n) / 3, points); loop(l, "opacity", 5, off: Double(n) / 3, times: [0, 0.1, 0.85, 1], [0, 1, 1, 0])
            pulse(points.last!.x, points.last!.y, 11, c, 0.1, 0.9, 5, Double(n) / 3 + 0.5)
        }
        pulse(m, top + Mural.treeMid * k, 16, 0xFFD88A, 0.15, 0.7, 4)
        for (n, d) in Mural.drops.enumerated() { pulse(m + d.x * k, top - 10 * k, 17, d.beam, 0.05, 0.55, 3.2, Double(n) * 0.27) }
        cast()
        pulse(X(0.125), top - 57 * k, 14, 0xFFD58A, 0.1, 0.7, 6)
        for i in 0..<5 { let W = (170 + 130 * hash(i, 2)) * k; fog(W, 0.045, top - (1 + 10 * hash(i, 4)) * k, (4 + 5 * hash(i, 1)) * k, hash(i, 12)) { x in 0.24 * min(1, max(0, min(x, self.w - x) - self.radius) / W) } }
    }
}
