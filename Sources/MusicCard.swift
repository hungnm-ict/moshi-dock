import AppKit
import SwiftUI

final class Peek {
    static let shared = Peek()
    static let slot = "w:music"
    private weak var owner: DockController?
    private var panel: KeyPanel?
    private var turn = 0
    var isOpen: Bool { panel != nil }

    func hover(_ c: DockController, _ id: String?) {
        guard id == Self.slot else { if owner === c { hide() }; return }
        turn += 1; let mine = turn
        if owner !== c { hide(now: true) }
        owner = c
        guard panel == nil else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { [weak self, weak c] in
            guard let self, let c, self.turn == mine, self.owner === c, self.panel == nil, c.state.hovered == Self.slot, Music.shared.hasTrack else { return }
            guard !Popup.shared.isOpen, !c.menuOpen, c.state.drag == nil, Arranger.shared.kind == nil, !Arranger.shared.editing, NSEvent.pressedMouseButtons == 0 else { return }
            self.show(c)
        }
    }
    func leave(_ c: DockController) { if owner === c { hide() } }

    private func show(_ c: DockController) {
        let (p, size) = Popup.make(.peek) { [weak self] in self?.fit($0) }
        p.ignoresMouseEvents = true; panel = p; fit(size)
        let goal = p.frame; p.alphaValue = 0
        if !Motion.reduced { p.setFrameOrigin(NSPoint(x: goal.minX, y: goal.minY - 6)) }
        p.orderFrontRegardless()
        NSAnimationContext.runAnimationGroup { a in
            a.duration = 0.18; a.timingFunction = CAMediaTimingFunction(name: .easeOut)
            p.animator().alphaValue = 1; p.animator().setFrameOrigin(goal.origin)
        }
    }
    private func fit(_ s: CGSize) {
        guard let p = panel, let c = owner, let at = c.slot(id: Self.slot), s.width > 10 else { return }
        let f = c.screen.frame, x = (c.panel.frame.minX + at.x + at.w / 2 - s.width / 2).clamped(f.minX + 8, f.maxX - s.width - 8)
        p.setFrame(NSRect(x: x, y: c.panel.frame.minY + DockController.margin + c.state.height + 12, width: s.width, height: s.height), display: true)
        p.invalidateShadow()
    }
    func hide(now: Bool = false) {
        turn += 1; owner = nil
        guard let p = panel else { return }
        panel = nil
        if now || Motion.reduced { p.orderOut(nil); p.close(); return }
        NSAnimationContext.runAnimationGroup({ $0.duration = 0.12; p.animator().alphaValue = 0 }) { p.orderOut(nil); p.close() }
    }
}

struct Mood: Seen {
    var seen: some View {
        let m = Music.shared, look = m.mood ?? m.source.flatMap { Player.url($0.id) }.flatMap { CoverLook.app($0.path)?.mood }
        ZStack {
            Color(hex: 0x1B1D24)
            if let look { Image(nsImage: look).resizable().interpolation(.high) }
            LinearGradient(colors: [.black.opacity(0), .black.opacity(0.28)], startPoint: .top, endPoint: .bottom)
        }
    }
}

struct CoverStage: Seen {
    var width: Double
    var tall = 158.0
    var seen: some View {
        let m = Music.shared
        ZStack {
            if let art = m.art {
                let px = Double(art.representations.map(\.pixelsWide).max() ?? 0), ratio = art.size.width / max(1, art.size.height), isWide = ratio > 1.3
                if isWide, px >= 320 {
                    Image(nsImage: art).resizable().interpolation(.high).scaledToFill().frame(width: width, height: tall).clipped()
                        .mask(LinearGradient(stops: [.init(color: .black, location: 0), .init(color: .black, location: 0.72), .init(color: .clear, location: 1)], startPoint: .top, endPoint: .bottom))
                } else {
                    let high = isWide ? min(tall - 36, (width - 72) / ratio) : tall - 28
                    Image(nsImage: art).resizable().interpolation(.high).scaledToFill().frame(width: high * max(1, min(ratio, 2.4)), height: high)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous)).shadow(color: .black.opacity(0.35), radius: 12, y: 6).padding(.top, 8)
                }
            } else if let b = m.source?.id, let u = Player.url(b) {
                Image(nsImage: Apps.shared.icon(u.path)).resizable().interpolation(.high).frame(width: 84, height: 84).shadow(color: .black.opacity(0.3), radius: 10, y: 5)
            } else {
                Image(systemName: "music.note").font(.system(size: 46, weight: .light)).foregroundStyle(.white.opacity(0.7))
            }
        }.frame(width: width, height: tall)
    }
}

struct TrackWords: Seen {
    var size = 15.0
    var seen: some View {
        let m = Music.shared
        VStack(alignment: .leading, spacing: 4) {
            Text(m.title).font(.system(size: size, weight: .semibold)).foregroundStyle(.white).lineLimit(2).fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 5) {
                if let s = m.source, let u = Player.url(s.id) { Image(nsImage: Apps.shared.icon(u.path)).resizable().frame(width: 15, height: 15) }
                Text([m.artist, m.source?.app].compactMap { $0 }.filter { !$0.isEmpty }.reduce(into: [String]()) { if !$0.contains($1) { $0.append($1) } }.joined(separator: ", "))
                    .font(.system(size: 12.5)).foregroundStyle(.white.opacity(0.8)).lineLimit(1)
            }
        }.frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct MusicPeek: Seen {
    static let width = 284.0
    var seen: some View {
        let m = Music.shared
        VStack(spacing: 0) {
            CoverStage(width: Self.width)
            VStack(spacing: 11) {
                TrackWords(size: 14)
                if m.duration > 0 {
                    TimelineView(.periodic(from: .now, by: 0.5)) { _ in
                        HStack(spacing: 9) {
                            Text(VN.clock(m.now))
                            GeometryReader { g in
                                Capsule().fill(.white.opacity(0.24)); Capsule().fill(m.hue ?? .white).frame(width: max(4, g.size.width * (m.now / m.duration).clamped(0, 1)))
                            }.frame(height: 4)
                            Text(VN.clock(m.duration))
                        }.font(.system(size: 11, weight: .medium)).monospacedDigit().foregroundStyle(.white.opacity(0.85))
                    }
                }
            }.padding(.horizontal, 16).padding(.top, 10).padding(.bottom, 15)
        }.frame(width: Self.width).background { Mood() }.environment(\.colorScheme, .dark)
    }
}

struct Scrubber: Seen {
    var width: Double
    @State var drag: Double?
    @State var over: Double?
    var seen: some View {
        let m = Music.shared
        TimelineView(.periodic(from: .now, by: 0.5)) { _ in
            let t = drag ?? m.now, part = (t / max(1, m.duration)).clamped(0, 1), isBusy = drag != nil || over != nil, high = isBusy ? 8.0 : 5.0
            VStack(spacing: 5) {
                ZStack(alignment: .leading) {
                    Capsule().fill(.white.opacity(0.24)).frame(height: high)
                    if let over, drag == nil { Capsule().fill(.white.opacity(0.22)).frame(width: max(high, over), height: high) }
                    Capsule().fill(m.hue ?? .white).frame(width: max(high, width * part), height: high)
                    Circle().fill(.white).frame(width: 14, height: 14).shadow(color: .black.opacity(0.35), radius: 3, y: 1)
                        .offset(x: (width * part - 7).clamped(0, width - 14)).scaleEffect(isBusy ? 1 : 0.01, anchor: UnitPoint(x: part, y: 0.5)).opacity(isBusy ? 1 : 0)
                }.frame(width: width, height: 20).contentShape(Rectangle())
                    .overlay(alignment: .topLeading) {
                        if let x = drag.map({ width * $0 / max(1, m.duration) }) ?? over {
                            Text(VN.clock(drag ?? x / width * m.duration)).font(.system(size: 11, weight: .semibold)).monospacedDigit().foregroundStyle(.black)
                                .padding(.horizontal, 7).padding(.vertical, 2.5).background(.white, in: Capsule()).fixedSize()
                                .frame(width: 60).offset(x: (x - 30).clamped(-4, width - 56), y: -19).allowsHitTesting(false)
                        }
                    }
                    .onContinuousHover { phase in if case .active(let p) = phase { over = p.x.clamped(0, width) } else { over = nil } }
                    .gesture(DragGesture(minimumDistance: 0).onChanged { drag = ($0.location.x / width).clamped(0, 1) * m.duration }
                        .onEnded { _ in if let drag { m.seek(drag) }; drag = nil })
                    .animation(Motion.reduced ? nil : .easeOut(duration: 0.14), value: isBusy)
                    .accessibilityElement().accessibilityLabel(tr("Vị trí đang phát", "Playback position")).accessibilityValue(VN.clock(t))
                    .accessibilityAdjustableAction { m.seek(m.now + ($0 == .increment ? 10 : -10)) }
                HStack { Text(VN.clock(t)); Spacer(); Text("-" + VN.clock(m.duration - t)) }
                    .font(.system(size: 11.5, weight: .medium)).monospacedDigit().foregroundStyle(.white.opacity(0.8))
            }
        }
    }
}

struct MusicPanel: Seen {
    static let width = 340.0
    @State private var showLyrics = false
    var seen: some View {
        let m = Music.shared
        if m.hasTrack { playing(m) } else { quiet }
    }
    private var quiet: some View {
        VStack(spacing: 10) {
            Image(systemName: "music.note.list").font(.system(size: 30, weight: .light)).foregroundStyle(Theme.dim)
            Text(tr("Chưa phát gì", "Nothing playing")).font(.system(size: 15, weight: .semibold))
            Text(tr("Mở nhạc, clip hay phim ở app bất kỳ, ảnh bìa và thanh tua sẽ hiện ở đây.", "Play a song, a clip or a film in any app. Its cover and seek bar show up here.")).font(.system(size: 13)).foregroundStyle(Theme.dim).multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
        }.padding(24).frame(width: 300)
    }
    private func playing(_ m: Music) -> some View {
        VStack(spacing: 0) {
            CoverStage(width: Self.width, tall: 190)
            VStack(spacing: 15) {
                HStack(alignment: .top, spacing: 10) {
                    TrackWords(size: 16)
                    button("arrow.up.forward.app", 15, tr("Mở \(m.source?.app ?? "")", "Open \(m.source?.app ?? "")")) { m.reveal(); Popup.shared.close() }.padding(.top, -6).padding(.trailing, -6)
                }
                if m.canSeek { Scrubber(width: Self.width - 40) }
                ZStack {
                    HStack(spacing: 10) {
                        if m.canGoBack { button("backward.end.fill", 16, tr("Bài trước", "Previous track")) { m.command("previous track") } }
                        if m.canSeek { button("gobackward.10", 18, tr("Lùi 10 giây", "Back 10 seconds")) { m.seek(m.now - 10) } }
                        Button { m.command("playpause") } label: {
                            Image(systemName: m.playing ? "pause.fill" : "play.fill").font(.system(size: 20, weight: .semibold)).foregroundStyle(.black).swapping().offset(x: m.playing ? 0 : 1.5)
                                .frame(width: 50, height: 50).background(.white, in: Circle())
                        }.buttonStyle(Press()).help(m.playing ? tr("Tạm dừng", "Pause") : tr("Phát", "Play")).accessibilityLabel(m.playing ? tr("Tạm dừng", "Pause") : tr("Phát", "Play"))
                        if m.canSeek { button("goforward.10", 18, tr("Tới 10 giây", "Forward 10 seconds")) { m.seek(m.now + 10) } }
                        if m.canSkip { button("forward.end.fill", 16, tr("Bài tiếp", "Next track")) { m.command("next track") } }
                    }
                    if m.hasLyrics { HStack { Spacer(); button(showLyrics ? "quote.bubble.fill" : "quote.bubble", 14, tr("Lời bài hát", "Lyrics")) { showLyrics.toggle(); if showLyrics { m.loadLyrics() } } }.padding(.trailing, -8) }
                }
                if !m.allowed, let s = m.source {
                    Button(m.hasLyrics ? tr("Cho phép Moshi Dock điều khiển \(s.name)", "Allow Moshi Dock to control \(s.name)") : tr("Cho phép đọc tên bài từ \(s.app)", "Allow reading the song title from \(s.app)")) { Script.permission(s.id, ask: true) { r in if r == 0 { m.refresh() } else { openPrivacy("Automation") } } }.controlSize(.large)
                }
                if showLyrics && m.hasLyrics {
                    if m.lyrics.isEmpty { Text(m.lyricState).font(.system(size: 13)).foregroundStyle(.white.opacity(0.8)).frame(height: 60).follow(m.title) { _ in m.loadLyrics() } }
                    else { LyricsView() }
                }
            }.padding(.horizontal, 20).padding(.top, 10).padding(.bottom, 18)
        }.frame(width: Self.width).background { Mood() }.environment(\.colorScheme, .dark)
    }
    private func button(_ s: String, _ size: Double, _ l: String, _ a: @escaping () -> Void) -> some View {
        Button(action: a) { Image(systemName: s).font(.system(size: size, weight: .medium)).foregroundStyle(.white).frame(width: 34, height: 34) }.buttonStyle(Ghost(pad: 3)).help(l).accessibilityLabel(l)
    }
}

struct Press: ButtonStyle {
    @State private var over = false
    func makeBody(configuration c: Configuration) -> some View {
        c.label.scaleEffect(Motion.reduced ? 1 : c.isPressed ? 0.93 : over ? 1.05 : 1).opacity(c.isPressed ? 0.85 : 1)
            .animation(.easeOut(duration: 0.13), value: c.isPressed).animation(.easeOut(duration: 0.13), value: over).onHover { over = $0 }
    }
}
