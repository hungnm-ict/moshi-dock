import AppKit
import SwiftUI

struct PetSprite: Seen {
    var pet: PetActor; var state: DockState
    var seen: some View {
        let n = pet.beat.count, z = Pets.shared.scale(pet, state.k), p = Pets.shared.place(pet, state), x = p.x - 100 * z, y = DockController.windowH - p.y - pet.y - 104 * z
        Canvas { g, _ in _ = n; PetLayer.draws &+= 1; g.scoped { l in l.translateBy(x: -x, y: -y); PetLayer.draw(l, pet, z, at: p) } }.frame(width: 200 * z, height: 118 * z)
    }
}

final class PetFloat: NSPanel {
    let pet: PetActor
    private let state: DockState
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
    override func constrainFrameRect(_ r: NSRect, to s: NSScreen?) -> NSRect { r }

    static func isNeeded(_ a: PetActor, _ k: Double) -> Bool { a.ground + a.y + 104 * Pets.shared.scale(a, k) > DockController.windowH }

    init(_ a: PetActor, _ s: DockState, over dock: NSPanel) {
        pet = a; state = s
        super.init(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        isOpaque = false; backgroundColor = .clear; hasShadow = false; hidesOnDeactivate = false; isReleasedWhenClosed = false; animationBehavior = .none
        ignoresMouseEvents = true; title = "Moshi Dock"
        level = NSWindow.Level(rawValue: dock.level.rawValue + 1); collectionBehavior = dock.collectionBehavior
        let h = NSHostingView(rootView: PetSprite(pet: a, state: s)); h.loose(); contentView = h
        follow(dock.frame); orderFrontRegardless()
    }
    func follow(_ dock: NSRect) {
        let z = Pets.shared.scale(pet, state.k)
        setFrame(NSRect(x: dock.minX + pet.x - 100 * z, y: dock.minY + pet.ground + pet.y - 14 * z, width: 200 * z, height: 118 * z), display: true)
    }
}
