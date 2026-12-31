import SwiftUI

extension Mural {
    private static func rider(_ n: Int, _ sec: Double, _ off: Double, _ z: Double = 0.8, _ y: Double = -1) -> Prop {
        parked("rider\(n)", CGRect(x: -26, y: -41, width: 52, height: 44), 0.05, 0.95, sec, off, y: y, z: z, isBig: n > 0) { i in i.at(-20, 0) { Art.bike(i, n, dry: true) } }
    }

    static let craft2: [Plate] = [
        Plate(theme: Theme(id: .hue, names: ("Huế", "Hue"), notes: ("Ngọ Môn, cầu Trường Tiền đổi màu, thuyền rồng, hoa đăng trôi", "Noon Gate, Truong Tien Bridge changing colour, a dragon boat, floating lanterns"), scene: true, ink: Theme.h(0xFFF1F7), accent: Theme.h(0xFFC66B), separator: .white.opacity(0.3),
                           tile: Theme.t(0x2A1A4E, 0.74, 0xFFF3F8, 0xDDC6E4, 0xFFC66B, 0.24), radius: 18, tileRadius: 11, panel: Theme.h(0x3A2866, 0.96), live: true),
              group: .diadiem, rise: 62, focus: 0.6, rim: (0xFFD0DC, 0.28, 1),
              props: (0..<3).map { n in stroller("aotim", Art.folkFrame, 0.62, 0.97, 150 + 20 * Double(n), 0.3 + 0.5 * Double(n), y: -1.2, step: 1.3) { i, st in Art.person(i, 0x8A4FC0, 0xF7F3EE, hat: true, step: st, dress: true) } }
                  + [parked("rong", Art.rongFrame, 0.2, 0.57, 130, 0.4, y: 1.2, z: 0.84, isBig: false) { i in Art.dragonBoat(i) }],
              sky: hueSky, ground: hueGround) { $0.hue() },
        Plate(theme: Theme(id: .caurong, names: ("Cầu Rồng", "Dragon Bridge"), notes: ("Rồng vàng qua sông Hàn, lúc phun lửa lúc phun nước", "The golden dragon over the Han River, breathing fire, then water"), scene: true, ink: Theme.h(0xEFEBFF), accent: Theme.h(0xFFC24B), separator: .white.opacity(0.25),
                           tile: Theme.t(0x0B0A22, 0.72, 0xF4F1FF, 0xB9B4DC), radius: 18, tileRadius: 11, panel: Theme.h(0x14122F, 0.95), live: true),
              group: .diadiem, rise: 62, focus: 0.3, rim: (0x9D8CFF, 0.28, 1),
              props: (0..<6).map { n in Prop(key: "mini\(n % 4)\(n % 2)", u: 0, y: -10.6, z: 0.92, frame: miniFrame, way: .glide(38 + 24 * hash(n, 1), isBack: n % 2 == 1), off: hash(n, 2)) { i, _ in i.at(0, 0, n % 2 == 1 ? -1 : 1, 1) { mini(i, [0xF2F4F7, 0xE5484D, 0x4FA3E0, 0xF2C94C][n % 4]) } } }
                  + [parked("cruise", Art.cruiseFrame, 0.1, 0.9, 170, 0.3, y: 3, z: 0.82) { i in Art.cruise(i) }],
              sky: caurongSky, ground: caurongGround) { $0.caurong() },
        Plate(theme: Theme(id: .dalat, names: ("Đà Lạt", "Da Lat"), notes: ("Đồi thông, ga cổ, nhà thờ Con Gà, tàu hơi nước, cẩm tú cầu", "Pine hills, the old station, the Rooster Church, a steam train, hydrangeas"), scene: true, ink: Theme.h(0xFBFFFA), accent: Theme.h(0xFFD9E8), separator: .white.opacity(0.35),
                           tile: Theme.t(0x173F3A, 0.76, 0xFBFFFA, 0xC4DED4, 0xFFFFFF, 0.16), radius: 20, tileRadius: 13, panel: Theme.h(0x21504A, 0.96), live: true),
              group: .diadiem, rise: 61, focus: 0.45, rim: (0xDDEFE4, 0.3, 1),
              props: (0..<3).map { n in stroller("dlat\(n)", Art.folkFrame, 0.05, 0.95, 200 + 40 * Double(n), 0.3 + 0.55 * Double(n), y: -0.5, z: 0.84) { i, st in Art.person(i, [0xB4453A, 0x3E5A8A, 0xE0A23C][n], [0x2E3444, 0x5A4636, 0x3A4A3E][n], step: st); i.f(i.r(-2.7, -20.4, 5.4, 2.2, 1), [0xF2E6D0, 0xE5533A, 0x5E8A6A][n]) } }
                  + (0..<4).map { n in Prop(key: "buom\(n)", u: 0.16 + 0.23 * Double(n), y: -18, frame: flyFrame, way: .float(22, 7, 13 + 3 * Double(n)), off: hash(n, 3), steps: 6, every: 0.36) { i, t in butterfly(i, t, [0xFFD15C, 0xFF9AC4, 0xFFFFFF, 0x8AB4FF][n]) } },
              sky: dalatSky, ground: dalatGround) { $0.dalat() },
        Plate(theme: Theme(id: .dienbien, names: ("Điện Biên Phủ", "Dien Bien Phu"), notes: ("Tượng đài, hoa ban, đoàn xe đạp thồ, cánh đồng Mường Thanh", "The monument, ban flowers, cargo bicycles, the Muong Thanh fields"), scene: true, ink: Theme.h(0xFFFBE8), accent: Theme.h(0xFFE25A), separator: .white.opacity(0.4),
                           tile: Theme.t(0x28401C, 0.82, 0xFFFBE8, 0xD0DDB4, 0xFFE25A, 0.22), radius: 14, tileRadius: 9, panel: Theme.h(0x2E4A22, 0.96), live: true),
              group: .diadiem, rise: 61, rim: (0x5A7A2E, 0.5, 1), isBusy: true,
              props: (0..<4).map { n in stroller("tho\(n % 3)", Art.thoFrame, 0.05, 0.95, 210, 0.2 + 0.05 * Double(n), z: 0.88, step: 1.5) { i, st in Art.tho(i, n % 3, st) } }
                  + (0..<3).map { n in Prop(key: "plant\(n)", u: [0.25, 0.264, 0.31][n], y: 0.8, z: 0.88, frame: CGRect(x: -8, y: -18, width: 20, height: 20), way: .bob(1, 2.4), off: 0.3 * Double(n), isBig: true) { i, _ in Art.planter(i, [0x7A4E9C, 0x3E6E9C, 0xC2474E][n]) } }
                  + [Prop(key: "trauban", u: 0.35, y: 1, z: 0.74, frame: Art.buffaloFrame, way: .walk(0.32, 0.39, 40), steps: 16, every: 3) { i, t in Art.buffalo(i, t * 2 * .pi, boy: true) }],
              sky: dienbienSky, ground: dienbienGround) { $0.dienbien() },
        Plate(theme: Theme(id: .saigon, names: ("Sài Gòn", "Saigon"), notes: ("Landmark 81, Bitexco, Nhà thờ Đức Bà, Bến Thành và metro", "Landmark 81, Bitexco, Notre-Dame, Ben Thanh Market and the metro"), scene: true, ink: Theme.h(0xFFF4E6), accent: Theme.h(0xFFC46A), separator: .white.opacity(0.3),
                           tile: Theme.t(0x2A1C44, 0.74, 0xFFF6EA, 0xDCC6D4, 0xFFD9B0, 0.2), radius: 16, tileRadius: 10, panel: Theme.h(0x3A2654, 0.96), live: true),
              group: .diadiem, rise: 63, focus: 0.45, rim: (0xFFD9B0, 0.3, 1),
              props: [Prop(key: "chopper", u: 0, y: -56, z: 0.8, frame: choppers, way: .glide(70), off: 0.8, steps: 4, every: 0.24, isBig: true) { i, t in chopper(i, t) }, rider(0, 24, 0.1), rider(1, 31, 0.95), rider(2, 20, 1.5)],
              sky: saigonSky, ground: saigonGround) { $0.saigon() },
        Plate(theme: Theme(id: .saigonmua, names: ("Sài Gòn mưa", "Saigon in the rain"), notes: ("Mưa đêm, biển hiệu loang trên đường ướt", "Night rain, shop signs smeared across the wet road"), scene: true, ink: Theme.h(0xEAF3FF), accent: Theme.h(0xFF5FA2), separator: .white.opacity(0.22),
                           tile: Theme.t(0x080B14, 0.76, 0xF0F6FF, 0xA9B7CC), radius: 16, tileRadius: 9, panel: Theme.h(0x10141F, 0.95), live: true),
              group: .diadiem, rise: 60, rim: (0x8FB6E8, 0.3, 1),
              props: (0..<3).map { n in stroller("um\(n)", Art.umbrellaFrame, 0.05, 0.95, [210, 260, 190][n], [0.2, 1.3, 0.75][n], step: 1.5) { i, st in Art.umbrella(i, [0xE5484D, 0x3FA7D6, 0xF2C94C][n], [0xF7F3EE, 0x7E5BB8, 0x2F8F83][n], st) } }
                  + [stroller("hangrong", Art.vendorFrame, 0.08, 0.92, 240, 0.5, step: 1.5) { i, st in Art.vendor(i, st) }, parked("xichlo", CGRect(x: Art.cycloFrame.minX - 20, y: Art.cycloFrame.minY, width: Art.cycloFrame.width, height: Art.cycloFrame.height), 0.06, 0.94, 95, 1.1, z: 0.92) { i in i.at(-20, 0) { Art.cyclo(i) } }]
                  + (0..<3).map { n in parked("xemua\(n)", beamFrame, 0.05, 0.95, [21, 27, 18][n], [0.1, 0.9, 1.4][n], z: 0.92, isBig: n > 0) { i in beamBike(i, n) } },
              sky: muaSky, ground: muaGround) { $0.mua() }
    ]
}
