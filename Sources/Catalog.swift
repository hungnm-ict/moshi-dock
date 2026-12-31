import SwiftUI

enum ThemeID: String, Codable, CaseIterable, Identifiable {
    case kinh, suong, muc, phienda, dan, khay, gachbong, sonmai, thanchi, sapa, tau, caphe, tet, hanoi
    case bacgiang, tokyo, singapore, london, thuonghai
    case hamquy, luuday, anhhung, longdat, khoivuong
    case riso, troixanh, deodem, dongho, catgiay, banve, thaibinh, hanoidem
    case saigon, caurong, hue, dalat, dienbien, saigonmua
    case ben, beca, thaonguyen, suongmai, giangsinh, daytoc, quang, kinhtrong
    case khunglong, khonggian, phoco, donglua, cyberpunk, deche
    case laclong, trongdong, giong, aulac, haibatrung, bachdang, thanglong, champa, quangtrung, trieunguyen
    var id: String { rawValue }
    init(from decoder: Decoder) throws { self = ThemeID(rawValue: try decoder.singleValueContainer().decode(String.self)) ?? .kinh }
}

/// Nhóm giao diện theo chủ đề, dùng chung cho Cài đặt và menu chuột phải.
enum ThemeGroup: String, CaseIterable, Identifiable {
    case diadiem, lichsu, thiennhien, giay, doithuong, trochoi, thegioi, chatlieu, nen
    var id: String { rawValue }
    var title: String {
        switch self {
        case .diadiem: tr("Địa điểm", "Places")
        case .lichsu: tr("Lịch sử Việt Nam", "Vietnamese history")
        case .thiennhien: tr("Thiên nhiên và lễ", "Nature and holidays")
        case .giay: tr("Tranh và giấy", "Prints and paper")
        case .doithuong: tr("Đời thường", "Everyday")
        case .trochoi: tr("Trò chơi", "Games")
        case .thegioi: tr("Pixel và thế giới khác", "Pixel and other worlds")
        case .chatlieu: tr("Chất liệu", "Materials")
        case .nen: tr("Nền đơn giản", "Plain")
        }
    }
    var ids: [ThemeID] { base + Mural.plates.filter { $0.group == self }.map(\.theme.id) }
    private var base: [ThemeID] {
        switch self {
        case .thiennhien, .giay, .thegioi, .lichsu: []
        case .diadiem: [.hanoi, .sapa] + Mural.cities
        case .doithuong: [.caphe, .tau, .tet]
        case .trochoi: Mural.games
        case .chatlieu: [.gachbong, .sonmai, .thanchi]
        case .nen: [.kinh, .kinhtrong, .suong, .muc, .phienda, .dan, .khay]
        }
    }
}

struct TileLook { var fill: Color; var ink: Color; var sub: Color; var line: Color }

struct Theme {
    var id: ThemeID
    var names: (String, String)
    var notes: (String, String)
    var name: String { tr(names.0, names.1) }
    var note: String { tr(notes.0, notes.1) }
    var scene = false            // nhập vai, có cảnh
    var ink: Color               // chấm, vạch, biểu tượng đầu dock
    var accent: Color
    var separator: Color
    var tile: TileLook
    var radius = 22.0
    var tileRadius = 13.0
    var scheme: ColorScheme? = .dark
    var panel: Color? = nil      // nền bảng mở ra
    var live = false             // có hoạt cảnh chạy liên tục, 60 hình mỗi giây

    static var isDark: Bool { NSApp?.effectiveAppearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua }
    static var onTint: Color { isDark ? .black : .white }
    static var dim: Color { .secondary }
    var tint: Color? {
        guard id != .kinh, id != .kinhtrong, let c = NSColor(accent).usingColorSpace(.sRGB) else { return nil }
        let isGrey = c.saturationComponent < 0.1
        let saturation = isGrey ? c.saturationComponent : Self.isDark ? min(c.saturationComponent, 0.75) : max(c.saturationComponent, 0.65)
        return Color(hue: c.hueComponent, saturation: saturation, brightness: Self.isDark ? max(c.brightnessComponent, 0.88) : min(c.brightnessComponent, 0.62))
    }

    /// Màu nhấn dùng trên thẻ tiện ích, nơi nền có thể khác hẳn nền dock.
    var tileAccent: Color {
        switch id {
        case .caphe: Color(hex: 0xB04F22); case .gachbong: Color(hex: 0xB9482E); case .giangsinh: Color(hex: 0x2F7A4B)
        case .tet: .clear
        case .trieunguyen: Color(hex: 0xFFD96A)
        default: accent }
    }
    /// Nền rối mắt thì lót thẻ dưới biểu tượng đầu dock và thùng rác.
    var busy: Bool { Mural.book[id]?.isBusy ?? [.sonmai, .gachbong, .khoivuong, .longdat, .anhhung].contains(id) }

    /// Biểu tượng thời tiết nhiều màu có mây trắng, chìm trên bảng sáng.
    static var skyMode: SymbolRenderingMode { isDark ? .multicolor : .monochrome }

    func look(_ k: WidgetKind) -> TileLook {
        switch id {
        case .caphe where k == .clock: return TileLook(fill: Color(hex: 0x26352D), ink: Color(hex: 0xF3F1E4), sub: Color(hex: 0xC3CFC2), line: Color(hex: 0xA87B4B))
        default: return tile
        }
    }

    static let rec = Color(hex: 0xF0443A)
    static func h(_ x: UInt32, _ a: Double = 1) -> Color { Color(hex: x, a) }
    static func t(_ f: UInt32, _ fa: Double, _ i: UInt32, _ s: UInt32, _ l: UInt32 = 0, _ la: Double = 0) -> TileLook { TileLook(fill: h(f, fa), ink: h(i), sub: h(s), line: h(l, la)) }

    static let list: [Theme] = first + Mural.plates.map(\.theme)
    private static let first: [Theme] = [
        Theme(id: .kinh, names: ("Kính", "Glass"), notes: ("Kính của macOS, theo sáng tối của máy", "macOS glass, follows your Mac's light and dark"), ink: .primary, accent: .accentColor, separator: .primary.opacity(0.2),
              tile: TileLook(fill: .primary.opacity(0.055), ink: .primary, sub: .secondary, line: .clear), radius: 26, tileRadius: 15, scheme: nil),
        Theme(id: .kinhtrong, names: ("Kính trong", "Clear glass"), notes: ("Gần như vô hình, thấy rõ hình nền", "Nearly invisible, your wallpaper shows through"), ink: .white, accent: .white, separator: .white.opacity(0.4),
              tile: t(0x000000, 0.34, 0xFFFFFF, 0xE4E8EA, 0xFFFFFF, 0.18), radius: 26, tileRadius: 15),
        Theme(id: .suong, names: ("Sương mờ", "Frost"), notes: ("Kính trắng đục như ô cửa mùa lạnh", "Milky glass, like a window in winter"), ink: h(0x2B3942), accent: h(0x2F7F97), separator: h(0x2B3942, 0.22),
              tile: t(0xFFFFFF, 0.42, 0x22303A, 0x4F606A, 0xFFFFFF, 0.55), radius: 26, tileRadius: 15, scheme: .light, panel: h(0xEEF3F5, 0.94)),
        Theme(id: .muc, names: ("Mực", "Ink"), notes: ("Đen đặc, phẳng, ít chi tiết nhất", "Solid black, flat, the least detail"), ink: h(0xF1F1EE), accent: h(0xFF6A4D), separator: .white.opacity(0.16),
              tile: t(0xFFFFFF, 0.065, 0xF1F1EE, 0xA2A3A6), radius: 20, tileRadius: 10, panel: h(0x0D0E10, 0.9)),
        Theme(id: .gachbong, names: ("Gạch bông", "Cement tiles"), notes: ("Nền gạch bông nhà cũ Sài Gòn", "Patterned floor of an old Saigon house"), ink: h(0xF7EBD3), accent: h(0xF2B544), separator: h(0xF7EBD3, 0.7),
              tile: t(0xF7EBD3, 0.9, 0x1E3B3D, 0x4F6563, 0x1F5155, 0.35), radius: 10, tileRadius: 6, panel: h(0x1F5155, 0.96)),
        Theme(id: .sonmai, names: ("Sơn mài", "Lacquer"), notes: ("Đỏ son, vàng lá và vỏ trứng", "Vermilion, gold leaf and eggshell"), ink: h(0xF6E3B8), accent: h(0xE9BC5E), separator: h(0xD9A94E, 0.5),
              tile: t(0x16090A, 0.55, 0xF6E3B8, 0xDDBB84, 0xD9A94E, 0.26), radius: 16, tileRadius: 8, panel: h(0x2B0C0B, 0.9)),

        Theme(id: .sapa, names: ("Sa Pa sớm", "Sa Pa morning"), notes: ("Núi chồng lớp, mây trôi qua ruộng bậc thang", "Layered hills, clouds over rice terraces"), scene: true, ink: .white, accent: h(0xFFE1A3), separator: .white.opacity(0.35),
              tile: t(0x16343B, 0.44, 0xFFFFFF, 0xDCE9E9, 0xFFFFFF, 0.1), radius: 20, tileRadius: 13, panel: h(0x24474E, 0.95), live: true),
        Theme(id: .tau, names: ("Tàu Thống Nhất", "Reunification train"), notes: ("Tàu chạy qua, mở nhiều app thì dài thêm", "A train passes by, longer with more apps open"), scene: true, ink: h(0xF6F3E2), accent: h(0xFFCF4D), separator: .white.opacity(0.35),
              tile: t(0x17361F, 0.5, 0xF8F6E8, 0xD3E0CB, 0xFFFFFF, 0.1), radius: 14, tileRadius: 9, panel: h(0x1F4329, 0.96), live: true),
        Theme(id: .caphe, names: ("Cà phê sáng", "Morning coffee"), notes: ("Quầy gỗ, ly phin bốc khói và mèo ngủ", "Wooden counter, steaming phin and a sleeping cat"), scene: true, ink: h(0xF7E8CF), accent: h(0xFFC069), separator: h(0x2A170D, 0.6),
              tile: t(0xEFDDBE, 0.88, 0x3A2415, 0x6E5038, 0x6B4526, 0.2), radius: 12, tileRadius: 7, panel: h(0x3B2416, 0.96), live: true),
        Theme(id: .tet, names: ("Tết", "Tết"), notes: ("Đào nở, cánh hoa bay, tiện ích là bao lì xì", "Peach blossom, drifting petals, lucky money widgets"), scene: true, ink: h(0x7A1A1A), accent: h(0xC8241F), separator: h(0x7A1A1A, 0.3),
              tile: t(0xC2231E, 0.9, 0xFFF0C4, 0xFFDCA4, 0xF2C14E, 0.4), radius: 18, tileRadius: 10, scheme: .light, panel: h(0xFBEADF, 0.97), live: true),
        Theme(id: .phienda, names: ("Phiến đá", "Honed stone"), notes: ("Đá mài mịn một màu, chỉ có dải sáng nhẹ", "Smooth stone in one tone with a soft light"), ink: h(0x35322E), accent: h(0xB4502E), separator: h(0x35322E, 0.16),
              tile: t(0xFFFFFF, 0.4, 0x2E2C29, 0x6A655D, 0xFFFFFF, 0.5), radius: 20, tileRadius: 12, scheme: .light, panel: h(0xEDEAE4, 0.97)),
        Theme(id: .dan, names: ("Nhôm phẳng", "Aluminium"), notes: ("Nhôm mờ phẳng, một vạch sáng khi có nhạc", "Flat matte metal, one thin light while music plays"), ink: h(0x2B2D30), accent: h(0xE0691A), separator: .black.opacity(0.13),
              tile: t(0xFFFFFF, 0.42, 0x25272A, 0x5E6266, 0xFFFFFF, 0.5), radius: 18, tileRadius: 11, scheme: .light, panel: h(0xEAEBED, 0.97)),
        Theme(id: .khay, names: ("Gỗ óc chó", "Walnut"), notes: ("Một tấm gỗ liền, vân mờ, phủ dầu", "One solid oiled plank with a faint grain"), ink: h(0xF7E8D3), accent: h(0xF0AE6A), separator: h(0xF7E8D3, 0.16),
              tile: t(0x25140B, 0.3, 0xFAEEDD, 0xDCC3A6, 0xFFE8CC, 0.08), radius: 18, tileRadius: 11, panel: h(0x3A2418, 0.96)),
        Theme(id: .thanchi, names: ("Bút chì", "Pencil"), notes: ("Phác bằng bút chì, rê chuột thì icon có màu", "A pencil sketch, icons gain colour under the mouse"), scene: true, ink: h(0x3B3936), accent: h(0xD98E1C), separator: h(0x3B3936, 0.28),
              tile: t(0xFFFEFA, 0.78, 0x2E2C2A, 0x6B6760, 0x4A4742, 0.42), radius: 14, tileRadius: 8, scheme: .light, panel: h(0xFAF7F0, 0.97)),
        Theme(id: .bacgiang, names: ("Bắc Giang", "Bac Giang"), notes: ("Vải thiều Lục Ngạn, mì Chũ, thuyền quan họ, cáp treo Tây Yên Tử", "Luc Ngan lychees, Chu noodles, quan ho singers, Tay Yen Tu cable car"), scene: true, ink: h(0xF9FBEC), accent: h(0xFFB29A), separator: .white.opacity(0.32),
              tile: t(0x173C22, 0.5, 0xF9FBEC, 0xD7E6CB, 0xFFFFFF, 0.1), radius: 18, tileRadius: 11, panel: h(0x24502F, 0.96), live: true),
        Theme(id: .tokyo, names: ("Tokyo", "Tokyo"), notes: ("Phú Sĩ, tháp Tokyo, hoa anh đào và tàu cao tốc", "Fuji, Tokyo Tower, cherry blossom and a bullet train"), scene: true, ink: h(0xFFF2F6), accent: h(0xFFA9C2), separator: .white.opacity(0.26),
              tile: t(0x1A1A40, 0.5, 0xFFF2F6, 0xD9CFE8, 0xFFFFFF, 0.1), radius: 18, tileRadius: 11, panel: h(0x2A2856, 0.96), live: true),
        Theme(id: .singapore, names: ("Singapore", "Singapore"), notes: ("Marina Bay, siêu cây và sư tử biển phun nước", "Marina Bay, Supertrees and the Merlion"), scene: true, ink: h(0xF1FCFB), accent: h(0xFFD98A), separator: .white.opacity(0.3),
              tile: t(0x0A3346, 0.48, 0xF1FCFB, 0xCBE4E8, 0xFFFFFF, 0.1), radius: 20, tileRadius: 12, panel: h(0x11485E, 0.96), live: true),
        Theme(id: .london, names: ("London", "London"), notes: ("Big Ben, cầu Tháp, xe buýt đỏ bên sông Thames", "Big Ben, Tower Bridge and a red bus by the Thames"), scene: true, ink: h(0xF6F8F9), accent: h(0xFFB39E), separator: .white.opacity(0.3),
              tile: t(0x1E2A35, 0.48, 0xF6F8F9, 0xD4DDE4, 0xFFFFFF, 0.1), radius: 16, tileRadius: 10, panel: h(0x384754, 0.96), live: true),
        Theme(id: .thuonghai, names: ("Thượng Hải", "Shanghai"), notes: ("Phố Đông lên đèn, tháp Đông Phương, thuyền buồm", "Pudong at night, the Oriental Pearl and junk boats"), scene: true, ink: h(0xFBF0FF), accent: h(0xFF9ACB), separator: .white.opacity(0.24),
              tile: t(0x100F34, 0.52, 0xFBF0FF, 0xCFC6EA, 0xFFFFFF, 0.1), radius: 18, tileRadius: 11, panel: h(0x231F56, 0.96), live: true),
        Theme(id: .hamquy, names: ("Diablo", "Diablo"), notes: ("Chúa quỷ, nhà thờ cháy, cầu máu, cầu mana, cổng về làng", "The demon lord, a burning cathedral, life and mana globes, a town portal"), scene: true, ink: h(0xF6E2C8), accent: h(0xFF8A4A), separator: h(0xC8A05A, 0.4),
              tile: t(0x0E0706, 0.6, 0xF6E2C8, 0xCDAF92, 0xC8A05A, 0.26), radius: 10, tileRadius: 6, panel: h(0x24130F, 0.96), live: true),
        Theme(id: .luuday, names: ("Path of Exile", "Path of Exile"), notes: ("Cây kỹ năng, bàn mở map với 6 cổng, orb rơi có cột sáng", "The passive tree, a map device with six portals, orb drops with beams"), scene: true, ink: h(0xEFE6CF), accent: h(0x8AE0E8), separator: h(0xC8A868, 0.4),
              tile: t(0x090F0F, 0.55, 0xEFE6CF, 0xBDBCA6, 0xC8A868, 0.24), radius: 12, tileRadius: 7, panel: h(0x1C2827, 0.96), live: true),
        Theme(id: .anhhung, names: ("Bit Heroes Quest", "Bit Heroes Quest"), notes: ("Hero cưỡi khủng long, đội familiar đánh theo lượt, thanh máu, nút AUTO", "A hero on a dino mount, familiars in a turn-based fight, health bars, AUTO"), scene: true, ink: h(0xFFFBEA), accent: h(0xFFD23F), separator: .white.opacity(0.3),
              tile: t(0x211848, 0.66, 0xFFFBEA, 0xD2C9F0, 0xFFFFFF, 0.14), radius: 8, tileRadius: 5, panel: h(0x32275E, 0.97), live: true),
        Theme(id: .longdat, names: ("Terraria", "Terraria"), notes: ("Mắt khổng lồ, vua slime, đảo bay, hang quặng và dung nham", "The giant eye, the slime king, a sky island, ore caves and lava"), scene: true, ink: h(0xFFF8E8), accent: h(0xFFC94A), separator: .white.opacity(0.3),
              tile: t(0x1E1614, 0.66, 0xFFF8E8, 0xD9CBBB, 0xFFFFFF, 0.12), radius: 8, tileRadius: 5, panel: h(0x3A2A22, 0.97), live: true),
        Theme(id: .khoivuong, names: ("Minecraft", "Minecraft"), notes: ("Creeper, Enderman, cổng Nether, TNT, kim cương trong đá", "Creeper, Enderman, a Nether portal, TNT and diamonds in stone"), scene: true, ink: h(0xFFFFFF), accent: h(0x9BE86A), separator: .white.opacity(0.32),
              tile: t(0x17191B, 0.64, 0xFFFFFF, 0xD3D6D6, 0xFFFFFF, 0.14), radius: 5, tileRadius: 3, panel: h(0x2C2F31, 0.97), live: true),
        Theme(id: .hanoi, names: ("Hà Nội", "Hanoi"), notes: ("Hồ Gươm, Tháp Rùa, cầu Thê Húc", "Hoan Kiem Lake, Turtle Tower, The Huc Bridge"), scene: true, ink: h(0xF7FBEF), accent: h(0xFFD27A), separator: .white.opacity(0.32),
              tile: t(0x143A2E, 0.46, 0xF7FBEF, 0xD6E6D8, 0xFFFFFF, 0.1), radius: 18, tileRadius: 11, panel: h(0x1E4A3A, 0.96), live: true),
    ]
    static let all: [ThemeID: Theme] = Dictionary(uniqueKeysWithValues: list.map { ($0.id, $0) })
    static let featured: [ThemeID] = [.hanoi, .sapa, .caphe, .tet, .tau, .kinh]
}

struct DockShape: InsettableShape {
    var radius: Double; var inset = 0.0
    func inset(by a: CGFloat) -> DockShape { var s = self; s.inset += a; return s }
    func path(in r0: CGRect) -> Path { Path(roundedRect: r0.insetBy(dx: inset, dy: inset), cornerRadius: max(0, radius - inset), style: .continuous) }
}
