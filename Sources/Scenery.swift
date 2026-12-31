import SwiftUI

extension Ink {
    func faint(_ a: Double, _ f: () -> Void) { c.saveGState(); c.setAlpha(a); c.beginTransparencyLayer(auxiliaryInfo: nil); f(); c.endTransparencyLayer(); c.restoreGState() }
    func plus(_ f: () -> Void) { c.saveGState(); c.setBlendMode(.plusLighter); f(); c.restoreGState() }
    func put(_ x: Double, _ y: Double, _ z: Double, flip: Bool = false, rot: Double = 0, _ f: (Ink) -> Void) { at(x, y, flip ? -z : z, z, rot: rot) { f(self) } }
}

extension Mural {
    static func pick<T>(_ plain: T, _ day: T) -> T { Tone.air == nil ? plain : day }
    static func hold(_ x: Double, _ half: Double, _ L: Double) -> Double { let m = half + 10; return m * 2 > L ? L / 2 : min(max(x, m), L - m) }
    static func strip(_ L: Double, _ n: Int, _ f: (Int, Double, Double) -> Void) { for j in 0..<n { let u = (Double(j) + 0.5) / Double(n); f(j, u * L, n == 1 ? 0.7 : 0.72 + 0.28 * sin(u * .pi)) } }
    static func ridge(_ i: Ink, _ L: Double, _ H: Double, _ s: Double, _ cs: [UInt32], _ line: Double = 0.35) { let p = range(L, H, s); i.v(p, cs); i.s(p, 0xFFFFFF, 0.6, line) }
    static func quay(_ i: Ink, _ L: Double, _ a: Double, _ b: Double, _ hi: UInt32, _ low: UInt32) { let x = max(12, a * L), e = min(L - 12, b * L); i.v(i.r(x, -1.6, e - x, 4.4, 1.6), [hi, low]) }
    static func wavy(_ i: Ink, _ L: Double, _ H: Double, _ y: Double, _ amp: Double, _ f: Double, _ cs: [UInt32], _ line: UInt32? = nil) {
        func at(_ x: Double) -> P { pt(x, y + amp * sin(x * f) + amp * 0.5 * sin(x * f * 2.7 + y)) }
        var e = Path(); e.move(to: at(-4)); var x = -4.0; while x <= L + 4 { x += 4; e.addLine(to: at(x)) }
        var p = e; p.addLine(to: pt(L + 8, H + 2)); p.addLine(to: pt(-4, H + 2)); p.closeSubpath(); i.v(p, cs)
        if let line { i.s(e, line, 1.1, 0.7) }
    }
    static func specks(_ i: Ink, _ L: Double, _ H: Double, _ n: Int, _ cs: [UInt32], _ z0: Double, _ z1: Double, _ a: Double, flat: Double = 1, y0: Double = 0, _ s: Int = 7) {
        for j in 0..<Int(Double(n) * L / 1400) { let z = z0 + (z1 - z0) * hash(j, s); i.f(oval(L * hash(j, s + 1), H * y0 + H * (1 - y0) * hash(j, s + 2), z, z * flat), cs[j % cs.count], a) }
    }
    static func stroller(_ key: String, _ frame: CGRect, _ a: Double, _ b: Double, _ sec: Double, _ off: Double, y: Double = 0, z: Double = 0.86, step: Double = 1.4, every: Double = 1, isBig: Bool = true, _ f: @escaping (Ink, Double) -> Void) -> Prop {
        Prop(key: key, u: a, y: y, z: z, frame: frame, way: .walk(a, b, sec), off: off, steps: 12, every: every, isBig: isBig) { i, t in f(i, step * sin(t * 2 * .pi)) }
    }
    static func parked(_ key: String, _ frame: CGRect, _ a: Double, _ b: Double, _ sec: Double, _ off: Double, y: Double = 0, z: Double = 0.86, isBig: Bool = true, _ f: @escaping (Ink) -> Void) -> Prop {
        Prop(key: key, u: a, y: y, z: z, frame: frame, way: .walk(a, b, sec), off: off, isBig: isBig) { i, _ in f(i) }
    }
}

extension Stage {
    func spot(_ x: Double) -> Double { (x - shift) * k }
    func haze(_ n: Int, _ y0: Double, _ y1: Double, _ a: Double, _ speed: Double = 5) {
        for j in 0..<(small ? max(1, n / 2) : n) { let W = (170 + 130 * hash(j, 2)) * k; fog(W, 0.055, top - (y0 + (y1 - y0) * hash(j, 4)) * k, speed * (0.6 + hash(j, 1)) * k, hash(j)) { x in a * min(1, max(0, min(x, self.w - x) - self.radius) / W) } }
    }
    func drift(_ key: String, _ gap: Double, _ colors: [UInt32], _ z: Double, _ path: String, _ speed: Double = 0.05) {
        let q = SVG.path(path)
        falling(key, gap, z, 60 * k, 10 * k, top - 4 * k, speed, sway: 8, edged: true) { g, i in g.fill(q, with: .color(Color(hex: colors[i % colors.count]))) }
    }
    func smoke(_ u: Double, _ y: Double, _ H: Double, _ color: UInt32 = 0xFFFFFF, _ alpha: Double = 0.42, _ n: Int = 4, _ sec: Double = 7, r0: Double = 1.5, r1: Double = 6) {
        let a = k; puffs(n, X(u), top + y * a, sec, color, r0 * a, r1 * a, alpha, 1.2) { CGPoint(x: (8 * $0 + 2 * sin($0 * 6)) * a, y: -H * $0 * a) }
    }
    func neon(_ l: CALayer, _ sec: Double, _ off: Double, _ low: Double = 0, _ high: Double = 1) {
        let dim = Tone.air == nil ? 1 : Tone.dark
        sampled(l, "opacity", sec, off: off, 24) { dim * (low + (high - low) * max(0, sin($0 * 2 * .pi))) }
    }
    func clipped(_ f: () -> Void) { let l = group(CGRect(x: radius * 0.8, y: 0, width: w - radius * 1.6, height: bot)) { into.bounds.origin.x = radius * 0.8; f() }; l.masksToBounds = true }
    func passBy(_ l: CALayer, _ length: Double, _ sec: Double, _ share: Double, _ off: Double) { let end = w + (length + 20) * k; loop(l, "position.x", sec, off: off, times: [0, share, 1], [-20 * k, end, end]) }
}
