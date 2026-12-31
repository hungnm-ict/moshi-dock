import SwiftUI

extension Mural {
    private static func rank(_ key: String, _ n: Int, _ gap: Double, u: Double, dx: Double = 0, y: Double = -0.6, z: Double = 0.9, way: Way, off: Double, every: Double = 1, isBig: Bool = true, isBack: Bool = false, _ f: @escaping (Ink, Int, Double) -> Void) -> Prop {
        Prop(key: key, u: u, y: y, z: z, frame: Art.squadFrame(n, gap).insetBy(dx: -4, dy: -1), way: way, off: off, steps: 12, every: every, isBig: isBig, dx: dx) { i, t in
            i.at(0, 0, isBack ? -1 : 1, 1) { Art.squad(i, n, gap, t) { j, q in f(i, j, 1.4 * q) } }
        }
    }
    private static func birds(_ key: String, _ n: Int, _ sec: Double, _ z: Double, _ y: Double, _ off: Double, _ c: UInt32, _ line: UInt32) -> [Prop] {
        (0..<n).map { (j: Int) -> Prop in
            let r = Double((j + 1) / 2), side: Double = j % 2 == 0 ? 1 : -1
            return Prop(key: key, u: 0, y: y + side * r * 4.6, z: z, frame: Art.lacFrame, way: .glide(sec), off: off - 0.024 * r, steps: 10, every: 1.1, isBig: j > 2) { i, t in Art.lac(i, sin(t * 2 * .pi), c, line) }
        }
    }
    private static func beat(_ u: Double, _ z: Double, _ shirt: UInt32, _ every: Double, _ off: Double) -> Prop {
        Prop(key: "trong\(shirt)", u: u, y: 0, z: z, frame: Art.beatFrame, off: off, steps: 12, every: every, isBig: true) { i, t in Art.bronzeBeat(i, shirt, t) }
    }

    private static let eggSac = Prop(key: "boctrung", u: 0.5, y: 0, z: 1.02, frame: Art.eggFrame, way: .sway(0.012, 2.9)) { i, _ in Art.eggs(i) }
    private static let mother = Prop(key: "auco", u: 0.5, y: 0, z: 1, frame: Art.auFrame.insetBy(dx: -4, dy: 0), way: .sway(0.02, 5.7), dx: 42) { i, _ in i.at(0, 0, -1, 1) { Art.auCo(i) } }
    private static let seaFolk: [Prop] = [eggSac, mother] + birds("lacTrang", 5, 62, 0.42, -50, 0.62, 0xFFFFFF, 0x9AB8B8)

    private static let dancers: [Prop] = [false, true].map { isBack in
        rank("mua\(isBack)", 6, 25, u: isBack ? 0.775 : 0.225, dx: isBack ? -62.5 : 62.5, z: 0.92, way: .still, off: 0.3, every: 1.4, isBack: isBack) { i, j, q in
            let shirt: UInt32 = [0xC2703A, 0x9A4A2A, 0xD8923E][j % 3], arm: Arm = [.axe, .none, .spear][j % 3]
            Art.troop(i, shirt, 0xC98F68, .feather, arm, step: q)
        }
    }
    private static let canoes: [Prop] = [0.12, 0.62].map { off in
        Prop(key: "thuyen", u: 0, y: 3.2, z: 0.74, frame: Art.pirogueFrame, way: .glide(64), off: off, steps: 10, every: 1.43, isBig: off > 0.5, isFront: true) { i, t in Art.pirogue(i, sin(t * 2 * .pi)) }
    }
    private static let drumLife: [Prop] = [beat(0.17, 0.92, 0xA85A34, 1.2, 1), beat(0.83, 0.92, 0xA85A34, 1.2, 0.5)] + dancers + canoes
    private static let drumBirds: [Prop] = birds("lacVang", 5, 74, 0.56, -44, 0.5, 0xF6D48A, 0x4A381C) + birds("lacXa", 3, 52, 0.42, -56, 0.9, 0xF6D48A, 0x4A381C)

    private static let ironHorse = Prop(key: "giong", u: 0.27, y: 0, z: 1, frame: CGRect(x: -62, y: -68, width: 222, height: 74), way: .walk(0.27, 0.68, 26), off: 0.4, steps: 14, every: 0.7) { i, t in
        let a = t * 2 * .pi, Y = -5 * abs(sin(a))
        for j in 0..<6 { let v = (t * 2 + Double(j) / 3).truncatingRemainder(dividingBy: 2) / 2, r = 2 + 6 * v; i.f(oval(-12 - 34 * v, -1 - 5 * v, r * 1.4, r), 0xF0E0B0, 0.55 * (1 - v)) }
        for j in 0..<4 {
            let b = a + Double(j) * 1.7, arm: Arm = [.spear, .shield, .none, .sword][j]
            i.at(88 + 16 * Double(j), -1.4 * abs(sin(b)), 0.86) { Art.troop(i, 0x3E4A6E, 0x23283E, .helm, arm, step: 1.7 * sin(b), belt: 0x8E9AB0) }
        }
        i.at(0, Y, -1, 1, rot: 0.075 * sin(a)) { Art.giong(i) }
        i.at(12, Y - 26) { Art.fireJet(i, 46, 1.25, t) }
    }

    private static let loaLife: [Prop] = [
        rank("tuan", 6, 15, u: 0.15, way: .walk(0.17, 0.43, 70), off: 0.3) { i, j, q in
            let shirt: UInt32 = [0xA85A34, 0x8A3A24, 0xC2703A, 0x7A4A2A][j % 4], arm: Arm = [.spear, .shield, .axe, .bow][j % 4]
            Art.troop(i, shirt, 0xC98F68, .feather, arm, step: q)
        },
        beat(0.79, 1, 0x9A4A2A, 1.4, 1)
    ]

    private static let sisters: [Prop] = [0, 1].map { (n: Int) -> Prop in
        let cloth: UInt32 = [0xC8282A, 0x2E6E8A][n], robe: UInt32 = [0xFFC93A, 0xF2704A][n], skirt: UInt32 = [0xE09A1E, 0xB8402E][n]
        return Prop(key: "ba\(n)", u: 0.3, y: 0, z: 0.86, frame: CGRect(x: -36, y: -78, width: 90, height: 82), way: .walk(0.32, 0.64, 80), off: 0.4, steps: 12, every: 2.6, isBig: n == 1, dx: 92 * Double(n)) { i, t in
            let a = t * 2 * .pi + Double(n) * 1.3
            i.at(40, 0) { Art.troop(i, 0x7A2E4A, 0x2E2436, .dau, .spear, step: 1.2 * sin(a * 2)) }
            i.at(0, -abs(sin(a)), -1, 1, rot: 0.024 * sin(a)) {
                Art.voi(i, cloth, 0xFFD05A) { r in r.at(-3, -4, 0.94) { r.arm(.parasol, -1.6, 0) }; Art.seat(r, robe, skirt, .vanh, .sword, skin: 0xF0C49E, belt: 0xB3261E) }
            }
        }
    }
    private static let rebels: [Prop] = [
        rank("nghiaquanA", 6, 15, u: 0.3, dx: -86, way: .walk(0.32, 0.64, 80), off: 0.4) { i, j, q in
            let shirt: UInt32 = [0xD8503A, 0x8A3A6A, 0xE8A03A, 0x5E4A8A][j % 4], hat: Hat = [.vanh, .non, .khan, .vanh][j % 4], arm: Arm = [.spear, .bow, .shield, .sword][j % 4]
            Art.troop(i, shirt, 0x33283E, hat, arm, step: q)
        },
        rank("nghiaquanB", 5, 15, u: 0.3, dx: 184, way: .walk(0.32, 0.64, 80), off: 0.4) { i, j, q in
            let shirt: UInt32 = [0xE8A03A, 0xD8503A, 0x5E4A8A, 0x8A3A6A][j % 4], hat: Hat = [.khan, .vanh, .vanh, .non][j % 4], arm: Arm = [.spear, .shield, .spear, .axe][j % 4]
            Art.troop(i, shirt, 0x33283E, hat, arm, step: q)
        }
    ]
    private static let warDrums: [Prop] = [(0.215, 1.0), (0.79, 0.5)].map { u, off in
        Prop(key: "trongtran", u: u, y: 0, z: 0.95, frame: CGRect(x: -34, y: -46, width: 52, height: 48), off: off, steps: 10, every: 0.9, isBig: true) { i, t in Art.warBeat(i, t) }
    }
    static func haibatrungStill(_ i: Ink, _ L: Double, _ H: Double) {
        for j in 0..<10 { i.at(L * (0.17 + 0.073 * Double(j)), -46) { Art.warFlag(i, 12, 7.4, j % 2 == 0 ? [0xFFD24A, 0xE8A92E, 0xFFE07A] : [0xF0483A, 0xC8282A, 0xFF6A54], j % 2 == 0 ? 0xC8282A : 0xFFD05A, Double(j)) } }
    }

    private static let lightBoats: [Prop] = (0..<3).map { (n: Int) -> Prop in
        let a: Double = [0.345, 0.08, 0.255][n], b: Double = [0.385, 0.17, 0.32][n]
        return Prop(key: "nhe", u: a, y: 1.6, z: 0.84, frame: Art.nheFrame.insetBy(dx: -2, dy: -3), way: .walk(a, b, 24 + 3 * Double(n)), off: 0.1 + 0.27 * Double(n), steps: 10, every: 1.1, isBig: n > 1) { i, t in
            Art.nhe(i, sin(t * 2 * .pi)); i.at(-22, -27, 1.1) { Art.banner(i, 0xE0322A, t * 2 * .pi) }
        }
    }

    private static let townsfolk: [Prop] = (0..<6).map { (n: Int) -> Prop in
        let shirt: UInt32 = [0xE8A03A, 0xB8483A, 0x5E8AA8][n % 3], hat: Hat = [.vanh, .canh, .none][n % 3], arm: Arm = [.none, .none, .parasol][n % 3]
        return stroller("ly\(n % 3)", Art.troopFrame, 0.08 + 0.02 * Double(n), 0.64 - 0.02 * Double(n), 150 + 14 * Double(n), 0.21 * Double(n) + 0.08, step: 1.2, every: 1.25, isBig: n > 1) { i, st in
            Art.troop(i, shirt, 0xF6EFE0, hat, arm, step: st, skin: 0xE0B48C, dress: true, belt: 0xF6E0A0)
        }
    }

    private static let apsaras: [Prop] = (0..<5).map { (n: Int) -> Prop in
        Prop(key: "apsara", u: 0.15 + 0.037 * Double(n), y: 0, z: n == 2 ? 1.06 : 0.94, frame: Art.apsaraFrame, way: .bob(1.4, 3.3), off: 0.06 * Double(n) + 0.01, steps: 16, every: 3.3) { i, t in let a = sin(t * 2 * .pi); i.at(0, 0, rot: 0.04 * a) { Art.apsara(i, a) } }
    }
    private static let drummers: [Prop] = [(0.115, false), (0.336, true)].map { u, isBack in
        Prop(key: "ginang\(isBack)", u: u, y: 0, z: 1, frame: Art.ginangFrame.insetBy(dx: -2, dy: 0), steps: 8, every: 0.77, isBig: true) { i, t in i.at(0, 0, isBack ? -1 : 1, 1) { Art.ginang(i, sin(t * 2 * .pi)) } }
    }
    private static let kate = rank("kate", 6, 17, u: 0.76, z: 0.92, way: .walk(0.76, 0.86, 60), off: 0.3, every: 1.25) { i, j, q in
        let m = j % 3, shirt: UInt32 = [0xFFFDF6, 0xD8463A, 0x3E8A7A][m]
        Art.troop(i, shirt, 0xF6F0E4, .none, m == 0 ? .parasol : .none, step: 0.85 * q, skin: 0xB87E56, dress: true, belt: 0xC2302A)
        i.f("M-2.3 -21.6 C-3 -26 3 -26 2.9 -22.4 C1 -23 -0.8 -22.6 -2.3 -21.6 Z", 0xFFFDF6); i.l(-2.2, -22.4, 2.8, -23.2, 0xC2302A, 0.6)
        if m == 1 { i.v("M-3.4 -26 C-4.4 -30 -2 -31 -2 -33 L2.4 -33 C2.4 -31 4.8 -30 3.8 -26 Z", [0xD88A54, 0x8A4424]); i.l(-3.4, -29, 3.8, -29, 0xF6DDB0, 0.5) }
    }

    private static let charge = Way.float(13, 0, 26)
    private static let emperor = Prop(key: "quangtrung", u: kingAt, y: 0, z: 0.92, frame: Art.voiFrame.insetBy(dx: -4, dy: -3), way: charge, off: 0.2, steps: 14, every: 2.24) { i, t in
        let a = t * 2 * .pi
        i.at(0, -1.4 * abs(sin(a)), -1, 1, rot: 0.03 * sin(a)) {
            Art.voi(i, 0xC8282A, 0xFFD05A) { r in
                r.f("M-3 -8 C-9 -6 -11 0 -14 3 C-8 4 -4 2 -2.6 -1 Z", 0xF0483A); Art.seat(r, 0xD8483A, 0x3A1E1A, .khan, .sword, belt: 0xFFD05A)
                for y in 0..<3 { for x in 0..<3 { r.f(oval(-1.4 + Double(x) * 1.4, -7 + Double(y) * 1.5, 0.55, 0.5), 0xFFD96A, 0.9) } }
            }
        }
    }
    private static let taySon = rank("tayson", 9, 14.5, u: kingAt, dx: -98, z: 0.92, way: charge, off: 0.2, every: 0.8) { i, j, q in
        let shirt: UInt32 = [0x7A3A24, 0xA8482E, 0x5E3424, 0x8E3A2A][j % 4], arm: Arm = [.sword, .spear, .shield, .spear][j % 4]
        Art.troop(i, shirt, 0x2E2430, .khan, arm, step: q, belt: 0xE8A92E)
    }
    private static let strawShields: [Prop] = [74.0, 136].map { dx in
        Prop(key: "rom", u: kingAt, y: 0, z: 0.94, frame: Art.mocFrame, way: charge, off: 0.2, steps: 10, every: 0.72, isBig: true, dx: dx) { i, t in let q = sin(t * 2 * .pi); i.at(0, -0.8 * abs(q)) { Art.moc(i, 1.4 * q) } }
    }
    private static let fireLances = Prop(key: "hoaho", u: kingAt, y: 0, z: 0.92, frame: CGRect(x: -16, y: -46, width: 122, height: 48), way: charge, off: 0.2, steps: 14, every: 0.72, isBig: true, dx: 176) { i, t in
        for n in 0..<3 {
            let q = sin(t * 2 * .pi + Double(n) * 1.9)
            i.at(18.5 * Double(n), 0) {
                Art.troop(i, 0x8E3A2A, 0x2E2430, .khan, .none, step: 1.2 * q, belt: 0xE8A92E)
                i.at(0.6, -11.4, 1, rot: -0.12) { i.v(i.r(-6, -1.4, 17, 2.8, 1), [0xC89A5A, 0x6E4420]); i.f(i.r(10, -1.8, 1.6, 3.6), 0x3A2418) }
                if n != 1 { i.at(12, -13) { Art.fireJet(i, 32, 0.9, n == 0 ? t : (t + 0.5).truncatingRemainder(dividingBy: 1)) } }
            }
        }
    }
    static func quangtrungStill(_ i: Ink, _ L: Double, _ H: Double) { for (j, q) in standards(L).enumerated() { i.at(q.0, q.1) { Art.warFlag(i, 15, 10, [0xF03A2E, 0xC0201C, 0xFF5A44], 0xFFC83A, Double(j)) } } }

    private static let courtElephants: [Prop] = [0.085, 0.915].map { u in
        let d: Double = u < 0.5 ? -1 : 1
        return Prop(key: "voichau\(u < 0.5)", u: u, y: 0, z: 0.72, frame: Art.voiFrame.insetBy(dx: -4, dy: -3), way: .sway(0.012, 5.7), isBig: true) { i, _ in i.at(0, 0, d, 1) { Art.voi(i, 0xF2B62E, 0xB3261E) { r in Art.seat(r, 0xC8322A, 0x5A1A16, .dau, .parasol) } } }
    }
    private static let guards: [Prop] = (0..<4).map { (n: Int) -> Prop in
        let isLeft = n % 2 == 0, arm: Arm = isLeft ? .parasol : .spear
        return stroller("linh\(n % 2)", Art.troopFrame, isLeft ? 0.11 : 0.76, isLeft ? 0.24 : 0.89, 50 + 8 * Double(n), 0.3 * Double(n) + 0.12, y: 1.2, z: 0.8, step: 1.2, every: 1.25) { i, st in Art.troop(i, 0xD8402E, 0xF6EFE0, .dau, arm, step: st, belt: 0xF2C94C) }
    }
    static func trieunguyenStill(_ i: Ink, _ L: Double, _ H: Double) {
        let cs: [(UInt32, UInt32)] = [(0x8E3AA0, 0x5A2270), (0x2E6EB0, 0x1C4478), (0x2E8A66, 0x1C5844), (0xC8402E, 0x86241C)]
        for c in courtiers(L) { for j in 0..<3 { i.at(c.x + Double(j - 1) * 21, 0, 0.96 * c.d, 0.96) { Art.quan(i, cs[c.n].0, cs[c.n].1, 0.2) } } }
    }

    private static func history(_ id: ThemeID, _ names: (String, String), _ notes: (String, String), _ ink: UInt32, _ accent: UInt32, _ sep: (UInt32, Double), _ tile: TileLook, _ r: (Double, Double), scheme: ColorScheme? = .dark, _ panel: (UInt32, Double)) -> Theme {
        Theme(id: id, names: names, notes: notes, scene: true, ink: Theme.h(ink), accent: Theme.h(accent), separator: Theme.h(sep.0, sep.1), tile: tile, radius: r.0, tileRadius: r.1, scheme: scheme, panel: Theme.h(panel.0, panel.1), live: true)
    }

    private static let early: [Plate] = [
        Plate(theme: history(.laclong, ("Lạc Long Quân", "Dragon Lord of Lạc"), ("Rồng biển, bọc trăm trứng, chim Lạc", "A sea dragon, the sac of a hundred eggs, Lạc birds"), 0xF0FFFB, 0xFFD98A, (0xBFF4E8, 0.4), Theme.t(0x0C3A4E, 0.8, 0xF0FFFB, 0xBCDDDC, 0xBFF4E8, 0.22), (20, 12), (0x14506A, 0.96)),
              group: .lichsu, rise: 56, rim: (0xBFF4E8, 0.4, 1), props: seaFolk, sky: laclongSky, ground: laclongGround, act: { $0.laclong() }, still: laclongStill),
        Plate(theme: history(.trongdong, ("Trống đồng", "Bronze drum"), ("Mặt trống Ngọc Lũ, chim Lạc, thuyền chiến", "The Ngọc Lũ drum, Lạc birds and war canoes"), 0xFFEFC4, 0xFFD98A, (0xF6D48A, 0.5), Theme.t(0x2E2412, 0.86, 0xFFEFC4, 0xD8BE8A, 0xF6D48A, 0.45), (10, 6), (0x46361C, 0.97)),
              group: .lichsu, rise: 60, rim: (0xF6D48A, 0.7, 1.4), isBusy: true, props: drumLife + drumBirds, sky: trongdongSky, ground: trongdongGround, act: { $0.trongdong() }, still: trongdongStill),
        Plate(theme: history(.giong, ("Thánh Gióng", "Saint Gióng"), ("Ngựa sắt phun lửa, tre đằng ngà", "The iron horse breathing fire, golden bamboo"), 0xFFFBE0, 0xFFDB5A, (0xFFF0A8, 0.4), Theme.t(0x2A3414, 0.86, 0xFFFBE0, 0xD6DAAA, 0xFFE68A, 0.28), (14, 8), (0x364420, 0.97)),
              group: .lichsu, rise: 62, focus: 0.24, rim: (0xFFE68A, 0.5, 1.2), props: [ironHorse], sky: giongSky, ground: giongGround, act: { $0.giong() }),
        Plate(theme: history(.aulac, ("Âu Lạc", "Âu Lạc"), ("Thành Cổ Loa, nỏ thần, rùa vàng", "Cổ Loa citadel, the magic crossbow, the golden turtle"), 0xFFF2DC, 0xFFC96A, (0xFFDCA8, 0.4), Theme.t(0x3A1E12, 0.84, 0xFFF2DC, 0xE0BE9A, 0xF0C080, 0.3), (10, 6), (0x4E2C1C, 0.97)),
              group: .lichsu, rise: 58, rim: (0xF0C080, 0.5, 1.2), props: loaLife + birds("coTrang", 3, 58, 0.42, -48, 0.7, 0xFFF6E0, 0xA8885A), sky: aulacSky, ground: aulacGround, act: { $0.aulac() }, still: aulacStill),
        Plate(theme: history(.haibatrung, ("Hai Bà Trưng", "Trưng Sisters"), ("Cưỡi voi ra trận, cờ và trống đồng", "Riding elephants to battle, flags and drums"), 0xFFF2E0, 0xFFCF6A, (0xFFD27A, 0.45), Theme.t(0x3E1230, 0.82, 0xFFF2E4, 0xE2B8C4, 0xFFD27A, 0.34), (16, 10), (0x55203E, 0.97)),
              group: .lichsu, rise: 62, rim: (0xFFD27A, 0.55, 1.2), props: warDrums + sisters + rebels, sky: haibatrungSky, ground: haibatrungGround, act: { $0.haibatrung() }, still: haibatrungStill)
    ]
    private static let later: [Plate] = [
        Plate(theme: history(.bachdang, ("Bạch Đằng", "Bạch Đằng River"), ("Bãi cọc nhô lên khi triều rút", "Stakes rising as the tide goes out"), 0xF0FBF8, 0xFFC46A, (0xCFE4E0, 0.35), Theme.t(0x0C2834, 0.84, 0xF0FBF8, 0xB4CED0, 0xCFE4E0, 0.22), (14, 9), (0x163E4C, 0.96)),
              group: .lichsu, rise: 58, rim: (0xCFE4E0, 0.35, 1), props: lightBoats, sky: bachdangSky, ground: bachdangGround, act: { $0.bachdang() }, still: bachdangStill),
        Plate(theme: history(.thanglong, ("Thăng Long", "Thăng Long"), ("Rồng vàng bay lên, chùa Một Cột", "The golden dragon rising, the One Pillar Pagoda"), 0xFBFFF4, 0xFFE48A, (0xF6FFE8, 0.42), Theme.t(0x143E38, 0.8, 0xFBFFF4, 0xC8E2D2, 0xFFE9A0, 0.28), (18, 11), (0x20584E, 0.96)),
              group: .lichsu, rise: 62, rim: (0xF6FFE8, 0.5, 1.2), props: townsfolk, sky: thanglongSky, ground: thanglongGround, act: { $0.thanglong() }, still: thanglongStill),
        Plate(theme: history(.champa, ("Chăm Pa", "Champa"), ("Tháp Po Klong Garai, vũ nữ Apsara", "Po Klong Garai towers and Apsara dancers"), 0xFFF1DE, 0xFFD27A, (0xFFD09A, 0.42), Theme.t(0x3E1810, 0.84, 0xFFF1DE, 0xE8BEA0, 0xFFD09A, 0.3), (12, 7), (0x582618, 0.97)),
              group: .lichsu, rise: 62, rim: (0xFFD09A, 0.5, 1.2), props: apsaras + drummers + [kate], sky: champaSky, ground: champaGround, act: { $0.champa() }),
        Plate(theme: history(.quangtrung, ("Quang Trung", "Quang Trung"), ("Tượng binh, cờ đào, lửa Ngọc Hồi", "War elephants, peach-red flags, the fires of Ngọc Hồi"), 0xFFEEDC, 0xFFC04A, (0xFFB05A, 0.45), Theme.t(0x2A0E18, 0.84, 0xFFF0E0, 0xE4B4A8, 0xFFB05A, 0.34), (12, 8), (0x451828, 0.97)),
              group: .lichsu, rise: 62, focus: 0.36, rim: (0xFFB05A, 0.55, 1.2), props: [taySon, emperor] + strawShields + [fireLances], sky: quangtrungSky, ground: quangtrungGround, act: { $0.quangtrung() }, still: quangtrungStill),
        Plate(theme: history(.trieunguyen, ("Triều Nguyễn", "Nguyễn court"), ("Điện Thái Hoà, bá quan chầu vua", "Thái Hoà Palace, mandarins before the king"), 0x5E1410, 0xB3261E, (0x8A1E18, 0.4), Theme.t(0x8E1E1A, 0.94, 0xFFF0C0, 0xF2CB8A, 0xFFDC7A, 0.75), (14, 8), scheme: .light, (0xFBEFD2, 0.97)),
              group: .lichsu, rise: 60, rim: (0xB3261E, 0.7, 1.4), isBusy: true, props: courtElephants + guards, sky: trieunguyenSky, ground: trieunguyenGround, act: { $0.trieunguyen() }, still: trieunguyenStill)
    ]
    static let craft5: [Plate] = early + later
}
