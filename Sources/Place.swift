import AppKit

struct Desk: Equatable { var name: String; var frame: CGRect; var room: CGRect }

enum Stand: CaseIterable {
    case centre, left, right, full
    var title: String {
        switch self {
        case .centre: tr("Đưa ra giữa", "Centre")
        case .left: tr("Nửa trái", "Left half")
        case .right: tr("Nửa phải", "Right half")
        case .full: tr("Phóng to", "Fill the screen")
        }
    }
    var symbol: String {
        switch self {
        case .centre: "rectangle.center.inset.filled"
        case .left: "rectangle.lefthalf.inset.filled"
        case .right: "rectangle.righthalf.inset.filled"
        case .full: "rectangle.inset.filled"
        }
    }
}

enum Place {
    static func desks() -> [Desk] {
        guard let main = NSScreen.screens.first else { return [] }
        let flip = main.frame.maxY
        return NSScreen.screens.map { s in
            var room = turned(s.visibleFrame, flip)
            if let dock = AppDelegate.shared.docks.first(where: { $0.screen.frame == s.frame }), let low = Room.shared.limit(dock, flip), low < room.maxY, low > room.minY + 200 { room.size.height = low - room.minY }
            return Desk(name: s.localizedName, frame: turned(s.frame, flip), room: room)
        }
    }
    static func turned(_ f: CGRect, _ flip: Double) -> CGRect { CGRect(x: f.minX, y: flip - f.maxY, width: f.width, height: f.height) }

    static func frame(_ s: Stand, _ f: CGRect, in r: CGRect) -> CGRect {
        let half = (r.width / 2).rounded(.down)
        switch s {
        case .centre:
            let w = min(f.width, r.width), h = min(f.height, r.height)
            return CGRect(x: (r.midX - w / 2).rounded(), y: (r.midY - h / 2).rounded(), width: w, height: h)
        case .left: return CGRect(x: r.minX, y: r.minY, width: half, height: r.height)
        case .right: return CGRect(x: r.minX + half, y: r.minY, width: r.width - half, height: r.height)
        case .full: return r
        }
    }
    static func home(_ f: CGRect, _ desks: [Desk]) -> Desk? {
        func shared(_ d: Desk) -> Double { let i = d.frame.intersection(f); return i.isNull ? 0 : i.width * i.height }
        func far(_ d: Desk) -> Double { hypot(d.frame.midX - f.midX, d.frame.midY - f.midY) }
        return desks.max { a, b in shared(a) == shared(b) ? far(a) > far(b) : shared(a) < shared(b) }
    }
    static func dropped(_ f: CGRect, at p: CGPoint, _ desks: [Desk]) -> CGRect? {
        guard let r = desks.first(where: { $0.frame.contains(p) })?.room else { return nil }
        let w = min(f.width, r.width), h = min(f.height, r.height)
        return inside(CGRect(x: p.x - w / 2, y: p.y - 14, width: w, height: h), r)
    }
    static func carried(_ f: CGRect, to d: Desk, from: Desk?) -> CGRect {
        let w = min(f.width, d.room.width), h = min(f.height, d.room.height), old = from?.frame ?? f
        func part(_ at: Double, _ low: Double, _ size: Double) -> Double { size > 0 ? ((at - low) / size).clamped(0, 1) : 0.5 }
        let x = d.room.minX + d.room.width * part(f.midX, old.minX, old.width), y = d.room.minY + d.room.height * part(f.midY, old.minY, old.height)
        return inside(CGRect(x: x - w / 2, y: y - h / 2, width: w, height: h), d.room)
    }
    static func inside(_ f: CGRect, _ r: CGRect) -> CGRect {
        CGRect(x: f.minX.clamped(r.minX, max(r.minX, r.maxX - f.width)).rounded(), y: f.minY.clamped(r.minY, max(r.minY, r.maxY - f.height)).rounded(), width: f.width, height: f.height)
    }
    static func isLost(_ f: CGRect, _ desks: [Desk]) -> Bool {
        let grip = CGRect(x: f.minX, y: f.minY, width: f.width, height: 28)
        return !desks.contains { d in let i = d.frame.intersection(grip); return !i.isNull && i.width >= 80 && i.height >= 14 }
    }

    static func put(_ el: AXUIElement, _ goal: CGRect, in room: CGRect?) {
        if (Apps.ax(el, "AXFullScreen") as Bool?) == true {
            AXUIElementSetAttributeValue(el, "AXFullScreen" as CFString, kCFBooleanFalse); Thread.sleep(forTimeInterval: 0.9)
        }
        if (Apps.ax(el, kAXMinimizedAttribute) as Bool?) == true {
            AXUIElementSetAttributeValue(el, kAXMinimizedAttribute as CFString, kCFBooleanFalse); Thread.sleep(forTimeInterval: 0.35)
        }
        size(el, goal.size); move(el, goal.origin); size(el, goal.size)
        guard let room, let now = Room.frame(el) else { return }
        let kept = inside(now, room)
        if abs(kept.minX - now.minX) > 1 || abs(kept.minY - now.minY) > 1 { move(el, kept.origin) }
    }
    private static func size(_ el: AXUIElement, _ s: CGSize) { var s = s; if let v = AXValueCreate(.cgSize, &s) { AXUIElementSetAttributeValue(el, kAXSizeAttribute as CFString, v) } }
    private static func move(_ el: AXUIElement, _ p: CGPoint) { var p = p; if let v = AXValueCreate(.cgPoint, &p) { AXUIElementSetAttributeValue(el, kAXPositionAttribute as CFString, v) } }

    static func gather(onto d: Desk?, lostOnly: Bool = false) {
        let all = desks(), pids = Apps.shared.running.filter { !$0.hidden }.map(\.pid)
        guard AXIsProcessTrusted(), let d = d ?? all.first else { return }
        Panes.queue.async {
            for pid in pids {
                for p in Panes.known(pid) ?? [] where !p.isResting {
                    guard let el = p.el, let f = Room.frame(el), (Apps.ax(el, "AXFullScreen") as Bool?) != true else { continue }
                    let from = home(f, all), lost = isLost(f, all)
                    guard lost || !lostOnly && from != d else { continue }
                    put(el, carried(f, to: d, from: lost ? nil : from), in: d.room)
                }
            }
        }
    }
}

struct Half: Equatable { var id: CGWindowID; var pid: pid_t; var frame: CGRect }

struct Pair: Equatable, Identifiable {
    var left: Half, right: Half
    var id: String { "\(left.id)-\(right.id)" }
    func shares(_ p: Pair) -> Bool { !Set([left.id, right.id]).isDisjoint(with: [p.left.id, p.right.id]) }

    static func find(_ front: [Half], _ desks: [Desk]) -> [Pair] {
        func isClear(_ n: Int, but mate: Int) -> Bool {
            let f = front[n].frame
            return !front[..<n].enumerated().contains { at, w in
                guard at != mate else { return false }
                let i = w.frame.intersection(f); return !i.isNull && i.width * i.height > 0.1 * f.width * f.height
            }
        }
        return desks.compactMap { d in
            let r = d.room
            let here = front.indices.filter { n in
                let f = front[n].frame
                return d.frame.contains(CGPoint(x: f.midX, y: f.midY)) && f.height >= 0.6 * r.height && f.width >= 0.2 * r.width && f.width <= 0.8 * r.width
            }
            for a in here where abs(front[a].frame.minX - r.minX) <= 14 {
                for b in here where a != b && abs(front[b].frame.maxX - r.maxX) <= 14 && abs(front[b].frame.minX - front[a].frame.maxX) <= 24 {
                    if isClear(a, but: b), isClear(b, but: a) { return Pair(left: front[a], right: front[b]) }
                }
            }
            return nil
        }
    }
    static func remember(_ new: [Pair], in old: [Pair]) -> [Pair] { Array((new + old.filter { o in !new.contains { $0.shares(o) } }).prefix(8)) }
}

struct Parting {
    private var had = false, empty = 0
    mutating func see(_ count: Int?) -> Bool {
        guard let count else { empty = 0; return false }
        if count > 0 { had = true; empty = 0; return false }
        guard had else { return false }
        empty += 1
        guard empty >= 3 else { return false }
        had = false; empty = 0; return true
    }
}

final class Leaver {
    static let shared = Leaver()
    private var seen: [pid_t: Parting] = [:]
    private var isBusy = false

    func tick() {
        let paths = Store.shared.config.leavers
        guard !paths.isEmpty, !isBusy, AXIsProcessTrusted() else { if paths.isEmpty { seen = [:] }; return }
        let apps = Apps.shared.running.filter { paths.contains($0.path) && $0.path != Store.finder }
        seen = seen.filter { k, _ in apps.contains { $0.pid == k } }
        let m = Music.shared, player = m.playing ? m.source?.id : nil
        isBusy = true
        Panes.queue.async {
            let counts = apps.map { a in (a.pid, a.hidden || a.bundleID != nil && a.bundleID == player ? nil : Panes.standing(a.pid)) }
            DispatchQueue.main.async {
                self.isBusy = false
                for (pid, count) in counts where self.seen[pid, default: Parting()].see(count) { NSRunningApplication(processIdentifier: pid)?.terminate() }
            }
        }
    }
}
