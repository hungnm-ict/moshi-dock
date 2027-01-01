import AppKit
import SwiftUI

enum MoonFace {
    static func phase(_ d: Date) -> Double { (Double(Agenda.lunarDay(d).day) - 0.5) / 29.53 }

    static func draw(_ g: inout GraphicsContext, _ c: CGPoint, _ r: Double, _ phase: Double) {
        let disc = Path(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: r * 2, height: r * 2))
        g.fill(disc, with: .color(.white.opacity(0.1)))
        let isGrowing = phase < 0.5, p = isGrowing ? phase : 1 - phase, side = isGrowing ? 1.0 : -1.0, bend = cos(2 * .pi * p)
        var lit = Path(); let n = 40
        for i in 0...n { let a = -Double.pi / 2 + .pi * Double(i) / Double(n), q = CGPoint(x: c.x + side * r * cos(a), y: c.y + r * sin(a)); if i == 0 { lit.move(to: q) } else { lit.addLine(to: q) } }
        for i in 0...n { let a = Double.pi / 2 - .pi * Double(i) / Double(n); lit.addLine(to: CGPoint(x: c.x + side * r * cos(a) * bend, y: c.y + r * sin(a))) }
        lit.closeSubpath()
        var glow = g; glow.addFilter(.blur(radius: r * 0.35)); glow.opacity = 0.35; glow.fill(lit, with: .color(Color(hex: 0xFFEFC2)))
        g.drawLayer { m in
            m.clip(to: lit)
            m.fill(disc, with: .radialGradient(Gradient(colors: [Color(hex: 0xFFFBEC), Color(hex: 0xF3DDA6)]), center: CGPoint(x: c.x - r * 0.25, y: c.y - r * 0.3), startRadius: r * 0.1, endRadius: r * 1.5))
            for (x, y, s) in [(-0.34, -0.3, 0.24), (0.2, -0.48, 0.15), (0.36, 0.08, 0.27), (-0.14, 0.22, 0.17), (-0.48, 0.3, 0.12), (0.12, 0.58, 0.16)] {
                m.fill(Path(ellipseIn: CGRect(x: c.x + (x - s) * r, y: c.y + (y - s) * r, width: 2 * s * r, height: 2 * s * r)), with: .color(Color(hex: 0xC9A968, 0.34)))
            }
        }
    }
}

enum Almanac {
    private static let stems = ["Giáp", "Ất", "Bính", "Đinh", "Mậu", "Kỷ", "Canh", "Tân", "Nhâm", "Quý"]
    private static let branches = ["Tý", "Sửu", "Dần", "Mão", "Thìn", "Tỵ", "Ngọ", "Mùi", "Thân", "Dậu", "Tuất", "Hợi"]
    private static let solar: Calendar = { var c = Calendar(identifier: .gregorian); c.timeZone = TimeZone(identifier: "Asia/Ho_Chi_Minh")!; return c }()

    static func day(_ d: Date) -> String {
        let c = solar.dateComponents([.day, .month, .year], from: d), n = Lunar.jd(c.day!, c.month!, c.year!)
        return "\(stems[(n + 9) % 10]) \(branches[(n + 1) % 12])"
    }
    static func year(_ d: Date) -> String {
        let c = solar.dateComponents([.month, .year], from: d), y = Agenda.lunarDay(d).month >= 11 && c.month! <= 2 ? c.year! - 1 : c.year!
        return "\(stems[(y + 6) % 10]) \(branches[(y + 8) % 12])"
    }
    private static var kept: (Date, Language, String)?
    static func ahead(_ today: Date) -> String {
        let start = solar.startOfDay(for: today), language = Lang.shared.current
        if let kept, kept.0 == start, kept.1 == language { return kept.2 }
        var words = ""
        for n in 1...400 {
            let d = solar.date(byAdding: .day, value: n, to: start)!, l = Agenda.lunarDay(d)
            if l.day == 1, l.month == 1, !l.leap { words = n <= 100 ? tr("Còn \(n) ngày nữa là Tết \(year(d))", "\(n) days until Tết \(year(d))") : ""; break }
        }
        if words.isEmpty {
            for n in 0...31 { let d = solar.date(byAdding: .day, value: n, to: start)!; if Agenda.lunarDay(d).day == 15 { words = n == 0 ? tr("Hôm nay là rằm", "Full moon today") : tr("Còn \(n) ngày nữa tới rằm", "\(n) days until the full moon"); break } }
        }
        kept = (start, language, words); return words
    }
}

extension Agenda {
    func on(_ day: Date) -> [Item] {
        let c = Calendar.current, start = c.startOfDay(for: day)
        return between(start, c.date(byAdding: .day, value: 1, to: start)!)
    }
}

struct CalendarPanel: Seen {
    static let width = 336.0
    @State private var shift = 0
    @State private var picked: Date?
    @State private var marks: [Date: [Color]] = [:]
    private var cal: Calendar { var c = Calendar(identifier: .gregorian); c.firstWeekday = 2; return c }
    private var base: Date { cal.date(byAdding: .month, value: shift, to: cal.dateInterval(of: .month, for: Date())!.start)! }
    private var red: Color { Color(hex: Theme.isDark ? 0xFF8A80 : 0xC62F2F) }

    var seen: some View {
        VStack(spacing: 0) {
            header(picked ?? Date())
            VStack(alignment: .leading, spacing: 10) {
                bar
                grid
                Divider().padding(.top, 1)
                events
            }.padding(.horizontal, 16).padding(.top, 13).padding(.bottom, 15)
        }.frame(width: Self.width).follow(shift) { _ in mark() }.follow(Agenda.shared.items.count) { _ in mark() }
    }

    private func mark() {
        let first = base, lead = (cal.component(.weekday, from: first) + 5) % 7, from = cal.date(byAdding: .day, value: -lead, to: first)!, to = cal.date(byAdding: .day, value: 42, to: from)!
        var out: [Date: [Color]] = [:]
        for e in Agenda.shared.between(from, to) {
            var d = max(cal.startOfDay(for: e.start), from)
            while d < e.end, d < to { if (out[d]?.count ?? 0) < 3 { out[d, default: []].append(e.color) }; d = cal.date(byAdding: .day, value: 1, to: d)! }
        }
        marks = out
    }

    private func header(_ d: Date) -> some View {
        let c = cal.dateComponents([.day, .month, .year, .weekday], from: d), l = Agenda.lunarDay(d), accent = NSColor(Store.shared.theme.tint ?? Color(hex: 0x6C7BFF)).usingColorSpace(.sRGB) ?? .systemIndigo
        let deep = NSColor(srgbRed: 0.06, green: 0.075, blue: 0.18, alpha: 1), mid = NSColor(srgbRed: 0.16, green: 0.18, blue: 0.4, alpha: 1)
        let low = Color(nsColor: mid.blended(withFraction: 0.22, of: accent) ?? mid), top = Color(nsColor: deep.blended(withFraction: 0.05, of: accent) ?? deep)
        let note = Agenda.lunarNote(d)
        return HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 0) {
                Text(VN.weekdayLong(c.weekday!)).font(.system(size: 13.5, weight: .semibold))
                HStack(alignment: .firstTextBaseline, spacing: 9) {
                    Text("\(c.day!)").font(.system(size: 54, weight: .light)).monospacedDigit()
                    Text(tr("tháng \(c.month!)", VN.monthLong(c.month!)) + (c.year! == cal.component(.year, from: Date()) ? "" : ", \(String(c.year!))")).font(.system(size: 17, weight: .medium))
                }.padding(.vertical, -4)
                Text(tr("\(l.day) tháng \(l.month)\(l.leap ? " nhuận" : "") âm, năm \(Almanac.year(d))", "Lunar \(l.day)/\(l.month)\(l.leap ? " (leap)" : ""), year \(Almanac.year(d))")).font(.system(size: 13, weight: .medium))
                Text(note.map { "\($0), " + tr("ngày \(Almanac.day(d))", "\(Almanac.day(d)) day") } ?? tr("Ngày \(Almanac.day(d))", "\(Almanac.day(d)) day")).font(.system(size: 12.5)).foregroundStyle(.white.opacity(0.84)).padding(.top, 2)
            }
            Spacer(minLength: 0)
            Canvas { g, z in MoonFace.draw(&g, CGPoint(x: z.width / 2, y: z.height / 2), 30, MoonFace.phase(d)) }.frame(width: 92, height: 92).padding(.trailing, -10).accessibilityHidden(true)
        }.foregroundStyle(.white).lineLimit(1).padding(.horizontal, 18).padding(.top, 15).padding(.bottom, 14).frame(width: Self.width)
            .background {
                ZStack {
                    LinearGradient(colors: [top, low], startPoint: .top, endPoint: .bottom)
                    Canvas { g, z in for i in 0..<34 { let n = Double(i), r = 0.5 + MoshiDock.hash(n * 1.9) * 0.8; g.fill(Path(ellipseIn: CGRect(x: MoshiDock.hash(n * 3.7 + 1) * z.width, y: MoshiDock.hash(n * 8.3) * z.height, width: r * 2, height: r * 2)), with: .color(.white.opacity(0.14 + 0.3 * MoshiDock.hash(n * 2.2 + 3)))) } }
                }
            }.environment(\.colorScheme, .dark)
    }

    private var bar: some View {
        let c = cal.dateComponents([.month, .year], from: base)
        return HStack(spacing: 2) {
            Text(tr("Tháng \(c.month!), \(String(c.year!))", "\(VN.monthLong(c.month!)) \(String(c.year!))")).font(.system(size: 14, weight: .semibold)); Spacer()
            if shift != 0 || picked != nil { Button(tr("Hôm nay", "Today")) { shift = 0; picked = nil }.buttonStyle(Ghost(pad: 5)).font(.system(size: 12, weight: .medium)) }
            Button { shift -= 1 } label: { Image(systemName: "chevron.left").font(.system(size: 12, weight: .semibold)).frame(width: 18, height: 16) }.buttonStyle(Ghost(pad: 5)).accessibilityLabel(tr("Tháng trước", "Previous month"))
            Button { shift += 1 } label: { Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold)).frame(width: 18, height: 16) }.buttonStyle(Ghost(pad: 5)).accessibilityLabel(tr("Tháng sau", "Next month"))
        }
    }

    private var grid: some View {
        let first = base, lead = (cal.component(.weekday, from: first) + 5) % 7, n = cal.range(of: .day, in: .month, for: first)!.count, start = cal.date(byAdding: .day, value: -lead, to: first)!
        return LazyVGrid(columns: Array(repeating: GridItem(.fixed(41), spacing: 2.8), count: 7), spacing: 2) {
            ForEach([2, 3, 4, 5, 6, 7, 1].map { "w\($0)" }, id: \.self) { id in let w = Int(id.dropFirst())!; Text(VN.weekday(w)).font(.system(size: 11, weight: .semibold)).foregroundStyle(w == 1 ? AnyShapeStyle(red) : AnyShapeStyle(Theme.dim)).padding(.bottom, 2) }
            ForEach(0..<((lead + n + 6) / 7 * 7), id: \.self) { i in
                let d = cal.date(byAdding: .day, value: i, to: start)!
                DayCell(date: d, isInside: i >= lead && i < lead + n, isToday: cal.isDateInToday(d), isPicked: picked.map { cal.isDate($0, inSameDayAs: d) } ?? false, isSunday: i % 7 == 6, dots: marks[d] ?? [], red: red) {
                    picked = cal.isDateInToday(d) ? nil : d
                }
            }
        }
    }

    @ViewBuilder private var events: some View {
        let a = Agenda.shared
        if a.granted {
            let list = picked.map { a.on($0) } ?? a.items
            if list.isEmpty { Text(picked == nil ? tr("14 ngày tới chưa có sự kiện nào.", "No events in the next 14 days.") : tr("Ngày này không có sự kiện.", "No events on this day.")).font(.system(size: 13)).foregroundStyle(Theme.dim) }
            ForEach(list.prefix(3)) { e in
                HStack(spacing: 10) {
                    Capsule().fill(e.color).frame(width: 4, height: 28)
                    VStack(alignment: .leading, spacing: 1) { Text(e.title).font(.system(size: 13, weight: .medium)).lineLimit(1); Text(VN.when(e)).font(.system(size: 11.5)).foregroundStyle(Theme.dim).lineLimit(1) }
                    Spacer(minLength: 0)
                }
            }
            HStack {
                Text(Almanac.ahead(Date())).font(.system(size: 12)).foregroundStyle(Theme.dim); Spacer()
                Button(tr("Mở Lịch", "Open Calendar")) { if let u = NSWorkspace.shared.urlForApplication(withBundleIdentifier: "com.apple.iCal") { Apps.shared.open(u.path); Popup.shared.close() } }.buttonStyle(Ghost(pad: 5)).font(.system(size: 12, weight: .medium)).padding(.trailing, -5)
            }
        } else {
            VStack(alignment: .leading, spacing: 9) {
                Text(Almanac.ahead(Date())).font(.system(size: 13, weight: .medium))
                HStack(spacing: 10) {
                    Text(tr("Cho đọc Lịch để hiện sự kiện của bạn ở đây.", "Allow Calendar to show your events here.")).font(.system(size: 12)).foregroundStyle(Theme.dim).fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    Button(a.status == .notDetermined ? tr("Cho phép", "Allow") : tr("Mở cài đặt quyền", "Open settings")) { a.ask() }
                }
            }
        }
    }
}

struct DayCell: Seen {
    var date: Date; var isInside: Bool; var isToday: Bool; var isPicked: Bool; var isSunday: Bool; var dots: [Color]; var red: Color
    var act: () -> Void
    @State private var over = false
    var seen: some View {
        let l = Agenda.lunarDay(date), isTet = !l.leap && l.month == 1 && l.day <= 3, isMarked = isTet || l.day == 1 || l.day == 15
        let onDay = Store.shared.theme.tint == nil ? Color.white : Theme.onTint, fill = Store.shared.theme.tint ?? Color.accentColor, shape = RoundedRectangle(cornerRadius: 10, style: .continuous)
        Button(action: act) {
            VStack(spacing: 0) {
                Text("\(Calendar.current.component(.day, from: date))").font(.system(size: 14, weight: isToday ? .bold : .medium)).foregroundStyle(isToday ? AnyShapeStyle(onDay) : isSunday || isTet ? AnyShapeStyle(red) : AnyShapeStyle(.primary))
                Text(isTet ? "Tết" : l.day == 1 ? "\(l.day)/\(l.month)" : "\(l.day)").font(.system(size: 10, weight: isMarked ? .bold : .regular))
                    .foregroundStyle(isToday ? AnyShapeStyle(onDay.opacity(0.85)) : isTet ? AnyShapeStyle(red) : isMarked ? AnyShapeStyle(.tint) : AnyShapeStyle(Theme.dim))
                HStack(spacing: 2.5) { ForEach(Array(dots.enumerated()), id: \.offset) { Circle().fill(isToday ? onDay : $0.element).frame(width: 4, height: 4) } }.frame(height: 5)
            }.monospacedDigit().frame(width: 41, height: 38).contentShape(Rectangle())
                .background { if isToday { shape.fill(fill) } else if over { shape.fill(.primary.opacity(0.08)) } }
                .overlay { if isPicked { shape.strokeBorder(.tint, lineWidth: 1.5) } }
        }.buttonStyle(.plain).opacity(isInside ? 1 : 0.38).onHover { over = $0 }.help(Agenda.lunarNote(date) ?? "")
    }
}
