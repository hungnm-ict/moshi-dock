import SwiftUI

enum Trips {
    static let least = 2.0 * 3600, pause = 10.0 * 3600
    static let keeps: [(keep: String, names: (String, String), themes: [ThemeID])] = [
        ("nonla", ("Nón lá", "Leaf hat"), [.hanoi, .hanoidem, .phoco]), ("anhdao", ("Cành anh đào", "Cherry blossom"), [.tokyo]),
        ("datrang", ("Đá mặt trăng", "Moon stone"), [.khonggian]), ("xebuyt", ("Xe buýt đỏ", "Red bus"), [.london]),
        ("saurieng", ("Sầu riêng", "Durian"), [.singapore]), ("banhbao", ("Bánh bao", "Steamed bun"), [.thuonghai]),
        ("vaithieu", ("Vải thiều", "Lychees"), [.bacgiang]), ("bonglua", ("Bông lúa", "Rice ear"), [.thaibinh, .donglua]),
        ("thocam", ("Thổ cẩm", "Brocade"), [.sapa]), ("dautay", ("Dâu tây", "Strawberry"), [.dalat]),
        ("quatgiay", ("Quạt giấy", "Paper fan"), [.hue, .trieunguyen]), ("cafe", ("Cà phê sữa đá", "Iced coffee"), [.saigon, .saigonmua, .caphe]),
        ("voso", ("Vỏ sò", "Seashell"), [.caurong, .ben]), ("baolixi", ("Bao lì xì", "Lucky envelope"), [.tet]),
        ("quachau", ("Quả châu", "Bauble"), [.giangsinh]), ("hoathach", ("Hoá thạch", "Fossil"), [.khunglong]),
        ("vimach", ("Vi mạch", "Microchip"), [.cyberpunk]), ("ngoc", ("Ngọc", "Gem"), [.hamquy, .luuday, .anhhung, .longdat, .khoivuong]),
        ("trongdong", ("Trống đồng nhỏ", "Bronze drum"), [.laclong, .trongdong, .giong, .aulac, .haibatrung, .bachdang, .thanglong, .champa, .quangtrung, .dienbien]),
        ("butlong", ("Bút lông", "Brush"), [.riso, .dongho, .catgiay, .muc, .sonmai, .gachbong]), ("cobonla", ("Cỏ bốn lá", "Four leaf clover"), [.thaonguyen, .suongmai, .troixanh, .deodem])
    ]
    static func title(_ keep: String) -> String { keeps.first { $0.keep == keep }.map { tr($0.names.0, $0.names.1) } ?? "" }

    static func plan(_ home: PetHome, _ roll: Int) -> (theme: ThemeID, keep: String) {
        let fresh = keeps.filter { !home.keeps.contains($0.keep) }, pool = fresh.isEmpty ? keeps : fresh
        let pick = pool[roll % pool.count]; return (pick.themes[roll / 7 % pick.themes.count], pick.keep)
    }
}

extension Pets {
    func leave(_ now: Date = Date()) { if home.slept == nil { home.slept = now } }

    func comeBack(_ now: Date = Date()) {
        var h = home; guard let from = h.slept else { return }
        h.slept = nil
        let away = now.timeIntervalSince(from), isReady = h.trip.map { now.timeIntervalSince($0) > Trips.pause } ?? true
        let crew = list.filter { $0.kind.isDrawn && $0.growth >= 0.35 }
        guard away >= Trips.least, isReady, !crew.isEmpty, h.pace != .quiet else { home = h; return }
        let roll = Int(now.timeIntervalSince1970 / 60), d = crew[roll % crew.count], plan = Trips.plan(h, roll)
        let card = Card(name: d.name, kind: d.kind, theme: plan.theme.rawValue, keep: plan.keep, date: now)
        h.cards.insert(card, at: 0); if h.cards.count > 60 { h.cards.removeLast() }
        if !h.keeps.contains(plan.keep) { h.keeps.append(plan.keep) }
        if plan.keep == "nonla", !h.owned.contains("nonla") { h.owned.append("nonla") }
        h.trip = now; h.coins += 5; h.news = card.id; home = h
        if let a = actor(d.id) { tell(a, "gift", 20, "keep-\(plan.keep)") }
    }
}

struct Postcard: Seen {
    var card: Card; var width = 304.0
    var seen: some View {
        let k = width / 304, place = ThemeID(rawValue: card.theme) ?? .hanoi, theme = Theme.all[place]!
        VStack(spacing: 0) {
            ZStack(alignment: .bottomLeading) {
                LinearGradient(colors: [Color(hex: 0x8FB4C8), Color(hex: 0xDCE9EC)], startPoint: .top, endPoint: .bottom)
                DockStrip(id: place, W: 430, H: 72, k: 1).fixedSize().offset(x: -24).scaleEffect(k, anchor: .bottomLeading).frame(width: 288 * k, height: 144 * k, alignment: .bottomLeading)
                PetPortrait(kind: card.kind, show: "joy", size: 92 * k).offset(x: 6 * k, y: -4 * k)
                ThingIcon(name: "keep-\(card.keep)", size: 34 * k).padding(4 * k).background(Color(hex: 0xFFFDF6), in: RoundedRectangle(cornerRadius: 4 * k))
                    .rotationEffect(.degrees(6)).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing).padding(9 * k)
            }.frame(width: 288 * k, height: 144 * k).clipShape(RoundedRectangle(cornerRadius: 5 * k, style: .continuous)).padding(.top, 8 * k)
            HStack(alignment: .firstTextBaseline, spacing: 6 * k) {
                Text(tr("\(card.name) ở \(theme.name)", "\(card.name) in \(theme.name)")).font(.system(size: 13 * k, weight: .semibold)).foregroundStyle(Color(hex: 0x2C2A33)).lineLimit(1).minimumScaleFactor(0.7)
                Spacer(minLength: 0)
                Text(Trips.title(card.keep)).font(.system(size: 11.5 * k)).foregroundStyle(Color(hex: 0x6C6675)).lineLimit(1)
            }.padding(.horizontal, 10 * k).frame(height: 36 * k)
        }.frame(width: width).background(Color(hex: 0xFFFDF6), in: RoundedRectangle(cornerRadius: 11 * k, style: .continuous))
    }
}
