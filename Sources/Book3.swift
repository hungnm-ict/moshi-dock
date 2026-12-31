import SwiftUI

extension Mural {
    private static func herd(_ name: String, _ n: Int, _ a: Double, _ b: Double, _ sec: Double, _ off: Double, _ z: Double, _ every: Double, isBig: Bool = true) -> Prop {
        Prop(key: "\(name)\(n)", u: a, y: 1.4, z: z, frame: Art.beastFrame, way: .walk(a, b, sec), off: off, steps: 12, every: every, isBig: isBig) { i, t in Art.beast(i, name, t) }
    }

    static let craft3: [Plate] = [
        Plate(theme: Theme(id: .ben, names: ("Bến sông", "River landing"), notes: ("Núi đá vôi Tràng An, thuyền buồm nâu, mặt nước đổi màu theo giờ", "Trang An limestone hills, brown sails, water that changes with the hour"), scene: true, ink: Theme.h(0xFFFFFF), accent: Theme.h(0xFFD08A), separator: .white.opacity(0.28),
                           tile: Theme.t(0x0B2A36, 0.5, 0xFFFFFF, 0xDCE9EC, 0xFFFFFF, 0.1), radius: 24, tileRadius: 14, panel: Theme.h(0x1A4456, 0.96), live: true),
              group: .thiennhien, rise: 56, focus: 0.4, rim: (0xFFFFFF, 0.26, 1),
              props: [parked("junk", Art.junkFrame, 0.36, 0.86, 210, 0.3, y: 2.6, z: 0.92, isBig: false) { i in Art.junk(i, lantern: Tone.air == nil || Tone.dark > 0.3) },
                      parked("sampan", Art.sampanFrame, 0.05, 0.5, 150, 0.75, y: 3.4, z: 1) { i in Art.sampan(i, lantern: Tone.air == nil || Tone.dark > 0.3) },
                      parked("sampan", Art.sampanFrame, 0.55, 0.96, 170, 1.3, y: 2.2, z: 0.82) { i in Art.sampan(i, lantern: Tone.air == nil || Tone.dark > 0.3) }]
                  + (0..<3).map { n in Prop(key: "co", u: 0, y: [-44, -38, -47][n], z: [0.62, 0.52, 0.48][n], frame: Art.egretFrame, way: .glide(52), off: [0.4, 0.37, 0.35][n], steps: 12, every: 0.9) { i, t in Art.egret(i, fly: t * 2 * .pi) } },
              sky: benSky, ground: benGround) { $0.ben() },
        Plate(theme: Theme(id: .beca, names: ("Bể cá", "Fish tank"), notes: ("Bể kính nhô trên dock, cá vàng bơi lại gần con trỏ", "A glass tank above the dock, goldfish swim towards the pointer"), scene: true, ink: Theme.h(0xFFFFFF), accent: Theme.h(0xFFC75A), separator: .white.opacity(0.3),
                           tile: Theme.t(0x04303F, 0.62, 0xFFFFFF, 0xBFE2E6, 0xFFFFFF, 0.16), radius: 5, tileRadius: 8, panel: Theme.h(0x0B4353, 0.95), live: true),
              group: .thiennhien, rise: 28, rim: (0xE9FBFF, 0, 1),
              sky: becaSky, ground: becaGround, act: { $0.beca() }, still: becaStill),
        Plate(theme: Theme(id: .thaonguyen, names: ("Thảo nguyên", "Savanna"), notes: ("Voi, hươu cao cổ, ngựa vằn dưới mặt trời lặn", "Elephants, giraffes and zebras under a setting sun"), scene: true, ink: Theme.h(0xFFF6E0), accent: Theme.h(0xFFD766), separator: .white.opacity(0.35),
                           tile: Theme.t(0x4A2415, 0.8, 0xFFF6E0, 0xEBC9A0, 0xFFD766, 0.2), radius: 22, tileRadius: 13, panel: Theme.h(0x5A2E1C, 0.96), live: true),
              group: .thiennhien, rise: 60, focus: 0.45, rim: (0xFFE0A0, 0.35, 1),
              props: [herd("elephant", 0, 0.14, 0.44, 240, 0.35, 1.04, 2.6, isBig: false), herd("elephant", 1, 0.14, 0.44, 240, 0.21, 0.92, 2.4), herd("elephant", 2, 0.14, 0.44, 240, 0.11, 0.52, 1.7)]
                  + (0..<4).map { n in herd("zebra", n, 0.5, 0.72, 130, 0.2 + 0.13 * Double(n) + 0.03 * hash(n, 6), [0.6, 0.54, 0.62, 0.5][n], 1.3) }
                  + [herd("rhinoceros", 0, 0.03, 0.12, 110, 0.4, 0.74, 2.2), herd("leopard", 0, 0.76, 0.9, 80, 0.5, 0.56, 1.1)],
              sky: thaonguyenSky, ground: thaonguyenGround) { $0.thaonguyen() },
        Plate(theme: Theme(id: .suongmai, names: ("Sương mai", "Morning dew"), notes: ("Giọt nước trên lá, phồng lên khi chuột tới gần", "Dew on a leaf, drops swell near the pointer"), scene: true, ink: Theme.h(0xEFFBE9), accent: Theme.h(0xD6F28B), separator: Theme.h(0xEFFBE9, 0.35),
                           tile: Theme.t(0x07281A, 0.55, 0xF1FBEC, 0xBFDCC4, 0xD8F7DC, 0.22), radius: 28, tileRadius: 17, panel: Theme.h(0x103A29, 0.95), live: true),
              group: .thiennhien, rise: 9, rim: (0xD7F5C6, 0.45, 1),
              props: [Prop(key: "borua", u: 0.2, y: -0.6, z: 1.15, frame: Art.ladyFrame, way: .walk(0.12, 0.88, 320), off: 0.4, steps: 8, every: 0.7) { i, t in Art.ladybird(i, t) }],
              sky: suongmaiSky, ground: suongmaiGround) { $0.suongmai() },
        Plate(theme: Theme(id: .giangsinh, names: ("Áo len Giáng sinh", "Christmas jumper"), notes: ("Len đan hoa tuyết, nhà gỗ và người tuyết trên mép", "Snowflake knit, cabins and snowmen along the edge"), scene: true, ink: Theme.h(0xFFF7EA), accent: Theme.h(0xFFD15C), separator: .white.opacity(0.45),
                           tile: Theme.t(0xFBF1DF, 1, 0x7A1420, 0x9A5A55, 0xFFFFFF, 0.8), radius: 22, tileRadius: 13, panel: Theme.h(0x7A1420, 0.96), live: true),
              group: .thiennhien, rise: 58, rim: (0xFFFFFF, 0.3, 1), isBusy: true,
              sky: giangsinhSky, ground: giangsinhGround) { $0.giangsinh() },
        Plate(theme: Theme(id: .daytoc, names: ("Dây tóc", "Filament"), notes: ("Sợi đèn nóng đỏ căng ngang mép dock", "A glowing filament strung along the edge"), scene: true, ink: Theme.h(0xFFD9A8), accent: Theme.h(0xFF9A3D), separator: Theme.h(0xFFB56B, 0.25),
                           tile: Theme.t(0x2A1D14, 0.9, 0xFFE2BC, 0xC79E74, 0xFF9A3D, 0.2), radius: 18, tileRadius: 10, panel: Theme.h(0x1B130D, 0.95), live: true),
              group: .chatlieu, rise: 15, rim: (0xFFB56B, 0.16, 1),
              sky: daytocSky, ground: daytocGround) { $0.daytoc() },
        Plate(theme: Theme(id: .quang, names: ("Quầng sáng", "Spotlight"), notes: ("Nền tối, ánh đèn đi theo con trỏ", "Dark, with a warm light that follows the pointer"), ink: Theme.h(0xFFF3D6), accent: Theme.h(0xFFDF9A), separator: Theme.h(0xFFF3D6, 0.16),
                           tile: Theme.t(0x000000, 0.34, 0xFFF3D6, 0xC9BD9F, 0xFFF3D6, 0.12), radius: 30, tileRadius: 18, panel: Theme.h(0x17150F, 0.94)),
              group: .nen, rise: 0, rim: (0xFFF3D6, 0.12, 1),
              sky: { _, _ in }, ground: { i, L, H in i.v(i.r(-4, -1, L + 8, H + 4), [0x1C1A15, 0x100F0C]) }, still: quangStill)
    ]
}
