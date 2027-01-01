import AppKit
import SwiftUI

struct StageSpec: Equatable {
    var theme: ThemeID
    var radius: Double
    var width: Double
    var height: Double
    var scale: Double
    var rate: Float
    var air: Air? = nil
}

@MainActor final class Stage {
    static let trainPeriod = 46.0, trainRun = 20.0
    nonisolated(unsafe) private static var sheets: [String: CGImage] = [:]
    nonisolated static func purge() { sheets = [:] }

    let root = CALayer()
    let spec: StageSpec
    let cars: Int
    let w: Double, h: Double, k: Double, top: Double, bot: Double, radius: Double
    var into: CALayer
    var shoal: [Swimmer] = []
    var small: Bool { w < 480 * k }

    init(_ spec: StageSpec, cars: Int) {
        self.spec = spec; self.cars = cars
        w = spec.width; h = spec.height; k = spec.scale; radius = spec.radius * spec.scale
        top = Scene.head * k; bot = top + h; into = root
        root.anchorPoint = .zero; root.bounds = CGRect(x: 0, y: 0, width: w, height: bot); root.masksToBounds = true
        Tone.with(spec.air) {
            if let air = spec.air { heavens(air) }
            switch spec.theme {
            case .caphe: caphe()
            case .tet: tet()
            case .tau: tau()
            case .sapa: sapa()
            case .hanoi: hanoi()
            default: if Mural.ids.contains(spec.theme) { mural() } else { band(0) }
            }
            if let air = spec.air { weather(air) }
        }
    }

    func frac(_ x: Double) -> Double { x - x.rounded(.down) }
    func edge(_ x: Double, _ m: Double = 40) -> Double { min(1, max(0, min(x, w - x) - radius * 0.6) / (m * k)) }
    func scaled(_ f: CGRect, _ z: Double) -> CGRect { CGRect(x: f.minX * z, y: f.minY * z, width: f.width * z, height: f.height * z) }

    static func needsFloor(_ id: ThemeID) -> Bool { id == .thanchi || Mural.ids.contains(id) }
    private(set) lazy var floor: CALayer? = Stage.needsFloor(spec.theme) ? plate(Pen.floor) : nil

    func band(_ part: Int) { into.addSublayer(plate(part)) }
    private func plate(_ part: Int) -> CALayer {
        let w = w, h = h, k = k, th = Theme.all[spec.theme]!, shape = DockShape(radius: radius), l = CALayer()
        let image = Tone.with(spec.air) { Snap(Canvas { g, _ in Pen.framed(g, w, h, k) { Pen(g: $0, w: w, h: h, k: k, t: 0, cars: 0, shape: shape, part: part).draw(th) } }.frame(width: w, height: bot), 2).cgImage }
        if let air = spec.air, air.dark > 0.3, let image { l.contents = Moonlight.bathe(image, air, moon: w * air.moonAt * 2, top: part == Pen.floor ? 0 : top * 2, scale: k * 2) } else { l.contents = image }
        l.anchorPoint = .zero; l.frame = root.bounds; return l
    }

    @discardableResult func sprite(_ key: String, _ f: CGRect, _ x: Double, _ y: Double, frames n: Int = 1, every sec: Double = 1, off: Double = 0, _ paint: @escaping (GraphicsContext, Double) -> Void) -> CALayer {
        let cw = f.width.rounded(.up) + 2, ch = f.height.rounded(.up) + 2, id = "\(key)|\(n)|\((k * 1000).rounded())|\(cw)x\(ch)\(Tone.tag)"
        let sheet = Stage.sheets[id] ?? {
            let img = Snap(Canvas { g, _ in
                for i in 0..<n { g.scoped { l in l.clip(to: box(Double(i) * cw, 0, cw, ch)); l.translateBy(x: Double(i) * cw + 1 - f.minX, y: 1 - f.minY); paint(l, Double(i) / Double(n)) } }
            }.frame(width: cw * Double(n), height: ch), 2).cgImage
            Stage.sheets[id] = img; return img
        }()
        let l = CALayer(); l.contents = sheet; l.bounds = CGRect(x: 0, y: 0, width: cw, height: ch)
        l.anchorPoint = CGPoint(x: (1 - f.minX) / cw, y: (1 - f.minY) / ch); l.position = CGPoint(x: x, y: y)
        if n > 1 {
            let u = 1 / Double(n); l.contentsRect = CGRect(x: 0, y: 0, width: u, height: 1)
            loop(l, "contentsRect", sec, off: off, jump: true, (0..<n).map { CGRect(x: Double($0) * u, y: 0, width: u, height: 1) })
        }
        into.addSublayer(l); return l
    }
    @discardableResult func art(_ key: String, _ f: CGRect, _ x: Double, _ y: Double, _ z: Double = 1, _ p: @escaping (Ink) -> Void) -> CALayer {
        let s = z * k; return sprite(key, scaled(f, s), x, y) { g, _ in Art.put(g, key, f, 0, 0, s, p) }
    }

    func loop(_ l: CALayer, _ path: String, _ sec: Double, off: Double = 0, times: [Double]? = nil, jump: Bool = false, _ values: [Any]) {
        let a = CAKeyframeAnimation(keyPath: path)
        a.values = values; a.keyTimes = times?.map { NSNumber(value: $0) }; a.calculationMode = jump ? .discrete : .linear
        a.duration = sec; a.repeatCount = .infinity; a.beginTime = -sec * (1 + frac(off)); a.isRemovedOnCompletion = false
        a.preferredFrameRateRange = CAFrameRateRange(minimum: min(10, spec.rate), maximum: spec.rate, preferred: spec.rate)
        l.add(a, forKey: path)
    }
    func sampled(_ l: CALayer, _ path: String, _ sec: Double, off: Double = 0, _ n: Int, _ f: (Double) -> Any) {
        loop(l, path, sec, off: off, (0...n).map { f(Double($0) / Double(n)) })
    }

    func walk(_ l: CALayer, _ a: Double, _ b: Double, _ sec: Double, _ off: Double) {
        let turn = min(0.2, 1 / (sec * 0.9)) / 2
        loop(l, "position.x", sec * 2, off: off / 2, [a, b, a])
        loop(l, "transform.scale.x", sec * 2, off: off / 2, times: [0, 0.5, 1], jump: true, [1.0, -1.0])
        loop(l, "opacity", sec * 2, off: off / 2, times: [0, turn, 0.5 - turn, 0.5, 0.5 + turn, 1 - turn, 1], [0, 1, 1, 0, 1, 1, 0])
    }

    @discardableResult func group(_ f: CGRect, _ fill: () -> Void) -> CALayer {
        let l = CALayer(), was = into; l.anchorPoint = .zero; l.frame = f; was.addSublayer(l); into = l; fill(); into = was; return l
    }

    func fog(_ width: Double, _ flat: Double, _ y: Double, _ speed: Double, _ off: Double, _ alpha: (Double) -> Double) {
        let id = "fog", img = Stage.sheets[id] ?? {
            let i = Snap(Canvas { g, _ in g.fill(oval(64, 64, 64, 64), with: .radialGradient(Gradient(colors: [.white, .white.opacity(0)]), center: pt(64, 64), startRadius: 0, endRadius: 64)) }.frame(width: 128, height: 128), 1).cgImage
            Stage.sheets[id] = i; return i
        }()
        let l = CALayer(), span = w + width * 2, dim = 1 - 0.62 * Tone.dark; l.contents = img; l.bounds = CGRect(x: 0, y: 0, width: width * 2, height: width * 2 * flat); l.position = CGPoint(x: 0, y: y); into.addSublayer(l)
        loop(l, "position.x", span / speed, off: off, [-width, w + width])
        sampled(l, "opacity", span / speed, off: off, 40) { dim * alpha(-width + $0 * span) }
    }

    func puffs(_ n: Int, _ x: Double, _ y: Double, _ sec: Double, _ color: UInt32, _ r0: Double, _ r1: Double, _ alpha: Double, _ wide: Double, _ at: (Double) -> CGPoint) {
        let big = r0 + r1
        for j in 0..<n {
            let l = sprite("puff\(color)\(wide)", CGRect(x: -big * wide, y: -big, width: big * wide * 2, height: big * 2), x, y) { g, _ in g.fill(oval(0, 0, big * wide, big), with: .color(Color(hex: color))) }, off = Double(j) / Double(n)
            sampled(l, "position", sec, off: off, 8) { let p = at($0); return CGPoint(x: x + p.x, y: y + p.y) }
            loop(l, "transform.scale", sec, off: off, [r0 / big, 1.0]); loop(l, "opacity", sec, off: off, [alpha, 0])
        }
    }

    func falling(_ key: String, _ gap: Double, _ z: Double, _ drift: Double, _ y0: Double, _ y1: Double, _ speed: Double, sway: Double, edged: Bool, _ paint: @escaping (GraphicsContext, Int) -> Void) {
        let room = max(1, w - radius * 2 - drift)
        for i in 0..<Int(w / (gap * k)) {
            let sec = 1 / (speed + 0.04 * hash(i, 1)), off = hash(i), x0 = radius + hash(i, 2) * room, turns = (sec * 0.9 / (2 * .pi)).rounded()
            let l = sprite("\(key)\(i % 3)", scaled(CGRect(x: -7, y: -7, width: 14, height: 14), k * z), 0, 0) { g, _ in g.scoped { m in m.scaleBy(x: self.k * z, y: self.k * z); paint(m, i % 3) } }
            sampled(l, "position", sec, off: off, 48) { CGPoint(x: x0 + $0 * drift + sway * k * sin(2 * .pi * turns * $0 + Double(i)), y: y0 + $0 * (y1 - y0)) }
            sampled(l, "opacity", sec, off: off, 24) { u in min(1, u * 6) * min(1, (1 - u) * 6) * (edged ? self.edge(x0 + u * drift) : 1) }
            loop(l, "transform.rotation.z", 2 * .pi / 1.1, off: hash(i, 5), [0, 2 * Double.pi])
            sampled(l, "transform.scale.y", .pi / 0.88, off: hash(i, 6), 16) { 0.4 + 0.6 * abs(cos($0 * .pi)) }
        }
    }

    func caphe() {
        let k = k, x = small ? w * 0.72 : w * 0.64, y = top + 0.5 * k, wave = 2 * Double.pi / 1.6, nap = 2 * Double.pi / 1.5
        sprite("steam", scaled(CGRect(x: -10, y: -65, width: 20, height: 30), k), x, y, frames: 94, every: wave) { g, u in
            for d in [-3.6, 0.4, 4] {
                var p = Path(); p.move(to: pt(d * k, -37 * k))
                for i in 1...10 { let v = Double(i); p.addLine(to: pt(d * k + (1 + v * 0.22) * k * sin(u * 2 * .pi + v * 0.8 + d), -(37 + v * 2.5) * k)) }
                g.stroke(p, with: .linearGradient(Gradient(colors: [.white.opacity(0.7), .white.opacity(0)]), startPoint: pt(0, -37 * k), endPoint: pt(0, -62 * k)), style: StrokeStyle(lineWidth: 1.8 * k, lineCap: .round, lineJoin: .round))
            }
        }
        band(1)
        let drop = sprite("drop", scaled(CGRect(x: -2, y: -2, width: 4, height: 4), k), x, y) { g, _ in g.fill(oval(0, 0, 0.8 * k, 1.3 * k), with: .color(Color(hex: 0x3B1D0E))) }
        sampled(drop, "position.y", 1.25, 8) { y - (21.4 - 6.4 * $0 * $0) * k }
        let z = 0.86 * k
        sprite("cat", scaled(CGRect(x: -48, y: -42, width: 96, height: 46), z), w * (small ? 0.3 : 0.31), y, frames: 50, every: nap) { g, u in
            g.scoped { l in l.scaleBy(x: -z, y: z); Critter(kind: .calico, pose: .make(.sleep, .calico), t: u * nap, wag: 0.25 * pow(sin(u * .pi), 2), res: z * Critter.unit * 2).draw(l) }
        }
    }

    func tet() {
        band(1)
        let z = (small ? 0.62 : 0.86) * k
        for side in small ? [false] : [false, true] {
            let f = side ? CGRect(x: -Art.branchFrame.maxX, y: Art.branchFrame.minY, width: Art.branchFrame.width, height: Art.branchFrame.height) : Art.branchFrame, d = side ? -1.0 : 1
            let l = sprite("branch\(side)", scaled(f, z), side ? w : 0, top) { g, _ in Art.put(g, "branch", Art.branchFrame, 0, 0, z, flip: side, Art.branch) }
            sampled(l, "transform.rotation.z", 2 * .pi / 0.8, 24) { d * 0.005 * sin($0 * 2 * .pi) }
        }
        let petal = SVG.path("M0 6 C-5 3.4 -6.2 -2 -3 -4.4 C-1.8 -5.2 -0.8 -4.8 0 -3.8 C0.8 -4.8 1.8 -5.2 3 -4.4 C6.2 -2 5 3.4 0 6 Z")
        falling("petal", 50, 0.55, 70 * k, 8 * k, bot - 4 * k, 0.055, sway: 9, edged: false) { g, _ in
            g.fill(petal, with: .linearGradient(Gradient(colors: [Color(hex: 0xFFD3DE), Color(hex: 0xEE6E95)]), startPoint: pt(0, -5), endPoint: pt(0, 6))); g.stroke(petal, with: .color(Color(hex: 0xD94A78, 0.5)), lineWidth: 0.6)
        }
    }

    func tau() {
        let k = k, a = radius * 0.8
        band(1)
        if !small {
            let f = Art.buffaloFrame, z = 0.72 * k, x = w * 0.485
            let l = sprite("buffalo", scaled(f, z), x, top - 2 * k, frames: 12, every: 1 / 0.35) { g, u in Art.put(g, "buf\(Int((u * 12).rounded()))", f, 0, 0, z) { Art.buffalo($0, u * 2 * .pi, boy: true) } }
            sampled(l, "position.x", 2 * .pi / 0.05, 32) { x + 30 * k * sin($0 * 2 * .pi) }
            loop(l, "transform.scale.x", 2 * .pi / 0.05, times: [0, 0.25, 0.75, 1], jump: true, [1.0, -1.0, 1.0])
        }
        band(2)
        let z = 0.96 * k, m = min(max(cars, 2), 8), pitch = 73.4 * z, full = Double(m) * pitch + 80 * k, y = top - 7 * k, x0 = a - 5 * k
        let clip = group(CGRect(x: x0, y: 0, width: w - a * 2 + 10 * k, height: bot)) {
            let train = group(CGRect(x: 0, y: 0, width: 1, height: 1)) {
                sprite("beam", CGRect(x: -30 * k, y: -40 * k, width: 112 * k, height: 56 * k), 0, y) { g, _ in
                    g.fill(oval(-2 * k, -11 * k, 26 * k, 26 * k), with: .radialGradient(Gradient(colors: [Color(hex: 0xFFF3B0, 0.75), Color(hex: 0xFFF3B0, 0)]), center: pt(-2 * k, -11 * k), startRadius: 0, endRadius: 26 * k))
                    g.fill(poly([(-5 * k, -11 * k), (80 * k, -20 * k), (80 * k, 0), (-5 * k, -10 * k)]), with: .linearGradient(Gradient(colors: [Color(hex: 0xFFF3B0, 0.45), Color(hex: 0xFFF3B0, 0)]), startPoint: .zero, endPoint: pt(80 * k, 0)))
                }
                puffs(9, -44 * k, y - 30 * k, 1 / 0.7, 0x55585E, 2 * k, 7 * k, 0.32, 1.3) { CGPoint(x: -$0 * 60 * k, y: -13 * $0 * k) }
                for i in (0..<m).reversed() { _ = art("coach\(i % 4)", Art.coachFrame, -78 * z - Double(i + 1) * pitch, y, 0.96) { Art.coach($0, i % 4) } }
                _ = art("loco", Art.locoFrame, -78 * z, y, 0.96, Art.loco)
            }
            let start = -10 * k - x0, end = start + w + full + 40 * k, stop = Stage.trainRun / Stage.trainPeriod
            loop(train, "position.x", Stage.trainPeriod, times: [0, stop, 1], [start, end, end])
            loop(train, "opacity", Stage.trainPeriod, times: [0, stop, 1], jump: true, [1, 0])
        }
        clip.masksToBounds = true
    }

    func ridge(_ s: Double, _ amp: Double, _ y: Double, _ x: Double) -> Double { y - amp * (0.5 + 0.28 * sin(x / k * 0.011 * s + s * 3) + 0.16 * sin(x / k * 0.027 * s + s * 7) + 0.07 * sin(x / k * 0.071 + s)) }

    func sapa() {
        let k = k, base = top + 0.5 * k, run = min(120, w / k / 5)
        func mist(_ i: Int, _ y: Double, _ a: Double, _ f: @escaping (Double) -> Double = { _ in 1 }) {
            let W = (190 + 120 * hash(i, 2)) * k
            fog(W, 0.07 + 0.03 * hash(i, 3), y, (3 + 4 * hash(i, 1)) * k, hash(i) * w / (w + W * 2)) { x in a * f(x) * min(1, max(0, min(x, self.w - x) + W * 0.35) / (W * 0.6)) }
        }
        band(1)
        for i in 0..<3 { mist(i, top - 10 * k, 0.75) { x in
            stride(from: -120.0, through: 120, by: 40).map { d in min(1, max(0, (self.top + 1 - self.ridge(1, 52 * k, self.top + 6 * k, x + d * k)) * self.edge(x + d * k, run)) / (26 * k)) }.min()!
        } }
        band(2)
        if !small {
            for (x, f) in [(0.215, false), (0.255, true), (0.555, false), (0.835, true)] {
                if Tone.air != nil { for d in [-10.5, 9.5] { pulse(x * w + (f ? -d : d) * 0.88 * k, base - 14 * k, 13, 0xFFB24E, 0.5, 0.72, 2.6, hash(Int(x * 1000), Int(d) + 20)) }; pulse(x * w, base, 30, 0xFFB24E, 0.24, 0.34, 3.4, x, flat: 0.2) }
                puffs(6, x * w + (f ? 4 : -4) * k, base - 28 * k, 1 / 0.13, 0xFFFFFF, 1.4 * k, 5 * k, 0.42, 1.2) { CGPoint(x: (7 * $0 + 1.6 * sin($0 * 6)) * k, y: -22 * $0 * k) }
            }
            for n in 0..<3 {
                let l = art("hm\(n % 2)", Art.hmongFrame, 0, base, 0.9) { Art.hmong($0, n % 2) }, a = radius + 30 * k, d = Double(n) * 13 * k
                walk(l, a + d, w - a + d, 230 + 30 * Double(n), 0.24 + 0.05 * Double(n))
                sampled(l, "position.y", 0.5 / 0.9, off: Double(n) * 0.33, 6) { base - 0.8 * k * sin($0 * .pi) }
            }
        }
        let inside = group(CGRect(x: 0, y: top, width: w, height: h)) {
            into.bounds.origin.y = top
            band(3); for i in 3..<6 { mist(i, top + 20 * k, 0.5) }
            band(4); for i in 6..<9 { mist(i, bot - 13 * k, 0.32) }
        }
        inside.masksToBounds = true
    }

    func mirror(_ key: String, _ f: CGRect, _ x: Double, _ z: Double, _ a: Double, _ p: @escaping (Ink) -> Void) {
        let s = z * k, r = scaled(f, s), k = k
        let l = sprite("mirror" + key, CGRect(x: r.minX, y: -r.maxY * 0.58, width: r.width, height: r.height * 0.58), x, top) { g, _ in g.scoped { m in m.scaleBy(x: 1, y: -0.58); Art.put(m, key, f, 0, 0, s, p) } }
        l.opacity = Float(a); sampled(l, "position.x", 2 * .pi / 0.9, off: x * 0.01 / (2 * .pi), 16) { x + 1.4 * k * sin($0 * 2 * .pi) }
    }
    func ripples(_ n: Int, _ color: UInt32, _ a: Double, _ groups: Int) {
        for q in 0..<groups {
            let l = group(CGRect(x: 0, y: 0, width: w, height: bot)) {
                for i in stride(from: q, to: n, by: groups) {
                    let len = (10 + 34 * hash(i, 8)) * k, x = hash(i, 6) * w; guard x > radius + 6 * k, x + len < w - radius - 6 * k else { continue }
                    let r = CALayer(); r.backgroundColor = NSColor(Color(hex: color, a)).cgColor; r.frame = CGRect(x: x, y: top + pow(hash(i, 7), 1.2) * h, width: len, height: 0.9); into.addSublayer(r)
                }
            }
            sampled(l, "position.x", 2 * .pi / 0.5, off: Double(q) / Double(groups), 16) { 6 * self.k * sin($0 * 2 * .pi) }
        }
    }

    func hanoi() {
        let k = k, ground = top - 1.4 * k
        band(1)
        for i in 0..<6 {
            let W = (170 + 130 * hash(i, 2)) * k
            fog(W, 0.055, top - (4 + 18 * hash(i, 4)) * k, 5 * (0.6 + hash(i, 1)) * k, hash(i) * w / (w + W * 2)) { x in 0.6 * min(1, max(0, min(x, self.w - x) - self.radius) / W) }
        }
        band(2)
        if !small { mirror("khue", Art.khue, w * 0.105, 1, 0.2, Art.khueVan); mirror("cotco", Art.cotco, w * 0.895, 0.98, 0.2, Art.flagTower); mirror("huc", Art.huc, w * 0.27, 1, 0.42, Art.theHuc) }
        mirror("tower", Art.turtleFrame, w * 0.5, small ? 0.9 : 1.12, 0.5, Art.turtleTower)
        ripples(80, 0xE4F4D0, 0.22, 4); ripples(30, 0x1E4634, 0.3, 2)
        band(3)
        if Tone.air != nil {
            pulse(w * 0.5, top - 20 * k, 40, 0xFFC26A, 0.26, 0.36, 7); pulse(w * 0.5, top + 14 * k, 34, 0xFFC26A, 0.2, 0.3, 5, 0.4, flat: 0.5)
            if !small {
                pulse(w * 0.27 - 14 * k, top - 10 * k, 74, 0xFF6A3A, 0.24, 0.34, 6, 0.2, flat: 0.34); pulse(w * 0.27 - 14 * k, top + 9 * k, 74, 0xFF6A3A, 0.22, 0.34, 5, 0.6, flat: 0.16)
                pulse(w * 0.105, top - 26 * k, 34, 0xFFB45A, 0.24, 0.34, 8, 0.5); pulse(w * 0.895, top - 22 * k, 34, 0xFFB45A, 0.18, 0.26, 8, 0.1)
                for (n, x) in [0.70, 0.735, 0.835].enumerated() { let X = x * w + (n == 1 ? -6.3 : 6.3) * k; pulse(X, top - 34 * k, 15, 0xFFD98A, 0.7, 0.85, 5, Double(n) * 0.3); pulse(X, top - 1 * k, 26, 0xFFD98A, 0.3, 0.38, 5, Double(n) * 0.3, flat: 0.16) }
            }
        }
        if !small {
            sprite("flag", scaled(CGRect(x: -1, y: -3, width: 18, height: 16), k), w * 0.895, top - 62 * k, frames: 36, every: 2 * .pi / 4) { g, u in flag(g, k, u * 2 * .pi) }
            let f = Art.flowerFrame, z = 0.86 * k
            let bike = sprite("bike", scaled(f, z), 0, ground, frames: 12, every: 1) { g, u in Art.put(g, "fb\(Int((u * 12).rounded()))", f, 0, 0, z) { Art.flowerBike($0, 1.4 * sin(u * 2 * .pi)) } }
            walk(bike, 0.67 * w, 0.97 * w, 95, 0.3)
            for n in 0..<3 {
                let f = Art.folkFrame, z = 0.84 * k
                let l = sprite("folk\(n)", scaled(f, z), 0, ground, frames: 12, every: 1, off: Double(n) * 0.3) { g, u in Art.put(g, "folk\(n)-\(Int((u * 12).rounded()))", f, 0, 0, z) { Art.folk($0, n, 1.4 * sin(u * 2 * .pi)) } }
                walk(l, 0.68 * w, 0.98 * w, 110 + 24 * Double(n), 0.5 + 0.43 * Double(n))
            }
            let c = Art.cycloFrame, y = 0.8 * k
            walk(sprite("cyclo", scaled(c, y).offsetBy(dx: -20 * k, dy: 0), 0, top - 1.2 * k) { g, _ in Art.put(g, "cyclo", c, -20 * k, 0, y, Art.cyclo) }, 0.67 * w, 0.98 * w, 60, 1.2)
        }
        turtle()
        let leaf = SVG.path("M0 6 C-4 2 -4 -3 0 -6 C4 -3 4 2 0 6 Z")
        falling("leaf", 56, 0.42, 60 * k, 10 * k, top + 2 * k, 0.05, sway: 8, edged: true) { g, i in g.fill(leaf, with: .color(Color(hex: [0xE5533A, 0xF2A23C, 0xC9D45A][i]))) }
    }

    func turtle() {
        let k = k, top = top, cycle = 2 * Double.pi / 0.09, start = 1.2 / (2 * Double.pi)
        func up(_ u: Double) -> Double { max(0, min(1, 1.6 * sin(u * 2 * .pi))) }
        let clip = group(CGRect(x: 0, y: 0, width: w, height: top + 1.5 * k)) {
            let f = Art.castFrame, z = 0.42 * k
            let l = sprite("turtle", scaled(CGRect(x: -f.maxX, y: f.minY, width: f.width, height: f.height), z), 0, top + 15 * k) { g, _ in Art.put(g, "cast-turtle", f, 0, 0, z, flip: true) { Art.cast($0, "turtle") } }
            walk(l, 0.38 * w, 0.62 * w, 120, 0.1); sampled(l, "position.y", cycle, off: start, 40) { top + (15 - 12 * up($0)) * k }
        }
        clip.masksToBounds = true
        let rings = group(CGRect(x: 0, y: 0, width: 1, height: 1)) {
            for d in 0..<2 {
                let r = 17 * k, l = sprite("ring", CGRect(x: -r - 1, y: -2.4 * k, width: r * 2 + 2, height: 4.8 * k), 0, top + 2 * k) { g, _ in g.stroke(oval(0, 0, r, 1.8 * k), with: .color(Color(hex: 0xF4FFE8)), lineWidth: 0.8) }
                loop(l, "transform.scale.x", 2.5, off: Double(d) / 2, [8.0 / 17, 1.0]); loop(l, "opacity", 2.5, off: Double(d) / 2, [0.6, 0])
            }
        }
        loop(rings, "position.x", 240, off: 0.05, [0.38 * w, 0.62 * w, 0.38 * w]); sampled(rings, "opacity", cycle, off: start, 40) { up($0) }
    }
}

func flag(_ g: GraphicsContext, _ k: Double, _ phase: Double) {
    let W = 15.0, H = 9.6, n = 12
    func q(_ u: Double, _ v: Double) -> P { pt(u * W * k, v * H * k + 1.3 * k * u * sin(phase - u * 6)) }
    var p = Path(); p.move(to: q(0, 0)); for j in 1...n { p.addLine(to: q(Double(j) / Double(n), 0)) }; for j in (0...n).reversed() { p.addLine(to: q(Double(j) / Double(n), 1)) }; p.closeSubpath()
    g.fill(p, with: .linearGradient(Gradient(colors: [Color(hex: 0xE4342A), Color(hex: 0xC81E1E), Color(hex: 0xF04A3A)]), startPoint: .zero, endPoint: pt(W * k, 0)))
    let m = q(0.5, 0.5); g.fill(starPath(m.x, m.y, H * 0.29 * k), with: .color(Color(hex: 0xFFEB3B)))
}

final class StageView: NSView {
    private var stage: Stage?
    private var time = Double(ProcessInfo.processInfo.environment["DOCK_T"] ?? "") ?? 60.0, began = 0.0
    private var isRunning = false
    private var waiting: DispatchWorkItem?
    private var want: (spec: StageSpec, cars: Int)?
    static var built = 0
    private let crop = CALayer()
    private(set) var isLow = false

    override var isFlipped: Bool { true }
    override func hitTest(_ p: NSPoint) -> NSView? { nil }
    init() { super.init(frame: .zero); wantsLayer = true; layerContentsRedrawPolicy = .never; crop.anchorPoint = .zero; crop.masksToBounds = true; crop.cornerCurve = .continuous; crop.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner] }
    required init?(coder: NSCoder) { fatalError() }

    private var now: Double { isRunning ? time + CACurrentMediaTime() - began : time }
    var stats: String { "dựng \(Self.built) lần, giờ cảnh \(Int(now)), \(isRunning ? "đang chạy" : "đứng yên")" }

    func show(_ spec: StageSpec, cars: Int, x: Double, y: Double, width: Double, run: Bool, low: Bool) {
        guard spec.width >= 100 else { return }
        CATransaction.begin(); CATransaction.setDisableActions(true); defer { CATransaction.commit() }
        want = (spec, cars)
        if let s = stage, s.spec.theme == spec.theme, s.spec.height == spec.height, s.spec.scale == spec.scale, s.spec.rate == spec.rate {
            if s.spec != spec { later(0.35) } else if spec.theme == .tau, s.cars != cars { later(trainLeaves) } else { waiting?.cancel(); waiting = nil }
        } else { build() }
        if let s = stage { for l in [s.root, s.floor].compactMap({ $0 }) { l.position = CGPoint(x: x, y: y); l.transform = CATransform3DMakeScale(width / max(1, s.spec.width), 1, 1) } }
        cut(spec, x, y, width, low)
        let isAwake = run && !low
        if isAwake != isRunning { time = now; isRunning = isAwake; tick() }
    }
    func touch(_ x: Double, _ pull: Double) {
        guard let stage, !stage.shoal.isEmpty else { return }
        CATransaction.begin(); CATransaction.setDisableActions(true); stage.lure(x, pull); CATransaction.commit()
    }
    private func cut(_ spec: StageSpec, _ x: Double, _ y: Double, _ width: Double, _ low: Bool) {
        let head = Scene.head * spec.scale, r = CGRect(x: x, y: low ? y + head : y, width: width, height: low ? spec.height : spec.height + head)
        let was = crop.presentation() ?? crop, from: [(String, Any?)] = [("position", was.position), ("bounds", was.bounds), ("cornerRadius", was.cornerRadius), ("opacity", was.opacity)]
        let turned = low != isLow; isLow = low
        crop.position = r.origin; crop.bounds = r; crop.cornerRadius = low ? spec.radius * spec.scale : 0; crop.opacity = low ? 0 : 1
        guard turned, window != nil, !Motion.reduced else { return }
        for (path, value) in from {
            let a = CABasicAnimation(keyPath: path); a.fromValue = value; a.duration = 0.35; a.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut); crop.add(a, forKey: path)
        }
    }
    private var trainLeaves: Double { let t = now.truncatingRemainder(dividingBy: Stage.trainPeriod); return t < Stage.trainRun ? Stage.trainRun - t + 0.5 : 0.35 }
    private func later(_ wait: Double) {
        guard waiting == nil else { return }
        let w = DispatchWorkItem { [weak self] in guard let self else { return }; self.waiting = nil; self.build() }
        waiting = w; DispatchQueue.main.asyncAfter(deadline: .now() + wait, execute: w)
    }
    private func build() {
        guard let want, let layer else { return }
        waiting?.cancel(); waiting = nil; Self.built += 1
        let old = stage, inRun = now.truncatingRemainder(dividingBy: Stage.trainPeriod) < Stage.trainRun
        let s = Stage(want.spec, cars: inRun && old?.spec.theme == .tau && want.spec.theme == .tau ? old!.cars : want.cars)
        CATransaction.begin(); CATransaction.setDisableActions(true)
        if let o = old?.root { for l in [s.root, s.floor].compactMap({ $0 }) { l.position = o.position; l.transform = CATransform3DMakeScale(o.frame.width / max(1, s.spec.width), 1, 1) } }
        stage = s; time = now; tick(); if crop.superlayer == nil { layer.addSublayer(crop) }; crop.addSublayer(s.root); old?.root.removeFromSuperlayer()
        if let f = s.floor { layer.insertSublayer(f, below: crop) }; old?.floor?.removeFromSuperlayer()
        CATransaction.commit()
        if s.cars != want.cars, want.spec.theme == .tau { later(trainLeaves) }
    }
    private func tick() {
        guard let r = stage?.root else { return }
        began = CACurrentMediaTime(); r.speed = isRunning ? 1 : 0; r.beginTime = isRunning ? began : 0; r.timeOffset = time
    }
}

struct StageHost: NSViewRepresentable {
    var spec: StageSpec
    var cars: Int
    var x: Double, y: Double, width: Double
    var run: Bool
    var low: Bool
    var touch: (x: Double, pull: Double)? = nil
    func makeNSView(context: Context) -> StageView { StageView() }
    func updateNSView(_ v: StageView, context: Context) {
        v.show(spec, cars: cars, x: x, y: y, width: width, run: run, low: low)
        if let touch { v.touch((touch.x - x) * spec.width / max(1, width), touch.pull) }
    }
}
