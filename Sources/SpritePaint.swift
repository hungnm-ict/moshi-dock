import SwiftUI

extension PetLayer {
    private static let native: [String: Double] = ["run": -1, "sleep": -1, "lie": -1, "hot": -1, "walk": 1]

    static func sideways(_ kind: PetKind, isFast: Bool) -> String { isFast && kind != .tabby ? "run" : "walk" }

    static func pose(_ a: PetActor) -> (name: String, flip: Double) {
        let name: String
        if a.isSideways { name = sideways(a.kind, isFast: a.act == .run || a.act == .play && a.stance == .run) } else { switch a.act {
        case .show: name = a.show == "fishing" ? "sit" : a.show
        case .sleep: name = "sleep"
        case .lie: name = "lie"
        case .held, .fall: name = "held"
        case .eat: name = a.dish == nil ? "fish" : "front"
        case .happy: name = a.manner == 1 ? "love" : "joy"
        case .sit: name = "sit"
        case .idle, .walk, .run: name = "front"
        case .play: name = a.stance == .happy ? "joy" : a.stance == .sit ? "sit" : "front"
        } }
        return (name, native[name] ?? 0)
    }

    static func sprite(_ g: GraphicsContext, _ a: PetActor, _ z: Double) {
        let pets = Pets.shared, home = pets.home, d = pets.data(a.id), (name, side) = pose(a)
        let wear = d.map { pets.wear($0) } ?? []
        let turned = a.phase - a.phase.rounded(.down)
        guard let cel = Sprites.cel(a.kind, name, home.style, wear, isBlinking: a.blink < 0, height: 56 * z * 2, step: Int(turned * Double(Sprites.steps))) else { return }
        let u = Sprites.unit, cut = cel.cut, half = cut.w * u * 0.36
        if a.y < 2, a.act != .held, a.roll == 0, a.sink == 0 {
            g.fill(oval(0, 0.4, half, 2.5), with: .color(.black.opacity(0.2)))
        }
        let flip = side == 0 ? 1 : side * (abs(a.face) < 0.14 ? (a.face < 0 ? -0.14 : 0.14) : a.face)
        g.scoped { l in
            if a.sq != 0 { l.scaleBy(x: 1 - a.sq * 0.55, y: 1 + a.sq) }
            if a.pinch > 0 { l.scaleBy(x: 1 - 0.6 * a.pinch, y: 1) }
            if a.lean != 0 { l.rotate(by: .radians(a.lean)) }
            if a.roll > 0 { let t = a.roll * a.roll * (3 - 2 * a.roll); l.translateBy(x: 0, y: -26); l.rotate(by: .radians(2 * .pi * t * a.turn)); l.translateBy(x: 0, y: 26) }
            move(&l, a, a.isSideways ? (a.stance == .run ? "run" : a.stance == .walk ? "walk" : "front") : name)
            l.scaleBy(x: flip, y: 1)
            l.draw(cel.image, in: CGRect(x: cel.box.minX * u, y: cel.box.minY * u, width: cel.box.width * u, height: cel.box.height * u))
        }
        let top = -(cut.h - cut.head[1]) * u, hx = (cut.head[0] - cut.ax) * u * (side == 0 ? 1 : side * (a.face < 0 ? -1 : 1))
        if a.act == .eat, let dish = a.dish {
            let drop = min(1, a.eaten * 18), s = 21 * (1 - 0.85 * a.eaten)
            if a.eaten < 0.97 { g.thing("food-\(dish)", CGRect(x: -s / 2, y: -15 - s / 2 - 34 * (1 - drop) * (1 - drop) - 1.2 * abs(sin(a.t * 11)), width: s, height: s), z * 2) }
        }
        if a.act == .show, a.show == "fishing" { rod(g, a) }
        for h in a.hearts where h.t > 0 { let t = h.t / 1.5; g.scoped { l in l.opacity = min(1, (1 - t) * 2.4); l.translateBy(x: hx + h.x + 2 * sin(h.t * 5), y: top + 6 - 26 * t); heart(l, 0.5 + 0.35 * min(1, t * 5)) } }
        if a.act == .sleep { snore(g, a.t, hx, top) }
        else if let says = a.says, a.act == .show { bubble(g, a, hx, top) { l in if says == "battery" { battery(l) } else if says.hasPrefix("wear-") { l.thing(says, CGRect(x: -11.7, y: -12.5, width: 23.3, height: 25), z * 2) } else { l.thing(says, CGRect(x: -9, y: -9, width: 18, height: 18), z * 2) } } }
        else if a.hungry, ![.eat, .held, .show, .play].contains(a.act), let food = Closet.favourite(a.kind) { bubble(g, a, hx, top) { l in l.thing("food-\(food)", CGRect(x: -9, y: -9, width: 18, height: 18), z * 2) } }
    }

    private static func move(_ l: inout GraphicsContext, _ a: PetActor, _ name: String) {
        let t = a.t
        switch name {
        case "walk": let s = sin(a.phase * 2 * .pi); l.translateBy(x: 0, y: -1.2 * abs(s)); l.rotate(by: .radians(0.016 * s))
        case "run" where Sprites.isStepped(a.kind, "run"): let u = a.phase * 2 * .pi; l.translateBy(x: 0, y: -2.6 * (1 + cos(u))); l.rotate(by: .radians(0.05 * sin(u) * a.turn))
        case "run": let s = sin(a.phase * 2 * .pi); l.translateBy(x: 0, y: -2 * abs(s)); l.rotate(by: .radians(0.02 * s))
        case "held": l.translateBy(x: 0, y: -50); l.rotate(by: .radians(0.1 * sin(t * 4))); l.translateBy(x: 0, y: 50)
        case "sleep", "lie": let b = 0.018 * sin(t * 1.5); l.scaleBy(x: 1 - b * 0.4, y: 1 + b)
        case "music": let b = sin(t * 6.3); l.rotate(by: .radians(0.035 * b)); l.scaleBy(x: 1 + 0.012 * abs(b), y: 1 - 0.022 * abs(b))
        case "laptop": let b = 0.008 * sin(t * 14); l.scaleBy(x: 1, y: 1 + b)
        case "hot": let b = 0.03 * sin(t * 1.3); l.scaleBy(x: 1 + b, y: 1 - b)
        case "fish", "joy": let b = 0.022 * sin(t * 9); l.scaleBy(x: 1 - b * 0.5, y: 1 + b)
        default: if a.act == .eat { let b = 0.022 * sin(t * 11); l.scaleBy(x: 1 - b * 0.5, y: 1 + b) } else { let b = 0.011 * sin(t * 2.1); l.scaleBy(x: 1 - b * 0.4, y: 1 + b) }
        }
    }

    private static func heart(_ g: GraphicsContext, _ s: Double) {
        g.scoped { l in l.scaleBy(x: s, y: s)
            let p = SVG.path("M0 6 C-9 0 -8 -7 -3.6 -7 C-1.4 -7 0 -5 0 -3.8 C0 -5 1.4 -7 3.6 -7 C8 -7 9 0 0 6 Z")
            l.stroke(p, with: .color(Color(hex: 0x43261A)), style: StrokeStyle(lineWidth: 2.4, lineJoin: .round)); l.fill(p, with: .color(Color(hex: 0xF0506E))); l.fill(oval(-3.6, -4, 1.3, 1), with: .color(.white.opacity(0.7))) }
    }
    static func snore(_ g: GraphicsContext, _ t: Double, _ x: Double, _ y: Double) {
        let p = SVG.path("M-3 -3.4 L3 -3.4 L-3 3.4 L3 3.4")
        for i in 0..<3 { let u = (t * 0.32 + Double(i) / 3).truncatingRemainder(dividingBy: 1); g.scoped { l in
            l.opacity = sin(u * .pi); l.translateBy(x: x + 4 + 10 * u, y: y - 2 - 22 * u); let s = 0.5 + 0.6 * u; l.scaleBy(x: s, y: s)
            l.stroke(p, with: .color(Color(hex: 0x43261A, 0.75)), style: StrokeStyle(lineWidth: 3.4, lineCap: .round, lineJoin: .round)); l.stroke(p, with: .color(.white), style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round)) } }
    }
    private static func bubble(_ g: GraphicsContext, _ a: PetActor, _ x: Double, _ y: Double, _ inside: @escaping (GraphicsContext) -> Void) {
        g.scoped { l in
            l.translateBy(x: x + 31, y: y + 1 + 1.2 * sin(a.t * 2)); let edge = Color(hex: 0x43261A), line = StrokeStyle(lineWidth: 1.3)
            for (q, r) in [(pt(-13, 14), 2.4), (pt(-17, 18), 1.4)] { l.fill(oval(q.x, q.y, r, r), with: .color(.white)); l.stroke(oval(q.x, q.y, r, r), with: .color(edge), style: line) }
            let c = Path(roundedRect: CGRect(x: -14, y: -12, width: 28, height: 24), cornerRadius: 11); l.fill(c, with: .color(.white)); l.stroke(c, with: .color(edge), style: line); inside(l)
        }
    }
    private static func battery(_ l: GraphicsContext) {
        let edge = Color(hex: 0x43261A), c = Path(roundedRect: CGRect(x: -8, y: -4.5, width: 14, height: 9), cornerRadius: 2.4)
        l.stroke(c, with: .color(edge), lineWidth: 1.4); l.fill(box(6.6, -1.8, 1.8, 3.6), with: .color(edge)); l.fill(Path(roundedRect: CGRect(x: -6.3, y: -2.8, width: 3, height: 5.6), cornerRadius: 0.8), with: .color(Color(hex: 0xE5484D)))
    }
    private static func rod(_ g: GraphicsContext, _ a: PetActor) {
        let s = a.turn, tip = pt(s * 42, -44), bite = a.left < 2.2 ? 2.6 * sin(a.t * 18) : 0, bob = pt(s * 45, 3 + 1.1 * sin(a.t * 2.3) + bite)
        var pole = Path(); pole.move(to: pt(s * 12, -16)); pole.addQuadCurve(to: tip, control: pt(s * 27, -36))
        g.stroke(pole, with: .color(Color(hex: 0x43261A)), style: StrokeStyle(lineWidth: 2.8, lineCap: .round)); g.stroke(pole, with: .color(Color(hex: 0xC98A4B)), style: StrokeStyle(lineWidth: 1.3, lineCap: .round))
        var line = Path(); line.move(to: tip); line.addQuadCurve(to: bob, control: pt(s * 46, -20)); g.stroke(line, with: .color(.white.opacity(0.9)), lineWidth: 0.7)
        g.fill(oval(bob.x, bob.y, 2.9, 2.9), with: .color(.white)); g.fill(Path { $0.addArc(center: bob, radius: 2.9, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false); $0.closeSubpath() }, with: .color(Color(hex: 0xE5484D))); g.stroke(oval(bob.x, bob.y, 2.9, 2.9), with: .color(Color(hex: 0x43261A)), lineWidth: 1)
    }
}

struct PetPortrait: Seen {
    var kind: PetKind
    var pose = Pose.Kind.sit, show: String? = nil
    var wear: [String] = [], young = 0.0, live = false, size = 60.0
    var style: PetStyle? = nil

    init(kind: PetKind, pose: Pose.Kind = .sit, show: String? = nil, wear: [String] = [], young: Double = 0, live: Bool = false, size: Double = 60, style: PetStyle? = nil) {
        self.kind = kind; self.pose = pose; self.show = show; self.wear = wear; self.young = young; self.live = live; self.size = size; self.style = style
    }
    init(_ d: PetData, size: Double) {
        self.init(kind: d.kind, pose: Pets.shared.mood[d.id] == tr("Đang ngủ", "Sleeping") ? .sleep : .sit, wear: Pets.shared.wear(d), young: 1 - d.growth, size: size)
    }

    var seen: some View {
        if live { TimelineView(.animation(minimumInterval: 1 / 30)) { x in art(x.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 10000)) } } else { art(1.3) }
    }
    private var name: String { if let show { return show }; switch pose { case .sleep: return "sleep"; case .lie: return "lie"; case .happy: return "joy"; case .eat: return "fish"; case .walk: return "walk"; case .run: return "run"; case .held: return "held"; default: return "front" } }
    private func art(_ t: Double) -> some View {
        Canvas { g, s in
            if kind.isDrawn { sprite(g, s, t); return }
            let z = s.height / 57; g.translateBy(x: s.width / 2, y: s.height - 5 * z); g.scaleBy(x: z, y: z)
            var c = Critter(kind: kind, pose: .make(pose, kind), t: t, look: 0.05 * sin(t * 0.8), mouth: pose == .happy || (kind.dog && live) ? 1 : 0, wag: 0.5, young: young, res: z * Critter.unit * 2)
            if live, t.truncatingRemainder(dividingBy: 3.7) < 0.13, c.pose.eye > 0.3 { c.pose.eye = 0.05 }
            c.draw(g)
        }.frame(width: size * 1.35, height: size)
    }
    private func sprite(_ g: GraphicsContext, _ s: CGSize, _ t: Double) {
        let isTall = wear.contains { Closet.slot($0) != .face }, room = (isTall ? 0.78 : 0.94) * s.height * (1 - 0.16 * young)
        let blinks = live && t.truncatingRemainder(dividingBy: 3.7) < 0.13
        guard let cel = Sprites.cel(kind, name, style ?? Pets.shared.home.style, wear, isBlinking: blinks, height: room * 2, step: live ? Int(t * 10) : 0) else { return }
        let b = live ? (name == "joy" || name == "fish" ? 0.02 * sin(t * 9) : 0.012 * sin(t * 2.1)) : 0
        let fit = min(room / 270, s.width * 0.97 / cel.cut.w), middle = (cel.cut.ax - cel.cut.w / 2) * 0.6
        g.scoped { l in
            l.translateBy(x: s.width / 2 + middle * fit, y: s.height * 0.97); l.scaleBy(x: fit * (1 - b * 0.4), y: fit * (1 + b))
            l.draw(cel.image, in: cel.box)
        }
    }
}

struct EggPortrait: Seen {
    var egg: Egg; var size = 60.0
    var seen: some View { ThingIcon(name: "egg-\(egg.kind.rawValue)\(egg.isCracked ? "-nut" : "")", size: size, ratio: 100.0 / 104) }
}
