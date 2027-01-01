import AppKit
import SwiftUI

final class Sheer: NSPanel {
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
    override func constrainFrameRect(_ r: NSRect, to s: NSScreen?) -> NSRect { r }

    init(_ frame: NSRect, level: NSWindow.Level, _ content: NSView) {
        super.init(contentRect: frame, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        isOpaque = false; backgroundColor = .clear; hasShadow = false; ignoresMouseEvents = true; hidesOnDeactivate = false; isReleasedWhenClosed = false; animationBehavior = .none
        title = "Moshi Dock"; self.level = level; collectionBehavior = [.canJoinAllSpaces, .ignoresCycle, .fullScreenAuxiliary]
        contentView = content
    }
}

final class Glimpse {
    static let shared = Glimpse()
    private var panel: Sheer?
    private var id: CGWindowID?
    private var turn = 0

    func aim(_ p: Pane) {
        guard Store.shared.config.showGlimpse, p.image != nil, !Carry.shared.isOn else { return }
        turn += 1; id = p.id; let mine = turn
        DispatchQueue.main.asyncAfter(deadline: .now() + (panel == nil ? 0.55 : 0.14)) {
            guard self.turn == mine, Peek.shared.isOpen, NSEvent.pressedMouseButtons == 0 else { return }
            Task { @MainActor in
                let got = await Panes.whole(p.id)
                guard self.turn == mine, Peek.shared.isOpen else { return }
                if let got { self.show(got.image, got.frame) } else { self.clear() }
            }
        }
    }
    func rest(_ of: CGWindowID) {
        guard id == of else { return }
        turn += 1; id = nil; let mine = turn
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.16) { if self.turn == mine { self.clear() } }
    }
    func stop() { turn += 1; id = nil; clear() }

    private func show(_ i: NSImage, _ f: CGRect) {
        guard let main = NSScreen.screens.first else { return }
        let old = panel, view = NSImageView(image: i); view.imageScaling = .scaleAxesIndependently
        let p = Sheer(Place.turned(f, main.frame.maxY), level: NSWindow.Level(rawValue: 18), view)
        p.hasShadow = true; p.alphaValue = Motion.reduced ? 1 : 0; panel = p; p.orderFrontRegardless()
        guard !Motion.reduced else { old?.orderOut(nil); old?.close(); return }
        NSAnimationContext.runAnimationGroup({ $0.duration = 0.14; p.animator().alphaValue = 1 }) { old?.orderOut(nil); old?.close() }
    }
    private func clear() {
        guard let p = panel else { return }
        panel = nil
        if Motion.reduced { p.orderOut(nil); p.close(); return }
        NSAnimationContext.runAnimationGroup({ $0.duration = 0.12; p.animator().alphaValue = 0 }) { p.orderOut(nil); p.close() }
    }
}

final class Carry {
    static let shared = Carry()
    private(set) var isOn = false
    private var pane: Pane?
    private var picture: Sheer?, spot: Sheer?
    private var goal: (to: CGRect, room: CGRect)?
    private var desks: [Desk] = []
    private var flip = 0.0

    func move(_ p: Pane, _ path: String) {
        guard Panes.shared.now.canMove else { return }
        if !isOn { begin(p, path) }
        guard isOn, let picture, let spot else { return }
        let m = NSEvent.mouseLocation, at = CGPoint(x: m.x, y: flip - m.y)
        picture.setFrameOrigin(NSPoint(x: m.x - picture.frame.width / 2, y: m.y - picture.frame.height + 36))
        let size = p.frame.width > 1 ? p.frame : CGRect(x: 0, y: 0, width: 900, height: 620)
        if !Peek.shared.covers(m), let to = Place.dropped(size, at: at, desks), let room = desks.first(where: { $0.frame.contains(at) })?.room {
            goal = (to, room); spot.setFrame(Place.turned(to, flip), display: true); spot.alphaValue = 1
        } else { goal = nil; spot.alphaValue = 0 }
    }
    private func begin(_ p: Pane, _ path: String) {
        guard let main = NSScreen.screens.first else { return }
        isOn = true; pane = p; desks = Place.desks(); flip = main.frame.maxY; Glimpse.shared.stop()
        let size = p.image.map { i in let z = min(200 / i.size.width, 130 / i.size.height); return CGSize(width: i.size.width * z, height: i.size.height * z) } ?? CGSize(width: 64, height: 64)
        let view = NSHostingView(rootView: CarryPicture(image: p.image ?? Apps.shared.icon(path), size: size, isPicture: p.image != nil)); view.loose()
        picture = Sheer(NSRect(x: 0, y: 0, width: size.width + 40, height: size.height + 40), level: NSWindow.Level(rawValue: NSWindow.Level.popUpMenu.rawValue + 2), view)
        let mark = NSHostingView(rootView: CarrySpot(tint: Store.shared.theme.tint ?? .accentColor)); mark.loose()
        spot = Sheer(.zero, level: NSWindow.Level(rawValue: 19), mark); spot?.alphaValue = 0
        spot?.orderFrontRegardless(); picture?.orderFrontRegardless()
    }
    func end() {
        guard isOn, let p = pane else { return }
        let g = goal; cancel()
        if let g { Panes.shared.drop(p, g.to, in: g.room) }
    }
    func cancel() {
        guard isOn else { return }
        isOn = false; pane = nil; goal = nil
        for w in [picture, spot] { w?.orderOut(nil); w?.close() }
        picture = nil; spot = nil
    }
}

struct CarryPicture: View {
    var image: NSImage; var size: CGSize; var isPicture: Bool
    var body: some View {
        Image(nsImage: image).resizable().interpolation(.high).frame(width: size.width, height: size.height)
            .clipShape(RoundedRectangle(cornerRadius: isPicture ? 9 : 0, style: .continuous))
            .overlay { if isPicture { RoundedRectangle(cornerRadius: 9, style: .continuous).strokeBorder(.white.opacity(0.35), lineWidth: 0.5) } }
            .shadow(color: .black.opacity(0.35), radius: 10, y: 5).opacity(0.94).padding(20)
    }
}

struct CarrySpot: View {
    var tint: Color
    var body: some View {
        RoundedRectangle(cornerRadius: 12, style: .continuous).fill(tint.opacity(0.16))
            .overlay { RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(tint.opacity(0.9), lineWidth: 2) }
    }
}
