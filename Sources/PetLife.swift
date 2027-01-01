import SwiftUI

enum WearSlot { case face, ear, head }
enum PetPace: String, Codable, CaseIterable, Identifiable {
    case quiet, medium, lively
    var id: String { rawValue }
    var title: String { switch self { case .quiet: tr("Yên", "Quiet"); case .medium: tr("Vừa", "Medium"); case .lively: tr("Náo nhiệt", "Lively") } }
    init(from decoder: Decoder) throws { self = PetPace(rawValue: try decoder.singleValueContainer().decode(String.self)) ?? .medium }
}

enum Closet {
    struct Item: Identifiable { var id: String; var names: (String, String); var price: Int; var title: String { tr(names.0, names.1) } }
    static let wears = [
        Item(id: "flower", names: ("Hoa cài", "Flower"), price: 30), Item(id: "glasses", names: ("Kính", "Glasses"), price: 40),
        Item(id: "bow", names: ("Nơ", "Bow"), price: 50), Item(id: "nightcap", names: ("Mũ ngủ", "Nightcap"), price: 60),
        Item(id: "beanie", names: ("Mũ len", "Beanie"), price: 70), Item(id: "headphones", names: ("Tai nghe", "Headphones"), price: 70),
        Item(id: "chef", names: ("Mũ bếp", "Chef hat"), price: 80), Item(id: "nonla", names: ("Nón lá", "Leaf hat"), price: 90),
        Item(id: "shades", names: ("Kính râm", "Shades"), price: 90), Item(id: "noel", names: ("Mũ Noel", "Santa hat"), price: 90),
        Item(id: "crown", names: ("Vương miện", "Crown"), price: 150), Item(id: "helmet", names: ("Mũ vũ trụ", "Space helmet"), price: 200)
    ]
    static let decor = [
        Item(id: "cay", names: ("Chậu cây", "Plant"), price: 40), Item(id: "lonhoa", names: ("Lọ hoa", "Flowers"), price: 40),
        Item(id: "densao", names: ("Đèn sao", "Star lights"), price: 60), Item(id: "gau", names: ("Gấu bông", "Teddy"), price: 80),
        Item(id: "beca", names: ("Bể cá", "Fish bowl"), price: 90), Item(id: "nhacu", names: ("Máy hát", "Record player"), price: 100)
    ]
    static let foods = [
        Item(id: "pho", names: ("phở", "pho"), price: 0), Item(id: "banhmi", names: ("bánh mì", "banh mi"), price: 0),
        Item(id: "duahau", names: ("dưa hấu", "watermelon"), price: 0), Item(id: "banhchung", names: ("bánh chưng", "banh chung"), price: 0),
        Item(id: "kem", names: ("kem", "ice cream"), price: 0), Item(id: "trasua", names: ("trà sữa", "milk tea"), price: 0), Item(id: "comnam", names: ("cơm nắm", "rice ball"), price: 0)
    ]
    static func slot(_ id: String) -> WearSlot { switch id { case "glasses", "shades": .face; case "flower", "bow": .ear; default: .head } }
    static func favourite(_ k: PetKind) -> String? { switch k { case .tabby, .calico: "fish"; case .corgi: "bone"; case .octo: "shrimp"; case .cloud: "candy"; case .buffalo: "grass"; case .capy: "duahau"; default: nil } }
}

enum PetForm: String, Codable {
    case scholar, chef, dreamer, astronaut
    var title: String { switch self { case .scholar: tr("học giả", "scholar"); case .chef: tr("bếp trưởng", "head chef"); case .dreamer: tr("mơ màng", "dreamer"); case .astronaut: tr("phi hành gia", "astronaut") } }
    var gift: String { switch self { case .scholar: "glasses"; case .chef: "chef"; case .dreamer: "nightcap"; case .astronaut: "helmet" } }
}

struct Tally: Codable, Equatable {
    var work = 0.0, sleep = 0.0, space = 0.0
    var dishes: [String] = []
    var best: PetForm? {
        if space >= 30 { return .astronaut }
        let all: [(PetForm, Double)] = [(.scholar, work / 120), (.chef, Double(dishes.count) / 5), (.dreamer, sleep / 1200)]
        return all.max { $0.1 < $1.1 }.flatMap { $0.1 >= 1 ? $0.0 : nil }
    }
}

struct Egg: Codable, Equatable {
    static let whole = 5.0 * 3600
    var kind: PetKind
    var left = Egg.whole
    var isCracked: Bool { left < 1500 }
    var wait: String {
        let minutes = max(1, Int((left / 60).rounded(.up)))
        return minutes < 60 ? tr("\(minutes) phút", "\(minutes) min") : tr("\((minutes + 30) / 60) giờ", "\((minutes + 30) / 60) h")
    }
}

struct Card: Codable, Equatable, Identifiable {
    var id = UUID().uuidString
    var name: String, kind: PetKind, theme: String, keep: String, date = Date()
}

struct Job: Codable, Equatable, Identifiable {
    enum Kind: String, CaseIterable { case focus, feed, dish, play, stroke, nap, wear, wand, bubbles, hide }
    var id: String
    var done = 0
    var kind: Kind? { Kind(rawValue: id) }
    var goal: Int { switch kind { case .focus: 25; case .stroke: 3; case .play: 2; default: 1 } }
    var isDone: Bool { done >= goal }
    var title: String {
        switch kind {
        case .focus: tr("Tập trung 25 phút", "Focus for 25 minutes")
        case .feed: tr("Cho ăn món ruột", "Feed a favourite")
        case .dish: tr("Cho ăn một món khác", "Try another dish")
        case .play: tr("Chơi hai ván", "Play two games")
        case .stroke: tr("Vuốt ve ba lần", "Stroke three times")
        case .nap: tr("Cho ngủ một giấc", "Put a pet to sleep")
        case .wear: tr("Thay đồ cho thú", "Change an outfit")
        case .wand: tr("Chơi một ván cần câu", "Play with the wand")
        case .bubbles: tr("Chơi một ván bong bóng", "Play with bubbles")
        case .hide: tr("Chơi một ván trốn tìm", "Play hide and seek")
        case nil: ""
        }
    }
}

struct PetHome: Codable, Equatable {
    static let ceiling = 60
    var coins = 40, earned = 0, day = ""
    var jobs: [Job] = []
    var owned: [String] = [], decor: [String] = [], keeps: [String] = []
    var cards: [Card] = []
    var met: [String] = []
    var resting: [PetData] = []
    var egg: Egg?
    var style = PetStyle.sticker, pace = PetPace.medium
    var slept: Date?, trip: Date?
    var news: String?

    init() {}
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        func get<T: Decodable>(_ key: CodingKeys, _ fallback: T) -> T { ((try? c.decodeIfPresent(T.self, forKey: key)) ?? nil) ?? fallback }
        coins = get(.coins, 40); earned = get(.earned, 0); day = get(.day, "")
        jobs = get(.jobs, []); owned = get(.owned, []); decor = get(.decor, []); keeps = get(.keeps, []); cards = get(.cards, [])
        met = get(.met, []); resting = get(.resting, []); egg = get(.egg, nil)
        style = get(.style, .sticker); pace = get(.pace, .medium)
        slept = get(.slept, nil); trip = get(.trip, nil); news = get(.news, nil)
    }

    static func today(_ date: Date = Date()) -> String { let c = Calendar.current.dateComponents([.year, .month, .day], from: date); return "\(c.year ?? 0)-\(c.month ?? 0)-\(c.day ?? 0)" }
    mutating func turnDay(_ date: Date = Date()) {
        let now = Self.today(date); guard day != now else { return }
        day = now; earned = 0
        let n = Int(date.timeIntervalSince1970 / 86400), rest: [Job.Kind] = [.feed, .dish, .play, .stroke, .nap, .wear, .wand, .bubbles, .hide]
        jobs = [Job(id: rest[n % rest.count].rawValue), Job(id: Job.Kind.focus.rawValue), Job(id: rest[(n + 1 + n / rest.count % (rest.count - 2)) % rest.count].rawValue)]
    }
    mutating func earn(_ n: Int) { let add = min(n, Self.ceiling - earned); if add > 0 { coins += add; earned += add } }
    mutating func did(_ kind: Job.Kind, _ n: Int = 1) {
        guard let i = jobs.firstIndex(where: { $0.id == kind.rawValue }), !jobs[i].isDone else { return }
        jobs[i].done = min(jobs[i].goal, jobs[i].done + n); if jobs[i].isDone { coins += 10 }
    }
}

extension PetKind {
    static let drawn: [PetKind] = [.tabby, .calico, .corgi, .octo, .cloud, .buffalo, .capy]
    static let book: [PetKind] = drawn + [.phuquoc, .fox, .rabbit, .duck]
    var isDrawn: Bool { Self.drawn.contains(self) }
}

extension Pets {
    var home: PetHome { get { Store.shared.config.home } set { if newValue != Store.shared.config.home { Store.shared.config.home = newValue } } }

    func wear(_ d: PetData) -> [String] {
        if let only = PetMind.shared.costume, home.pace != .quiet, !d.wear.contains(where: { Closet.slot($0) == .head }) { return d.wear + [only] }
        return d.wear
    }

    func meet() {
        var h = home; let isNew = h.day.isEmpty; h.turnDay()
        for d in list + h.resting where !h.met.contains(d.kind.rawValue) { h.met.append(d.kind.rawValue) }
        if isNew, h.egg == nil, let first = ([.octo] + PetKind.drawn).first(where: { !h.met.contains($0.rawValue) }) { h.egg = Egg(kind: first, left: 1200) }
        home = h
        if isNew, list.contains(where: { $0.kind.isDrawn }) { for d in list where !d.kind.isDrawn { sendHome(d.id) } }
    }

    func nest(_ s: DockState) -> Double { let wide = s.restW > 0 ? s.restW : s.total, from = s.restW > 0 ? s.rest0 : s.x0; return from + wide - 30 * s.k }
    var unmet: [PetKind] { PetKind.drawn.filter { !$0.isMet(home) } }
    func brood(_ k: PetKind) { guard home.egg == nil, !k.isMet(home) else { return }; home.egg = Egg(kind: k) }
    func warm(_ seconds: Double) {
        guard var e = home.egg else { return }
        e.left -= seconds
        if e.left > 0 { home.egg = e; return }
        var h = home; h.egg = nil; h.met.append(e.kind.rawValue)
        let d = PetData(kind: e.kind, name: e.kind.defaultName)
        if list.count > 3 { h.resting.append(d); home = h } else {
            home = h; Store.shared.config.pets.append(d); sync()
            if let a = actor(d.id) { tell(a, "joy", 8, nil); a.hearts = [(-10, 0), (8, -0.3), (0, -0.6)] }
        }
        selected = d.id
    }

    func callUp(_ id: String) {
        guard list.count < 3, let i = home.resting.firstIndex(where: { $0.id == id }) else { return }
        var h = home, d = h.resting.remove(at: i); d.seen = Date(); home = h
        hidden = false; Store.shared.config.pets.append(d); selected = d.id; sync(); if let a = actor(d.id) { set(a, .happy, 2) }
    }
    func sendHome(_ id: String) {
        guard let d = data(id) else { return }
        if game?.lead == id { endGame(cheer: false) }
        home.resting.append(d); Store.shared.config.pets.removeAll { $0.id == id }; sync()
    }

    func owns(_ item: String) -> Bool { home.owned.contains(item) }
    func buy(_ item: Closet.Item) -> Bool {
        if owns(item.id) { return true }
        guard home.coins >= item.price else { return false }
        var h = home; h.coins -= item.price; h.owned.append(item.id); home = h; return true
    }
    func dress(_ id: String, _ item: Closet.Item) {
        guard buy(item) else { return }
        edit(id) { d in
            let was = d.wear.contains(item.id)
            d.wear.removeAll { Closet.slot($0) == Closet.slot(item.id) }
            if !was { d.wear.append(item.id) }
        }
        var h = home; h.did(.wear); home = h
    }
    func place(_ item: Closet.Item) {
        guard buy(item) else { return }
        var h = home
        if h.decor.contains(item.id) { h.decor.removeAll { $0 == item.id } } else { h.decor.append(item.id); if h.decor.count > 3 { h.decor.removeFirst() } }
        home = h
    }

    func grow(_ id: String) {
        guard let d = data(id), d.form == nil, d.growth >= 1, d.days >= 7, let form = d.tally.best else { return }
        edit(id) { $0.form = form; if !$0.wear.contains(where: { Closet.slot($0) == Closet.slot(form.gift) }) { $0.wear.append(form.gift) } }
        if !owns(form.gift) { home.owned.append(form.gift) }
        if let a = actor(id) { tell(a, "joy", 6, "wear-\(form.gift)") }
    }
}

extension PetKind { func isMet(_ h: PetHome) -> Bool { h.met.contains(rawValue) } }
