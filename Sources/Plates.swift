import SwiftUI

enum Way {
    case still
    case sway(Double, Double)
    case bob(Double, Double)
    case turn(Double)
    case float(Double, Double, Double)
    case glide(Double, isBack: Bool = false)
    case walk(Double, Double, Double)
}

struct Prop {
    var key: String
    var u: Double
    var y: Double
    var z = 1.0
    var frame: CGRect
    var way = Way.still
    var off = 0.0
    var steps = 1
    var every = 1.0
    var isBig = false
    var dx = 0.0
    var isFront = false
    var paint: (Ink, Double) -> Void
}

struct Plate {
    var theme: Theme
    var group: ThemeGroup
    var rise = 62.0
    var focus = 0.5
    var rim: (UInt32, Double, Double) = (0xFFFFFF, 0.22, 1)
    var isBusy = false
    var props: [Prop] = []
    var sky: (Ink, Double) -> Void
    var ground: (Ink, Double, Double) -> Void
    var act: @MainActor (Stage) -> Void = { _ in }
    var still: (Ink, Double, Double) -> Void = { _, _, _ in }
}

extension Mural {
    static let plates: [Plate] = craft1 + craft2 + craft3 + craft4 + craft5
    static let book: [ThemeID: Plate] = Dictionary(uniqueKeysWithValues: plates.map { ($0.theme.id, $0) })

    static func propStill(_ id: ThemeID, _ i: Ink, _ L: Double) {
        for p in book[id]?.props ?? [] {
            var u = p.u
            if case .glide = p.way { u = 0.1 + 0.8 * p.off }
            i.at(L * u + p.dx, p.y, p.z) { p.paint(i, 0) }
        }
    }
    static func grain(_ i: Ink, _ p: Path, _ c: UInt32, _ dense: Double, _ s: Int, _ f: (Double, Double) -> Double) {
        let b = p.boundingRect, n = Int(b.width * b.height * dense)
        var q = Path()
        for j in 0..<n {
            let u = hash(j, s), v = hash(j, s + 1)
            guard hash(j, s + 2) < f(u, v) else { continue }
            let r = 0.4 + 0.55 * hash(j, s + 3)
            q.addRect(CGRect(x: b.minX + b.width * u, y: b.minY + b.height * v, width: r, height: r))
        }
        i.clip(p) { i.f(q, c) }
    }
    static func swell(_ L: Double, _ y: Double, _ H: Double, _ amp: Double, _ wave: Double, _ ph: Double) -> Path {
        var p = Path(); p.move(to: pt(-10, H + 4)); var x = -10.0
        while x <= L + 10 { p.addLine(to: pt(x, y + amp * sin(x / wave * 2 * .pi + ph) + amp * 0.4 * sin(x / wave * 4.6 + ph * 2))); x += 3 }
        p.addLine(to: pt(L + 10, H + 4)); p.closeSubpath(); return p
    }
}

extension Stage {
    func glide(_ l: CALayer, _ sec: Double, _ off: Double, _ wide: Double, isBack: Bool = false) {
        let W = wide * k, span = w + W * 2
        loop(l, "position.x", sec, off: off, isBack ? [w + W, -W] : [-W, w + W])
        sampled(l, "opacity", sec, off: off, 40) { let x = -W + span * (isBack ? 1 - $0 : $0); return min(1, max(0, min(x, self.w - x) - self.radius * 0.4) / (W * 1.1)) }
    }
    func perform(_ props: [Prop]) {
        for (n, p) in props.enumerated() where !(small && p.isBig) {
            let dx = p.dx * k, x = X(p.u) + dx, y = top + p.y * k, off = p.off == 0 ? hash(n, 151) : p.off, s = p.z * k, key = "\(spec.theme.rawValue)-\(p.key)"
            let l: CALayer
            if p.steps == 1 { l = art(key, p.frame, x, y, p.z) { p.paint($0, 0) } }
            else { l = sprite(key, scaled(p.frame, s), x, y, frames: p.steps, every: p.every, off: off) { g, u in g.withCGContext { c in c.scaleBy(x: s, y: s); p.paint(Ink(c: c), u) } } }
            if p.isFront { l.zPosition = 1 }
            switch p.way {
            case .still: break
            case .sway(let a, let sec): sampled(l, "transform.rotation.z", sec, off: off, 16) { a * sin($0 * 2 * .pi) }
            case .bob(let h, let sec): sampled(l, "position.y", sec, off: off, 16) { y - h * self.k * (0.5 + 0.5 * sin($0 * 2 * .pi)) }
            case .turn(let sec): loop(l, "transform.rotation.z", abs(sec), off: off, sec > 0 ? [0, 2 * Double.pi] : [2 * Double.pi, 0])
            case .float(let a, let b, let sec): sampled(l, "position", sec, off: off, 24) { CGPoint(x: x + a * self.k * sin($0 * 2 * .pi), y: y + b * self.k * cos($0 * 2 * .pi)) }
            case .glide(let sec, let isBack): glide(l, sec, off, max(p.frame.width, 20) * p.z * 0.6, isBack: isBack)
            case .walk(let a, let b, let sec): walk(l, X(a) + dx, X(b) + dx, sec, off)
            }
        }
    }
}
