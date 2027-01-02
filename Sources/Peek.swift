import AppKit
import OSLog
import SwiftUI

final class Peek {
    static let shared = Peek()
    static let log = Logger(subsystem: "net.hungnm.moshidock", category: "peek")
    private weak var owner: DockController?
    private var panel: KeyPanel?
    private var slot = ""
    private var kind: PopKind?
    private var isGripped = false
    private var menus: [NSObjectProtocol] = []
    private var turn = 0
    private var watch: Timer?
    private var away = 0
    private var middle: Any?
    private var asked = ""
    var isHeld = false
    var isOpen: Bool { panel != nil }
    func covers(_ at: NSPoint) -> Bool { panel.map { $0.frame.insetBy(dx: -4, dy: -4).contains(at) } ?? false }
    private var isPanes: Bool { kind == .panes }
    func holds(_ c: DockController) -> Bool { owner === c && panel != nil }

    static func card(_ id: String) -> PopKind? {
        let rest = String(id.dropFirst(2))
        if id == "trash" { return .trash }
        if id.hasPrefix("a:") { return Jumps.shared.source(of: rest) == nil ? nil : .app(rest) }
        if id.hasPrefix("f:") { return .folder(rest) }
        return id.hasPrefix("w:") ? WidgetKind(rawValue: rest).map { .widget($0) } : nil
    }
    private static func hasPanes(_ id: String) -> Bool { id.hasPrefix("a:") && Store.shared.config.showPanes && Apps.shared.info(String(id.dropFirst(2))) != nil }
    static func serves(_ id: String) -> Bool { hasPanes(id) || Store.shared.config.showCards && card(id) != nil }

    func hover(_ c: DockController, _ id: String?) {
        if c.state.bare != nil { c.state.bare = nil }
        if c.state.dropOn != nil || Carry.shared.isOn || isHeld { return }
        guard let id, Self.serves(id) else {
            if owner === c, panel == nil { hide() }
            return
        }
        turn += 1; let mine = turn
        if owner !== c { hide(now: true); turn = mine }
        owner = c
        if panel != nil, slot == id { return }
        let isSwitch = panel != nil, start = CACurrentMediaTime(), path = String(id.dropFirst(2)), slow = isSwitch ? 0.12 : 0.32
        let isApp = id.hasPrefix("a:"), wait = { (rest: Double, run: @escaping (Peek, DockController) -> Void) in
            DispatchQueue.main.asyncAfter(deadline: .now() + max(0, start + rest - CACurrentMediaTime())) { [weak self, weak c] in
                guard let self, let c, self.ready(c, id, mine) else { return }
                run(self, c)
            }
        }
        let card = { (isReady: @escaping () -> Bool) in
            wait(slow) { me, c in
                guard Store.shared.config.showCards, let k = Self.card(id), isReady() else { me.hide(); c.state.bare = id; return }
                me.show(c, id, k)
            }
        }
        let about = {
            guard isApp, Store.shared.config.showCards else { card { true }; return }
            Jumps.shared.load(path) { set in card { Jumps.shared.take(set); return !set.isBlank } }
        }
        wait(isSwitch ? 0.02 : 0.05) { _, _ in
            if isApp, Self.hasPanes(id) { Facts.shared.load(path) }
            if id == "trash" { Trash.shared.list { Self.log.notice("trash \(Trash.shared.count) items, \(Trash.shared.files.count) listed, barred \(Trash.shared.isBarred)"); about() }; return }
            guard Self.hasPanes(id) else { about(); return }
            Panes.shared.load(path) { set in
                let read = CACurrentMediaTime()
                guard !set.list.isEmpty else { about(); return }
                wait(isSwitch ? 0.06 : 0.14) { me, c in
                    Panes.shared.take(set); me.show(c, id, .panes)
                    Self.log.notice("card \(Int((CACurrentMediaTime() - start) * 1000)) ms, list \(Int((read - start) * 1000)) ms, windows \(set.list.count)")
                }
            }
        }
    }
    func offer(_ c: DockController, _ id: String?) {
        guard id != asked else { return }
        asked = id ?? ""
        guard let id, Self.hasPanes(id), !(panel != nil && slot == id) else { return }
        turn += 1; let mine = turn
        DispatchQueue.main.asyncAfter(deadline: .now() + (panel == nil ? 0.6 : 0.35)) { [weak self, weak c] in
            guard let self, let c, self.turn == mine, self.asked == id, c.state.dropOn == id else { return }
            Panes.shared.load(String(id.dropFirst(2))) { [weak self, weak c] set in
                guard let self, let c, self.turn == mine, self.asked == id, c.state.dropOn == id, !set.list.isEmpty else { return }
                if self.owner !== c { self.hide(now: true) }
                self.owner = c; Panes.shared.take(set); self.show(c, id, .panes)
            }
        }
    }
    private func ready(_ c: DockController, _ id: String, _ mine: Int) -> Bool {
        turn == mine && owner === c && c.state.hovered == id && !Popup.shared.isOpen && !c.menuOpen && c.state.drag == nil && Arranger.shared.kind == nil && !Arranger.shared.editing && NSEvent.pressedMouseButtons == 0
    }
    func leave(_ c: DockController) { if owner === c { hide() } }

    private func show(_ c: DockController, _ id: String, _ k: PopKind) {
        let old = panel; slot = id; kind = k
        let (p, size) = Popup.make(k) { [weak self] in self?.fit($0) }
        panel = p; fit(size)
        c.state.peeking = id; c.sync()
        let goal = p.frame, isCalm = Motion.reduced || old != nil
        p.alphaValue = isCalm ? 1 : 0
        if !isCalm { p.setFrameOrigin(NSPoint(x: goal.minX, y: goal.minY - 6)) }
        p.orderFrontRegardless(); old?.orderOut(nil); old?.close()
        if !isCalm {
            NSAnimationContext.runAnimationGroup { a in
                a.duration = 0.12; a.timingFunction = CAMediaTimingFunction(name: .easeOut)
                p.animator().alphaValue = 1; p.animator().setFrameOrigin(goal.origin)
            }
        }
        stay()
    }
    private func fit(_ s: CGSize) {
        guard let p = panel, let c = owner, let at = c.slot(id: slot), s.width > 10 else { return }
        let f = c.screen.frame, x = (c.panel.frame.minX + at.x + at.w / 2 - s.width / 2).clamped(f.minX + 8, max(f.minX + 8, f.maxX - s.width - 8))
        let y = c.panel.frame.minY + c.perch(at.item), ceiling = f.maxY - NSStatusBar.system.thickness - 4 - s.height
        p.setFrame(NSRect(x: x, y: max(f.minY, min(y, ceiling)), width: s.width, height: s.height), display: true)
        p.invalidateShadow()
    }

    static func keeps(_ at: NSPoint, card: NSRect, dock: NSRect) -> Bool {
        if card.insetBy(dx: -8, dy: -8).contains(at) { return true }
        return NSRect(x: card.minX - 8, y: dock.maxY - 4, width: card.width + 16, height: max(0, card.minY - dock.maxY + 8)).contains(at)
    }
    private func stay() {
        watch?.invalidate(); watch = nil; away = 0; isGripped = false
        if menus.isEmpty {
            menus = [(NSMenu.didBeginTrackingNotification, true), (NSMenu.didEndTrackingNotification, false)].map { name, isOn in
                NotificationCenter.default.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in guard let self else { return }; self.isHeld = isOn && self.panel != nil }
            }
        }
        let t = Timer(timeInterval: 0.08, repeats: true) { [weak self] _ in
            guard let self, let p = self.panel, let c = self.owner else { return }
            let isOver = Self.keeps(NSEvent.mouseLocation, card: p.frame, dock: c.dockRect)
            if NSEvent.pressedMouseButtons == 0 { self.isGripped = isOver }
            let isTyping = p.isKeyWindow && p.firstResponder is NSText
            let isIn = self.isHeld || Carry.shared.isOn || c.state.hovered == self.slot || c.state.dropOn == self.slot || isOver || self.isGripped || isTyping
            self.away = isIn ? 0 : self.away + 1
            if self.away >= 4 { self.hide() }
        }
        RunLoop.main.add(t, forMode: .common); watch = t
        guard middle == nil, isPanes else { return }
        middle = NSEvent.addLocalMonitorForEvents(matching: .otherMouseUp) { [weak self] e in
            guard e.buttonNumber == 2, let self, e.window === self.panel, let p = Panes.shared.over else { return e }
            Panes.shared.close(p); return nil
        }
    }

    func hide(now: Bool = false) {
        turn += 1; watch?.invalidate(); watch = nil
        if let m = middle { NSEvent.removeMonitor(m); middle = nil }
        Carry.shared.cancel(); Glimpse.shared.stop(); Panes.shared.over = nil
        let c = owner; owner = nil; slot = ""; kind = nil
        guard let p = panel else { return }
        panel = nil
        if c?.state.peeking != nil { c?.state.peeking = nil }
        c?.sync()
        if now || Motion.reduced { p.orderOut(nil); p.close(); return }
        NSAnimationContext.runAnimationGroup({ $0.duration = 0.12; p.animator().alphaValue = 0 }) { p.orderOut(nil); p.close() }
    }
}
