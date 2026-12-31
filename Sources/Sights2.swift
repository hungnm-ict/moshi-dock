import SwiftUI

// Cảnh của mười theme thêm sau: năm thành phố và năm phong cách.

extension Pen {
    /// Đi lại trong một đoạn của dock (0...1).
    func pace(_ a: Double, _ b: Double, _ sec: Double, _ off: Double) -> (x: Double, flip: Bool, a: Double) {
        let u = (t / sec + off).truncatingRemainder(dividingBy: 2), back = u >= 1, v = back ? 2 - u : u; return ((a + (b - a) * v) * w, back, min(1, min(frac(u), 1 - frac(u)) * sec * 0.9))
    }
    /// Bóng soi dưới nước.
    func mirror(_ l: GraphicsContext, _ key: String, _ f: CGRect, _ x: Double, _ z: Double, _ a: Double, flip: Bool = false, _ p: (Ink) -> Void) {
        l.scoped { m in m.translateBy(x: x + 1.4 * k * sin(t * 0.9 + x * 0.01), y: top); m.scaleBy(x: 1, y: -0.58); Art.put(m, key, f, 0, 0, z * k, flip: flip, alpha: a, p) }
    }
    func ripples(_ l: GraphicsContext, _ n: Int, _ hi: UInt32, _ a: Double) { var p = Path(); for i in 0..<n { let x = hash(i, 6) * w + 6 * k * sin(t * 0.5 + Double(i)), y = top + pow(hash(i, 7), 1.2) * h; p.addRect(CGRect(x: x, y: y, width: (10 + 34 * hash(i, 8)) * k, height: 0.9)) }; l.fill(p, with: c(hi, a)) }
    /// Dãy sương trôi ngang.
    func haze(_ n: Int, _ y0: Double, _ y1: Double, _ col: UInt32, _ a: Double, _ sp: Double = 5) {
        for i in 0..<n { let W = (170 + 130 * hash(i, 2)) * k, x = (hash(i) * w + t * sp * (0.6 + hash(i, 1)) * k).truncatingRemainder(dividingBy: w + W * 2) - W, y = top - (y0 + (y1 - y0) * hash(i, 4)) * k, e = min(1, max(0, min(x, w - x) - shape.radius) / W)
            g.scoped { m in m.translateBy(x: x, y: y); m.scaleBy(x: 1, y: 0.055); m.fill(oval(0, 0, W, W), with: .radialGradient(Gradient(colors: [Color(hex: col, a * e), Color(hex: col, 0)]), center: .zero, startRadius: 0, endRadius: W)) } }
    }
    /// Dải núi vẽ một lần, thấp dần về hai đầu.
    func range(_ key: String, _ s: Double, _ H: Double, _ cs: [UInt32], _ a: Double = 1) {
        let L = w / k - shape.radius * 1.4 / k; Art.put(g, "\(key)\(Int(L))", CGRect(x: 0, y: -62, width: L, height: 64), shape.radius * 0.7, top, k, alpha: a) { i in
            var p = Path(), r = Path(); p.move(to: pt(0, 1)); var x = 0.0; while x <= L { let e = min(1, min(x, L - x) / 160), y = -H * e * (0.52 + 0.3 * sin(x * 0.011 * s + s * 3) + 0.14 * sin(x * 0.029 * s + s) + 0.05 * sin(x * 0.083 * s)); p.addLine(to: pt(x, y)); if x == 0 { r.move(to: pt(x, y)) } else { r.addLine(to: pt(x, y)) }; x += 3 }; p.addLine(to: pt(L, 1)); p.closeSubpath(); i.v(p, cs); i.s(r, 0xFFFFFF, 0.6, 0.35) }
    }
    func petals(_ n: Int, _ cs: [UInt32], _ z: Double, _ path: String) { let q = SVG.path(path); for i in 0..<Int(w / (Double(n) * k)) { let u = frac(t * (0.05 + 0.04 * hash(i, 1)) + hash(i)), x = (hash(i, 2) * w + u * 60 * k + 8 * k * sin(t * 0.9 + Double(i))).truncatingRemainder(dividingBy: w), y = 10 * k + u * (top - 8 * k), a = t * 1.1 + Double(i); g.scoped { l in l.opacity = min(1, u * 6) * min(1, (1 - u) * 6) * edge(x); l.translateBy(x: x, y: y); l.rotate(by: .radians(a)); l.scaleBy(x: k * z, y: k * z * (0.4 + 0.6 * abs(cos(a * 0.8)))); l.fill(q, with: c(cs[i % cs.count])) } } }
    /// Bờ kè đá dọc mép trên.
    func quay(_ a: Double, _ b: Double, _ top1: UInt32, _ low: UInt32) { let L = max(shape.radius * 0.8, a * w), R = min(w - shape.radius * 0.8, b * w); g.fill(Path(roundedRect: CGRect(x: L, y: top - 1.6 * k, width: R - L, height: 4.4 * k), cornerRadius: 1.6 * k), with: .linearGradient(Gradient(colors: [Color(hex: top1), Color(hex: low)]), startPoint: pt(0, top - 1.6 * k), endPoint: pt(0, top + 2.8 * k))) }
    /// Giữ hình nằm gọn trong hai đầu dock.
    func hold(_ x: Double, _ half: Double) -> Double { let m = half * k + shape.radius * 0.5; return m * 2 > w ? w / 2 : min(max(x, m), w - m) }
    /// Trải một hình dọc theo cả dock, thu nhỏ ở hai đầu.
    func strip(_ n: Int, _ f: (Int, Double, Double) -> Void) { for i in 0..<n { let u = (Double(i) + 0.5) / Double(n); f(i, u * w, n == 1 ? 0.7 : 0.72 + 0.28 * sin(u * .pi)) } }

    // MARK: Hà Nội

    func hanoi() {
        let far: [UInt32] = [0x7FA58C, 0x9CBF9A, 0xBBD4A8], near: [UInt32] = [0x3C6E48, 0x558C52, 0x86B566], n = small ? 1 : max(4, Int(w / (200 * k)))
        if on(1) { strip(n) { i, x, z in put("grove\(i % 2)", Art.grove, hold(x, 124 * z), top, z * 1.02, flip: i % 2 == 1, alpha: 0.75) { Art.trees($0, 3 + i % 2, far, 34) } } }; if live { haze(6, 4, 22, 0xFFFFFF, 0.6) }
        if on(2) { strip(small ? 1 : max(5, Int(w / (185 * k)))) { i, x, z in put("groveN\(i % 3)", Art.grove, hold(x + 40 * k, 100 * z), top, z * 0.8, flip: i % 2 == 0, alpha: 0.96) { Art.trees($0, 9 + i % 3, i % 3 == 1 ? [0x3C6E48, 0x6A8A44, 0xD8623C] : near, 21) } } }
        if live { inside { l in
            if !small { for (x, z) in [(0.105, 1.0), (0.895, 0.9)] { mirror(l, "khue", Art.khue, w * x, z, 0.2) { Art.khueVan($0) } }; mirror(l, "huc", Art.huc, w * 0.27, 1, 0.42, Art.theHuc) }
            mirror(l, "tower", Art.turtleFrame, w * 0.5, small ? 0.9 : 1.12, 0.5, Art.turtleTower); ripples(l, 80, 0xE4F4D0, 0.22); ripples(l, 30, 0x1E4634, 0.3) } }
        if on(3) { quay(0, small ? 0.2 : 0.175, 0xD8CDB4, 0x8A7E68); quay(small ? 0.84 : 0.66, 1, 0xD8CDB4, 0x8A7E68); rim(0xE4F4D0, 0.25) }
        if !small, on(3) {
            put("huc", Art.huc, w * 0.27, top + 2 * k, 1, Art.theHuc); put("khue", Art.khue, w * 0.105, top - 1.6 * k, 0.98, Art.khueVan); put("cotco", Art.cotco, w * 0.895, top - 1.6 * k, 0.98, Art.flagTower)
            let fx = w * 0.895, fy = top - 45 * k; g.stroke(Path { $0.move(to: pt(fx, fy)); $0.addLine(to: pt(fx, fy - 17 * k)) }, with: c(0xD8DEE8), lineWidth: 0.8 * k); if live { g.scoped { l in l.translateBy(x: fx, y: fy - 17 * k); flag(l, k, t * 4) } }
            for (n, x) in [0.70, 0.735, 0.835].enumerated() { put("lamp", Art.lampFrame, x * w, top - 1.6 * k, 0.7, flip: n == 1, Art.lamp) }
        }
        if !small, live {
            let v = pace(0.67, 0.97, 95, 0.3), f = gait(0.2, 1); put("fb\(f.0)", Art.flowerFrame, v.x, top - 1.4 * k, 0.86, flip: v.flip, alpha: v.a) { Art.flowerBike($0, 1.4 * f.1) }
            for n in 0..<3 { let s = pace(0.68, 0.98, 110 + 24 * Double(n), 0.5 + 0.43 * Double(n)), f = gait(Double(n) * 0.3, 1); put("folk\(n % 4)-\(f.0)", Art.folkFrame, s.x, top - 1.4 * k, 0.84, flip: s.flip, alpha: s.a) { Art.folk($0, n % 4, 1.4 * f.1) } }
            let y = pace(0.67, 0.98, 60, 1.2); put("cyclo", Art.cycloFrame, y.x + (y.flip ? 20 : -20) * k, top - 1.2 * k, 0.8, flip: y.flip, alpha: y.a, Art.cyclo)
        }
        if on(3) { put("tower", Art.turtleFrame, w * 0.5, top, small ? 0.9 : 1.12, Art.turtleTower) }
        guard live else { return }
        let s = pace(0.38, 0.62, 120, 0.1), up = max(0, min(1, 1.6 * sin(t * 0.09 + 1.2))); if up > 0 { g.scoped { l in l.clip(to: box(0, 0, w, top + 1.5 * k)); Art.put(l, "cast-turtle", Art.castFrame, s.x, top + (15 - 12 * up) * k, 0.42 * k, flip: !s.flip) { Art.cast($0, "turtle") } }; for d in 0..<2 { let v = frac(t * 0.4 + Double(d) / 2); g.stroke(oval(s.x, top + 2 * k, (8 + 9 * v) * k, 1.8 * k), with: c(0xF4FFE8, 0.6 * up * (1 - v)), lineWidth: 0.8) } }
        petals(56, [0xE5533A, 0xF2A23C, 0xC9D45A], 0.42, "M0 6 C-4 2 -4 -3 0 -6 C4 -3 4 2 0 6 Z")
    }
}
