import SwiftUI

// Dock gồm ba cây giao diện xếp chồng: nền đứng yên, phần chuyển động, và biểu tượng.
// Tách ra để cảnh chạy 60 hình một giây mà không kéo theo cả hàng biểu tượng và tiện ích phải dò lại.

private extension View {
    /// Trượt lên xuống khi dock ẩn hiện, áp cho cả ba lớp như nhau.
    func onDock(_ s: DockState) -> some View {
        let th = Store.shared.theme
        return frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity, alignment: .topLeading).offset(y: (1 - s.reveal) * (s.height + 60)).opacity(s.reveal < 0.01 ? 0 : 1)
            .environment(\.colorScheme, th.scheme ?? (NSApp.effectiveAppearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua ? .dark : .light)).ignoresSafeArea()
    }
}

/// Nền dock, chỉ vẽ lại khi đổi cỡ hay đổi giao diện.
struct DockBack: Seen {
    var state: DockState
    var seen: some View {
        let th = Store.shared.theme
        ZStack(alignment: .topLeading) {
            Color.clear
            do {
                Scene(theme: th, w: max(1, state.total), h: state.height, k: state.k, x0: state.x0, still: true, air: Skies.shared.air(th.id)).offset(x: state.x0, y: DockController.windowH - DockController.margin - state.height - Scene.head * state.k)
            }
        }.onDock(state)
    }
}

struct DockLive: Seen {
    var state: DockState
    var seen: some View {
        let th = Store.shared.theme, k = state.k, p = Pets.shared, y = DockController.windowH - DockController.margin - state.height - Scene.head * k
        ZStack(alignment: .topLeading) {
            Color.clear
            if Scene.moves(th.id) {
                StageHost(spec: StageSpec(theme: th.id, radius: th.radius, width: state.restW, height: state.height, scale: k, rate: Store.shared.config.smooth.rate, air: Skies.shared.air(th.id)),
                          cars: Apps.shared.running.count, x: state.x0, y: y, width: state.total, run: state.run, low: Store.shared.config.rise == .bar || Store.shared.config.rise == .auto && state.under, touch: th.id == .beca ? (state.touch, state.pull) : nil)
            }
            if Touch.ids.contains(th.id), th.id != .beca { Touch(state: state, y: y, isLow: Store.shared.config.rise == .bar || Store.shared.config.rise == .auto && state.under) }
            if th.id == .dan {
                Capsule().fill(LinearGradient(colors: [Color(hex: 0xFFB36B), Color(hex: 0xF0701C), Color(hex: 0xFFB36B)], startPoint: .leading, endPoint: .trailing)).frame(width: max(1, state.total - 56 * k), height: 1.6 * k)
                    .shadow(color: Color(hex: 0xF0701C, 0.8), radius: 3 * k).opacity(Music.shared.playing ? 1 : 0).animation(.easeInOut(duration: 0.6), value: Music.shared.playing).offset(x: state.x0 + 28 * k, y: y + (Scene.head + 3.4) * k)
            }
            if !p.hidden { PetsView(state: state) }
        }.allowsHitTesting(false).onDock(state)
    }
}

struct PetsView: Seen {
    var state: DockState
    var seen: some View {
        let p = Pets.shared, n = state.frame, k = state.k
        ZStack(alignment: .topLeading) {
            if let egg = p.home.egg { let e = 30 * k * Store.shared.config.petSize; EggPortrait(egg: egg, size: e).offset(x: p.nest(state) - e / 2, y: DockController.windowH - p.ground(state) - e * 0.97) }
            ForEach(p.actors) { a in
                let z = p.scale(a, k), spot = p.place(a, state), x = n >= 0 ? spot.x - 100 * z : 0, y = DockController.windowH - spot.y - a.y - 104 * z
                PetSprite(pet: a, state: state).opacity(state.aloft == a.id || !state.primary && a.act == .held ? 0 : 1).offset(x: x, y: y)
            }
            if let g = p.game, let lead = p.actor(g.lead) { let spot = p.place(lead, state); ToyLayer(g: g, ground: spot.y, k: k).offset(x: spot.x - lead.x) }
        }
    }
}

/// Hàng biểu tượng, tiện ích và nhãn. Nằm trên thú: biểu tượng phồng lên thì che chân thú, thú không đè lên app.
struct DockView: Seen {
    var state: DockState
    private let H = DockController.windowH, M = DockController.margin

    var seen: some View {
        let th = Store.shared.theme
        ZStack(alignment: .topLeading) {
            Color.clear
            ForEach(state.slots) { s in
                let q = state.slips[s.id] ?? Slip()
                SlotView(slot: s, state: state, theme: th)
                    .frame(width: s.w, height: H - M, alignment: .bottom)
                    .scaleEffect(x: q.sx, y: q.sy, anchor: .bottom).rotationEffect(.degrees(q.tilt), anchor: UnitPoint(x: 0.5, y: 0.86))
                    .offset(x: s.x + q.x, y: -q.lift * state.k)
                    .transition(.opacity)
            }
            ForEach(state.gone) { a in
                SlotView(slot: a.slot, state: state, theme: th).frame(width: a.slot.w, height: H - M, alignment: .bottom)
                    .scaleEffect(0.4 + 0.6 * a.u, anchor: .bottom).opacity(a.u).offset(x: a.slot.x).id("gone" + a.id)
            }
            if state.petHover != nil, !state.quiet { PetName(state: state) }
            if let a = state.ghost {
                Image(nsImage: Apps.shared.icon(a.path)).resizable().interpolation(.high)
                    .frame(width: a.size, height: a.size).shadow(color: .black.opacity(a.mode == .held ? 0.35 : 0.2), radius: a.mode == .held ? 9 : 4, y: a.mode == .held ? 6 : 2)
                    .rotationEffect(.degrees(a.tilt)).opacity(a.alpha * (state.drag?.off == true ? 0.6 : 1)).position(x: a.x, y: H - a.y)
                if state.drag?.off == true { Label1(text: tr("Bỏ khỏi Dock", "Remove from Dock")).fixedSize().position(x: Label1.inside(state.wide, tr("Bỏ khỏi Dock", "Remove from Dock"), a.x), y: H - a.y - a.size / 2 - 20) }
            } else if let d = state.drag {        // máy bật Giảm chuyển động
                VStack(spacing: 6) {
                    if d.off { Label1(text: tr("Bỏ khỏi Dock", "Remove from Dock")) }
                    Image(nsImage: Apps.shared.icon(d.path)).resizable().frame(width: 58, height: 58).opacity(d.off ? 0.6 : 1)
                }.fixedSize().position(x: d.at.x, y: H - d.at.y - (d.off ? 14 : 0))
            } else if let h = state.hovered, !state.quiet, state.peeking != h, let s = state.slots.first(where: { $0.id == h }), let t = label(s.item) {
                Label1(text: t).fixedSize().position(x: Label1.inside(state.wide, t, s.x + s.w / 2), y: H - M - max(state.height, s.icon + 12) - 22)
            }
        }.onDock(state)
    }
    private func label(_ i: DockItem) -> String? {
        switch i {
        case .app(let p): !Store.shared.config.showLabels ? nil : [Apps.shared.name(p), Apps.shared.news(p) ?? (state.bare == "a:" + p && Apps.shared.info(p) != nil ? tr("chưa mở cửa sổ nào", "no open windows") : nil)].compactMap { $0 }.joined(separator: ", ")
        case .folder(let p): Store.shared.config.showLabels ? Apps.shared.name(p) : nil
        case .trash: Store.shared.config.showLabels ? tr("Thùng rác", "Trash") : nil
        case .workspace: Store.shared.ws.name
        default: nil
        }
    }
}

/// Tên và tâm trạng con thú đang rê chuột, đi theo nó.
struct PetName: Seen {
    var state: DockState
    var seen: some View {
        if let id = state.petHover, state.frame >= 0, let a = Pets.shared.actor(id), let d = Pets.shared.data(id) { let t = "\(d.name): \((Pets.shared.mood[id] ?? "").lowercased())"; Label1(text: t).fixedSize().position(x: Label1.inside(state.wide, t, a.x), y: DockController.windowH - a.ground - a.y - 62 * Pets.shared.scale(a, state.k)) }
    }
}

struct Label1: Seen {
    var text: String
    static func inside(_ wide: Double, _ text: String, _ center: Double) -> Double {
        let half = (text as NSString).size(withAttributes: [.font: NSFont.systemFont(ofSize: 12.5, weight: .medium)]).width / 2 + 17
        return wide > half * 2 ? center.clamped(half, wide - half) : center
    }
    var seen: some View {
        Text(text).font(.system(size: 12.5, weight: .medium)).foregroundStyle(.white).lineLimit(1)
            .padding(.horizontal, 11).padding(.vertical, 5)
            .background(Color(hex: 0x17181B, 0.94), in: Capsule())
    }
}



struct SlotView: Seen {
    var slot: Slot; var state: DockState; var theme: Theme
    private var bottomPad: Double { 12 * state.k }

    var seen: some View {
        switch slot.item {
        case .sep:
            Rectangle().fill(theme.separator).frame(width: 1, height: state.height * 0.5).padding(.bottom, state.height * 0.25)
        case .workspace:
            SpaceMark(symbol: Store.shared.ws.symbol, theme: theme, side: slot.icon * 0.8, isLit: state.hovered == slot.id || state.isSpaceOpen).padding(.bottom, bottomPad + slot.icon * 0.1)
        case .widget(let k):
            let q = state.k * Store.shared.config.iconSize / 46, a = Arranger.shared, held = a.kind == k, rim = RoundedRectangle(cornerRadius: theme.tileRadius * q * WidgetKind.snug, style: .continuous)
            WidgetTile(kind: k, theme: theme, k: q, span: Store.shared.ws.span(k), hovered: state.hovered == slot.id).opacity(held ? 0 : 1)
                .overlay { if held { rim.strokeBorder(theme.ink.opacity(0.75), style: StrokeStyle(lineWidth: 1.6, dash: [5, 4])).background(theme.ink.opacity(0.1), in: rim) } }
                .overlay(alignment: .topLeading) { if a.editing && a.kind == nil { Image(systemName: "minus").font(.system(size: 9, weight: .heavy)).foregroundStyle(.white).frame(width: 18, height: 18).background(Color(hex: 0x3A3C41), in: Circle()).overlay(Circle().strokeBorder(.white.opacity(0.85), lineWidth: 1.2)).offset(x: -5, y: -5) } }
                .frame(width: slot.w - 6 * state.k, height: WidgetKind.tall * q)
                .padding(.bottom, bottomPad + (46 - WidgetKind.tall) / 2 * q)
        case .app(let p):
            icon(Apps.shared.icon(p), dim: Apps.shared.info(p)?.hidden == true)
                .overlay(alignment: .topTrailing) { if let b = Apps.shared.badges[p] { badge(b) } }
                .opacity(state.drag?.path == p || (state.ghost?.path == p && state.ghost?.mode == .landing) ? 0.001 : 1)
                .overlay(alignment: .bottom) {
                    if let r = Apps.shared.info(p) {
                        let front = r.pid == Apps.shared.frontPID, dot = max(4 * state.k, min(3, 8 * state.k))
                        DockShape(radius: dot / 2).fill(front ? theme.accent : theme.ink.opacity(0.75))
                            .frame(width: front ? dot * 3 : dot, height: dot).padding(.bottom, 4 * state.k)
                            .animation(.snappy(duration: 0.25), value: front)
                    }
                }
        case .folder(let p): icon(Apps.shared.icon(p), dim: false)
        case .trash: icon(Trash.shared.full ? Trash.shared.filled : Trash.shared.empty, dim: false)
                .background(alignment: .bottom) { if theme.busy { RoundedRectangle(cornerRadius: theme.tileRadius * state.k, style: .continuous).fill(theme.tile.fill).frame(width: slot.icon + 4 * state.k, height: slot.icon + 4 * state.k).padding(.bottom, bottomPad - 2 * state.k) } }
        }
    }
    private func icon(_ i: NSImage, dim: Bool) -> some View {
        Image(nsImage: i).resizable().interpolation(.high)
            .frame(width: slot.icon, height: slot.icon)
            .scaleEffect(state.dropOn == slot.id ? 1.14 : 1, anchor: .bottom)
            .opacity(dim ? 0.5 : 1).grayscale(theme.id == .thanchi && state.hovered != slot.id ? 0.92 : 0).animation(.easeOut(duration: 0.2), value: theme.id == .thanchi && state.hovered == slot.id)
            .padding(.bottom, bottomPad + (state.bounce[slot.id] ?? 0))
    }
    private func badge(_ t: String) -> some View {
        let size = max(slot.icon / 46, min(1, slot.icon / 32))
        return Badge(text: t, size: size).offset(x: 2 * size, y: -1 * size)
    }
}

struct Badge: View {
    var text: String; var size: Double
    static func short(_ t: String) -> String {
        guard let first = t.first(where: \.isNumber), first.isASCII else { return "" }
        let digits = t.filter(\.isNumber)
        return digits.count > 2 ? "99+" : t.count > 4 ? digits : t
    }
    var body: some View {
        let label = Self.short(text), high = (label.isEmpty ? 10.5 : 16) * size
        Text(label).font(.system(size: 10.5 * size, weight: .semibold, design: .rounded)).monospacedDigit().foregroundStyle(.white)
            .padding(.horizontal, label.count > 1 ? 4.5 * size : 0).frame(minWidth: high).frame(height: high).fixedSize()
            .background(LinearGradient(colors: [Color(hex: 0xFF7468), Color(hex: 0xE8392F)], startPoint: .top, endPoint: .bottom), in: Capsule())
            .padding(1.1 * size).background(.white, in: Capsule()).compositingGroup()
            .shadow(color: .black.opacity(0.24), radius: 1.5 * size, y: 0.8 * size)
    }
}

struct SpaceMark: Seen {
    var symbol: String; var theme: Theme; var side: Double; var isLit: Bool
    var seen: some View {
        let shape = RoundedRectangle(cornerRadius: side * 0.26, style: .continuous), ink = theme.busy ? theme.tile.ink : theme.ink
        Image(systemName: symbol).font(.system(size: side * 0.4, weight: .medium)).foregroundStyle(ink.opacity(isLit ? 1 : 0.86))
            .frame(width: side, height: side)
            .background { if theme.busy { shape.fill(theme.tile.fill) } }
            .background(ink.opacity(isLit ? 0.13 : 0), in: shape)
            .overlay { shape.strokeBorder(ink.opacity(isLit ? 0.2 : theme.busy ? 0.1 : 0), lineWidth: 0.8) }
            .animation(.easeOut(duration: 0.16), value: isLit)
    }
}

// MARK: - Tiện ích trên dock

struct WidgetTile: Seen {
    var kind: WidgetKind; var theme: Theme; var unit: Double; var span: Int; var hovered: Bool
    init(kind: WidgetKind, theme: Theme, k: Double, span: Int = 0, hovered: Bool = false) { self.kind = kind; self.theme = theme; unit = k; self.span = span; self.hovered = hovered }
    var k: Double { unit * WidgetKind.snug }
    func f(_ s: Double, _ w: Font.Weight = .medium) -> Font { .system(size: s * unit * 0.85, weight: w == .bold ? .semibold : w == .semibold ? .medium : .regular) }

    var seen: some View {
        sized.foregroundStyle(look.ink).lineLimit(1)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background { TileBack(theme: theme, look: look, kind: kind, k: k, hovered: hovered) }
            .contentShape(Rectangle())
    }

    var look: TileLook { theme.look(kind) }
    var hot: Color { theme.id == .tet ? look.ink : theme.tileAccent }

    @ViewBuilder var content: some View {
        switch kind {
        case .music:
            let m = Music.shared
            HStack(spacing: 8 * k) {
                ArtView(size: 40 * k, radius: (theme.tileRadius - 6) * k)
                VStack(alignment: .leading, spacing: 1 * k) {
                    Text(m.hasTrack ? m.title : tr("Nhạc", "Music")).font(f(12.5, .semibold))
                    TimelineView(.periodic(from: .now, by: m.artist.isEmpty && m.playing ? 20 : 3600)) { _ in
                        Text(m.hasTrack ? m.under : tr("Chưa phát", "Not playing")).font(f(11)).foregroundStyle(look.sub)
                    }
                }.frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: m.playing ? "pause.fill" : "play.fill").font(.system(size: 14 * k)).frame(width: 18 * k)
                    .swapping()
            }.padding(.leading, 6 * k).padding(.trailing, 8 * k)
        case .calendar:
            TimelineView(.everyMinute) { t in
                let c = Calendar.current.dateComponents([.day, .weekday], from: t.date), a = Agenda.shared
                HStack(spacing: 9 * k) {
                    VStack(spacing: -1 * k) {
                        Text(VN.weekday(c.weekday!)).font(f(a.granted ? 9 : 10, .bold)).foregroundStyle(hot)
                        Text("\(c.day!)").font(f(a.granted ? 18 : 21, .semibold)).monospacedDigit()
                        if a.granted { let l = Agenda.lunarDay(t.date); Text("\(l.day)/\(l.month)").font(f(9, .medium)).foregroundStyle(look.sub).monospacedDigit() }
                    }.frame(width: 32 * k)
                    VStack(alignment: .leading, spacing: 1 * k) {
                        if !a.granted { let l = Agenda.lunarDay(t.date); Text(Agenda.lunarNote(t.date) ?? tr("Âm lịch", "Lunar date")).font(f(12.5, .semibold)); Text(tr("\(l.day) tháng \(l.month)", "Day \(l.day), month \(l.month)")).font(f(11)).foregroundStyle(look.sub) }
                        else if let n = a.next { Text(n.title).font(f(12.5, .semibold)); Text(VN.when(n)).font(f(11)).foregroundStyle(look.sub) }
                        else { Text(tr("Không có lịch", "No events")).font(f(12.5, .semibold)); Text(Agenda.lunarNote(t.date) ?? tr("14 ngày tới trống", "Next 14 days free")).font(f(11)).foregroundStyle(look.sub) }
                    }.frame(maxWidth: .infinity, alignment: .leading)
                }.padding(.horizontal, 9 * k)
            }
        case .clock:
            TimelineView(.everyMinute) { t in
                let c = Calendar.current.dateComponents([.day, .month], from: t.date)
                VStack(spacing: 0) {
                    Text(VN.time(t.date)).font(f(22, .semibold)).monospacedDigit()
                    Text("\(c.day!)/\(c.month!) · \(Agenda.lunarShort(t.date))").font(f(11)).foregroundStyle(look.sub).minimumScaleFactor(0.8)
                }
            }
        case .weather:
            let w = Weather.shared
            VStack(spacing: 1 * k) {
                HStack(spacing: 5 * k) {
                    Image(systemName: Weather.symbol(w.code, w.night)).symbolRenderingMode(sky).font(.system(size: 16 * k))
                    Text(w.temp.map { "\(Int($0.rounded()))°" } ?? "--").font(f(20, .semibold)).monospacedDigit()
                }
                Text(w.failed ? tr("Mất kết nối", "Offline") : w.temp == nil ? tr("Đang tải", "Loading") : Weather.text(w.code)).font(f(11)).foregroundStyle(look.sub)
            }.padding(.horizontal, 6 * k)
        case .quota: quota
        case .system:
            let s = SystemStats.shared
            VStack(spacing: 5 * k) {
                bar("CPU", s.cpu); bar("RAM", s.memUsed / s.memTotal)
            }.padding(.horizontal, 10 * k)
        case .focus:
            TimelineView(.periodic(from: .now, by: Focus.shared.end != nil ? 1 : 60)) { _ in
                let x = Focus.shared
                VStack(spacing: 0) {
                    Text(VN.clock(x.left)).font(f(20, .semibold)).monospacedDigit()
                    Text(x.paused != nil ? tr("Tạm dừng", "Pause") : x.end != nil ? tr("Đang chạy", "Running") : x.done ? tr("Xong phiên", "Done") : tr("Tập trung", "Focus")).font(f(11)).foregroundStyle(x.end != nil || x.done ? hot : look.sub)
                }
            }
        case .voice:
            let v = Voice.shared
            action(v.since, tr("Ghi âm", "Voice"), tr("Micro", "Mic"), tr("Đang ghi", "Recording"), v.on ? "stop.fill" : "mic.fill", v.on)
        case .capture:
            let c = Capture.shared
            action(c.since, tr("Màn hình", "Screen"), c.starting ? tr("Chờ chút", "One moment") : tr("Chụp, quay", "Shoot, record"), tr("Đang quay", "Recording"), c.on ? "stop.fill" : "camera.fill", c.on)
        case .pet:
            let p = Pets.shared, d = p.current
            if p.list.count > 1 { family(p.list.count == 2 ? 40 : 34, p.list.count == 2 ? -2 : -9) } else { HStack(spacing: 3 * k) {
                if let d { PetPortrait(d, size: 42 * k).frame(width: 46 * k) } else { Image(systemName: "pawprint.fill").font(.system(size: 20 * k)).frame(width: 40 * k) }
                VStack(alignment: .leading, spacing: 1 * k) { Text(d?.name ?? tr("Thú nuôi", "Pet")).font(f(12.5, .semibold)); Text(d.map { p.mood[$0.id] ?? "" } ?? tr("Nhận nuôi", "Adopt")).font(f(11)).foregroundStyle(look.sub) }.frame(maxWidth: .infinity, alignment: .leading).minimumScaleFactor(0.7)
            }.padding(.horizontal, 5 * k) }
        case .clipboard:
            VStack(spacing: 2 * k) {
                Image(systemName: "doc.on.clipboard").font(.system(size: 17 * k, weight: .medium))
                Text("\(Clipboard.shared.clips.count)").font(f(11)).monospacedDigit().foregroundStyle(look.sub)
            }
        }
    }
    private func action(_ since: Date?, _ t: String, _ sub: String, _ live: String, _ icon: String, _ on: Bool) -> some View {
        HStack(spacing: 4 * k) {
            VStack(alignment: .leading, spacing: 1 * k) {
                if let since { TimelineView(.periodic(from: since, by: 1)) { x in Text(VN.clock(x.date.timeIntervalSince(since))).font(f(15, .semibold)).monospacedDigit() } } else { Text(t).font(f(12.5, .semibold)) }
                if since != nil, icon == "stop.fill", t == tr("Ghi âm", "Voice") { Bars(levels: Array(Voice.shared.levels.suffix(14)), color: Theme.rec).frame(height: 13 * k) }
                else { Text(since == nil ? sub : live).font(f(11)).foregroundStyle(look.sub) }
            }.frame(maxWidth: .infinity, alignment: .leading).minimumScaleFactor(0.75)
            Image(systemName: icon).font(.system(size: 12 * k, weight: .semibold)).foregroundStyle(on ? .white : look.ink)
                .frame(width: 27 * k, height: 27 * k).background(on ? Theme.rec : look.ink.opacity(0.16), in: Circle())
        }.padding(.leading, 9 * k).padding(.trailing, 7 * k)
    }
    private func bar(_ n: String, _ v: Double) -> some View {
        HStack(spacing: 6 * k) {
            Text(n).font(f(10, .semibold)).foregroundStyle(look.sub).fixedSize().frame(width: 27 * k, alignment: .leading)
            GeometryReader { g in ZStack(alignment: .leading) { Capsule().fill(look.ink.opacity(0.18)); Capsule().fill(v > 0.85 ? Color(hex: 0xFF6A4D) : hot).frame(width: max(4 * k, g.size.width * v.clamped(0, 1))) } }.frame(height: 5 * k)
            Text("\(Int(v * 100))").font(f(10.5, .semibold)).monospacedDigit().frame(width: 19 * k, alignment: .trailing)
        }
    }
}

struct ArtView: Seen {
    var size: Double; var radius: Double
    var seen: some View {
        let m = Music.shared, s = RoundedRectangle(cornerRadius: max(3, radius), style: .continuous)
        Group {
            if let a = m.art { Image(nsImage: a).resizable().scaledToFill() }
            else if m.hasTrack, let b = m.source?.id, let u = Player.url(b) { Image(nsImage: Apps.shared.icon(u.path)).resizable().padding(size * 0.08) }
            else { ZStack { s.fill(.primary.opacity(0.12)); Image(systemName: "music.note").font(.system(size: size * 0.42)) } }
        }.frame(width: size, height: size).clipShape(s)
    }
}

struct TileBack: Seen {
    var theme: Theme; var look: TileLook; var kind: WidgetKind; var k: Double; var hovered: Bool
    var seen: some View {
        let s = DockShape(radius: theme.tileRadius * k)
        s.fill(look.fill).overlay(s.fill(look.ink.opacity(hovered ? 0.09 : 0)))
            .overlay { s.strokeBorder(look.line, lineWidth: theme.id == .caphe && kind == .clock ? 1.6 * k : 0.8) }
            .overlay {
                switch theme.id {
                case .tet: // nắp bao lì xì
                    GeometryReader { g in Path { p in p.move(to: CGPoint(x: 0, y: 1)); p.addQuadCurve(to: CGPoint(x: g.size.width, y: 1), control: CGPoint(x: g.size.width / 2, y: 17 * k)) }.stroke(look.line.opacity(0.45), lineWidth: 1) }.clipShape(s)
                default: EmptyView()
                }
            }
    }
}
