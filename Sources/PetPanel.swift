import SwiftUI

enum PetTab: String, CaseIterable, Identifiable {
    case home, closet, book
    var id: String { rawValue }
    var title: String { switch self { case .home: tr("Nhà", "Home"); case .closet: tr("Tủ đồ", "Closet"); case .book: tr("Sổ thú", "Pet book") } }
}
enum ClosetPart: String, CaseIterable, Identifiable {
    case wear, decor, style
    var id: String { rawValue }
    var title: String { switch self { case .wear: tr("Đồ mặc", "Outfits"); case .decor: tr("Đồ bày", "Decor"); case .style: tr("Nét vẽ", "Art style") } }
}

struct PetPanel: Seen {
    @Bindable var st = Store.shared
    @State var tab = PetTab(rawValue: ProcessInfo.processInfo.environment["DOCK_PET_TAB"] ?? "") ?? .home
    @State var part = ClosetPart.wear
    @State var tray = ProcessInfo.processInfo.environment["DOCK_GAMES"] != nil ? "play" : ""
    @State private var picked: PetKind?

    var seen: some View {
        let p = Pets.shared
        VStack(alignment: .leading, spacing: 14) {
            if let d = p.current {
                switch tab {
                case .home: house(p, d)
                case .closet: closet(p, d)
                case .book: book(p)
                }
                Segments(items: PetTab.allCases, title: \.title, pick: $tab)
            } else { book(p) }
        }.frame(width: 304)
    }

    @ViewBuilder private func house(_ p: Pets, _ d: PetData) -> some View {
        let h = p.home
        if let id = h.news, let card = h.cards.first(where: { $0.id == id }) {
            Postcard(card: card)
            wide(tr("Cất bưu thiếp vào sổ", "Keep the postcard"), "book") { p.home.news = nil }
        } else { PetRoom(pet: d) }
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            TextField(tr("Tên", "Name"), text: Binding(get: { d.name }, set: { p.rename(d.id, $0) })).textFieldStyle(.plain).font(.system(size: 17, weight: .bold)).fixedSize().accessibilityLabel(tr("Tên thú", "Pet name"))
            Text(about(d)).font(.system(size: 13)).foregroundStyle(Theme.dim).lineLimit(1).minimumScaleFactor(0.8)
            Spacer(minLength: 4); Coins(count: h.coins)
        }
        HStack(spacing: 0) { Gauge3(title: tr("No bụng", "Full"), value: d.food, color: 0xF09A3E); Spacer(minLength: 0); Gauge3(title: tr("Vui vẻ", "Happy"), value: d.joy, color: 0xE9607F); Spacer(minLength: 0); Gauge3(title: tr("Khoẻ", "Energy"), value: d.rest, color: 0x4B9FE0) }
        if p.hidden { wide(tr("Hiện thú trên dock", "Show pets on the dock"), "eye") { p.hidden = false } } else {
            HStack(spacing: 7) {
                act(tr("Cho ăn", "Feed"), "fork.knife", on: tray == "food") { tray = tray == "food" ? "" : "food" }
                act(tr("Chơi", "Play"), PlayKind.ball.symbol, on: tray == "play") { tray = tray == "play" ? "" : "play" }
                act(tr("Vuốt ve", "Stroke"), "heart") { p.stroke(d.id) }
                act(p.mood[d.id] == tr("Đang ngủ", "Sleeping") ? tr("Gọi dậy", "Wake up") : tr("Cho ngủ", "Sleep"), "moon") { p.nap(d.id) }
            }
            if tray == "food" { foods(p, d) }
            if tray == "play" { games(p, d) }
        }
        if tray.isEmpty { VStack(spacing: 9) { ForEach(h.jobs) { job($0) } } }
        HStack(spacing: 6) {
            ForEach(p.list) { q in Button { p.selected = q.id } label: { PetPortrait(q, size: 32).frame(width: 38, height: 34) }.buttonStyle(Ghost(pad: 2)).background(q.id == d.id ? Color.primary.opacity(0.12) : .clear, in: RoundedRectangle(cornerRadius: 9)).help(q.name).accessibilityLabel(q.name) }
            if let egg = h.egg { Button { tab = .book } label: { EggPortrait(egg: egg, size: 28).frame(width: 34, height: 34) }.buttonStyle(Ghost(pad: 2)).help(tr("Còn \(egg.wait) nữa nở", "Hatches in \(egg.wait)")).accessibilityLabel(tr("Trứng đang ấp", "Egg")) }
            Spacer(minLength: 0)
            Menu {
                if !p.hidden { Button(tr("Ẩn cả nhóm trên dock", "Hide all on the dock"), systemImage: "eye.slash") { p.hidden = true } }
                Button(tr("Cho \(d.name) nghỉ ở nhà", "Let \(d.name) rest at home"), systemImage: "house") { p.sendHome(d.id) }
                Picker(tr("Cỡ thú", "Pet size"), selection: $st.config.petSize) { ForEach([0.7, 0.85, 1, 1.25, 1.5], id: \.self) { Text("\(Int($0 * 100))%").tag($0) } }
                Picker(tr("Mức quậy", "Liveliness"), selection: $st.config.home.pace) { ForEach(PetPace.allCases) { Text($0.title).tag($0) } }
            } label: { Image(systemName: "ellipsis").font(.system(size: 14, weight: .medium)).frame(width: 30, height: 30).contentShape(Rectangle()) }
                .menuStyle(.button).buttonStyle(Ghost(pad: 2)).menuIndicator(.hidden).fixedSize().accessibilityLabel(tr("Thêm", "More"))
        }
    }
    private func about(_ d: PetData) -> String {
        if let form = d.form { return tr("\(form.title), ngày thứ \(d.days)", "\(form.title), day \(d.days)") }
        return tr("\(d.stage.lowercased()), ngày thứ \(d.days)", "\(d.stage.lowercased()), day \(d.days)")
    }
    private func foods(_ p: Pets, _ d: PetData) -> some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 7), count: 4), spacing: 7) {
            if let food = Closet.favourite(d.kind) { dish(food, d.kind.food, isNew: false) { p.feed(d.id) } }
            ForEach(Closet.foods.filter { $0.id != Closet.favourite(d.kind) }) { f in dish(f.id, f.title, isNew: !d.tally.dishes.contains(f.id)) { p.feed(d.id, f.id) } }
        }
    }
    private func dish(_ id: String, _ title: String, isNew: Bool, _ run: @escaping () -> Void) -> some View {
        Button(action: run) { VStack(spacing: 3) { ThingIcon(name: "food-\(id)", size: 34); Text(title).font(.system(size: 11)).lineLimit(1).minimumScaleFactor(0.8) }.frame(maxWidth: .infinity) }
            .buttonStyle(Ghost(pad: 6)).background(.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay(alignment: .topTrailing) { if isNew { Circle().fill(Color(hex: 0xE9607F)).frame(width: 6, height: 6).padding(7).accessibilityLabel(tr("chưa thử", "not tried yet")) } }
    }
    private func games(_ p: Pets, _ d: PetData) -> some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 7), count: 2), spacing: 7) { ForEach(PlayKind.menu) { q in
            Button { p.play(d.id, q); Popup.shared.close() } label: { HStack(spacing: 8) { Image(systemName: q.symbol).font(.system(size: 15)).frame(width: 20); VStack(alignment: .leading, spacing: 1) { Text(q.title).font(.system(size: 13, weight: .medium)); Text(q.note).font(.system(size: 11)).foregroundStyle(Theme.dim).lineLimit(2).fixedSize(horizontal: false, vertical: true) }; Spacer(minLength: 0) }.frame(maxWidth: .infinity, minHeight: 40, alignment: .leading) }
                .buttonStyle(Ghost(pad: 8)).background(.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 10, style: .continuous)) } }
    }
    private func job(_ j: Job) -> some View {
        HStack(spacing: 9) {
            Image(systemName: j.isDone ? "checkmark.circle.fill" : "circle").font(.system(size: 16)).foregroundStyle(j.isDone ? Color(hex: 0x3FAE6A) : Theme.dim)
            Text(j.title).font(.system(size: 13.5)); Spacer(minLength: 0)
            Text(j.isDone || j.goal == 1 ? "+10" : "\(j.done)/\(j.goal)").font(.system(size: 12.5)).monospacedDigit().foregroundStyle(Theme.dim)
        }.accessibilityElement(children: .combine)
    }

    @ViewBuilder private func closet(_ p: Pets, _ d: PetData) -> some View {
        PetRoom(pet: d)
        HStack(alignment: .firstTextBaseline) { Text(d.name).font(.system(size: 17, weight: .bold)); Spacer(); Coins(count: p.home.coins) }
        Segments(items: ClosetPart.allCases, title: \.title, pick: $part, isSmall: true)
        switch part {
        case .wear where !d.kind.isDrawn: waiting(d)
        case .wear: shelf(Closet.wears, p, d, isOn: { d.wear.contains($0.id) }, on: tr("Đang đeo", "Wearing"), run: { p.dress(d.id, $0) }) { item in PetPortrait(kind: d.kind, wear: [item.id], size: 54).frame(width: 66) }
        case .decor: shelf(Closet.decor, p, d, isOn: { p.home.decor.contains($0.id) }, on: tr("Đang bày", "On show"), run: { p.place($0) }) { item in ThingIcon(name: "decor-\(item.id)", size: 50).frame(width: 66, height: 54) }
        case .style: StylePicker(kind: d.kind)
        }
    }
    private func waiting(_ d: PetData) -> some View { Text(tr("\(d.name) đang chờ nét vẽ mới. Có hình mới là thay đồ được.", "\(d.name) is waiting for its new look, then it can dress up.")).font(.system(size: 12.5)).foregroundStyle(Theme.dim).fixedSize(horizontal: false, vertical: true) }
    private func shelf<V: View>(_ items: [Closet.Item], _ p: Pets, _ d: PetData, isOn: @escaping (Closet.Item) -> Bool, on: String, run: @escaping (Closet.Item) -> Void, @ViewBuilder picture: @escaping (Closet.Item) -> V) -> some View {
        LazyVGrid(columns: Array(repeating: GridItem(.fixed(70), spacing: 8), count: 4), spacing: 8) { ForEach(items) { item in
            let isActive = isOn(item), owned = p.owns(item.id), isPoor = !owned && p.home.coins < item.price
            Button { run(item) } label: { VStack(spacing: 2) {
                picture(item).opacity(isPoor ? 0.45 : 1)
                if isActive { Text(on).font(.system(size: 11, weight: .medium)).foregroundStyle(Color(hex: 0x3B8FD6)) }
                else if owned { Text(item.title).font(.system(size: 11)).foregroundStyle(Theme.dim).lineLimit(1).minimumScaleFactor(0.8) }
                else { HStack(spacing: 3) { Coin(size: 9); Text("\(item.price)").font(.system(size: 11, weight: .medium)).monospacedDigit() }.foregroundStyle(isPoor ? Theme.dim : .primary) }
            }.frame(width: 70, height: 76) }
                .buttonStyle(Ghost(pad: 0)).background(.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 11, style: .continuous))
                .overlay { if isActive { RoundedRectangle(cornerRadius: 11, style: .continuous).strokeBorder(Color(hex: 0x3B8FD6), lineWidth: 1.8) } }
                .help(isPoor ? tr("\(item.title): còn thiếu \(item.price - p.home.coins) xu", "\(item.title): \(item.price - p.home.coins) coins short") : item.title)
                .accessibilityLabel(owned ? item.title : tr("\(item.title), \(item.price) xu", "\(item.title), \(item.price) coins")).accessibilityAddTraits(isActive ? .isSelected : [])
        } }
    }

    @ViewBuilder private func book(_ p: Pets) -> some View {
        let h = p.home, met = PetKind.allCases.filter { $0.isMet(h) }.count
        VStack(alignment: .leading, spacing: 3) {
            Text(tr("Sổ thú", "Pet book")).font(.system(size: 17, weight: .bold))
            Text(h.egg.map { tr("\(met) trên 12 loài. Trứng còn \($0.wait) dùng máy nữa là nở.", "\(met) of 12. The egg hatches after \($0.wait) more of use.") } ?? tr("\(met) trên 12 loài.", "\(met) of 12.")).font(.system(size: 13)).foregroundStyle(Theme.dim).fixedSize(horizontal: false, vertical: true)
        }
        if h.egg == nil, !p.unmet.isEmpty {
            HStack(spacing: 10) {
                Text(tr("Chọn một quả trứng để ấp", "Choose an egg to hatch")).font(.system(size: 13, weight: .medium)).fixedSize(horizontal: false, vertical: true); Spacer(minLength: 0)
                ForEach(p.unmet) { k in Button { p.brood(k) } label: { ThingIcon(name: "egg-\(k.rawValue)", size: 42, ratio: 0.96) }.buttonStyle(Ghost(pad: 4)).accessibilityLabel(tr("Ấp trứng", "Hatch this egg")) }
            }.padding(10).background(.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        LazyVGrid(columns: Array(repeating: GridItem(.fixed(70), spacing: 8), count: 4), spacing: 8) {
            ForEach(PetKind.book) { k in page(p, h, k) }
            entry(tr("Sắp có", "Coming")) { shade { ThingIcon(name: "egg-octo", size: 46, ratio: 0.96).frame(width: 70, height: 54) } }
        }
        if let k = picked, let d = (p.list + h.resting).first(where: { $0.kind == k }) {
            let isOut = p.list.contains { $0.id == d.id }
            HStack {
                VStack(alignment: .leading, spacing: 1) { Text(d.name).font(.system(size: 13.5, weight: .semibold)); Text("\(k.title), \(about(d))").font(.system(size: 12)).foregroundStyle(Theme.dim).lineLimit(1).minimumScaleFactor(0.8) }; Spacer(minLength: 4)
                if isOut { small(tr("Cho nghỉ", "Rest"), false) { p.sendHome(d.id) } } else { small(tr("Lên dock", "To the dock"), p.list.count >= 3) { p.callUp(d.id) }.help(p.list.count >= 3 ? tr("Dock có tối đa ba con, cho một con nghỉ trước đã.", "The dock holds three, let one rest first.") : "") }
            }
            if !k.isDrawn { waiting(d).padding(.top, -8) }
            if !isOut, p.list.count >= 3 { Text(tr("Dock có tối đa ba con, cho một con nghỉ trước đã.", "The dock holds three, let one rest first.")).font(.system(size: 12)).foregroundStyle(Theme.dim).padding(.top, -8) }
        }
        if !h.keeps.isEmpty {
            Text(tr("Mang về từ các chuyến đi", "Brought back from trips")).font(.system(size: 13, weight: .semibold))
            ScrollView(.horizontal, showsIndicators: false) { HStack(spacing: 8) { ForEach(h.keeps.reversed(), id: \.self) { ThingIcon(name: "keep-\($0)", size: 30).padding(5).background(.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 9)).help(Trips.title($0)).accessibilityLabel(Trips.title($0)) } } }.frame(width: 304)
            ScrollView(.horizontal, showsIndicators: false) { LazyHStack(spacing: 8) { ForEach(h.cards) { c in Button { p.home.news = c.id; tab = .home } label: { Postcard(card: c, width: 150) }.buttonStyle(.plain).accessibilityLabel(tr("Bưu thiếp của \(c.name)", "Postcard from \(c.name)")) } } }.frame(width: 304, height: 97)
        }
    }
    @ViewBuilder private func page(_ p: Pets, _ h: PetHome, _ k: PetKind) -> some View {
        let d = (p.list + h.resting).first { $0.kind == k }
        if k.isMet(h) {
            Button { picked = picked == k ? nil : k; if let d { p.selected = d.id } } label: { entry(d?.name ?? k.title, isDim: !p.list.contains { $0.kind == k }) { PetPortrait(kind: k, wear: d.map { p.wear($0) } ?? [], size: 54).frame(width: 70) } }
                .buttonStyle(.plain).overlay { if picked == k { RoundedRectangle(cornerRadius: 11, style: .continuous).strokeBorder(Color(hex: 0x3B8FD6), lineWidth: 1.8) } }
        } else if let egg = h.egg, egg.kind == k { entry(egg.wait) { EggPortrait(egg: egg, size: 46).frame(width: 70, height: 54) } }
        else { entry(k.isDrawn ? "?" : tr("Sắp có", "Coming")) { shade { PetPortrait(kind: k, size: 54).frame(width: 70) } } }
    }
    private func shade<V: View>(@ViewBuilder _ v: () -> V) -> some View { Rectangle().fill(.primary.opacity(0.17)).frame(width: 70, height: 54).mask { v() } }
    private func entry<V: View>(_ title: String, isDim: Bool = false, @ViewBuilder _ v: () -> V) -> some View {
        VStack(spacing: 3) { v(); Text(title).font(.system(size: 11.5)).foregroundStyle(Theme.dim).lineLimit(1).minimumScaleFactor(0.8) }.frame(width: 70, height: 80).opacity(isDim ? 0.6 : 1)
            .background(.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 11, style: .continuous)).contentShape(Rectangle())
    }

    private func small(_ t: String, _ isOff: Bool, _ run: @escaping () -> Void) -> some View { Button(action: run) { Text(t).font(.system(size: 12.5, weight: .medium)) }.buttonStyle(Ghost(pad: 8)).background(.primary.opacity(0.08), in: RoundedRectangle(cornerRadius: 9, style: .continuous)).disabled(isOff).opacity(isOff ? 0.45 : 1) }
    private func wide(_ t: String, _ s: String, _ run: @escaping () -> Void) -> some View { Button(action: run) { Label(t, systemImage: s).font(.system(size: 13, weight: .medium)).frame(maxWidth: .infinity) }.buttonStyle(Ghost(pad: 10)).background(.primary.opacity(0.07), in: RoundedRectangle(cornerRadius: 10, style: .continuous)) }
    private func act(_ t: String, _ s: String, on: Bool = false, _ f: @escaping () -> Void) -> some View {
        Button(action: f) { VStack(spacing: 5) { Image(systemName: s).font(.system(size: 15)).frame(height: 18); Text(t).font(.system(size: 11.5)).lineLimit(1).minimumScaleFactor(0.9) }.frame(maxWidth: .infinity) }.buttonStyle(Ghost(pad: 8)).background(.primary.opacity(on ? 0.18 : 0.07), in: RoundedRectangle(cornerRadius: 11, style: .continuous))
    }
}

struct PetRoom: Seen {
    var pet: PetData
    var seen: some View {
        let p = Pets.shared, h = p.home, hour = Daylight.hour, mood = p.mood[pet.id] ?? ""
        let isAsleep = mood == tr("Đang ngủ", "Sleeping"), show = isAsleep ? "sleep" : mood == tr("Thích lắm", "Loves it") ? "joy" : mood == tr("Đang ăn", "Eating") ? "fish" : p.actor(pet.id).flatMap { $0.act == .show && !["fishing", "sit"].contains($0.show) ? $0.show : nil } ?? "front"
        ZStack(alignment: .topLeading) {
            ThingIcon(name: hour >= 6 && hour < 17 ? "room-ngay" : hour >= 17 && hour < 19 ? "room-chieu" : "room-dem", size: 190, ratio: 304.0 / 190)
            ForEach(Array(h.keeps.suffix(3).enumerated()), id: \.element) { i, k in ThingIcon(name: "keep-\(k)", size: 25).offset(x: 196 + Double(i) * 28, y: 28) }
            if h.decor.contains("densao") { ThingIcon(name: "decor-densao", size: 50).offset(x: 126, y: 0) }
            ForEach(Array(h.decor.filter { $0 != "densao" }.enumerated()), id: \.element) { i, k in ThingIcon(name: "decor-\(k)", size: 46).offset(x: [6, 212, 54][i % 3], y: [112, 112, 130][i % 3]) }
            PetPortrait(kind: pet.kind, show: show, wear: p.wear(pet), young: 1 - pet.growth, live: true, size: 150).frame(width: 304).offset(y: 26)
            if pet.food < 28, !isAsleep, let food = Closet.favourite(pet.kind) { Wish(name: "food-\(food)").offset(x: 205, y: 62) }
        }
        .frame(width: 304, height: 190, alignment: .topLeading).clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous)).contentShape(Rectangle())
        .onTapGesture { p.stroke(pet.id) }.accessibilityLabel(tr("\(pet.name) ở nhà", "\(pet.name) at home"))
    }
}

struct Wish: Seen {
    var name: String
    var seen: some View {
        ThingIcon(name: name, size: 26).padding(.horizontal, 10).padding(.vertical, 5).background(.white, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .background(alignment: .bottomLeading) { Circle().fill(.white).frame(width: 10, height: 10).offset(x: -3, y: 7) }
    }
}
struct Coin: Seen {
    var size = 13.0
    var seen: some View { Circle().fill(RadialGradient(colors: [Color(hex: 0xFFE08A), Color(hex: 0xF0A926)], center: .init(x: 0.35, y: 0.3), startRadius: 0, endRadius: size * 0.75)).overlay { Circle().strokeBorder(Color(hex: 0xC7821A), lineWidth: size * 0.08) }.frame(width: size, height: size) }
}
struct Coins: Seen {
    var count: Int
    var seen: some View { HStack(spacing: 5) { Coin(); Text("\(count)").font(.system(size: 14, weight: .semibold)).monospacedDigit().contentTransition(.numericText()) }.animation(.snappy, value: count).fixedSize().accessibilityElement(children: .ignore).accessibilityLabel(tr("\(count) xu", "\(count) coins")) }
}
struct Gauge3: Seen {
    var title: String; var value: Double; var color: UInt32
    var seen: some View {
        HStack(spacing: 7) {
            ZStack { Circle().stroke(.primary.opacity(0.12), lineWidth: 4); Circle().trim(from: 0, to: value / 100).stroke(Color(hex: color), style: StrokeStyle(lineWidth: 4, lineCap: .round)).rotationEffect(.degrees(-90)) }.frame(width: 20, height: 20).animation(.snappy, value: value)
            Text(title).font(.system(size: 13)).foregroundStyle(Theme.dim)
        }.accessibilityElement(children: .ignore).accessibilityLabel(title).accessibilityValue(tr("\(Int(value)) phần trăm", "\(Int(value)) percent"))
    }
}
struct Segments<T: Identifiable & Equatable>: Seen {
    var items: [T]; var title: (T) -> String; @Binding var pick: T; var isSmall = false
    var seen: some View {
        HStack(spacing: 0) { ForEach(items) { i in
            Button { pick = i } label: { Text(title(i)).font(.system(size: isSmall ? 12 : 13, weight: pick == i ? .semibold : .regular)).foregroundStyle(pick == i ? .primary : Theme.dim).frame(maxWidth: .infinity).frame(height: isSmall ? 22 : 27).contentShape(Rectangle()) }
                .buttonStyle(.plain).background { if pick == i { RoundedRectangle(cornerRadius: isSmall ? 6 : 8, style: .continuous).fill(.background.opacity(0.9)).overlay { RoundedRectangle(cornerRadius: isSmall ? 6 : 8, style: .continuous).fill(.primary.opacity(0.04)) } } }.accessibilityAddTraits(pick == i ? .isSelected : [])
        } }.padding(3).background(.primary.opacity(0.07), in: RoundedRectangle(cornerRadius: isSmall ? 9 : 11, style: .continuous))
    }
}
struct StylePicker: Seen {
    var kind = PetKind.tabby
    var columns = 3, size = 76.0
    var seen: some View {
        let p = Pets.shared, shown = kind.isDrawn ? kind : .tabby
        LazyVGrid(columns: Array(repeating: GridItem(.fixed(size + 20), spacing: 8), count: columns), spacing: 8) { ForEach(PetStyle.allCases) { s in
            let isOn = p.home.style == s
            Button { p.home.style = s } label: { VStack(spacing: 3) { PetPortrait(kind: shown, size: size, style: s).frame(width: size + 14); Text(s.title).font(.system(size: 11.5, weight: isOn ? .medium : .regular)).foregroundStyle(isOn ? Color(hex: 0x3B8FD6) : Theme.dim) }.frame(width: size + 20, height: size + 26) }
                .buttonStyle(Ghost(pad: 0)).background(.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 11, style: .continuous)).overlay { if isOn { RoundedRectangle(cornerRadius: 11, style: .continuous).strokeBorder(Color(hex: 0x3B8FD6), lineWidth: 1.8) } }.accessibilityAddTraits(isOn ? .isSelected : [])
        } }
    }
}
