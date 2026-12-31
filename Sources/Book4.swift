import SwiftUI

extension Mural {
    private static func gait(_ i: Ink, _ t: Double, _ high: Double, _ tilt: Double, _ f: () -> Void) { let a = t * 2 * .pi; i.at(0, -high * abs(sin(a)), rot: tilt * sin(a), f) }

    private static let phocoCrowd: [Prop] = (0..<5).map { n in
        Prop(key: "nguoi\(n)", u: 0.1, y: 1, z: 0.92, frame: Art.folkFrame, way: .walk(0.04 + 0.03 * Double(n), 0.96 - 0.04 * Double(n), 150 + 30 * Double(n)), off: 0.37 * Double(n) + 0.2, steps: 12, every: 1, isBig: n > 2) { i, t in i.pixel(Art.folkFrame, 1.2) { Art.folk($0, n, 1.4 * sin(t * 2 * .pi)) } }
    }

    private static let plantBox = CGRect(x: -8, y: -18, width: 20, height: 20)
    private static let planters: [Prop] = (0..<4).map { (n: Int) -> Prop in
        let u: Double = [0.405, 0.418, 0.6, 0.873][n], shirt: UInt32 = [0x7A4E9C, 0x3E6E9C, 0xC2474E, 0x7A4E9C][n], z: Double = [1, 0.9, 1, 0.95][n]
        return Prop(key: "cay\(n)", u: u, y: 1, z: z, frame: plantBox, way: .bob(1.2, 2.4 + 0.3 * Double(n)), isBig: n > 1) { i, _ in i.pixel(plantBox, 1.25) { Art.planter($0, shirt) } }
    }
    private static let egrets: [Prop] = (0..<2).map { (n: Int) -> Prop in
        Prop(key: "cobay", u: 0, y: -31 - 5 * Double(n), z: 0.72, frame: Art.egretFrame, way: .glide(38 + 9 * Double(n)), off: 0.32 + 0.4 * Double(n), steps: 8, every: 0.8) { i, t in i.pixel(Art.egretFrame, 1.5) { Art.egret($0, fly: t * 2 * .pi) } }
    }
    private static let flutist = Prop(key: "trau", u: 0.2, y: 1.4, z: 1.02, frame: Art.buffaloFrame, way: .walk(0.1, 0.9, 130), off: 0.3, steps: 12, every: 1.8) { i, t in i.pixel(Art.buffaloFrame, 1.25) { Art.buffalo($0, t * 2 * .pi, boy: true) } }
    private static let paddyLife: [Prop] = planters + egrets + [flutist]

    private static let airTraffic: [Prop] = (0..<7).map { n in
        let isBack = n % 2 == 1, c = Art.neon[n % 5]
        return Prop(key: "xebay\(n)", u: 0, y: [-33, -45, -56, -38, -51, -30, -42][n], z: [0.72, 0.56, 0.42, 0.64, 0.48, 0.7, 0.6][n], frame: Art.trailFrame, way: .glide(14 + 3.4 * Double(n), isBack: isBack), off: hash(n, 71), isBig: n > 3) { i, _ in i.at(0, 0, isBack ? -1 : 1, 1) { Art.trailCar(i, c) } }
    }
    private static let nightCrowd: [Prop] = (0..<5).map { n in
        stroller("punk\(n)", Art.punkFrame, 0.05 + 0.04 * Double(n), 0.95 - 0.05 * Double(n), 130 + 26 * Double(n), 0.31 * Double(n) + 0.1, y: 1, z: 0.92, isBig: n > 2) { i, st in Art.punk(i, n, st) }
    }
    private static let racers: [Prop] = [(0, 13.0, 0.2, UInt32(0xFF2A6D)), (1, 17, 0.7, 0x00F0FF)].map { q in
        Prop(key: "moto\(q.0)", u: 0, y: 2.4, z: 0.96, frame: Art.raceFrame, way: .glide(q.1, isBack: q.0 == 1), off: q.2, isBig: q.0 == 1) { i, _ in i.at(0, 0, q.0 == 1 ? -1 : 1, 1) { Art.racer(i, q.3) } }
    }

    private static let mining: [Prop] = [(0.091, 1.0, armies.blue, false), (0.119, 1, armies.blue, true), (0.278, 0.9, armies.blue, false), (0.302, 0.9, armies.blue, true)].enumerated().map { n, q in
        Prop(key: "tho\(n)", u: q.0, y: 1.4, z: 0.82 * q.1, frame: Art.workerFrame.insetBy(dx: -4, dy: 0), off: 0.27 * Double(n), steps: 10, every: 1.33, isBig: n > 1) { i, t in
            let a = t < 0.6 ? -1.5 * sin(t / 0.6 * .pi / 2) : -1.5 + 2 * min(1, (t - 0.6) / 0.15) - 0.5 * max(0, (t - 0.75) / 0.25)
            i.at(0, 0, q.3 ? -1 : 1, 1) { Art.worker(i, a, q.2); if t > 0.72 && t < 0.92 { i.star(13.4, -11, 2.4, 0xFFF3B0) } }
        }
    }
    private static let hosts: [Prop] = (0..<3).map { n in
        Prop(key: "kysi", u: 0.6, y: 1.8, z: 0.86, frame: Art.knightFrame, way: .walk(0.6 + 0.022 * Double(n), 0.41 + 0.022 * Double(n), 46), off: 0.3, steps: 10, every: 0.9, isBig: n > 0) { i, t in gait(i, t, 2, 0.05) { Art.knight(i, armies.blue) } }
    } + [Prop(key: "voi", u: 0.72, y: 1.8, z: 0.98, frame: Art.warFrame, way: .walk(0.79, 0.64, 62), off: 0.4, steps: 12, every: 2.2) { i, t in gait(i, t, 1.2, 0.03) { Art.warElephant(i, armies.red) } }]

    private static let beastBox = CGRect(x: -26, y: -47, width: 52, height: 52)
    private static let herdProps: [Prop] = [(0.115, 1.42, 0.3, false), (0.155, 0.8, 1.9, false), (0.875, 1.36, 2.3, true)].enumerated().map { n, q in
        Prop(key: "coDai\(n)", u: q.0, y: 1, z: q.1, frame: beastBox, way: .sway(0.022, 6 + 1.3 * Double(n)), isBig: n == 1) { i, _ in i.at(0, 0, q.3 ? -1 : 1, 1) { Art.cast(i, "sauropod", hue: q.2) } }
    } + [Prop(key: "nest", u: 0.27, y: 0.6, z: 1, frame: Art.nestFrame) { i, _ in Art.nest(i) }] + [(1.0, 0.5, false), (0.58, 0.44, true)].map { z, off, isBig in
        Prop(key: "basung", u: 0.7, y: 1.6, z: z, frame: Art.triFrame.insetBy(dx: -2, dy: -3), way: .walk(0.84, 0.56, 110), off: off, steps: 12, every: 2, isBig: isBig) { i, t in gait(i, t, 1, 0.03) { Art.triceratops(i) } }
    }
    private static let chase: [Prop] = [Prop(key: "baochua", u: 0, y: 1.8, z: 1.16, frame: beastBox, way: .glide(48, isBack: true), off: 0.3, steps: 12, every: 0.9) { i, t in gait(i, t, 2.6, 0.07) { Art.cast(i, "t_rex", hue: -2.1) } }] + (0..<3).map { n in
        Prop(key: "chay", u: 0, y: 1.6, z: 0.42, frame: beastBox, way: .glide(48, isBack: true), off: 0.345 + 0.014 * Double(n), steps: 10, every: 0.42, isBig: n == 2) { i, t in gait(i, t, 4, 0.1) { Art.cast(i, "t_rex", hue: -1.7) } }
    }
    private static let flock: [Prop] = (0..<3).map { n in
        Prop(key: "thanlan", u: 0, y: [-50, -44, -54][n], z: [0.8, 0.56, 0.48][n], frame: Art.pteroFrame, way: .glide(40, isBack: true), off: [0.55, 0.51, 0.5][n], steps: 12, every: 1.1) { i, t in Art.ptero(i, t * 2 * .pi) }
    }

    private static let planets: [Prop] = (0..<3).map { (n: Int) -> Prop in
        let u: Double = [0.185, 0.56, 0.88][n], y: Double = [-35, -38, -42][n], z: Double = [0.86, 0.6, 0.48][n]
        return Prop(key: "tinh\(n)", u: u, y: y, z: z, frame: Art.worldFrame, way: .float(1.2, 1.6, 14 + 3 * Double(n)), isBig: n == 2) { i, _ in Art.world(i, n) }
    }
    private static let saturn = Prop(key: "saotho", u: 0.735, y: -14, z: 1.08, frame: beastBox, way: .float(0.8, 1.8, 17)) { i, _ in Art.cast(i, "ringed_planet") }
    private static let hoppers: [Prop] = (0..<3).map { (n: Int) -> Prop in
        let u: Double = [0.265, 0.47, 0.64][n]
        return Prop(key: "phihanh\(n % 2)", u: u, y: -1.6, z: 0.76, frame: Art.astroFrame.insetBy(dx: -2, dy: 0), way: .bob(7, 3.4 + 0.5 * Double(n)), isBig: n == 2) { i, _ in i.at(0, 0, n == 1 ? -1 : 1, 1) { Art.astronaut(i, 0.8) } }
    }
    private static let crew: [Prop] = [
         Prop(key: "xe", u: 0.5, y: -1.2, z: 0.96, frame: Art.roverFrame, way: .walk(0.45, 0.72, 70), off: 0.4) { i, _ in Art.rover(i) },
         Prop(key: "dia", u: 0, y: -26, z: 0.72, frame: Art.ufoFrame, way: .glide(40), off: 0.27) { i, _ in Art.ufo(i) },
         Prop(key: "vetinh", u: 0, y: -34, z: 0.6, frame: beastBox, way: .glide(120, isBack: true), off: 0.68) { i, _ in Art.cast(i, "satellite") }]

    static let craft4: [Plate] = [
        Plate(theme: Theme(id: .khunglong, names: ("Khủng long", "Dinosaurs"), notes: ("Núi lửa, T-rex, hoá thạch dưới đất", "A volcano, a T-rex, fossils in the ground"), scene: true, ink: Theme.h(0xFFF8E6), accent: Theme.h(0xB8F06A), separator: .white.opacity(0.35),
                           tile: Theme.t(0x2E2019, 0.82, 0xFFF8E6, 0xDCC8AA, 0xB8F06A, 0.22), radius: 16, tileRadius: 10, panel: Theme.h(0x3E2C22, 0.96), live: true),
              group: .thegioi, rise: 64, rim: (0xBFE08A, 0.3, 1), props: herdProps + chase + flock, sky: khunglongSky, ground: khunglongGround, act: { $0.khunglong() }, still: khunglongStill),
        Plate(theme: Theme(id: .khonggian, names: ("Không gian", "Moon base"), notes: ("Căn cứ mặt trăng, tên lửa cất cánh", "A moon base and a rocket lifting off"), scene: true, ink: Theme.h(0xF2F1FF), accent: Theme.h(0x8FD0FF), separator: .white.opacity(0.25),
                           tile: Theme.t(0x0E0C2C, 0.76, 0xF4F3FF, 0xB8B6DC, 0x8FD0FF, 0.22), radius: 20, tileRadius: 12, panel: Theme.h(0x1A1744, 0.96), live: true),
              group: .thegioi, rise: 64, rim: (0xB8B4E8, 0.4, 1), props: planets + [saturn] + hoppers + crew,sky: khonggianSky, ground: khonggianGround, act: { $0.khonggian() }, still: khonggianStill),
        Plate(theme: Theme(id: .phoco, names: ("Phố cổ pixel", "Pixel old quarter"), notes: ("Phố đèn lồng về đêm, vẽ bằng ô vuông", "A lantern street at night, drawn in squares"), scene: true, ink: Theme.h(0xFFF0C9), accent: Theme.h(0xFFB347), separator: Theme.h(0xFFF0C9, 0.3),
                           tile: Theme.t(0x120F2C, 0.92, 0xFFF0C9, 0xB9ACC9, 0xFFB347, 0.55), radius: 9, tileRadius: 6, panel: Theme.h(0x1B1740, 0.97), live: true),
              group: .thegioi, rise: 58, rim: (0x4B3F8A, 1, 2), props: phocoCrowd, sky: phocoSky, ground: phocoGround, act: { $0.phoco() }, still: phocoStill),
        Plate(theme: Theme(id: .donglua, names: ("Đồng lúa pixel", "Pixel paddy"), notes: ("Bé thổi sáo trên lưng trâu, cò bay ngang", "A boy with a flute on his buffalo, egrets passing"), scene: true, ink: Theme.h(0x1F3A16), accent: Theme.h(0xC9421F), separator: Theme.h(0x1F3A16, 0.4),
                           tile: Theme.t(0xFFF6D8, 1, 0x274019, 0x647148, 0x3F6B27, 1), radius: 9, tileRadius: 6, scheme: .light, panel: Theme.h(0xF7F0CF, 0.97), live: true),
              group: .thegioi, rise: 46, rim: (0x3F6B27, 1, 2.2), props: paddyLife, sky: dongluaSky, ground: dongluaGround, act: { $0.donglua() }, still: dongluaStill),
        Plate(theme: Theme(id: .cyberpunk, names: ("Cyberpunk", "Cyberpunk"), notes: ("Phố neon, xe bay, hologram và mưa đêm", "Neon streets, flying cars, holograms and night rain"), scene: true, ink: Theme.h(0xFCEE0A), accent: Theme.h(0x00F0FF), separator: Theme.h(0xFF2A6D, 0.6),
                           tile: Theme.t(0x0A0812, 0.88, 0xF4F6FF, 0xA9B4D8, 0xFCEE0A, 0.7), radius: 5, tileRadius: 3, panel: Theme.h(0x120E22, 0.97), live: true),
              group: .thegioi, rise: 62, rim: (0xFCEE0A, 1, 1.6), isBusy: true, props: airTraffic + nightCrowd + racers, sky: cyberpunkSky, ground: cyberpunkGround, act: { $0.cyberpunk() }, still: cyberpunkStill),
        Plate(theme: Theme(id: .deche, names: ("Đế chế", "Empires"), notes: ("Kỵ sĩ, voi chiến và máy bắn đá", "Knights, a war elephant and a catapult"), scene: true, ink: Theme.h(0xFFEFC8), accent: Theme.h(0xF2C35A), separator: Theme.h(0xE4B95C, 0.6),
                           tile: Theme.t(0x2A1B10, 0.86, 0xFFEFC8, 0xD0B48A, 0xE4B95C, 0.65), radius: 7, tileRadius: 4, panel: Theme.h(0x3A2616, 0.97), live: true),
              group: .trochoi, rise: 60, rim: (0xE8C27A, 0.75, 1.4), props: mining + hosts, sky: decheSky, ground: decheGround, act: { $0.deche() }, still: decheStill)
    ]
}
