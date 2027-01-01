import SwiftUI

/// Cỡ thẻ tính theo ô lưới: dock cao một ô, thẻ rộng từ một tới bốn ô.
extension WidgetKind {
    static let cell = 44.0, gap = 5.0, tall = 42.0, snug = 0.8
    static func width(_ n: Int) -> Double { cell * Double(n) + gap * Double(n - 1) }
    /// Cỡ mặc định, gần với cỡ của bản trước.
    var natural: Int { switch self { case .music, .calendar: 3; case .clipboard: 1; default: 2 } }
    var sizes: ClosedRange<Int> { switch self { case .music, .calendar, .weather, .system, .quota: 1...4; default: 1...3 } }
    func note(_ n: Int) -> String {
        switch (self, n) {
        case (.music, 1): tr("Bìa đĩa", "Cover"); case (.music, 2): tr("Bìa đĩa và nút phát", "Cover and play button"); case (.music, 3): tr("Bìa đĩa, tên bài", "Cover, title"); case (.music, _): tr("Tên bài, nút tới và lui", "Title, next and previous")
        case (.calendar, 1): tr("Ngày hôm nay", "Today's date"); case (.calendar, 2): tr("Ngày và âm lịch", "Date and lunar date"); case (.calendar, 3): tr("Sự kiện kế tiếp", "Next event"); case (.calendar, _): tr("Cả tuần này", "The whole week")
        case (.clock, 1): tr("Mặt kim", "Clock face"); case (.clock, 2): tr("Giờ và ngày", "Time and date"); case (.clock, _): tr("Giờ và hai thành phố", "Time and two cities")
        case (.weather, 1): tr("Nhiệt độ", "Temperature"); case (.weather, 2): tr("Nhiệt độ, trạng thái trời", "Temperature, conditions"); case (.weather, 3): tr("Cao thấp trong ngày", "High and low today"); case (.weather, _): tr("Năm giờ tới", "Next five hours")
        case (.system, 1): "CPU"; case (.system, 2): tr("CPU và bộ nhớ", "CPU and memory"); case (.system, 3): tr("CPU, bộ nhớ, ổ đĩa", "CPU, memory, disk"); case (.system, _): tr("Biểu đồ CPU", "CPU chart")
        case (.focus, 1): tr("Vòng đếm", "Countdown ring"); case (.focus, 2): tr("Giờ còn lại", "Time left"); case (.focus, _): tr("Giờ còn lại, nút chạy", "Time left, start button")
        case (.clipboard, 1): tr("Số mục đã chép", "Number of items"); case (.clipboard, 2): tr("Số mục, có nhãn", "Number of items, with label"); case (.clipboard, _): tr("Mục chép gần nhất", "Latest item")
        case (.voice, 1): tr("Nút micro", "Mic button"); case (.voice, 2): tr("Nút ghi, thời gian", "Record button, time"); case (.voice, _): tr("Nút ghi, sóng âm", "Record button, sound wave")
        case (.capture, 1): tr("Nút máy ảnh", "Camera button"); case (.capture, 2): tr("Chụp vùng", "Capture area"); case (.capture, _): tr("Chụp vùng, cả màn hình, quay", "Area, full screen, record")
        case (.quota, 1): tr("Vòng ngoài Claude, vòng trong Codex", "Outer ring Claude, inner ring Codex"); case (.quota, 2): tr("Hai vòng phần trăm", "Two percent rings"); case (.quota, 3): tr("Hai thanh phần trăm", "Two percent bars"); case (.quota, _): tr("Phần trăm, giờ làm mới", "Percent, reset time")
        case (.pet, 1): tr("Chân dung", "Portrait"); case (.pet, 2): tr("Tên, tâm trạng", "Name, mood"); case (.pet, _): tr("Tâm trạng, độ no, độ vui", "Mood, fullness, joy")
        }
    }
    /// Nút nằm trong thẻ, tính từ mép phải.
    func press(_ n: Int, fromRight edge: Double) -> (() -> Void)? {
        let r = edge / Self.snug
        switch self {
        case .music:
            if n == 2 || n == 4 {
                if !Music.shared.canSkip { return r < 38 ? { Music.shared.command("playpause") } : nil }
                if r < 34 { return { Music.shared.command("next track") } }
                if r < 62 { return { Music.shared.command("playpause") } }
                if n == 4 && r < 92 { return { Music.shared.command("previous track") } }
            } else if n == 3 && r < 38 { return { Music.shared.command("playpause") } }
        case .voice: if Voice.shared.on || n > 1 && r < 40 { return { Voice.shared.toggle() } }
        case .capture:
            if Capture.shared.on { return { Capture.shared.stop() } }
            if n == 2 && r < 40 { return { Capture.shared.shot(.region) } }
            if n == 3 { if r < 38 { return { Capture.shared.record(.region) } }; if r < 68 { return { Capture.shared.shot(.full) } }; if r < 98 { return { Capture.shared.shot(.region) } } }
        case .focus: if n == 3 && r < 40 { return { Focus.shared.toggle() } }
        default: break
        }
        return nil
    }
}

extension Workspace {
    func span(_ k: WidgetKind) -> Int { min(max(spans?[k.rawValue] ?? k.natural, k.sizes.lowerBound), k.sizes.upperBound) }
    mutating func setSpan(_ k: WidgetKind, _ n: Int) { var s = spans ?? [:]; s[k.rawValue] = n; spans = s }
}

struct Ring: Seen {
    var v: Double; var color: Color; var base: Color; var w: Double
    var seen: some View { ZStack { Circle().stroke(base, lineWidth: w); Circle().trim(from: 0, to: v.clamped(0.001, 1)).stroke(color, style: StrokeStyle(lineWidth: w, lineCap: .round)).rotationEffect(.degrees(-90)) }.padding(w / 2) }
}

extension WidgetTile {
    var sky: SymbolRenderingMode { theme.id == .muc || theme.scene && theme.scheme == .dark && theme.id != .caphe && theme.id != .giangsinh ? .multicolor : .monochrome }
    private func two(_ a: String, _ b: String) -> some View {
        VStack(alignment: .leading, spacing: 1 * k) { Text(a).font(f(12.5, .semibold)); Text(b).font(f(11)).foregroundStyle(look.sub) }.minimumScaleFactor(0.75)
    }
    private func round(_ i: String, on: Bool = false, _ d: Double = 27) -> some View {
        Image(systemName: i).font(.system(size: d * 0.44 * k, weight: .semibold)).foregroundStyle(on ? .white : look.ink).frame(width: d * k, height: d * k).background(on ? Theme.rec : look.ink.opacity(0.16), in: Circle())
    }
    private func plain(_ i: String) -> some View { Image(systemName: i).font(.system(size: 13 * k)).frame(width: 28 * k).swapping() }
    private func gauge(_ n: String, _ v: Double) -> some View {
        ZStack {
            Ring(v: v, color: v > 0.85 ? Color(hex: 0xFF6A4D) : hot == .clear ? look.ink : hot, base: look.ink.opacity(0.18), w: 4 * k)
            VStack(spacing: -1 * k) { Text("\(Int(v * 100))").font(f(12.5, .semibold)).monospacedDigit(); Text(n).font(f(8, .semibold)).foregroundStyle(look.sub) }
        }.frame(width: 43 * k, height: 43 * k)
    }

    /// Cỡ nào có cách bày riêng thì ở đây, còn lại dùng bản gốc.
    @ViewBuilder var sized: some View {
        switch (kind, span) {
        case (.music, 1):
            ArtView(size: 42 * k, radius: (theme.tileRadius - 5) * k).overlay(alignment: .bottomTrailing) {
                if Music.shared.playing { Image(systemName: "waveform").font(.system(size: 9 * k, weight: .bold)).foregroundStyle(.white).padding(3 * k).background(.black.opacity(0.7), in: Circle()).offset(x: 2 * k, y: 2 * k) }
            }
        case (.music, 2):
            HStack(spacing: 0) { ArtView(size: 40 * k, radius: (theme.tileRadius - 6) * k); Spacer(minLength: 0); plain(Music.shared.playing ? "pause.fill" : "play.fill"); if Music.shared.canSkip { plain("forward.fill") } }.padding(.leading, 6 * k).padding(.trailing, 3 * k)
        case (.music, 4):
            let m = Music.shared
            HStack(spacing: 8 * k) {
                ArtView(size: 40 * k, radius: (theme.tileRadius - 6) * k)
                TimelineView(.periodic(from: .now, by: m.artist.isEmpty && m.playing ? 20 : 3600)) { _ in
                    two(m.hasTrack ? m.title : tr("Nhạc", "Music"), m.hasTrack ? m.under : tr("Chưa phát", "Not playing")).frame(maxWidth: .infinity, alignment: .leading)
                }
                HStack(spacing: 0) { if m.canSkip { plain("backward.fill") }; plain(m.playing ? "pause.fill" : "play.fill"); if m.canSkip { plain("forward.fill") } }
            }.padding(.leading, 6 * k).padding(.trailing, 3 * k)
        case (.calendar, 1):
            TimelineView(.everyMinute) { t in
                let c = Calendar.current.dateComponents([.day, .weekday], from: t.date)
                VStack(spacing: -1 * k) { Text(VN.weekday(c.weekday!)).font(f(10.5, .bold)).foregroundStyle(hot == .clear ? look.sub : hot); Text("\(c.day!)").font(f(24, .semibold)).monospacedDigit() }
            }
        case (.calendar, 2):
            TimelineView(.everyMinute) { t in
                let c = Calendar.current.dateComponents([.day, .month, .weekday], from: t.date), l = Agenda.lunarDay(t.date)
                HStack(spacing: 9 * k) { Text("\(c.day!)").font(f(27, .semibold)).monospacedDigit(); two(tr("\(VN.weekday(c.weekday!)), Th \(c.month!)", "\(VN.weekday(c.weekday!)), \(VN.monthLong(c.month!).prefix(3))"), Agenda.lunarNote(t.date) ?? tr("Âm \(l.day)/\(l.month)", "Lunar \(l.day)/\(l.month)")) }.padding(.horizontal, 8 * k)
            }
        case (.calendar, 4):
            TimelineView(.everyMinute) { t in
                let cal = Calendar.current, w = (cal.component(.weekday, from: t.date) + 5) % 7
                HStack(spacing: 0) { ForEach(0..<7, id: \.self) { i in
                    let d = cal.date(byAdding: .day, value: i - w, to: t.date)!, on = i == w
                    VStack(spacing: 0) {
                        Text(VN.weekday(cal.component(.weekday, from: d))).font(f(9, .semibold)).foregroundStyle(look.sub)
                        Text("\(cal.component(.day, from: d))").font(f(13.5, on ? .bold : .medium)).monospacedDigit().frame(width: 24 * k, height: 18 * k).background(look.ink.opacity(on ? 0.2 : 0), in: Capsule())
                        let l = Agenda.lunarDay(d); Text(l.day == 1 ? "1/\(l.month)" : "\(l.day)").font(f(8.5, l.day == 1 || l.day == 15 ? .bold : .regular)).foregroundStyle(look.sub).monospacedDigit()
                    }.frame(maxWidth: .infinity)
                } }.padding(.horizontal, 6 * k)
            }
        case (.clock, 1):
            TimelineView(.everyMinute) { t in
                let c = Calendar.current.dateComponents([.hour, .minute], from: t.date), ink = look.ink, sub = look.sub, h = hot == .clear ? look.ink : hot
                Canvas { g, s in
                    let o = CGPoint(x: s.width / 2, y: s.height / 2), r = s.width / 2 - 1
                    func at(_ a: Double, _ q: Double) -> CGPoint { CGPoint(x: o.x + sin(a) * q, y: o.y - cos(a) * q) }
                    func hand(_ a: Double, _ q: Double, _ w: Double, _ c: Color) { g.stroke(Path { $0.move(to: at(a + .pi, r * 0.12)); $0.addLine(to: at(a, q)) }, with: .color(c), style: StrokeStyle(lineWidth: w, lineCap: .round)) }
                    g.fill(Path(ellipseIn: CGRect(x: o.x - r, y: o.y - r, width: r * 2, height: r * 2)), with: .color(ink.opacity(0.1)))
                    for i in 0..<12 { let a = Double(i) * .pi / 6; g.stroke(Path { $0.move(to: at(a, r * (i % 3 == 0 ? 0.76 : 0.85))); $0.addLine(to: at(a, r * 0.93)) }, with: .color(i % 3 == 0 ? ink : sub.opacity(0.7)), lineWidth: (i % 3 == 0 ? 1.8 : 1) * k) }
                    let m = Double(c.minute!) / 60; hand((Double(c.hour! % 12) + m) * .pi / 6, r * 0.5, 3 * k, ink); hand(m * 2 * .pi, r * 0.76, 2.2 * k, h)
                    g.fill(Path(ellipseIn: CGRect(x: o.x - 2.2 * k, y: o.y - 2.2 * k, width: 4.4 * k, height: 4.4 * k)), with: .color(ink))
                }.frame(width: 44 * k, height: 44 * k)
            }
        case (.clock, 3):
            TimelineView(.everyMinute) { t in
                let c = Calendar.current.dateComponents([.day, .month, .weekday], from: t.date)
                HStack(spacing: 10 * k) {
                    VStack(spacing: 0) { Text(VN.time(t.date)).font(f(18, .semibold)).monospacedDigit(); Text("\(VN.weekday(c.weekday!)), \(c.day!)/\(c.month!)").font(f(9.5)); Text(Agenda.lunarShort(t.date)).font(f(9.5)).foregroundStyle(look.sub) }.fixedSize()
                    Rectangle().fill(look.ink.opacity(0.16)).frame(width: 1, height: 30 * k)
                    VStack(alignment: .leading, spacing: 3 * k) { ForEach(Array(Store.shared.config.worldClocks.prefix(2)), id: \.self) { z in
                        HStack(spacing: 4 * k) { Text(ClockPanel.name(z)).foregroundStyle(look.sub).frame(maxWidth: .infinity, alignment: .leading); Text(Self.zoned(t.date, z)).monospacedDigit().fontWeight(.semibold).fixedSize() }.font(f(11))
                    } }.minimumScaleFactor(0.8)
                }.padding(.horizontal, 9 * k)
            }
        case (.weather, 1):
            let w = Weather.shared
            VStack(spacing: 1 * k) { Image(systemName: Weather.symbol(w.code, w.night)).symbolRenderingMode(sky).font(.system(size: 17 * k)).frame(height: 20 * k); Text(w.temp.map { "\(Int($0.rounded()))°" } ?? "--").font(f(15, .semibold)).monospacedDigit() }
        case (.weather, 3):
            let w = Weather.shared, d = w.days.first
            HStack(spacing: 8 * k) {
                Image(systemName: Weather.symbol(w.code, w.night)).symbolRenderingMode(sky).font(.system(size: 21 * k)).frame(width: 30 * k)
                Text(w.temp.map { "\(Int($0.rounded()))°" } ?? "--").font(f(24, .semibold)).monospacedDigit().fixedSize()
                two(w.failed ? tr("Mất kết nối", "Offline") : w.temp == nil ? tr("Đang tải", "Loading") : Weather.text(w.code), d.map { tr("\(Int($0.lo.rounded()))° tới \(Int($0.hi.rounded()))°", "\(Int($0.lo.rounded()))° to \(Int($0.hi.rounded()))°") } ?? Store.shared.config.city.name).frame(maxWidth: .infinity, alignment: .leading)
            }.padding(.horizontal, 9 * k)
        case (.weather, 4):
            let w = Weather.shared
            HStack(spacing: 8 * k) {
                VStack(spacing: 1 * k) { Text(w.temp.map { "\(Int($0.rounded()))°" } ?? "--").font(f(21, .semibold)).monospacedDigit(); Text(w.failed ? tr("Mất mạng", "Offline") : w.temp == nil ? tr("Đang tải", "Loading") : Weather.text(w.code)).font(f(10.5)).foregroundStyle(look.sub) }.fixedSize()
                Rectangle().fill(look.ink.opacity(0.16)).frame(width: 1, height: 34 * k)
                HStack(spacing: 0) { ForEach(w.hours.prefix(5)) { h in
                    VStack(spacing: 1 * k) { Text(h.label).font(f(9)).foregroundStyle(look.sub); Image(systemName: Weather.symbol(h.code, h.night)).symbolRenderingMode(sky).font(.system(size: 11 * k)).frame(height: 14 * k); Text("\(Int(h.temp.rounded()))°").font(f(10.5, .semibold)).monospacedDigit() }.frame(maxWidth: .infinity)
                } }.frame(maxWidth: .infinity)
            }.padding(.horizontal, 9 * k)
        case (.quota, _): quota
        case (.system, 1): gauge("CPU", SystemStats.shared.cpu)
        case (.system, 3):
            let s = SystemStats.shared
            HStack(spacing: 0) { gauge("CPU", s.cpu).frame(maxWidth: .infinity); gauge("RAM", s.memUsed / s.memTotal).frame(maxWidth: .infinity); gauge(tr("ĐĨA", "DISK"), 1 - s.diskFree / max(1, s.diskTotal)).frame(maxWidth: .infinity) }.padding(.horizontal, 5 * k)
        case (.system, 4):
            let s = SystemStats.shared, c = hot == .clear ? look.ink : hot
            HStack(spacing: 10 * k) {
                gauge("CPU", s.cpu); gauge("RAM", s.memUsed / s.memTotal)
                Canvas { g, z in
                    let h = s.history.suffix(40), n = Double(max(1, h.count - 1)); var p = Path()
                    for (i, v) in h.enumerated() { let q = CGPoint(x: Double(i) / n * z.width, y: z.height - 1 - v.clamped(0, 1) * (z.height - 3)); i == 0 ? p.move(to: q) : p.addLine(to: q) }
                    var a = p; a.addLine(to: CGPoint(x: z.width, y: z.height)); a.addLine(to: CGPoint(x: 0, y: z.height)); a.closeSubpath()
                    g.fill(a, with: .linearGradient(Gradient(colors: [c.opacity(0.4), c.opacity(0.04)]), startPoint: .zero, endPoint: CGPoint(x: 0, y: z.height))); g.stroke(p, with: .color(c), style: StrokeStyle(lineWidth: 1.6 * k, lineJoin: .round))
                }.frame(maxWidth: .infinity).frame(height: 36 * k)
            }.padding(.horizontal, 8 * k)
        case (.focus, 1), (.focus, 3):
            TimelineView(.periodic(from: .now, by: Focus.shared.end != nil ? 1 : 60)) { _ in
                let x = Focus.shared, c = hot == .clear ? look.ink : hot
                HStack(spacing: 9 * k) {
                    ZStack { Ring(v: x.active ? 1 - x.progress : 1, color: c.opacity(x.active ? 1 : 0.45), base: look.ink.opacity(0.18), w: 4 * k)
                        if span == 1 { Text("\(Int((x.left / 60).rounded(.up)))").font(f(15, .semibold)).monospacedDigit() } else { Image(systemName: "timer").font(.system(size: 14 * k, weight: .semibold)) } }.frame(width: (span == 1 ? 43 : 36) * k, height: (span == 1 ? 43 : 36) * k)
                    if span == 3 {
                        VStack(alignment: .leading, spacing: 0) { Text(VN.clock(x.left)).font(f(18, .semibold)).monospacedDigit(); Text(x.paused != nil ? tr("Tạm dừng", "Pause") : x.end != nil ? tr("Đang chạy", "Running") : x.done ? tr("Xong phiên", "Done") : tr("Tập trung", "Focus")).font(f(11)).foregroundStyle(look.sub) }.frame(maxWidth: .infinity, alignment: .leading)
                        round(x.end != nil ? "pause.fill" : "play.fill")
                    }
                }.padding(.horizontal, span == 3 ? 8 * k : 0)
            }
        case (.voice, 1): let v = Voice.shared; round(v.on ? "stop.fill" : "mic.fill", on: v.on, 40)
        case (.capture, 1): let c = Capture.shared; round(c.on ? "stop.fill" : "camera.fill", on: c.on, 40)
        case (.voice, 3):
            let v = Voice.shared
            HStack(spacing: 8 * k) {
                VStack(alignment: .leading, spacing: 1 * k) {
                    if let s = v.since { TimelineView(.periodic(from: s, by: 1)) { x in Text(VN.clock(x.date.timeIntervalSince(s))).font(f(15, .semibold)).monospacedDigit() } } else { Text(tr("Ghi âm", "Voice")).font(f(12.5, .semibold)) }
                    Text(v.on ? tr("Đang ghi", "Recording") : Store.shared.config.voiceSystem ? (Store.shared.config.voiceMic ? tr("Micro, máy", "Mic, Mac") : tr("Tiếng máy", "Mac audio")) : tr("Micro", "Mic")).font(f(11)).foregroundStyle(look.sub)
                }.fixedSize()
                Group { if v.on && !v.memos { Bars(levels: Array(v.levels.suffix(16)), color: Theme.rec) } else { Bars(levels: (0..<16).map { 0.16 + 0.12 * sin(Double($0) * 0.9) }, color: v.memos ? Theme.rec : look.ink.opacity(0.35)) } }.frame(maxWidth: .infinity).frame(height: 24 * k)
                round(v.on ? "stop.fill" : "mic.fill", on: v.on)
            }.padding(.leading, 9 * k).padding(.trailing, 7 * k)
        case (.capture, 3):
            let c = Capture.shared
            HStack(spacing: 3 * k) {
                VStack(alignment: .leading, spacing: 1 * k) {
                    if let s = c.since { TimelineView(.periodic(from: s, by: 1)) { x in Text(VN.clock(x.date.timeIntervalSince(s))).font(f(15, .semibold)).monospacedDigit() }; Text(tr("Đang quay", "Recording")).font(f(11)).foregroundStyle(look.sub) }
                    else { Text(tr("Màn hình", "Screen")).font(f(12.5, .semibold)); Text(c.starting ? tr("Chờ chút", "One moment") : tr("Chụp, quay", "Shoot, record")).font(f(11)).foregroundStyle(look.sub) }
                }.minimumScaleFactor(0.75).frame(maxWidth: .infinity, alignment: .leading)
                if c.on { round("stop.fill", on: true) } else { round("rectangle.dashed"); round("camera.fill"); round("record.circle") }
            }.padding(.leading, 9 * k).padding(.trailing, 7 * k)
        case (.pet, 1):
            let p = Pets.shared
            if p.list.count > 1 { family(p.list.count == 2 ? 28 : 21, p.list.count == 2 ? -20 : -12) } else if let d = p.current { PetPortrait(d, size: 40 * k).frame(width: 48 * k, height: 46 * k) } else { Image(systemName: "pawprint.fill").font(.system(size: 22 * k)) }
        case (.pet, 3):
            let p = Pets.shared, d = p.current
            if p.list.count > 1 {
                HStack(spacing: 6 * k) { family(p.list.count == 2 ? 38 : 30, p.list.count == 2 ? -8 : -12).fixedSize(); two(p.list.map(\.name).joined(separator: ", "), p.gist).frame(maxWidth: .infinity, alignment: .leading) }.padding(.leading, 2 * k).padding(.trailing, 7 * k)
            } else { HStack(spacing: 6 * k) {
                if let d { PetPortrait(d, size: 44 * k).frame(width: 46 * k) } else { Image(systemName: "pawprint.fill").font(.system(size: 20 * k)).frame(width: 40 * k) }
                two(d?.name ?? tr("Thú nuôi", "Pet"), d.map { p.mood[$0.id] ?? "" } ?? tr("Nhận nuôi", "Adopt")).frame(maxWidth: .infinity, alignment: .leading)
                if let d { VStack(alignment: .leading, spacing: 5 * k) { meter("fork.knife", d.food); meter("heart.fill", d.joy) }.frame(width: 52 * k) }
            }.padding(.leading, 5 * k).padding(.trailing, 9 * k) }
        case (.clipboard, 2):
            HStack(spacing: 8 * k) { Image(systemName: "doc.on.clipboard").font(.system(size: 18 * k, weight: .medium)); two(tr("Đã chép", "Copied"), tr("\(Clipboard.shared.clips.count) mục", Clipboard.shared.clips.count == 1 ? "1 item" : "\(Clipboard.shared.clips.count) items")) }.padding(.horizontal, 8 * k)
        case (.clipboard, 3):
            let c = Clipboard.shared.clips.first
            HStack(spacing: 9 * k) {
                if let c, c.small != nil || !c.files.isEmpty { ClipFace(clip: c, side: 30 * k).id(c.id) } else { Image(systemName: "doc.on.clipboard").font(.system(size: 18 * k, weight: .medium)) }
                Text(c.map { String($0.title.prefix(80)) } ?? tr("Chép gì đó để thấy ở đây", "Copy something to see it here")).font(f(11.5)).foregroundStyle(c == nil ? look.sub : look.ink).lineLimit(2).frame(maxWidth: .infinity, alignment: .leading) }.padding(.horizontal, 9 * k)
        default: content
        }
    }
    func family(_ size: Double, _ gap: Double) -> some View {
        let p = Pets.shared
        return HStack(spacing: gap * k) { ForEach(p.list) { d in PetPortrait(d, size: size * k * (p.list.count > 3 ? 0.78 : 1)).accessibilityLabel(d.name) } }
    }
    private func meter(_ i: String, _ v: Double) -> some View {
        HStack(spacing: 4 * k) { Image(systemName: i).font(.system(size: 9 * k)).foregroundStyle(look.sub).frame(width: 11 * k)
            GeometryReader { g in ZStack(alignment: .leading) { Capsule().fill(look.ink.opacity(0.18)); Capsule().fill(hot == .clear ? look.ink : hot).frame(width: max(4 * k, g.size.width * (v / 100).clamped(0, 1))) } }.frame(height: 5 * k) }
    }
    private static func zoned(_ d: Date, _ z: String) -> String { var c = Calendar.current; c.timeZone = TimeZone(identifier: z) ?? .current; let x = c.dateComponents([.hour, .minute], from: d); return String(format: "%d:%02d", x.hour!, x.minute!) }
}
