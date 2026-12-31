import SwiftUI

extension Mural {
    private static func flower(_ u: Double, _ kind: Int, _ H: Double) -> Prop {
        Prop(key: "flower\(kind)\(Int(H))", u: u, y: 1, frame: flowerFrame, way: .sway(0.055, 5 + Double(kind)), off: hash(kind, Int(u * 100))) { i, _ in risoFlower(i, kind, H) }
    }
    private static func bird(_ y: Double, _ z: Double, _ sec: Double, _ off: Double, _ c: UInt32, _ isBack: Bool = false) -> Prop {
        Prop(key: "swallow\(c)\(isBack)", u: 0, y: y, z: z, frame: swallowFrame, way: .glide(sec, isBack: isBack), off: off, steps: 10, every: 0.7) { i, u in i.at(0, 0, isBack ? -1 : 1, 1) { swallow(i, u, c) } }
    }
    private static func drift(_ key: String, _ y: Double, _ z: Double, _ sec: Double, _ off: Double, _ paint: @escaping (Ink) -> Void) -> Prop {
        Prop(key: key, u: 0, y: y, z: z, frame: cloudFrame, way: .glide(sec), off: off) { i, _ in paint(i) }
    }
    private static func afloat(_ u: Double, _ y: Double, _ z: Double, _ sec: Double, _ a: UInt32, _ b: UInt32) -> Prop {
        Prop(key: "balloon\(a)", u: u, y: y, z: z, frame: balloonFrame, way: .float(5, 3.6, sec)) { i, _ in balloon(i, a, b) }
    }
    private static func flown(_ u: Double, _ y: Double, _ z: Double, _ sec: Double, _ a: UInt32, _ b: UInt32) -> Prop {
        Prop(key: "kite\(a)", u: u, y: y, z: z, frame: kiteFrame, way: .float(9, 3, sec)) { i, _ in kite(i, a, b) }
    }
    private static func guest(_ u: Double, _ fur: UInt32, _ coat: UInt32, _ gear: Gear, _ off: Double) -> Prop {
        Prop(key: "mouse\(gear)\(coat)", u: u, y: -0.4, z: 1.06, frame: mouseFrame, way: .bob(1.6, 1.1), off: off, steps: 8, every: 1.1) { i, t in mouse(i, fur, coat, gear, t) }
    }

    static let craft1: [Plate] = [
        Plate(theme: Theme(id: .riso, names: ("Riso", "Riso print"), notes: ("In riso ba màu, hạt mực mịn, hoa đung đưa và chim én", "Three-ink riso print, fine grain, swaying flowers and swallows"), scene: true, ink: Theme.h(0x2B438F), accent: Theme.h(0xE4523F), separator: Theme.h(0x3558C0, 0.35),
                           tile: Theme.t(0xFFFCF3, 0.86, 0x22305F, 0x5A6590, 0x3558C0, 0.34), radius: 14, tileRadius: 8, scheme: .light, panel: Theme.h(0xF7EFDF, 0.97), live: true),
              group: .giay, rise: 60, rim: (0x3558C0, 0.7, 1.1),
              props: [flower(0.06, 0, 34), flower(0.105, 3, 44), flower(0.15, 1, 38), flower(0.195, 2, 26), flower(0.375, 3, 27), flower(0.415, 0, 36), flower(0.8, 2, 32), flower(0.845, 1, 45), flower(0.89, 0, 37), flower(0.935, 3, 28),
                      bird(-49, 0.9, 27, 0.2, navy), bird(-43, 0.66, 27, 0.17, navy), bird(-54, 0.6, 35, 0.75, 0xC23F52, true)],
              sky: risoSky, ground: risoGround),
        Plate(theme: Theme(id: .troixanh, names: ("Trời xanh", "Blue sky"), notes: ("Mây mỗi đám một dáng, mây thỏ, cá voi, bạch tuộc, khinh khí cầu và diều", "No two clouds alike: a rabbit, a whale, an octopus, plus balloons and kites"), scene: true, ink: Theme.h(0x1A4A74), accent: Theme.h(0x1F78C2), separator: Theme.h(0x1A4A74, 0.2),
                           tile: Theme.t(0xFFFFFF, 0.66, 0x173F63, 0x45708F, 0xFFFFFF, 0.8), radius: 26, tileRadius: 15, scheme: .light, panel: Theme.h(0xEAF6FF, 0.96), live: true),
              group: .thiennhien, rise: 62, rim: (0xFFFFFF, 0.8, 1.2),
              props: [drift("rabbit", -34, 0.86, 74, 0.08) { fluff($0, rabbitCloud) }, drift("whale", -40, 0.84, 88, 0.43) { fluff($0, whaleCloud); $0.f(oval(15, -9, 0.9, 1.1), 0x5A9CCB) }, drift("octo", -35, 0.9, 80, 0.76) { fluff($0, octoCloud); for x in [-4.0, 4] { $0.f(oval(x, -17, 1.1, 1.4), 0x5A9CCB) } }, drift("wispy", -52, 0.8, 120, 0.6) { wisp($0, 3, 80) },
                      afloat(0.14, -8, 0.92, 11, 0xFFC95A, 0xFFF6DE), afloat(0.61, -6, 1, 13, 0x3F9CEB, 0xFFFFFF), afloat(0.69, -14, 0.66, 9, 0xFF8FA8, 0xFFF0C8), flown(0.835, -44, 0.9, 7, 0xFF8FA6, 0x3F9CEB), flown(0.478, -47, 0.66, 8.4, 0xFFD25A, 0xFF8FA6),
                      Prop(key: "plane", u: 0, y: -28, frame: CGRect(x: -32, y: -10, width: 46, height: 20), way: .glide(31), off: 0.3) { i, _ in paperPlane(i) }],
              sky: skySky, ground: skyGround),
        Plate(theme: Theme(id: .deodem, names: ("Đèo đêm", "Night pass"), notes: ("Đường đèo quanh co, xe rọi đèn trong sương, nhà sàn sáng cửa", "A winding pass, headlights in the mist, a stilt house with lit windows"), scene: true, ink: Theme.h(0xEEF2FA), accent: Theme.h(0xFFC766), separator: .white.opacity(0.22),
                           tile: Theme.t(0x080C15, 0.56, 0xF1F4FB, 0xB9C3D6, 0xFFFFFF, 0.1), radius: 16, tileRadius: 10, panel: Theme.h(0x1C2333, 0.96), live: true),
              group: .diadiem, rise: 58, focus: 0.55, rim: (0xAFC0E0, 0.3, 1),
              props: [Prop(key: "suv", u: 0.3, y: 1.4, z: 0.94, frame: carFrame, way: .walk(0.07, 0.92, 24), off: 0.42, steps: 6, every: 0.36) { i, t in suv(i, t) }],
              sky: deodemSky, ground: deodemGround) { $0.deodem() },
        Plate(theme: Theme(id: .dongho, names: ("Tranh Đông Hồ", "Dong Ho print"), notes: ("Đám cưới chuột, gà đại cát, lợn âm dương, cá chép trông trăng", "The mouse wedding, the lucky rooster, yin-yang pigs, a carp under the moon"), scene: true, ink: Theme.h(0x4A2A16), accent: Theme.h(0xC03A22), separator: Theme.h(0x2B1A12, 0.4),
                           tile: Theme.t(0xFFF7DF, 0.9, 0x3A2114, 0x7A583C, 0x2B1A12, 0.6), radius: 10, tileRadius: 6, scheme: .light, panel: Theme.h(0xF6E8C6, 0.97), live: true),
              group: .giay, rise: 58, rim: (0x2B1A12, 0.85, 1.2),
              props: [Prop(key: "cat", u: 0.25, y: 0, z: 1.08, frame: catFrame, steps: 16, every: 3.2) { i, t in cat(i, t) },
                      guest(0.312, 0xB8A890, leafy, .horn, 0), guest(0.342, 0xD9C8A0, son, .bird, 0.4), guest(0.374, 0xB8A890, 0x3A6A9A, .fish, 0.7),
                      Prop(key: "groom", u: 0.427, y: 0, z: 1.04, frame: groomFrame, way: .bob(1.4, 1.3), steps: 8, every: 1.3) { i, t in groom(i, t) },
                      guest(0.474, 0xD9C8A0, hoe, .flag, 0.2),
                      Prop(key: "chair", u: 0.533, y: 0, z: 1.02, frame: chairFrame, way: .bob(1.5, 1.1), off: 0.35, steps: 8, every: 1.1) { i, t in chair(i, t) },
                      guest(0.591, 0xB8A890, son, .flag, 0.6),
                      Prop(key: "sow", u: 0.707, y: 0, z: 1.02, frame: CGRect(x: -30, y: -38, width: 64, height: 41), way: .bob(0.8, 3)) { i, _ in pig(i, 0xE58A4A) },
                      Prop(key: "piglet", u: 0.753, y: 0, z: 0.46, frame: CGRect(x: -30, y: -38, width: 64, height: 41), way: .bob(4, 1.7)) { i, _ in pig(i, hoe) },
                      Prop(key: "piglet2", u: 0.783, y: 0, z: 0.42, frame: CGRect(x: -30, y: -38, width: 64, height: 41), way: .bob(4, 2.1), off: 0.6) { i, _ in pig(i, 0xD9C8A0) },
                      Prop(key: "chick", u: 0.118, y: 0, z: 1, frame: CGRect(x: -8, y: -12, width: 18, height: 14), way: .bob(1.8, 1.3)) { i, _ in chick(i) },
                      Prop(key: "chick", u: 0.137, y: 0, z: 0.9, frame: CGRect(x: -8, y: -12, width: 18, height: 14), way: .bob(1.8, 1.6), off: 0.4) { i, _ in chick(i) },
                      Prop(key: "chick", u: 0.156, y: 0, z: 1.05, frame: CGRect(x: -8, y: -12, width: 18, height: 14), way: .bob(1.8, 1.1), off: 0.8) { i, _ in chick(i) }],
              sky: donghoSky, ground: donghoGround),
        Plate(theme: Theme(id: .catgiay, names: ("Cắt giấy", "Paper cut"), notes: ("Giấy màu xếp lớp có bóng, đôi nai trong rừng thông", "Layered coloured paper with soft shadows, two deer in a pine wood"), scene: true, ink: Theme.h(0xFFEBD2), accent: Theme.h(0xFFB87A), separator: Theme.h(0xFFEBD2, 0.24),
                           tile: Theme.t(0x2A1430, 0.5, 0xFFF1DE, 0xE6C3BE, 0xFFE2C4, 0.12), radius: 18, tileRadius: 11, panel: Theme.h(0x4C2646, 0.96), live: true),
              group: .giay, rise: 57, rim: (0xFFD9B8, 0.35, 1),
              props: [drift("cloud1", -38, 0.9, 92, 0.12) { paperCloud($0, 4, 0xFFF3DF) }, drift("cloud2", -45, 0.66, 120, 0.4) { paperCloud($0, 17, 0xFFF9EF) }, drift("cloud3", -31, 0.8, 104, 0.66) { paperCloud($0, 31, 0xFFE0C4) }, drift("cloud4", -48, 0.56, 80, 0.9) { paperCloud($0, 46, 0xFFF9EF) },
                      bird(-50, 0.62, 33, 0.35, 0x6E3558), bird(-46, 0.5, 33, 0.325, 0x6E3558), bird(-53, 0.46, 33, 0.31, 0x6E3558)],
              sky: cutSky, ground: cutGround),
        Plate(theme: Theme(id: .banve, names: ("Bản vẽ", "Blueprint"), notes: ("Cầu Long Biên trên giấy xanh, tàu chạy, bánh răng quay", "Long Bien Bridge on blue paper, a moving train, a turning gear"), scene: true, ink: Theme.h(0xEAF4FF), accent: Theme.h(0xFFE08A), separator: Theme.h(0xEAF4FF, 0.4),
                           tile: Theme.t(0x123F80, 0.72, 0xF2F8FF, 0xBCD5F0, 0xEAF4FF, 0.5), radius: 6, tileRadius: 3, panel: Theme.h(0x1A4E96, 0.97), live: true),
              group: .giay, rise: 62, focus: 0.4, rim: (0xEAF4FF, 0.8, 1.1),
              props: [Prop(key: "gear", u: 0.815, y: -30, frame: gearFrame, way: .turn(26)) { i, _ in gear(i) },
                      Prop(key: "train", u: 0.4, y: -11.4, z: 0.9, frame: sketchTrain, way: .walk(0.13, 0.7, 22), off: 0.45) { i, _ in outlineTrain(i) }],
              sky: planSky, ground: planGround),
        Plate(theme: Theme(id: .thaibinh, names: ("Thái Bình", "Thai Binh"), notes: ("Gác chuông chùa Keo, lúa chín, chiếu cói Hới, rối nước, chèo và biển Đồng Châu", "Keo Pagoda bell tower, ripe rice, Hoi sedge mats, water puppets, cheo singers, Dong Chau sea"), scene: true, ink: Theme.h(0xFFF8E0), accent: Theme.h(0xFFDB70), separator: Theme.h(0x3A2A0C, 0.35),
                           tile: Theme.t(0x33240A, 0.62, 0xFFF8E0, 0xE8D6A8, 0xFFF0C0, 0.14), radius: 18, tileRadius: 11, panel: Theme.h(0x54400F, 0.97), live: true),
              group: .diadiem, rise: 62, focus: 0.45, isBusy: true,
              props: [Prop(key: "trau", u: 0.258, y: 1, z: 0.92, frame: Art.buffaloFrame, way: .walk(0.215, 0.285, 30), steps: 16, every: 3) { i, t in Art.buffalo(i, t * 2 * .pi, boy: true) },
                      Prop(key: "co", u: 0, y: -40, z: 0.66, frame: Art.egretFrame, way: .glide(36), off: 0.2, steps: 12, every: 0.9) { i, t in Art.egret(i, fly: t * 2 * .pi) },
                      Prop(key: "co", u: 0, y: -34, z: 0.56, frame: Art.egretFrame, way: .glide(36), off: 0.17, steps: 12, every: 0.9) { i, t in Art.egret(i, fly: t * 2 * .pi) },
                      Prop(key: "co", u: 0, y: -37, z: 0.5, frame: Art.egretFrame, way: .glide(43), off: 0.62, steps: 12, every: 0.9) { i, t in Art.egret(i, fly: t * 2 * .pi) }],
              sky: thaibinhSky, ground: thaibinhGround) { $0.thaibinh() },
        Plate(theme: Theme(id: .hanoidem, names: ("Hà Nội đêm", "Hanoi night"), notes: ("Phố cổ tường vàng, bia hơi Tạ Hiện, Nhà thờ Lớn, Tháp Rùa lên đèn", "Old ochre houses, Ta Hien beer, St Joseph's, Turtle Tower lit up"), scene: true, ink: Theme.h(0xFFF3DC), accent: Theme.h(0xFFB347), separator: Theme.h(0xFFD9A0, 0.3),
                           tile: Theme.t(0x0E0A17, 0.6, 0xFFF3DC, 0xD9C2B8, 0xFFC27A, 0.18), radius: 14, tileRadius: 8, panel: Theme.h(0x281D36, 0.97), live: true),
              group: .diadiem, rise: 62, focus: 0.48, rim: (0xFFC27A, 0.32, 1),
              props: beerSpots.enumerated().flatMap { n, u in
                  [(-10.5, false), (10.5, true)].map { d, isLeft in
                      Prop(key: "guest\(n)\(isLeft)", u: u, y: 0.6, z: 1.02, frame: CGRect(x: -24, y: -24, width: 48, height: 26), off: hash(n, isLeft ? 3 : 5), steps: 24, every: 5 + 2 * hash(n, isLeft ? 7 : 9)) { i, t in
                          i.at(d, 0, isLeft ? -1 : 1, 1) { sitter(i, [0xE8553C, 0x3F8AC8, 0xF2C04A, 0x4CA86A, 0xE58AB0, 0xF2F2EC, 0x7A5AC0, 0xF08A3C, 0x2F6FB8, 0xD84A6A][n * 2 + (isLeft ? 1 : 0)], n % 2 == 0 ? 0xD8342A : 0x2F6FB8, 2.6 * pow(max(0, sin(t * 2 * .pi)), 3), n % 3) }
                      }
                  }
              } + [Prop(key: "scoot1", u: 0.5, y: 1.4, z: 1.06, frame: scootFrame, way: .walk(0.06, 0.71, 13), off: 0.5) { i, _ in scooter(i, 0xC8302A, 0x3F8AC8, 0xF2C04A, 0xE58AB0) },
                   Prop(key: "scoot2", u: 0.5, y: 1.8, z: 1.06, frame: scootFrame, way: .walk(0.05, 0.71, 17), off: 1.24, isBig: true) { i, _ in scooter(i, 0x2F8A6A, 0xF2F2EC, 0xD8342A, nil) },
                   stroller("xehoa", Art.flowerFrame, 0.1, 0.72, 150, 0.8, y: 1.2, z: 0.96, isBig: false) { i, st in Art.flowerBike(i, st) },
                   stroller("ganh", Art.vendorFrame, 0.08, 0.7, 210, 1.55, y: 1, z: 0.98, step: 1.5) { i, st in Art.vendor(i, st) },
                   parked("xichlo", CGRect(x: Art.cycloFrame.minX - 20, y: Art.cycloFrame.minY, width: Art.cycloFrame.width, height: Art.cycloFrame.height), 0.07, 0.71, 84, 0.3, y: 1.4, z: 0.96) { i in i.at(-20, 0) { Art.cyclo(i) } }],
              sky: hanoidemSky, ground: hanoidemGround) { $0.hanoidem() }
    ]
}
