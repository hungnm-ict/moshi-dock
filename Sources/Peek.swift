import AppKit
import OSLog
import SwiftUI

final class Peek {
    static let shared = Peek()
    static let music = "w:music"
    static let log = Logger(subsystem: "net.hungnm.moshidock", category: "peek")
    private weak var owner: DockController?
    private var panel: KeyPanel?
    private var slot = ""
    private var turn = 0
    private var watch: Timer?
    private var away = 0
    private var middle: Any?
    private var asked = ""
    var isHeld = false
    var isOpen: Bool { panel != nil }
    func covers(_ at: NSPoint) -> Bool { panel.map { $0.frame.insetBy(dx: -4, dy: -4).contains(at) } ?? false }
    private var isPanes: Bool { slot.hasPrefix("a:") }
    func holds(_ c: DockController) -> Bool { owner === c && panel != nil && isPanes }

    static func serves(_ id: String) -> Bool {
        if id == music { return Music.shared.hasTrack }
        return id.hasPrefix("a:") && Store.shared.config.showPanes && Apps.shared.info(String(id.dropFirst(2))) != nil
    }

    func hover(_ c: DockController, _ id: String?) {
        if c.state.bare != nil { c.state.bare = nil }
        if c.state.dropOn != nil || Carry.shared.isOn || isHeld { return }
        guard let id, Self.serves(id) else {
            if owner === c, !(panel != nil && isPanes && id == nil) { hide() }
            return
        }
        turn += 1; let mine = turn
        if owner !== c { hide(now: true); turn = mine }
        owner = c
        if panel != nil, slot == id { return }
        let isSwitch = panel != nil, isApp = id.hasPrefix("a:"), start = CACurrentMediaTime(), rest = isSwitch ? 0.06 : isApp ? 0.14 : 0.24
        DispatchQueue.main.asyncAfter(deadline: .now() + (isApp ? isSwitch ? 0.02 : 0.05 : rest)) { [weak self, weak c] in
            guard let self, let c, self.ready(c, id, mine) else { return }
            guard isApp else { self.show(c, id); return }
            Panes.shared.load(String(id.dropFirst(2))) { [weak self] set in
                let read = CACurrentMediaTime()
                DispatchQueue.main.asyncAfter(deadline: .now() + max(0, start + rest - read)) { [weak self, weak c] in
                    guard let self, let c, self.ready(c, id, mine) else { return }
                    guard !set.list.isEmpty else { self.hide(); c.state.bare = id; return }
                    Panes.shared.take(set); self.show(c, id)
                    Self.log.notice("card \(Int((CACurrentMediaTime() - start) * 1000)) ms, list \(Int((read - start) * 1000)) ms, windows \(set.list.count)")
                }
            }
        }
    }
    func offer(_ c: DockController, _ id: String?) {
        guard id != asked else { return }
        asked = id ?? ""
        guard let id, id.hasPrefix("a:"), Self.serves(id), !(panel != nil && slot == id) else { return }
        turn += 1; let mine = turn
        DispatchQueue.main.asyncAfter(deadline: .now() + (panel == nil ? 0.6 : 0.35)) { [weak self, weak c] in
            guard let self, let c, self.turn == mine, self.asked == id, c.state.dropOn == id else { return }
            Panes.shared.load(String(id.dropFirst(2))) { [weak self, weak c] set in
                guard let self, let c, self.turn == mine, self.asked == id, c.state.dropOn == id, !set.list.isEmpty else { return }
                if self.owner !== c { self.hide(now: true) }
                self.owner = c; Panes.shared.take(set); self.show(c, id)
            }
        }
    }
    private func ready(_ c: DockController, _ id: String, _ mine: Int) -> Bool {
        turn == mine && owner === c && c.state.hovered == id && !Popup.shared.isOpen && !c.menuOpen && c.state.drag == nil && Arranger.shared.kind == nil && !Arranger.shared.editing && NSEvent.pressedMouseButtons == 0
    }
    func leave(_ c: DockController) { if owner === c { hide() } }

    private func show(_ c: DockController, _ id: String) {
        let old = panel; slot = id
        let (p, size) = Popup.make(isPanes ? .panes : .peek) { [weak self] in self?.fit($0) }
        p.ignoresMouseEvents = !isPanes; panel = p; fit(size)
        c.state.peeking = isPanes ? id : nil; c.sync()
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
        let y = isPanes ? DockController.above(icon: c.tallIcon, k: c.state.k) : DockController.margin + c.state.height + 12
        p.setFrame(NSRect(x: x, y: c.panel.frame.minY + y, width: s.width, height: s.height), display: true)
        p.invalidateShadow()
    }

    static func keeps(_ at: NSPoint, card: NSRect, dock: NSRect) -> Bool {
        if card.insetBy(dx: -8, dy: -8).contains(at) { return true }
        return NSRect(x: card.minX - 8, y: dock.maxY - 4, width: card.width + 16, height: max(0, card.minY - dock.maxY + 8)).contains(at)
    }
    private func stay() {
        watch?.invalidate(); watch = nil; away = 0
        guard isPanes else { return }
        let t = Timer(timeInterval: 0.08, repeats: true) { [weak self] _ in
            guard let self, let p = self.panel, let c = self.owner else { return }
            let isIn = self.isHeld || Carry.shared.isOn || c.state.hovered == self.slot || c.state.dropOn == self.slot || Self.keeps(NSEvent.mouseLocation, card: p.frame, dock: c.dockRect)
            self.away = isIn ? 0 : self.away + 1
            if self.away >= 4 { self.hide() }
        }
        RunLoop.main.add(t, forMode: .common); watch = t
        guard middle == nil else { return }
        middle = NSEvent.addLocalMonitorForEvents(matching: .otherMouseUp) { [weak self] e in
            guard e.buttonNumber == 2, let self, e.window === self.panel, let p = Panes.shared.over else { return e }
            Panes.shared.close(p); return nil
        }
    }

    func hide(now: Bool = false) {
        turn += 1; watch?.invalidate(); watch = nil
        if let m = middle { NSEvent.removeMonitor(m); middle = nil }
        Carry.shared.cancel(); Glimpse.shared.stop(); Panes.shared.over = nil
        let c = owner; owner = nil; slot = ""
        guard let p = panel else { return }
        panel = nil
        if c?.state.peeking != nil { c?.state.peeking = nil }
        c?.sync()
        if now || Motion.reduced { p.orderOut(nil); p.close(); return }
        NSAnimationContext.runAnimationGroup({ $0.duration = 0.12; p.animator().alphaValue = 0 }) { p.orderOut(nil); p.close() }
    }
}
