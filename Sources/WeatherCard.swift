import SwiftUI

func hash(_ x: Double) -> Double { return hash(Int((x * 1000).rounded()), 17) }

struct SkyLook {
    enum Kind { case clear, fair, cloud, fog, rain, snow, storm }
    var kind: Kind
    var night: Bool

    init(_ code: Int, _ night: Bool) {
        self.night = night
        kind = switch code { case 0: .clear; case 1, 2: .fair; case 45, 48: .fog; case 51...67, 80...82: .rain; case 71...77, 85, 86: .snow; case 95...99: .storm; default: .cloud }
    }
    var colors: [Color] {
        let pair: (UInt32, UInt32) = switch (kind, night) {
        case (.clear, false), (.fair, false): (0x154E99, 0x2E75BE)
        case (.clear, true), (.fair, true): (0x0A1233, 0x2B3A78)
        case (.cloud, false): (0x37506B, 0x5A728B)
        case (.cloud, true): (0x121A2C, 0x36435F)
        case (.fog, false): (0x4A5763, 0x65737E)
        case (.fog, true): (0x1B222B, 0x3E4852)
        case (.rain, false): (0x263A50, 0x4A637C)
        case (.rain, true): (0x0E1624, 0x2A3A52)
        case (.snow, false): (0x3E566F, 0x60768D)
        case (.snow, true): (0x1A2436, 0x3E4E6B)
        case (.storm, _): (0x171A2B, 0x3D4163)
        }
        return [Color(hex: pair.0), Color(hex: pair.1)]
    }
    var clouds: Double { switch kind { case .clear: 0; case .fair: 0.5; case .fog: 0.8; default: 1 } }
}

struct SkyBack: Seen {
    var look: SkyLook
    var seen: some View {
        TimelineView(.animation(minimumInterval: 1 / 30, paused: Motion.reduced)) { time in
            let t = Motion.reduced ? 40 : time.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 4000)
            Canvas { g, z in
                g.fill(Path(CGRect(origin: .zero, size: z)), with: .linearGradient(Gradient(colors: look.colors), startPoint: .zero, endPoint: CGPoint(x: 0, y: z.height)))
                if look.night, look.clouds < 0.9 { stars(&g, z, t) }
                if look.kind == .clear || look.kind == .fair { light(&g, z) }
                clouds(&g, z, t)
                if look.kind == .rain || look.kind == .storm { rain(&g, z, t) }
                if look.kind == .snow { snow(&g, z, t) }
            }
        }
    }
    private func light(_ g: inout GraphicsContext, _ z: CGSize) {
        let c = CGPoint(x: z.width - 62, y: 58), r = look.night ? 20.0 : 25.0, glow: Color = look.night ? Color(hex: 0xC9D6FF) : Color(hex: 0xFFE2A0)
        g.fill(Path(ellipseIn: CGRect(x: c.x - 130, y: c.y - 130, width: 260, height: 260)), with: .radialGradient(Gradient(colors: [glow.opacity(look.night ? 0.3 : 0.55), glow.opacity(0.1), .clear]), center: c, startRadius: 6, endRadius: 130))
        let disc = Path(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: r * 2, height: r * 2))
        if look.night { MoonFace.draw(&g, c, r, MoonFace.phase(Date())) }
        else { g.fill(disc, with: .radialGradient(Gradient(colors: [Color(hex: 0xFFF6D6), Color(hex: 0xFFD166)]), center: CGPoint(x: c.x - 6, y: c.y - 8), startRadius: 2, endRadius: r * 1.3)) }
    }
    private func stars(_ g: inout GraphicsContext, _ z: CGSize, _ t: Double) {
        for i in 0..<46 {
            let n = Double(i), x = MoshiDock.hash(n * 3.1) * z.width, y = MoshiDock.hash(n * 7.7 + 2) * z.height * 0.62, r = 0.5 + MoshiDock.hash(n * 1.3 + 5) * 0.9
            g.fill(Path(ellipseIn: CGRect(x: x, y: y, width: r * 2, height: r * 2)), with: .color(.white.opacity(0.3 + 0.35 * (0.5 + 0.5 * sin(t * (0.4 + r * 0.5) + n)))))
        }
    }
    private func clouds(_ g: inout GraphicsContext, _ z: CGSize, _ t: Double) {
        guard look.clouds > 0 else { return }
        let all: [(x: Double, y: Double, wide: Double, alpha: Double, soft: Double)] = look.kind == .fair ? [(96, 66, 92, 0.85, 0.6)]
            : [(210, 4, 150, 0.3, 5), (40, 14, 190, 0.26, 4), (118, 46, 120, 0.72, 0.8), (26, 74, 86, 0.5, 1.6)]
        let tone = Color(hex: look.night ? 0x93A3C9 : look.kind == .storm || look.kind == .rain ? 0xC6D3E1 : 0xF4F8FD)
        for (i, q) in all.enumerated() {
            let n = Double(i), x = z.width - q.x - q.wide * 0.4 + 7 * sin(t * (0.16 + 0.03 * n) + n * 2), high = q.wide * 0.42
            var c = g; c.addFilter(.blur(radius: q.soft)); c.opacity = q.alpha * (look.night ? 0.6 : 1)
            let base = CGRect(x: x, y: q.y + high * 0.48, width: q.wide, height: high * 0.52)
            var p = Path(roundedRect: base, cornerRadius: base.height / 2)
            for (a, b, r) in [(0.3, 0.42, 0.34), (0.56, 0.3, 0.46), (0.78, 0.56, 0.26)] {
                let d = r * q.wide * 0.9; p = p.union(Path(ellipseIn: CGRect(x: x + a * q.wide - d / 2, y: q.y + b * high - d / 2, width: d, height: d)))
            }
            p = p.intersection(Path(CGRect(x: x - 10, y: q.y - high, width: q.wide + 20, height: base.maxY - q.y + high)))
            c.fill(p, with: .linearGradient(Gradient(colors: [tone, tone.opacity(0.35)]), startPoint: CGPoint(x: x, y: q.y - high * 0.2), endPoint: CGPoint(x: x, y: base.maxY)))
        }
    }
    private func rain(_ g: inout GraphicsContext, _ z: CGSize, _ t: Double) {
        var p = Path()
        for i in 0..<54 {
            let n = Double(i), speed = 210 + 120 * MoshiDock.hash(n + 9), long = 9 + 7 * MoshiDock.hash(n * 2.3), y = (MoshiDock.hash(n * 5.1) * 400 + t * speed).truncatingRemainder(dividingBy: z.height + 40) - 20, x = MoshiDock.hash(n * 1.7) * (z.width + 40) - y * 0.14
            p.move(to: CGPoint(x: x, y: y)); p.addLine(to: CGPoint(x: x - long * 0.16, y: y + long))
        }
        g.stroke(p, with: .color(.white.opacity(0.2)), style: StrokeStyle(lineWidth: 1.1, lineCap: .round))
    }
    private func snow(_ g: inout GraphicsContext, _ z: CGSize, _ t: Double) {
        for i in 0..<40 {
            let n = Double(i), r = 1 + MoshiDock.hash(n * 2.9) * 1.4, y = (MoshiDock.hash(n * 5.1) * 400 + t * (16 + r * 8)).truncatingRemainder(dividingBy: z.height + 10) - 5, x = MoshiDock.hash(n * 1.7) * z.width + sin(t * 0.7 + n) * 7
            g.fill(Path(ellipseIn: CGRect(x: x, y: y, width: r * 2, height: r * 2)), with: .color(.white.opacity(0.5)))
        }
    }
}

struct WeatherMark: Seen {
    var code: Int; var night = false; var size = 15.0
    var onSky = false
    var seen: some View {
        let dark = onSky || Theme.isDark
        let cloud = Color(hex: dark ? 0xE6EDF6 : 0x8796A8), sun = Color(hex: dark ? 0xFFD35C : 0xE8960C), moon = Color(hex: dark ? 0xFFE9A8 : 0x6A74B8), drop = Color(hex: dark ? 0x86CCFF : 0x2C86CF), bolt = Color(hex: dark ? 0xFFD35C : 0xD98A00)
        let (a, b, c): (Color, Color, Color) = switch code {
        case 0: night ? (moon, cloud, cloud) : (sun, sun, sun)
        case 1, 2: night ? (cloud, moon, moon) : (cloud, sun, sun)
        case 51...67, 71...77, 80...86: (cloud, drop, drop)
        case 95...99: (cloud, bolt, drop)
        default: (cloud, cloud.opacity(0.7), cloud) }
        Image(systemName: Weather.symbol(code, night)).symbolRenderingMode(.palette).foregroundStyle(a, b, c).font(.system(size: size)).accessibilityLabel(Weather.text(code))
    }
}

struct HourCurve: Seen {
    static let step = 3
    var hours: [Weather.Hour]; var width: Double
    var seen: some View {
        let picks = Array(stride(from: 0, to: hours.count, by: Self.step)), slot = width / Double(max(1, picks.count)), tall = 46.0
        let low = hours.map(\.temp).min() ?? 0, high = max(low + 4, hours.map(\.temp).max() ?? 1)
        let at = { (i: Int) in CGPoint(x: slot * (Double(i) / Double(Self.step) + 0.5), y: 7 + (tall - 14) * (1 - (hours[i].temp - low) / (high - low))) }
        let shown = (0..<hours.count).filter { at($0).x <= width }
        VStack(spacing: 5) {
            ZStack(alignment: .topLeading) {
                Canvas { g, _ in
                    guard shown.count > 2 else { return }
                    let pts = shown.map(at); var line = Path(); line.move(to: CGPoint(x: 0, y: pts[0].y)); line.addLine(to: pts[0])
                    for i in 1..<pts.count {
                        let a = pts[i - 1], b = pts[i], before = pts[max(0, i - 2)], after = pts[min(pts.count - 1, i + 1)]
                        line.addCurve(to: b, control1: CGPoint(x: a.x + (b.x - before.x) / 6, y: a.y + (b.y - before.y) / 6), control2: CGPoint(x: b.x - (after.x - a.x) / 6, y: b.y - (after.y - a.y) / 6))
                    }
                    line.addLine(to: CGPoint(x: width, y: pts[pts.count - 1].y))
                    var area = line; area.addLine(to: CGPoint(x: width, y: tall)); area.addLine(to: CGPoint(x: 0, y: tall)); area.closeSubpath()
                    g.fill(area, with: .linearGradient(Gradient(colors: [.white.opacity(0.26), .white.opacity(0)]), startPoint: .zero, endPoint: CGPoint(x: 0, y: tall)))
                    g.stroke(line, with: .color(.white.opacity(0.9)), style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                    g.fill(Path(ellipseIn: CGRect(x: pts[0].x - 4, y: pts[0].y - 4, width: 8, height: 8)), with: .color(.white))
                }
            }.frame(width: width, height: tall)
            HStack(spacing: 0) { ForEach(picks, id: \.self) { i in let h = hours[i]
                VStack(spacing: 4) {
                    Text("\(Int(h.temp.rounded()))°").font(.system(size: 13, weight: .semibold))
                    WeatherMark(code: h.code, night: h.night, size: 15, onSky: true).frame(height: 18)
                    Text(h.rain >= 30 ? "\(h.rain)%" : " ").font(.system(size: 10.5, weight: .medium)).foregroundStyle(Color(hex: 0xC4E6FF))
                    Text(h.label).font(.system(size: 11, weight: i == 0 ? .semibold : .regular)).foregroundStyle(.white.opacity(0.92)).lineLimit(1).fixedSize()
                }.frame(width: slot).monospacedDigit()
            } }
        }.foregroundStyle(.white)
    }
}

struct WeatherPanel: Seen {
    static let width = 348.0
    @State private var editing = false
    @State private var q = ""
    @State private var found: [City] = []
    @State private var searched = false
    @FocusState private var focus: Bool

    static func warmth(_ t: Double) -> Color {
        let stops: [(Double, UInt32)] = [(0, 0x5B8DEF), (10, 0x3FAFC9), (18, 0x4DB37A), (24, 0xE3B23C), (30, 0xEE8434), (37, 0xDE4B3B)]
        guard let i = stops.firstIndex(where: { $0.0 >= t }) else { return Color(hex: stops.last!.1) }
        guard i > 0 else { return Color(hex: stops[0].1) }
        let a = stops[i - 1], b = stops[i]
        return Color(hex: a.1).mix(with: Color(hex: b.1), by: (t - a.0) / (b.0 - a.0))
    }

    var seen: some View {
        let w = Weather.shared
        VStack(spacing: 0) {
            sky(w)
            VStack(alignment: .leading, spacing: 11) {
                days(w)
                Divider().padding(.top, 2)
                facts(w)
            }.padding(.horizontal, 18).padding(.top, 15).padding(.bottom, 15)
        }.frame(width: Self.width)
    }

    private func sky(_ w: Weather) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 0) {
                Button { editing.toggle(); focus = editing } label: {
                    HStack(spacing: 5) { Image(systemName: "location.fill").font(.system(size: 10)); Text(Store.shared.config.city.name).font(.system(size: 13.5, weight: .semibold)).lineLimit(1); Image(systemName: "chevron.down").font(.system(size: 9.5, weight: .bold)) }
                }.buttonStyle(Ghost(pad: 5)).padding(.leading, -5).frame(maxWidth: 236, alignment: .leading)
                Text(w.temp.map { "\(Int($0.rounded()))°" } ?? "--").font(.system(size: 62, weight: .thin)).monospacedDigit().padding(.vertical, -5)
                if w.failed { Text(tr("Không tải được thời tiết, sẽ thử lại.", "Could not load the weather, trying again.")).font(.system(size: 13.5)) }
                else {
                    Text(Weather.text(w.code)).font(.system(size: 15, weight: .semibold))
                    HStack(spacing: 8) {
                        Text(tr("Cảm giác \(Int(w.feels.rounded()))°", "Feels like \(Int(w.feels.rounded()))°"))
                        if let d = w.days.first { Text(tr("Cao \(Int(d.hi.rounded()))°, thấp \(Int(d.lo.rounded()))°", "High \(Int(d.hi.rounded()))°, low \(Int(d.lo.rounded()))°")) }
                    }.font(.system(size: 12.5)).foregroundStyle(.white.opacity(0.92)).monospacedDigit().padding(.top, 2)
                }
            }
            if editing { search(w) }
            if let t = w.temp, !w.hours.isEmpty {
                HourCurve(hours: [Weather.Hour(id: -1, label: tr("Nay", "Now"), temp: t, code: w.code, night: w.night)] + w.hours, width: Self.width - 20).padding(.horizontal, -8)
            }
        }.foregroundStyle(.white).padding(.horizontal, 18).padding(.top, 14).padding(.bottom, 13).frame(width: Self.width, alignment: .leading)
            .background { SkyBack(look: SkyLook(w.code, w.night)) }.environment(\.colorScheme, .dark)
    }
    private func search(_ w: Weather) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            TextField(tr("Tìm thành phố", "Find a city"), text: $q).textFieldStyle(.plain).font(.system(size: 13.5)).focused($focus).onSubmit { Weather.search(q) { found = $0; searched = true } }
                .padding(.horizontal, 11).padding(.vertical, 7).background(.black.opacity(0.28), in: RoundedRectangle(cornerRadius: 9, style: .continuous))
            if searched && found.isEmpty { Text(tr("Không tìm thấy. Thử tên không dấu.", "Not found. Try the name without accents.")).font(.system(size: 12.5)).padding(.top, 2) }
            ForEach(found, id: \.name) { c in Button { Store.shared.config.city = c; w.tick(); editing = false; found = []; q = ""; searched = false } label: { Text(c.name).font(.system(size: 13)).frame(maxWidth: .infinity, alignment: .leading) }.buttonStyle(Ghost()) }
        }
    }
    private func days(_ w: Weather) -> some View {
        let low = w.days.map(\.lo).min() ?? 0, high = max(low + 1, w.days.map(\.hi).max() ?? 1)
        return ForEach(w.days) { d in
            HStack(spacing: 8) {
                Text(d.label).font(.system(size: 13, weight: d.id == 0 ? .semibold : .medium)).frame(width: 60, alignment: .leading)
                WeatherMark(code: d.code, size: 16).frame(width: 26, height: 20)
                Text(d.rain >= 20 ? "\(d.rain)%" : "").font(.system(size: 11, weight: .medium)).foregroundStyle(Color(hex: Theme.isDark ? 0x86CCFF : 0x1F6FA8)).frame(width: 32, alignment: .leading)
                Text("\(Int(d.lo.rounded()))°").foregroundStyle(Theme.dim).frame(width: 28, alignment: .trailing)
                GeometryReader { g in
                    let x = g.size.width * (d.lo - low) / (high - low), long = max(8, g.size.width * (d.hi - d.lo) / (high - low))
                    Capsule().fill(.primary.opacity(0.1))
                    Capsule().fill(LinearGradient(colors: [Self.warmth(d.lo), Self.warmth(d.hi)], startPoint: .leading, endPoint: .trailing)).frame(width: long).offset(x: min(x, g.size.width - long))
                    if d.id == 0, let t = w.temp {
                        Circle().fill(.white).frame(width: 8, height: 8).overlay(Circle().strokeBorder(.black.opacity(0.45), lineWidth: 1.5)).offset(x: (g.size.width * (t - low) / (high - low) - 4).clamped(0, g.size.width - 8), y: -1)
                    }
                }.frame(height: 6)
                Text("\(Int(d.hi.rounded()))°").fontWeight(.medium).frame(width: 28, alignment: .trailing)
            }.font(.system(size: 13)).monospacedDigit()
        }
    }
    private func facts(_ w: Weather) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 0) {
            fact("humidity", "\(w.humidity)%", tr("Độ ẩm", "Humidity")); Spacer(minLength: 4)
            fact("wind", "\(Int(w.wind.rounded())) km/h", tr("Gió", "Wind")); Spacer(minLength: 4)
            if !w.sunrise.isEmpty { fact("sunrise", w.sunrise, tr("Mọc", "Sunrise")); Spacer(minLength: 4); fact("sunset", w.sunset, tr("Lặn", "Sunset")); Spacer(minLength: 4) }
            Link("Open-Meteo", destination: URL(string: "https://open-meteo.com")!).font(.system(size: 10.5)).foregroundStyle(Theme.dim).help(tr("Nguồn dữ liệu", "Data source"))
        }
    }
    private func fact(_ icon: String, _ value: String, _ name: String) -> some View {
        HStack(spacing: 4) { Image(systemName: icon).font(.system(size: 11)).foregroundStyle(Theme.dim); Text(value).font(.system(size: 12, weight: .medium)).monospacedDigit() }.help(name).accessibilityElement(children: .ignore).accessibilityLabel("\(name) \(value)")
    }
}
