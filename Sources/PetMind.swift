import AppKit

final class PetMind {
    static let shared = PetMind()
    enum Cue: String { case typing, music, rain, hot, battery, late }

    private(set) var cue: Cue?
    private let forced = ProcessInfo.processInfo.environment["DOCK_CUE"].flatMap(Cue.init)
    private var keys: UInt32 = 0, typing = 0, silence = 0
    private var beats = 0, minute = Date(), load = Date.distantPast
    private var heavy: Date?, working: Date?
    private var rested = Date.distantPast, asked = Date.distantPast
    private var observers: [NSObjectProtocol] = []

    static let country: Set<ThemeID> = [.donglua, .thaibinh, .bacgiang, .ben, .hue]
    static let water: Set<ThemeID> = [.hanoi, .hanoidem, .ben, .hue, .dalat, .bachdang, .caurong]
    var costume: String? {
        let id = Store.shared.theme.id
        return Self.country.contains(id) ? "nonla" : id == .khonggian ? "helmet" : id == .giangsinh ? "noel" : nil
    }

    func start() {
        let center = NSWorkspace.shared.notificationCenter
        for name in [NSWorkspace.willSleepNotification, NSWorkspace.screensDidSleepNotification] {
            observers.append(center.addObserver(forName: name, object: nil, queue: .main) { _ in Pets.shared.leave() })
        }
        for name in [NSWorkspace.didWakeNotification, NSWorkspace.screensDidWakeNotification] {
            observers.append(center.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in self?.working = nil; self?.heavy = nil; self?.minute = Date(); DispatchQueue.main.asyncAfter(deadline: .now() + 3) { Pets.shared.comeBack() } })
        }
    }

    func tick() {
        let pets = Pets.shared
        guard !pets.list.isEmpty || pets.home.egg != nil else { return }
        let now = Date(); beats += 1
        if now.timeIntervalSince(minute) >= 60 { let passed = min(180, now.timeIntervalSince(minute)); minute = now; pets.live(passed / 60) }
        guard !pets.hidden, !pets.list.isEmpty else { return }
        let next = forced ?? read(now, pets)
        guard next != cue else { return }
        let old = cue; cue = next
        for a in pets.actors where a.act == .show && old.map({ a.show == Self.pose($0) }) == true { a.left = min(a.left, 0.3) }
        if next != nil, pets.home.pace != .quiet { for a in pets.actors where [.idle, .sit, .lie].contains(a.act) && !a.cared { a.left = min(a.left, 0.3) } }
    }

    private func read(_ now: Date, _ pets: Pets) -> Cue? {
        let count = CGEventSource.counterForEventType(.combinedSessionState, eventType: .keyDown), fresh = keys == 0 ? 0 : Int(count &- keys); keys = count
        if fresh >= 3, fresh < 1000 { typing = min(4, typing + 1); silence = 0 } else { silence += 1; if silence > 4 { typing = 0 } }

        let idle = CGEventType(rawValue: ~0).map { CGEventSource.secondsSinceLastEventType(.combinedSessionState, eventType: $0) } ?? 0
        if idle > 300 { working = nil } else if working == nil { working = now }

        let stats = SystemStats.shared
        if now.timeIntervalSince(load) >= 10 { load = now
            if !Store.shared.ws.widgets.contains(.system) { stats.tick() }
            if stats.cpu > 0.6 { heavy = heavy ?? now }
            else if stats.cpu < 0.25, let from = heavy {
                heavy = nil
                if now.timeIntervalSince(from) > 240, pets.home.pace != .quiet, let a = host(pets) { pets.tell(a, "gift", 14, nil) }
            }
        }
        if let from = working, now.timeIntervalSince(from) > 5400, now.timeIntervalSince(rested) > 2700 { rested = now }
        if now.timeIntervalSince(rested) < 90 { return .late }
        if let battery = stats.battery, battery <= 15, !stats.charging, now.timeIntervalSince(asked) > 600 { asked = now }
        if now.timeIntervalSince(asked) < 24, !stats.charging { return .battery }
        if ProcessInfo.processInfo.thermalState.rawValue >= ProcessInfo.ThermalState.serious.rawValue { return .hot }
        if typing >= 3 || cue == .typing && typing > 0 { return .typing }
        if Music.shared.playing { return .music }
        if let sky = Skies.shared.air(Store.shared.theme.id)?.kind, sky == .rain || sky == .storm { return .rain }
        return nil
    }

    private func host(_ pets: Pets) -> PetActor? {
        let awake = pets.actors.filter { $0.kind.isDrawn && $0.act != .sleep }
        return awake.isEmpty ? nil : awake[Int(Date().timeIntervalSince1970 / 900) % awake.count]
    }

    static func pose(_ c: Cue) -> String { switch c { case .typing: "laptop"; case .music: "music"; case .rain: "umbrella"; case .hot: "hot"; case .battery: "front"; case .late: "tea" } }

    func wish(_ a: PetActor) -> (pose: String, seconds: Double, says: String?)? {
        let pets = Pets.shared, pace = pets.home.pace
        guard pace != .quiet, a.kind.isDrawn else { return nil }
        let isHost = host(pets) === a
        if let cue {
            let pose = Self.pose(cue)
            switch cue {
            case .typing, .late: if isHost { return (pose, 40, nil) }
            case .battery: if isHost { return (pose, 18, "battery") }
            case .hot: if isHost || pace == .lively { return (pose, 20, nil) }
            case .music: if isHost || Double.random(in: 0...1) < (pace == .lively ? 0.7 : 0.35) { return (pose, .random(in: 14...24), nil) }
            case .rain: if isHost, Double.random(in: 0...1) < 0.7 { return (pose, .random(in: 14...22), nil) }
            }
        }
        if let d = pets.data(a.id), d.joy < 18, Double.random(in: 0...1) < 0.5 { return ("sulk", 9, nil) }
        if Self.water.contains(Store.shared.theme.id), !a.hungry, Double.random(in: 0...1) < (pace == .lively ? 0.14 : 0.08) { return ("fishing", 26, nil) }
        return nil
    }

    enum Tie { case close, cool, squabble }
    static func tie(_ a: PetActor, _ b: PetActor) -> Tie {
        var seed = 7; for c in [a.id, b.id].sorted().joined().utf8 { seed = (seed &* 31 &+ Int(c)) % 1_000_003 }
        let r = hash(seed, 11); return r < 0.5 ? .close : r < 0.72 ? .squabble : .cool
    }
}

extension Pets {
    func tell(_ a: PetActor, _ pose: String, _ seconds: Double, _ says: String?) {
        guard a.act != .held, a.act != .fall, a.act != .play, !hidden else { return }
        a.show = pose; a.says = says; set(a, .show, seconds)
    }

    func live(_ minutes: Double) {
        var h = home; let old = h; h.turnDay()
        let isFocused = Focus.shared.active && Focus.shared.paused == nil
        if isFocused { h.did(.focus, Int(minutes.rounded())); focused += minutes; while focused >= 2 { focused -= 2; h.earn(1) } }
        if h != old { home = h }
        for a in actors { edit(a.id) { d in
            if isFocused { d.tally.work += minutes }
            if a.act == .sleep { d.tally.sleep += minutes }
            if Store.shared.theme.id == .khonggian { d.tally.space += minutes }
        }; grow(a.id) }
        if home.egg != nil { warm(minutes * 60 * (isFocused ? 1.5 : 1)) }
    }

    func visit(_ a: PetActor) -> Bool {
        let friends = actors.filter { $0 !== a && $0.kind.isDrawn && [.idle, .sit, .lie, .sleep, .show].contains($0.act) }
        guard let b = friends.randomElement() else { return false }
        approach(a, b); return true
    }
    func approach(_ a: PetActor, _ b: PetActor) {
        let gap = 24 * (scale(a) + scale(b)), side: Double = a.x < b.x ? -1 : 1
        let x = b.x + side * gap; a.goal = x < lo || x > hi ? b.x - side * gap : x
        a.visit = b.id; set(a, .walk, 20)
    }
    func arrive(_ a: PetActor, _ id: String) {
        guard let b = actor(id), abs(a.x - b.x) < 40 * (scale(a) + scale(b)) else { set(a, .idle, 0.6); return }
        let side: Double = b.x > a.x ? 1 : -1; a.turn = side
        if b.act == .sleep { tired(a) ? set(a, .sleep, 120) : set(a, .lie, 10); return }
        if b.act == .eat || b.dish == "share" { b.dish = nil; tell(a, "fish", 6, nil); care(a.id, food: 12, joy: 4); a.hearts.append((0, -0.4)); return }
        guard [.idle, .sit, .lie, .show].contains(b.act) else { set(a, .idle, 1); return }
        switch PetMind.tie(a, b) {
        case .close: tell(a, "love", 4, nil); tell(b, "love", 4.4, nil); a.hearts.append((side * 12, 0)); b.hearts.append((0, -0.5)); care(a.id, joy: 5); care(b.id, joy: 5)
        case .cool: tell(a, "joy", 3, nil); b.turn = -side; tell(b, "sit", 4, nil)
        case .squabble: a.turn = -side; b.turn = side; tell(a, "sulk", 4, nil); tell(b, "sulk", 3.4, nil)
        }
    }
    private func tired(_ a: PetActor) -> Bool { let hour = Daylight.hour; return (data(a.id)?.rest ?? 60) < 40 || hour >= 23 || hour < 5.5 || Focus.shared.active }
}
