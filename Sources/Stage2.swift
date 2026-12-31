import SwiftUI

extension Stage {
    private var units: Double { Mural.span(w / k) }
    private var shift: Double { Mural.shift(spec.theme, w / k) }
    private func X(_ u: Double) -> Double { (u * units - shift) * k }

    func mural() {
        switch spec.theme {
        case .tokyo: band(0); tokyo()
        case .singapore: singapore()
        case .london: london()
        case .thuonghai: band(0); thuonghai()
        case .bacgiang: band(0); bacgiang()
        case .hamquy: band(0); hamquy()
        case .luuday: band(0); luuday()
        case .anhhung: band(0); anhhung()
        case .longdat: skyClouds(4, 2.6); band(0); longdat()
        case .khoivuong: skyClouds(4, 4.4); band(0); khoivuong()
        default: band(0)
        }
    }

    private func pulse(_ x: Double, _ y: Double, _ r: Double, _ color: UInt32, _ low: Double, _ high: Double, _ sec: Double, _ off: Double = 0, flat: Double = 1) {
        let R = r * k, l = sprite("pulse\(color)\(Int(r * 10))\(flat)", CGRect(x: -R, y: -R * flat, width: R * 2, height: R * 2 * flat), x, y) { g, _ in
            g.scoped { m in m.scaleBy(x: 1, y: flat); m.fill(oval(0, 0, R, R), with: .radialGradient(Gradient(colors: [Color(hex: color), Color(hex: color, 0)]), center: .zero, startRadius: 0, endRadius: R)) }
        }
        loop(l, "opacity", sec, off: off, [low, high, low])
    }
    private func flame(_ x: Double, _ y: Double, _ z: Double, _ off: Double) {
        pulse(x, y - 2 * z * k, 9 * z, 0xFF9A3A, 0.35, 0.62, 1.7, off); let s = z * k
        sprite("flame\(Int(z * 100))", scaled(CGRect(x: -3, y: -8, width: 6, height: 9), s), x, y, frames: 10, every: 0.9, off: off) { g, u in
            let q = sin(u * 2 * .pi), v = cos(u * 4 * .pi), H = 6.4 + 0.8 * v
            var p = Path(); p.move(to: pt(0, 0.4 * s)); p.addQuadCurve(to: pt(q * 0.9 * s, -H * s), control: pt(-2.6 * s, -2.4 * s)); p.addQuadCurve(to: pt(0, 0.4 * s), control: pt(2.6 * s, -2.4 * s))
            g.fill(p, with: .linearGradient(Gradient(colors: [Color(hex: 0xFFF3B0), Color(hex: 0xFFB030), Color(hex: 0xF0561E)]), startPoint: .zero, endPoint: pt(0, -H * s))); g.fill(oval(0, -1.4 * s, 0.8 * s, 1.4 * s), with: .color(Color(hex: 0xFFFBE0)))
        }
    }
    private func dots(_ key: String, _ frames: [Dots], _ u: Double, _ x: Double, _ y: Double, every sec: Double, off: Double = 0) -> CALayer {
        let q = u * k, f = frames[0].frame(q), n = frames.count
        return sprite(key, f, x, y, frames: n, every: sec, off: off) { g, t in g.withCGContext { c in frames[min(n - 1, Int((t * Double(n)).rounded()))].draw(Ink(c: c), 0, 0, q) } }
    }
    private func embers(_ n: Int, _ a: Double, _ b: Double, _ y0: Double, _ y1: Double, _ colors: [UInt32], _ r: Double) {
        for i in 0..<n {
            let c = colors[i % colors.count], R = r * k * (0.6 + 0.7 * hash(i, 41)), x = X(a + (b - a) * hash(i, 42)), sec = 5 + 5 * hash(i, 43)
            let l = sprite("ember\(c)\(i % 5)", CGRect(x: -R * 2, y: -R * 2, width: R * 4, height: R * 4), x, y0) { g, _ in g.fill(oval(0, 0, R * 2, R * 2), with: .radialGradient(Gradient(colors: [Color(hex: c), Color(hex: c, 0)]), center: .zero, startRadius: R * 0.3, endRadius: R * 2)) }
            sampled(l, "position", sec, off: hash(i, 44), 16) { CGPoint(x: x + (10 * $0 * (hash(i, 45) - 0.3) + 2.6 * sin($0 * 9 + Double(i))) * self.k, y: y0 + (y1 - y0) * $0) }
            loop(l, "opacity", sec, off: hash(i, 44), times: [0, 0.12, 0.6, 1], [0, 0.95, 0.7, 0])
        }
    }
    private func inBody(_ f: () -> Void) { let l = group(CGRect(x: 0, y: top, width: w, height: h)) { into.bounds.origin.y = top; f() }; l.masksToBounds = true; l.cornerRadius = radius; l.cornerCurve = .continuous }
    private func skyClouds(_ n: Int, _ u: Double) {
        for i in 0..<n {
            let c = Pixel.cloud(12 + 2 * i, i), l = dots("pixcloud\(i)\(Int(u * 10))", [c], u, 0, top - (40 + 12 * hash(i, 61)) * k, every: 1), W = Double(c.width) * u * k / 2, sec = (w + W * 2) / ((2.2 + 1.6 * hash(i, 62)) * k), off = (Double(i) + 0.4 * hash(i, 63)) / Double(n)
            loop(l, "position.x", sec, off: off, [-W, w + W]); sampled(l, "opacity", sec, off: off, 30) { 0.92 * min(1, max(0, min($0, 1 - $0)) * 9) }
        }
    }
    private func hop(_ l: CALayer, _ a: Double, _ b: Double, _ ground: Double, _ sec: Double, _ off: Double, high: Double, beat: Double) {
        walk(l, X(a), X(b), sec, off); sampled(l, "position.y", beat, off: off * 3, 12) { ground - high * self.k * pow(max(0, sin($0 * 2 * .pi)), 0.8) }
    }

    private func bacgiang() {
        for i in 0..<4 { let W = (150 + 120 * hash(i, 2)) * k; fog(W, 0.05, top - (14 + 18 * hash(i, 4)) * k, (3 + 3 * hash(i, 1)) * k, hash(i)) { x in 0.4 * min(1, max(0, min(x, self.w - x) - self.radius) / W) } }
        let peak = X(Mural.peak)
        for n in 0..<4 {
            let color: UInt32 = [0xE5483A, 0xF5B83D, 0x3E7FD0, 0x35A37A][n], l = art("gondola\(n)", Mural.gondolaFrame, peak, top, 0.8) { Mural.gondola($0, color) }
            sampled(l, "position", 34, off: Double(n) / 4, 24) { let p = Mural.cablePoint($0); return CGPoint(x: peak + p.x * self.k, y: self.top + (p.y + 1) * self.k) }
            loop(l, "opacity", 34, off: Double(n) / 4, times: [0, 0.05, 0.95, 1], [0, 1, 1, 0])
        }
        let boat = art("quanho", Mural.quanhoFrame, 0, top - 2.4 * k, 0.86) { Mural.quanho($0) }
        sampled(boat, "position.x", 64, off: 0.1, 40) { peak + (-6 + 52 * sin($0 * 2 * .pi)) * self.k }
        sampled(boat, "transform.rotation.z", 4.2, off: 0.2, 12) { 0.022 * sin($0 * 2 * .pi) }
        guard !small else { return }
        for n in 0..<3 {
            let shirt: UInt32 = [0xF2EDE2, 0xE8705A, 0x6FA8D8][n], z = 0.98, l = art("moto\(n)", Mural.motoFrame, 0, top, z) { Mural.lycheeMoto($0, shirt) }
            walk(l, X(0.045), X(0.955), 58 + 11 * Double(n), 0.18 + 0.62 * Double(n)); sampled(l, "position.y", 0.46, off: Double(n) * 0.3, 6) { self.top - 0.35 * self.k * sin($0 * .pi) }
        }
        let f = Art.folkFrame, z = 0.8 * k
        for n in 0..<2 { let l = sprite("folk\(n)", scaled(f, z), 0, top, frames: 12, every: 1, off: Double(n) * 0.4) { g, u in Art.put(g, "folk\(n)-\(Int((u * 12).rounded()))", f, 0, 0, z) { Art.folk($0, n, 1.4 * sin(u * 2 * .pi)) } }; walk(l, X(0.2), X(0.4), 60 + 14 * Double(n), 0.3 + 0.7 * Double(n)) }
    }

    private func tokyo() {
        let f = Mural.bulletFrame, z = 0.95, clip = group(CGRect(x: radius, y: 0, width: w - radius * 2, height: bot)) {
            let l = art("bullet", f, 0, top, z) { Mural.bullet($0) }, end = w + 4 * k, start = -10 * k
            loop(l, "position.x", 40, times: [0, 0.2, 1], [start, end + 190 * k, end + 190 * k])
        }
        clip.masksToBounds = true
        pulse(X(0.565), top - 28 * k, 30, 0xFF7A3A, 0.1, 0.42, 6); pulse(X(0.82), top - 40 * k, 16, 0x7AE8FF, 0.1, 0.5, 5, 0.4)
        for j in 0..<5 { pulse(X(0.565) + 0, top - (58 - Double(j) * 0) * k, 3.4, 0xFF4A3A, 0, j == 0 ? 1 : 0, 2.2) }
        let petal = SVG.path("M0 5 C-4 2 -4 -3 -1 -5 L0 -3.6 L1 -5 C4 -3 4 2 0 5 Z")
        falling("sakura", 44, 0.46, 74 * k, 10 * k, bot - 6 * k, 0.05, sway: 9, edged: true) { g, i in g.fill(petal, with: .color(Color(hex: [0xFFD3DF, 0xF9B4CA, 0xFFE6EE][i]))) }
    }

    private func singapore() {
        let R = 21.0, y = top - 27 * k, x = X(0.85)
        let l = sprite("flyer", scaled(CGRect(x: -R - 3, y: -R - 3, width: R * 2 + 6, height: R * 2 + 6), k), x, y) { g, _ in g.withCGContext { c in c.scaleBy(x: self.k, y: self.k); Mural.flyer(Ink(c: c)) } }
        loop(l, "transform.rotation.z", 26, [0, 2 * Double.pi])
        band(0)
        ripples(70, 0xE8FBFA, 0.2, 4)
        let mx = X(0.71) + 6.4 * k, my = top - 24 * k
        sprite("spout", scaled(CGRect(x: -1, y: -3, width: 25, height: 30), k), mx, my, frames: 16, every: 0.8) { g, u in
            let k = self.k; for j in 0..<34 { let v = (Double(j) / 34 + u / 3).truncatingRemainder(dividingBy: 1), spread = (hash(j, 7) - 0.5) * 3.2 * v; g.fill(oval((20 * v + spread) * k, (-5 * v + 30 * v * v + spread * 0.4) * k, (0.6 + 0.7 * v) * k, (0.7 + 0.8 * v) * k), with: .color(Color(hex: j % 3 == 0 ? 0xFFFFFF : 0xCDEFF6, 0.85 * (1 - 0.5 * v)))) }
        }
        for (u, H, o) in [(0.325, 40.0, 0.0), (0.352, 30, 0.3), (0.3, 27, 0.6), (0.625, 34, 0.45)] { pulse(X(u), top - H * 0.94 * k, H * 0.42, 0xF07AF0, 0.08, 0.5, 7, o, flat: 0.5) }
        if !small { inBody { let b = art("bumboat", Mural.junkFrame, 0, top + 13 * k, 0.72) { Mural.junk($0) }; walk(b, X(0.12), X(0.62), 130, 0.45) } }
    }

    private func london() {
        let R = 24.0, l = sprite("eye", scaled(CGRect(x: -R - 3, y: -R - 3, width: R * 2 + 6, height: R * 2 + 6), k), X(0.335), top - 30 * k) { g, _ in g.withCGContext { c in c.scaleBy(x: self.k, y: self.k); Mural.eye(Ink(c: c)) } }
        loop(l, "transform.rotation.z", 32, [0, 2 * Double.pi])
        band(0); ripples(70, 0xF0F5F8, 0.2, 4)
        for i in 0..<5 { let W = (170 + 130 * hash(i, 2)) * k; fog(W, 0.05, top - (6 + 22 * hash(i, 4)) * k, (3 + 3 * hash(i, 1)) * k, hash(i, 9)) { x in 0.42 * min(1, max(0, min(x, self.w - x) - self.radius) / W) } }
        guard !small else { return }
        for n in 0..<2 { walk(art("bus", Mural.busFrame, 0, top - 0.8 * k, 1) { Mural.bus($0) }, X(0.05), X(0.95), 84 + 16 * Double(n), 0.24 + 0.9 * Double(n)) }
        for n in 0..<2 { walk(art("cab", Mural.cabFrame, 0, top - 0.8 * k, 0.92) { Mural.cab($0) }, X(0.05), X(0.95), 57 + 9 * Double(n), 0.7 + 0.8 * Double(n)) }
    }

    private func thuonghai() {
        for (y, r, o) in [(-14.0, 11.0, 0.0), (-39, 9, 0.35), (-48.4, 5, 0.7)] { pulse(X(0.565), top + y * k, r, 0xFF7AC0, 0.05, 0.6, 4.4, o) }
        pulse(X(0.665), top - 40 * k, 26, 0x7AE0FF, 0.03, 0.3, 7, 0.2); pulse(X(0.705), top - 49 * k, 9, 0xBFD0FF, 0, 0.6, 5, 0.6); pulse(X(0.742), top - 48 * k, 10, 0xFFE7A0, 0.05, 0.6, 5.6, 0.1)
        ripples(50, 0xFF9ACB, 0.24, 3); ripples(50, 0x8AE8FF, 0.22, 3)
        guard !small else { return }
        for n in 0..<2 { let l = art("junk", Mural.junkFrame, 0, top + 1 * k, 0.95) { Mural.junk($0) }; walk(l, X(0.06), X(0.94), 190 + 40 * Double(n), 0.3 + 0.75 * Double(n)); sampled(l, "transform.rotation.z", 4.6, off: Double(n) * 0.4, 12) { 0.018 * sin($0 * 2 * .pi) } }
    }

    private func hamquy() {
        pulse(X(0.5), top - 14 * k, 34, 0xFF5A1E, 0.12, 0.5, 3.4)
        for (u, n) in [(40.0 / units, 0xFF3A2E as UInt32), (1 - 40 / units, 0x3A8AFF)] { pulse(X(u), top - 13 * k, 17, n, 0.05, 0.42, 4, n == 0xFF3A2E ? 0 : 0.5) }
        for (u, hs) in [(0.225, [5.0, 8, 4]), (0.245, [7.0, 4]), (0.37, [6.0, 9, 5]), (0.63, [8.0, 5, 6]), (0.77, [5.0, 7])] { for (j, q) in hs.enumerated() { flame(X(u) + Double(j) * 4.4 * k, top - (q + 0.8) * k, 0.5, u * 7 + Double(j) * 0.37) } }
        for d in [-1.0, 1] { flame(X(0.5) + d * 38 * k, top - 26 * k, 1.25, d * 0.3) }
        embers(small ? 8 : 26, 0.06, 0.94, top + 3 * k, top - 54 * k, [0xFF7A2A, 0xFFC04A, 0xFF4A1E], 0.8)
        inBody { for (j, u) in [0.12, 0.31, 0.52, 0.74, 0.9].enumerated() { pulse(X(u), bot - 2 * k, 46, 0xFF4A12, 0.08, 0.42, 5, Double(j) * 0.23, flat: 0.34) } }
    }

    private func luuday() {
        pulse(X(0.5), top - 9 * k, 26, 0x6AD0FF, 0.15, 0.75, 4, flat: 0.55)
        for j in 0..<3 {
            let r = 15 * k, l = sprite("rune", CGRect(x: -r - 1, y: -r * 0.2 - 1, width: r * 2 + 2, height: r * 0.4 + 2), X(0.5), top - 9 * k) { g, _ in g.stroke(oval(0, 0, r, r * 0.18), with: .color(Color(hex: 0xBFF0FF)), lineWidth: 0.9) }
            loop(l, "position.y", 4.2, off: Double(j) / 3, [top - 9 * k, top - 34 * k]); loop(l, "opacity", 4.2, off: Double(j) / 3, times: [0, 0.2, 1], [0, 0.8, 0]); loop(l, "transform.scale", 4.2, off: Double(j) / 3, [1.0, 0.6])
        }
        for (u, r, c, o) in [(0.395, 4.4, UInt32(0xFF5A4A), 0.0), (0.62, 4.4, 0x5AE07A, 0.33), (0.66, 4, 0x5AA8FF, 0.66)] { pulse(X(u), top - (11.6 + r * 1.3) * k, r * 2.6, c, 0.05, 0.75, 3.6, o) }
        pulse(X(0.125), top - 57 * k, 14, 0xFFD58A, 0.1, 0.7, 6)
        for i in 0..<7 { let W = (170 + 130 * hash(i, 2)) * k; fog(W, 0.055, top - (3 + 22 * hash(i, 4)) * k, (4 + 5 * hash(i, 1)) * k, hash(i, 12)) { x in 0.36 * min(1, max(0, min(x, self.w - x) - self.radius) / W) } }
        embers(small ? 4 : 12, 0.44, 0.56, top - 6 * k, top - 50 * k, [0x9AE8FF, 0xD8F8FF], 0.6)
    }

    private func anhhung() {
        let ground = top, u = 1.55
        for (n, x) in [(0, X(0.6775) - 28 * k), (1, X(0.6775) + 28 * k)] { flame(x, ground - 11 * k, 0.9, Double(n) * 0.4) }
        pulse(X(0.6775), top - 12 * k, 15, 0xC88AFF, 0.1, 0.7, 3.8)
        guard !small else { return }
        for n in 0..<4 { let l = dots("hero\(n)", [Pixel.hero(n, 0), Pixel.hero(n, 1)], u, 0, ground, every: 0.5, off: Double(n) * 0.25); walk(l, X(0.06) + Double(3 - n) * 21 * k, X(0.76) + Double(3 - n) * 21 * k, 96, 0.36) }
        for (n, c) in [(0x5FD85A as UInt32, 0x2A7A34 as UInt32, 0xC8FFB0 as UInt32), (0x5AB8F0, 0x245A9A, 0xD0F4FF), (0xF07AB0, 0x9A2F66, 0xFFD8EA)].enumerated() { let l = dots("slime\(n)", [Pixel.slime(c.0, c.1, c.2, false), Pixel.slime(c.0, c.1, c.2, true)], 1.4, 0, ground, every: 1.1, off: Double(n) * 0.3); hop(l, 0.4 + 0.13 * Double(n), 0.56 + 0.13 * Double(n), ground, 34 + 7 * Double(n), 0.2 + 0.4 * Double(n), high: 6, beat: 1.1) }
        for n in 0..<2 { let l = dots("bat", Pixel.bat, 1.3, 0, top - 40 * k, every: 0.36, off: Double(n) * 0.5); walk(l, X(0.5 + 0.1 * Double(n)), X(0.78 + 0.1 * Double(n)), 26 + 6 * Double(n), Double(n) * 0.7); sampled(l, "position.y", 5, off: Double(n) * 0.4, 14) { self.top - (40 + 6 * sin($0 * 2 * .pi)) * self.k } }
    }

    private func longdat() {
        let ground = top
        inBody { for (j, u) in Mural.hollows.enumerated() { pulse(X(u), top + 41 * k, 26, 0xFFB84A, 0.08, 0.4, 1.9, Double(j) * 0.31) } }
        guard !small else { return }
        for (n, c) in [(0x4FD87A as UInt32, 0x1F7A48 as UInt32, 0xC4FFD0 as UInt32), (0x5A9AF5, 0x2448A0, 0xD0E4FF), (0xB87AF0, 0x5A2F9A, 0xEAD8FF)].enumerated() { let l = dots("mud\(n)", [Pixel.slime(c.0, c.1, c.2, false), Pixel.slime(c.0, c.1, c.2, true)], 1.5, 0, ground, every: 1.2, off: Double(n) * 0.3); hop(l, 0.06 + 0.3 * Double(n), 0.3 + 0.31 * Double(n), ground, 48 + 9 * Double(n), 0.3 + 0.5 * Double(n), high: 9, beat: 1.2) }
        let miner = dots("miner", [Pixel.hero(3, 0), Pixel.hero(3, 1)], 1.45, 0, ground, every: 0.5); walk(miner, X(0.24), X(0.72), 74, 0.42)
        let rabbit = dots("bunny", [Pixel.bunny], 1.2, 0, ground, every: 1); hop(rabbit, 0.56, 0.9, ground, 40, 0.6, high: 5, beat: 0.9)
    }

    private func khoivuong() {
        guard !small else { return }
        for (n, a) in [("pig", [Pixel.pig(0), Pixel.pig(1)], 0.13, 0.3, 66.0), ("sheep", [Pixel.sheep(0), Pixel.sheep(1)], 0.36, 0.6, 82), ("cow", [Pixel.cow(0), Pixel.cow(1)], 0.55, 0.88, 94), ("sheep", [Pixel.sheep(0), Pixel.sheep(1)], 0.7, 0.94, 72)].enumerated() { let l = dots(a.0, a.1, 1.62, 0, top, every: 0.8, off: Double(n) * 0.3); walk(l, X(a.2), X(a.3), a.4, 0.2 + 0.45 * Double(n)) }
        let rabbit = dots("bunny", [Pixel.bunny], 1.35, 0, top, every: 1); hop(rabbit, 0.22, 0.48, top, 38, 0.3, high: 5, beat: 0.9)
        inBody { for i in 0..<5 { pulse(X(0.1 + 0.2 * Double(i)), bot - (10 + 18 * hash(i, 5)) * k, 13, [0x5DECE4, 0xFFD94A][i % 2], 0, 0.3, 5, Double(i) * 0.27) } }
    }
}
