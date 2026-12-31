import SwiftUI

// Cảnh nhập vai của từng theme, ghép từ các mảnh trong Art và phần chuyển động vẽ sống.


extension Pen {
    func put(_ key: String, _ f: CGRect, _ x: Double, _ y: Double, _ z: Double = 1, flip: Bool = false, alpha: Double = 1, rot: Double = 0, _ p: (Ink) -> Void) {
        guard x + f.width * z * k > 0, x - f.width * z * k < w else { return }
        Art.put(g, key, f, x, y, z * k, flip: flip, alpha: alpha, rot: rot, p)
    }
    var small: Bool { w < 480 * k }
    func frac(_ x: Double) -> Double { x - x.rounded(.down) }
    /// Đi qua đi lại hết chiều dài dock. Trả về vị trí, hướng và độ rõ ở hai đầu.
    func stroll(_ sec: Double, _ off: Double, _ m: Double = 30) -> (x: Double, flip: Bool, a: Double) {
        let u = (t / sec + off).truncatingRemainder(dividingBy: 2), back = u >= 1, v = back ? 2 - u : u, a = shape.radius + m * k
        return (a + v * (w - a * 2), back, min(1, min(frac(u), 1 - frac(u)) * sec * 0.9))
    }
    func gait(_ off: Double = 0, _ sp: Double = 1.1) -> (Int, Double) { let f = Int(frac(t * sp + off) * 12); return (f, sin(Double(f) / 12 * 2 * .pi)) }

    // MARK: Đường tàu

    func tau() {
        if on(1) { rim(0x1B4226, 0.7) }
        let a = shape.radius * 0.8, base = top - 3 * k, spots: [(Double, Double, Int)] = small ? [(0.62, 0.8, 1)] : [(0.13, 1, 1), (0.34, 0.8, 2), (0.56, 1.05, 3), (0.86, 0.95, 4)]
        if on(1) { for s in spots { put("hill\(s.2)", Art.hillFrame, s.0 * w, base, s.1) { Art.hill($0, s.2) } } }
        if !small, on(1) {
            put("farm", Art.farmFrame, w * 0.24, base, 0.92, Art.farm); put("farm", Art.farmFrame, w * 0.93, base, 0.8, flip: true, Art.farm); put("station", Art.stationFrame, w * 0.685, base, 1, Art.station)
            for (x, h, l) in [(0.05, 34.0, 3.0), (0.062, 26, -2), (0.43, 36, -3), (0.442, 28, 3), (0.78, 33, 2)] { put("palm\(h)", CGRect(x: -20, y: -52, width: 40, height: 54), x * w, base, 0.95) { Art.palm($0, h, l) } }
            put("tree1", CGRect(x: -20, y: -36, width: 40, height: 38), w * 0.615, base, 0.9) { Art.tree($0, 0, 32, 5) }; put("tree2", CGRect(x: -20, y: -36, width: 40, height: 38), w * 0.33, base, 0.75) { Art.tree($0, 0, 32, 9) }
            for (n, x) in [0.40, 0.408, 0.835].enumerated() { put("plant\(n)", CGRect(x: -8, y: -18, width: 20, height: 20), x * w, base + 1, 0.8, flip: n == 1) { Art.planter($0, [0x7A4E9C, 0x3E6E9C, 0xC2474E][n]) } }
        }
        if !small, live {
            let b = gait(0, 0.35); put("buf\(b.0)", Art.buffaloFrame, w * 0.485 + 30 * k * sin(t * 0.05), base + 1, 0.72, flip: cos(t * 0.05) < 0) { Art.buffalo($0, Double(b.0) / 12 * 2 * .pi, boy: true) }
        }
        let n = max(1, Int((w - a * 2) / (230 * k))), gap = (w - a * 2) / Double(n)
        if on(2) {
        for i in 0..<n { let x = a + Double(i) * gap; for d in [-5.0, 0, 5] { var p = Path(); p.move(to: pt(x + d * k, top - 47 * k)); p.addQuadCurve(to: pt(x + gap + d * k, top - 47 * k), control: pt(x + gap / 2, top - 36 * k)); g.stroke(p, with: c(0x2B2A2E, 0.5), lineWidth: 0.6) } }
        for i in 0...n { put("telepole", CGRect(x: -9, y: -52, width: 18, height: 54), a + Double(i) * gap, top - 2 * k) { i in i.v(i.r(-0.9, -48, 1.8, 48), [0x8A6A4C, 0x4F3A28]); i.v(i.r(-7, -45.4, 14, 1.4), [0x8A6A4C, 0x4F3A28]); i.l(-5, -44, 0, -39, 0x4F3A28, 0.7); i.l(5, -44, 0, -39, 0x4F3A28, 0.7); for x in [-5.0, 0, 5] { i.f(i.r(x - 0.7, -47.4, 1.4, 2, 0.5), 0xDDE6EA) } } }
        g.scoped { l in l.clip(to: Path(roundedRect: CGRect(x: a - 6 * k, y: top - 8 * k, width: w - a * 2 + 12 * k, height: 10 * k), cornerRadius: 2 * k)); var x = a - 8 * k; while x < w - a + 8 * k { Art.put(l, "ballast", CGRect(x: 0, y: -8, width: 160, height: 10), x, top, k, Art.ballast); x += 160 * k } }
        }
        guard live, let u = Pen.trainProgress(t) else { return }
        let z = 0.96, m = min(max(cars, 2), 8), pitch = 73.4 * z * k, full = Double(m) * pitch + 80 * k, head = -10 * k + u * (w + full + 40 * k), y = top - 7 * k + 0.25 * k * sin(t * 17)
        g.scoped { l in l.clip(to: box(a - 5 * k, 0, w - a * 2 + 10 * k, bot))
            glow(head - 2 * k, y - 11 * k, 26 * k, 0xFFF3B0, 0.75, l); l.fill(poly([(head - 5 * k, y - 11 * k), (head + 80 * k, y - 20 * k), (head + 80 * k, y), (head - 5 * k, y - 10 * k)]), with: .linearGradient(Gradient(colors: [Color(hex: 0xFFF3B0, 0.45), Color(hex: 0xFFF3B0, 0)]), startPoint: pt(head, 0), endPoint: pt(head + 80 * k, 0)))
            for j in 0..<9 { let v = frac(t * 0.7 + Double(j) / 9), r = (2 + 7 * v) * k; l.fill(oval(head - 44 * k - v * 60 * k, y - (30 + 13 * v) * k, r * 1.3, r), with: c(0x55585E, 0.32 * (1 - v))) }
            for i in (0..<m).reversed() { let X = head - 78 * z * k - Double(i + 1) * pitch; if X > -pitch && X < w { Art.put(l, "coach\(i % 4)", Art.coachFrame, X, y, z * k) { Art.coach($0, i % 4) } } }
            Art.put(l, "loco", Art.locoFrame, head - 78 * z * k, y, z * k, Art.loco) }
    }

    // MARK: Cầu Rồng


    // MARK: Sài Gòn mưa


    // MARK: Bến sông


    // MARK: Cà phê

    func caphe() {
        if on(1) { rim(0x2A150A, 0.8, 1.4) }; let x = small ? w * 0.72 : w * 0.64, y = top + 0.5 * k
        func steam(_ d: Double) { var p = Path(); p.move(to: pt(x + d * k, y - 37 * k)); for i in 1...10 { let v = Double(i); p.addLine(to: pt(x + d * k + (1 + v * 0.22) * k * sin(t * 1.6 + v * 0.8 + d), y - (37 + v * 2.5) * k)) }; g.stroke(p, with: .linearGradient(Gradient(colors: [.white.opacity(0.7), .white.opacity(0)]), startPoint: pt(0, y - 37 * k), endPoint: pt(0, y - 62 * k)), style: StrokeStyle(lineWidth: 1.8 * k, lineCap: .round, lineJoin: .round)) }
        if live { steam(-3.6); steam(0.4); steam(4) }
        if on(1) { put("phin", Art.phinFrame, x, y, 1, Art.phin); if !small { put("paper", Art.paperFrame, x - 78 * k, y, 1, Art.paper); put("phin", Art.phinFrame, w * 0.12, y, 0.86, flip: true, Art.phin) } }
        guard live else { return }
        let d = frac(t * 0.8); g.fill(oval(x, y - (21.4 - 6.4 * d * d) * k, 0.8 * k, 1.3 * k), with: c(0x3B1D0E))
        g.scoped { l in l.translateBy(x: w * (small ? 0.3 : 0.31), y: y); l.scaleBy(x: -0.86 * k, y: 0.86 * k); Critter(kind: .calico, pose: .make(.sleep, .calico), t: t, wag: 0.25, res: 0.86 * k * Critter.unit * 2).draw(l) }
    }

    // MARK: Bể cá

    private func n(_ i: Int) -> Bool { i % 2 == 0 }

    // MARK: Phố cổ, đồng lúa (điểm ảnh)


    // MARK: Giáng sinh


    // MARK: Tết

    func tet() {
        if on(1) { rim(0xC8241F, 0.55, 1.2) }
        guard live else { return }; let z = small ? 0.62 : 0.86
        for side in small ? [false] : [false, true] { put("branch", Art.branchFrame, side ? w : 0, top, z, flip: side, rot: (side ? -1 : 1) * 0.005 * sin(t * 0.8), Art.branch) }
        for i in 0..<Int(w / (50 * k)) { let u = frac(t * (0.055 + 0.04 * hash(i, 1)) + hash(i)), x = (hash(i, 2) * w + u * 70 * k + 9 * k * sin(t * 0.9 + Double(i))).truncatingRemainder(dividingBy: w), y = 8 * k + u * (top + h - 12 * k), a = t * 1.1 + Double(i); guard y < top || edge(x) > 0.2 else { continue }
            g.scoped { l in l.opacity = min(1, u * 6) * min(1, (1 - u) * 6); l.translateBy(x: x, y: y); l.rotate(by: .radians(a)); l.scaleBy(x: k * 0.55, y: k * 0.55 * (0.4 + 0.6 * abs(cos(a * 0.8)))); let p = SVG.path("M0 6 C-5 3.4 -6.2 -2 -3 -4.4 C-1.8 -5.2 -0.8 -4.8 0 -3.8 C0.8 -4.8 1.8 -5.2 3 -4.4 C6.2 -2 5 3.4 0 6 Z"); l.fill(p, with: .linearGradient(Gradient(colors: [Color(hex: 0xFFD3DE), Color(hex: 0xEE6E95)]), startPoint: pt(0, -5), endPoint: pt(0, 6))); l.stroke(p, with: c(0xD94A78, 0.5), lineWidth: 0.6) } }
    }

    // MARK: Sa Pa

    func sapa() {
        let run = min(120, w / k / 5)
        @discardableResult func hill(_ s: Double, _ amp: Double, _ y: Double, _ col: [UInt32], _ l: GraphicsContext, taper: Bool = false, lit: UInt32? = nil) -> Path { var p = Path(), r = Path(); p.move(to: pt(0, taper ? top + 1 : bot)); var x = 0.0
            while x <= w { let yy = ridge(s, amp, y, x), q = pt(x, taper ? top + 1 - (top + 1 - yy) * edge(x, run) : yy); p.addLine(to: q); if x == 0 || taper && q.y > top - 0.5 { r.move(to: q) } else { r.addLine(to: q) }; x += 5 }; p.addLine(to: pt(w, taper ? top + 1 : bot)); p.closeSubpath()
            l.fill(p, with: .linearGradient(Gradient(colors: col.map { Color(hex: $0) }), startPoint: pt(0, y - amp), endPoint: pt(0, y + 10 * k))); if let q = lit { l.stroke(r, with: c(q, 0.55), lineWidth: 1 * k) }; return p }
        func mist(_ i: Int, _ y: Double, _ a: Double, _ l: GraphicsContext) { let W = (190 + 120 * hash(i, 2)) * k, sp = (3 + 4 * hash(i, 1)) * k, x = (hash(i) * w + t * sp).truncatingRemainder(dividingBy: w + W * 2) - W
            l.scoped { m in m.translateBy(x: x, y: y); m.scaleBy(x: 1, y: 0.07 + 0.03 * hash(i, 3)); m.fill(oval(0, 0, W, W), with: .radialGradient(Gradient(colors: [.white.opacity(a), .white.opacity(0)]), center: .zero, startRadius: 0, endRadius: W)) } }
        if on(1) { let far = hill(1, 52 * k, top + 6 * k, [0x9FBFC6, 0xCFE0DE], g, taper: true, lit: 0xFFFFFF); hill(1.7, 30 * k, top + 6 * k, [0x6E9C9C, 0x9CBFB6], g, taper: true, lit: 0xE4F2EA)
            if live { g.scoped { l in l.clip(to: far); for i in 0..<3 { mist(i, top - 10 * k, 0.75, l) } } } }
        let base = top + 0.5 * k
        if on(2) {
        for (x, z, n) in small ? [(0.7, 0.8, 1)] : [(0.12, 0.8, 1), (0.135, 0.6, 2), (0.335, 0.85, 3), (0.47, 0.65, 1), (0.61, 0.85, 2), (0.78, 0.7, 3), (0.9, 0.85, 1)] { put("fir\(n)", CGRect(x: -14, y: -42, width: 28, height: 44), x * w, base, z) { i in // cây sa mộc
            i.v(i.r(-0.9, -40, 1.8, 41), [0x7A5A3C, 0x4A3322]); for r in 0..<9 { let y = -4 - Double(r) * 4.1, W = 11.6 - Double(r) * 1.15 + 1.4 * hash(r, n); for d in [-1.0, 1] { i.v(ribbon([(pt(0, y - 3), 0.7), (pt(d * W * 0.5, y - 2.4), 1.7), (pt(d * W, y + 0.6), 0.4)]), r % 2 == 0 ? [0x4F8A6A, 0x24503E] : [0x3F7A5E, 0x1E4636]) } } } }
        if small { put("stilt", Art.stiltFrame, w * 0.42, base - 1 * k, 0.8, Art.stilt) } else { for (x, f) in [(0.215, false), (0.255, true), (0.555, false), (0.835, true)] { put("stilt", Art.stiltFrame, x * w, base - 2 * k, 0.88, flip: f, Art.stilt) } }
        }
        if !small, live {
            for (x, f) in [(0.215, false), (0.255, true), (0.555, false), (0.835, true)] { let X = x * w + (f ? 4 : -4) * k; for j in 0..<6 { let v = frac(t * 0.13 + Double(j) / 6), r = (1.4 + 5 * v) * k; g.fill(oval(X + (7 * v + 1.6 * sin(t * 0.7 + v * 6)) * k, base - (28 + 22 * v) * k, r * 1.2, r), with: c(0xFFFFFF, 0.42 * (1 - v))) } }
            for n in 0..<3 { let s = stroll(230 + 30 * Double(n), 0.24 + 0.05 * Double(n)), f = gait(Double(n) * 0.33, 0.9); put("hm\(n % 2)", Art.hmongFrame, s.x + Double(n) * 13 * k, base - 0.8 * k * abs(f.1), 0.9, flip: s.flip, alpha: s.a) { Art.hmong($0, n % 2) } } }
        inside { l in
            if on(3) { hill(1.3, 30 * k, top + 32 * k, [0x7FAAA6, 0x5E8E88], l) }; if live { for i in 3..<6 { mist(i, top + 20 * k, 0.5, l) } }
            let cs: [UInt32] = [0x5A8E5E, 0x8DB95A, 0x6FA45A, 0xB5CC62, 0x5E9658, 0x93BC58, 0x4C8054]
            if on(4) { for j in 0..<7 { let y = top + (44 + 5.4 * Double(j)) * k; hill(2.1, 28 * k, y, [cs[j], cs[j]], l, lit: j % 2 == 0 ? 0xF2F6C4 : 0xCFEAF0) }
                hill(2.9, 14 * k, bot + 1 * k, [0x3A6A58, 0x24483E], l, lit: 0x7FB08A) }; if live { for i in 6..<9 { mist(i, bot - 13 * k, 0.32, l) } }
        }
        if on(4) { rim(0xFFFFFF, 0.2) }
    }

    // MARK: Dây tóc

    private func put(_ key: String, _ f: CGRect, _ x: Double, _ y: Double, _ p: (Ink) -> Void) { put(key, f, x, y, 1, p) }
}

extension Art {
}

