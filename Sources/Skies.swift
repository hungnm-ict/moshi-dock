import SwiftUI

struct Air: Equatable {
    enum Kind: String { case clear, fair, cloudy, fog, rain, snow, storm }
    var height: Int
    var isMorning: Bool
    var kind: Kind
    var moon = 0

    var tag: String { "@\(height)\(isMorning ? "m" : "e")\(kind.rawValue)" }
    var moonAt: Double { let depth = min(1, max(0, Double(-height) / 50)); return isMorning ? 0.86 - 0.34 * depth : 0.14 + 0.34 * depth }
    var dark: Double { let u = min(1, max(0, (5 - Double(height)) / 13)); return u * u * (3 - 2 * u) }
    var gloom: Double {
        switch kind {
        case .clear, .fair: 0
        case .cloudy, .snow: 0.45
        case .fog: 0.6
        case .rain: 0.7
        case .storm: 0.9
        }
    }
    var warm: Double { max(0, 1 - abs(Double(height) - 1) / 10) * (1 - gloom) }

    static func kind(_ code: Int) -> Kind {
        switch code {
        case 0: .clear
        case 1, 2: .fair
        case 45, 48: .fog
        case 51...67, 80...82: .rain
        case 71...77, 85, 86: .snow
        case 95...99: .storm
        default: .cloudy
        }
    }
    static func at(_ lat: Double, _ lon: Double, _ date: Date, _ kind: Kind) -> Air {
        let rad = Double.pi / 180, d = date.timeIntervalSince1970 / 86400 + 2440587.5 - 2451545
        let g = (357.529 + 0.98560028 * d) * rad, L = (280.459 + 0.98564736 * d + 1.915 * sin(g) + 0.02 * sin(2 * g)) * rad, e = 23.439 * rad
        let rise = atan2(cos(e) * sin(L), cos(L)), dec = asin(sin(e) * sin(L)), star = (18.697374558 + 24.06570982441908 * d) * 15 + lon
        let turn = star * rad - rise, up = asin(sin(lat * rad) * sin(dec) + cos(lat * rad) * cos(dec) * cos(turn)) / rad
        let step = up > 12 || up < -12 ? 10.0 : 3, height = min(60, max(-50, Int((up / step).rounded() * step)))
        let age = (d + 2451545 - 2451550.1) / 29.530588853, phase = Int((age - age.rounded(.down)) * 16)
        return Air(height: height, isMorning: sin(turn) < 0, kind: kind, moon: height < 0 ? phase : 0)
    }
}

enum Tone {
    nonisolated(unsafe) private(set) static var air: Air?
    nonisolated(unsafe) private static var isLight = false
    static var tag: String { air?.tag ?? "" }
    static var dark: Double { air?.dark ?? 0 }

    static func with<T>(_ a: Air?, _ f: () -> T) -> T { let was = air; air = a; defer { air = was }; return f() }
    static func light<T>(_ f: () -> T) -> T { let was = isLight; isLight = true; defer { isLight = was }; return f() }

    private typealias RGB = SIMD3<Double>
    private static func parts(_ h: UInt32) -> RGB { RGB(Double(h >> 16 & 255), Double(h >> 8 & 255), Double(h & 255)) / 255 }
    static func rgb(_ h: UInt32) -> SIMD3<Double> {
        var c = parts(h)
        guard let air, !isLight else { return c }
        let n = air.dark
        if let day = days[h] { c = parts(day) * (1 - n) + c * n }
        else if let lamp = lamps[h] { c = c * (1 - n) + parts(lamp) * n }
        else { let night = c * RGB(0.5, 0.57, 0.76) + RGB(0.03, 0.055, 0.12); c = c * (1 - n) + night * n }
        if air.gloom > 0 { let grey = (c * RGB(0.3, 0.59, 0.11)).sum(), q = air.gloom * 0.5 * (1 - 0.6 * n); c = c * (1 - q) + RGB(grey * 0.9, grey * 0.94, grey) * q }
        if air.warm > 0 { c = dusk(c, air.warm) }
        return c.clamped(lowerBound: .zero, upperBound: .one)
    }

    private static func dusk(_ c: RGB, _ warm: Double) -> RGB {
        let light = (c * RGB(0.3, 0.59, 0.11)).sum(), leaf = min(1, max(0, (c.y - max(c.x, c.z)) * 5)), vivid = min(1, max(0, (c.max() - c.min()) * 1.6 - 0.35))
        let low = RGB(0.24, 0.16, 0.42), mid = RGB(0.8, 0.43, 0.52), high = RGB(1, 0.84, 0.66)
        let sky = light < 0.5 ? low + (mid - low) * (light * 2) : mid + (high - mid) * (light * 2 - 1)
        let q = 0.48 * warm * (1 - 0.8 * max(leaf, vivid))
        let sunlit = c * RGB(1 + 0.08 * warm, 1 - 0.05 * warm, 1 - 0.2 * warm)
        return sunlit * (1 - q) + sky * q
    }

    private static let days: [UInt32: UInt32] = [
        0x6A62A6: 0xEAE4DE, 0x3A3570: 0xA9ABB8, 0x574F92: 0xCBD5DF, 0x2F2B60: 0x8797AB, 0x7C6CAE: 0xF0DCCB, 0x433A78: 0xB59C92,
        0x8E88C8: 0x86A2CC, 0x9F8AC0: 0xA4BBDA, 0xD9A4BE: 0xD3E0EC, 0x4B437E: 0x8DB6CB, 0x2E2C5C: 0x5D8DAA, 0x1A1B3E: 0x386584, 0xC9C4DC: 0xE8E0D4, 0x7A749E: 0xA59C90,
        0x5A4AA0: 0xC7D1DF, 0x2A2360: 0x7D8EA9, 0x3E5AA8: 0xAAC4DE, 0x1E2A62: 0x6081A8, 0x6E4A9C: 0xDED2CA, 0x35235E: 0x9A8C8E,
        0x3B2F78: 0x9DB0A4, 0x231F56: 0x688784, 0x121233: 0x3D5C60, 0xB6C6F8: 0xD2E2EF, 0x4A5CB4: 0x82A6C6, 0x272C6C: 0x4B7093, 0x2C3F8E: 0x4F7FA8,
        0x4C5CA8: 0x9CB6CE, 0x23265C: 0x6F8FAA, 0x5A4A94: 0xD2CDC6, 0x2A2358: 0xA09A92, 0x3C6A94: 0x8FB8CC, 0x1E2E5A: 0x5F8AA6, 0x6A5490: 0xDCCDB8, 0x2E2558: 0xAE9E86, 0x3E86B4: 0x7CC0DA, 0x1F3264: 0x4A86A8, 0x2C2F66: 0xB2C4D2, 0x1D1C48: 0x8AA0B2,
        0x14304A: 0x2F6B34, 0x1E4A54: 0x43883F, 0x3A7A64: 0x6BAF4F, 0x3B4A86: 0x6E9A78, 0x1A2250: 0x33604A, 0x4C609C: 0x8CB884, 0x141B42: 0x28503C,
        0x24486A: 0x2F6A44, 0x2E6A78: 0x4E8C54, 0x4E9A8C: 0x8CB86A, 0xFFD9A0: 0xE8DCC4, 0x8A5A8E: 0xA0968A, 0xFFDFA0: 0xE8DCC2, 0xC98A4E: 0xB29C7C
    ]
    private static let lamps: [UInt32: UInt32] = [
        0xE4EDF2: 0xFFE3A0, 0xFFD98A: 0xFFE09A, 0xA8E4FF: 0xA8E4FF, 0xFFB37A: 0xFFB37A, 0x6FA0FF: 0x6FA0FF,
        0x5A4426: 0xFFCB6E, 0x5F5A4C: 0xFFD98A, 0x6E3E24: 0xFFB65A, 0x6E7278: 0xFFE0A0, 0xFFF9E2: 0xFFF6D0, 0xFFF6CC: 0xFFE9A0, 0x4F8C9E: 0xFFDF9A,
        0xFFF0B8: 0xFFF6D0, 0xFFF4B0: 0xFFF9D8, 0xFFD66A: 0xFFD66A, 0xFFC24A: 0xFFC24A, 0xFFF4B8: 0xFFF6D0, 0xE8F6FF: 0xFFF2C4, 0x7FA6BC: 0xE8B868, 0xDCEEF4: 0xFFEFC0,
        0xE4472E: 0xFF6236, 0xFFF4E8: 0xFFE2C0, 0xE0C4B0: 0xFFC890, 0xF2F6FF: 0xC8DCFF, 0x9AA8D8: 0x5E7CE0, 0x8AF0FF: 0x8AF0FF,
        0xC86AC8: 0xF07AF0, 0x8E5AC0: 0x9A7AFF, 0xF2A8F0: 0xFFB8FF, 0xE08AF0: 0xF09AFF, 0x5FE0F0: 0x7AF4FF, 0xD3DAD8: 0xD8C79A, 0xDCE8EA: 0x8AD8FF, 0xDCE6EC: 0xFF7AB8,
        0xFFB6D8: 0xFFB6D8, 0xF0468E: 0xF0468E, 0x8A1E62: 0x8A1E62, 0xD2F2FF: 0xBDEBFF, 0x5F9AD8: 0x5F9AD8, 0xFFE7B0: 0xFFE7B0, 0xB98A5E: 0xC98E4E, 0xFFFBE8: 0xFFFBE8, 0xFFF3CC: 0xFFF3CC,
        0xBFDCEA: 0x9AE0FF, 0x5FA3CC: 0x4E9AE0, 0x4A2418: 0xFFC060, 0x6F97AC: 0x4E78B0, 0xFFC861: 0xFFC861, 0xF2C35A: 0xFFC95A,
        0xFFE3A0: 0xFFE9A8, 0xF0A848: 0xFFB44A, 0xFFF6DC: 0xFFF8E0, 0xFFE0A0: 0xFFE0A0, 0xFFE9A6: 0xFFF0B0, 0xD23B2E: 0xE2432F, 0x99211C: 0xA8261C,
        0xE4342A: 0xE4342A, 0xC81E1E: 0xC81E1E, 0xF04A3A: 0xF04A3A, 0xFFEB3B: 0xFFEB3B,
        0xE6DFCD: 0xF4D592, 0xB9B09B: 0xAD8648, 0x2C2A26: 0xFFC65E, 0xF2ECDC: 0xFFE8B4, 0x8F8772: 0x8E6C38, 0xF5F0E2: 0xFFE9B8,
        0xE5503A: 0xFF6A42, 0xE2442F: 0xFF5C38, 0xC22E22: 0xD8412A, 0xC9301F: 0xE04A2C, 0xF0785A: 0xFFD98A, 0xB3251B: 0xC83A26, 0x4A2A1C: 0xFFC65E, 0xE9D9B0: 0xE8C47E, 0xC4AE7E: 0x94703A,
        0xC23A24: 0xDC4E30, 0x8A2216: 0x902A1A, 0xFFE9B0: 0xFFF0B8, 0xF2E2C0: 0xE8C080, 0xBFA67C: 0x94703E, 0xFFCF7A: 0xFFCF7A,
        0xE8BE4A: 0xA08C50, 0xB98A24: 0x5C5A44, 0xF2CE5C: 0xAE9C5C, 0xDDAE38: 0x8C7E48, 0xE9BF48: 0x9C8A50, 0xCF9E2E: 0x7C7044, 0xFFE58A: 0xD8CC8C, 0xA87A1E: 0x5A5030,
        0xC98A62: 0xC8874E,0x8A4E36: 0x6E3E2C, 0xD39A70: 0xDC9E60, 0xE0B088: 0xEDB878, 0xF0C8A0: 0xF6CC90
    ]
}

@Observable final class Skies {
    static let shared = Skies()
    static let places: [ThemeID: City] = [
        .hanoi: City(name: "Hà Nội", lat: 21.028, lon: 105.852), .sapa: City(name: "Sa Pa", lat: 22.336, lon: 103.844), .bacgiang: City(name: "Bắc Giang", lat: 21.273, lon: 106.194),
        .tokyo: City(name: "Tokyo", lat: 35.659, lon: 139.745), .singapore: City(name: "Singapore", lat: 1.283, lon: 103.86), .london: City(name: "London", lat: 51.5, lon: -0.124),
        .thuonghai: City(name: "Shanghai", lat: 31.24, lon: 121.49),
        .thaibinh: City(name: "Thái Bình", lat: 20.45, lon: 106.34), .dienbien: City(name: "Điện Biên Phủ", lat: 21.386, lon: 103.017), .hue: City(name: "Huế", lat: 16.464, lon: 107.59),
        .caurong: City(name: "Đà Nẵng", lat: 16.061, lon: 108.227), .dalat: City(name: "Đà Lạt", lat: 11.94, lon: 108.458), .saigon: City(name: "Sài Gòn", lat: 10.776, lon: 106.7),
        .ben: City(name: "Tràng An", lat: 20.25, lon: 105.92)
    ]
    private var airs: [ThemeID: Air] = [:]
    @ObservationIgnored private var known: [ThemeID: (kind: Air.Kind, at: Date)] = [:]
    @ObservationIgnored private var asked: [ThemeID: Date] = [:]
    @ObservationIgnored private let fake = ProcessInfo.processInfo.environment["DOCK_AIR"].flatMap(Skies.parse)

    static func parse(_ s: String) -> Air? {
        let p = s.split(separator: ",").map(String.init)
        guard p.count == 3, let height = Int(p[0]), let kind = Air.Kind(rawValue: p[2]) else { return nil }
        return Air(height: height, isMorning: p[1] == "m", kind: kind, moon: height < 0 ? 4 : 0)
    }
    func air(_ id: ThemeID) -> Air? { Store.shared.config.realTime ? airs[id] : nil }

    func tick() {
        let id = Store.shared.theme.id
        guard Store.shared.config.realTime, let place = Skies.places[id] else { return }
        let last = known[id], isFresh = last.map { Date().timeIntervalSince($0.at) < 3 * 3600 } ?? false
        let now = fake ?? Air.at(place.lat, place.lon, Date(), isFresh ? last!.kind : .fair)
        if airs[id] != now { let isFirst = airs[id] == nil; airs[id] = now; if !isFirst { AppDelegate.shared.purgeSoon() } }
        guard fake == nil, Date().timeIntervalSince(asked[id] ?? .distantPast) > (isFresh ? 1800 : 180) else { return }
        asked[id] = Date()
        let url = URL(string: "https://api.open-meteo.com/v1/forecast?latitude=\(place.lat)&longitude=\(place.lon)&current=weather_code")!
        URLSession.shared.dataTask(with: url) { data, _, _ in
            let json = data.flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] }, current = json?["current"] as? [String: Any]
            guard let code = (current?["weather_code"] as? NSNumber)?.intValue else { return }
            DispatchQueue.main.async { self.known[id] = (Air.kind(code), Date()); self.tick() }
        }.resume()
    }
}

extension Stage {
    func heavens(_ a: Air) {
        let isOpen = a.kind == .clear || a.kind == .fair, depth = min(1, Double(-a.height) / 50), climb = min(1, max(0, Double(a.height) / 45))
        if isOpen, a.height >= -3 {
            let x = w * (a.isMorning ? 0.14 + 0.34 * climb : 0.86 - 0.34 * climb), y = top - (8 + 34 * min(1, Double(max(0, a.height)) / 24)) * k, isLow = a.height < 9
            Tone.light {
                sprite("sun\(isLow)", scaled(CGRect(x: -22, y: -22, width: 44, height: 44), k), x, y) { g, _ in
                    let k = self.k, c: UInt32 = isLow ? 0xFF7A3E : 0xFFD04A
                    g.fill(oval(0, 0, 22 * k, 22 * k), with: .radialGradient(Gradient(colors: [Color(hex: c, 0.55), Color(hex: c, 0)]), center: .zero, startRadius: 6 * k, endRadius: 22 * k))
                    g.fill(oval(0, 0, 9 * k, 9 * k), with: .linearGradient(Gradient(colors: isLow ? [Color(hex: 0xFFC46A), Color(hex: 0xF2603A)] : [Color(hex: 0xFFF3B8), Color(hex: 0xFFC63E)]), startPoint: pt(0, -9 * k), endPoint: pt(0, 9 * k)))
                }
            }
        }
        if isOpen, a.height < -3 {
            for i in 0..<Int(w / (30 * k)) {
                let r = (0.5 + 0.6 * hash(i, 71)) * k, l = CALayer(); l.backgroundColor = CGColor(srgbRed: 1, green: 1, blue: 0.94, alpha: 1); l.frame = CGRect(x: radius + hash(i, 72) * (w - radius * 2), y: 3 * k + hash(i, 73) * 34 * k, width: r * 2, height: r * 2); l.cornerRadius = r
                into.addSublayer(l); loop(l, "opacity", 3 + 4 * hash(i, 74), off: hash(i, 75), [0.85, 0.25, 0.85])
            }
            moon(a.moon, w * a.moonAt, top - (30 + 14 * depth) * k)
        }
        let n = [Air.Kind.clear: 0, .fair: 3, .cloudy: 7, .fog: 3, .rain: 8, .snow: 7, .storm: 9][a.kind] ?? 0
        for i in 0..<n {
            let v = i % 6, W = 48 * k, z = 0.8 + 0.5 * hash(i, 81), heavy = a.kind == .rain || a.kind == .storm
            let l = art("sky\(v)\(heavy)", CGRect(x: -46, y: -17, width: 92, height: 22), 0, top - (40 + 11 * hash(i, 82)) * k, z) { Skies.cloud($0, v, heavy) }
            let span = w + W * 4, sec = span / ((heavy ? 5.5 : 3) * (0.7 + 0.6 * hash(i, 83)) * k), off = (Double(i) + 0.5 * hash(i, 84)) / Double(n)
            loop(l, "position.x", sec, off: off, [-W * 2, w + W * 2]); sampled(l, "opacity", sec, off: off, 40) { let x = -W * 2 + span * $0; return (heavy ? 0.96 : 0.9) * min(1, max(0, min(x, self.w - x) - self.radius * 0.4) / (W * 1.1)) }
        }
        guard a.kind == .storm else { return }
        for i in 0..<2 {
            let l = Tone.light { sprite("bolt", scaled(CGRect(x: -16, y: -2, width: 32, height: 44), k), w * (0.24 + 0.5 * Double(i)), top - 42 * k) { g, _ in g.withCGContext { c in
                let i = Ink(c: c); c.scaleBy(x: self.k, y: self.k); i.glow(0, 12, 16, 0xBFD8FF, 0.7); i.f("M2 0 L-6 17 L-1 16 L-6 38 L8 12 L2 13 L7 0 Z", 0xFFF8D0)
            } } }
            loop(l, "opacity", 11 + 4 * Double(i), off: 0.3 + 0.45 * Double(i), times: [0, 0.01, 0.02, 0.03, 0.06, 1], [0, 1, 0.2, 1, 0, 0])
        }
    }
    private func moon(_ phase: Int, _ x: Double, _ y: Double) {
        Tone.light {
            sprite("moon\(phase)", scaled(CGRect(x: -18, y: -18, width: 36, height: 36), k), x, y) { g, _ in
                let k = self.k, R = 7.6 * k, u = Double(phase) / 16, bend = cos(u * 2 * .pi), isWaxing = u < 0.5
                g.fill(oval(0, 0, 18 * k, 18 * k), with: .radialGradient(Gradient(colors: [Color(hex: 0xDCE8FF, 0.4), Color(hex: 0xDCE8FF, 0)]), center: .zero, startRadius: 5 * k, endRadius: 18 * k))
                g.fill(oval(0, 0, R, R), with: .color(Color(hex: 0x3C4664, 0.9)))
                var p = Path(); let side = isWaxing ? 1.0 : -1.0
                for j in 0...24 { let a = -Double.pi / 2 + Double.pi * Double(j) / 24; let q = pt(side * cos(a) * R, sin(a) * R); if j == 0 { p.move(to: q) } else { p.addLine(to: q) } }
                for j in (0...24).reversed() { let a = -Double.pi / 2 + Double.pi * Double(j) / 24; p.addLine(to: pt(side * bend * cos(a) * R, sin(a) * R)) }
                p.closeSubpath(); g.fill(p, with: .color(Color(hex: 0xFFF6DA)))
            }
        }
    }
    func weather(_ a: Air) {
        switch a.kind {
        case .rain: rain(1); splashes()
        case .storm: rain(1.6); splashes()
        case .snow: Tone.light { falling("flake", 15, 0.32, 14 * k, 6 * k, top + 2 * k, 0.07, sway: 7, edged: true) { g, _ in g.fill(oval(0, 0, 5, 5), with: .radialGradient(Gradient(colors: [.white, .white, Color(hex: 0xEAF3FF, 0)]), center: .zero, startRadius: 0, endRadius: 5)) } }
        case .fog: for i in 0..<9 { let W = (190 + 130 * hash(i, 91)) * k; fog(W, 0.07, top - (4 + 34 * hash(i, 92)) * k, (3 + 3 * hash(i, 93)) * k, hash(i, 94)) { x in 0.85 * min(1, max(0, min(x, self.w - x) - self.radius) / W) } }
        default: break
        }
    }
    private func rain(_ thick: Double) {
        let clip = group(CGRect(x: 0, y: 0, width: w, height: top + 1 * k)) {
            for (n, gap, long, speed, wide, alpha) in [(0, 11.0, 6.0, 120.0, 0.6, 0.55), (1, 17.0, 9.5, 170.0, 0.9, 0.8)] {
                let P = (34 + 13 * Double(n)) * k, lean = P * 0.16, H = top + P
                let l = Tone.light { sprite("rain\(n)\(thick)", CGRect(x: 0, y: 0, width: w, height: H), 0, 0) { g, _ in
                    let k = self.k
                    for i in 0..<Int(self.w / (gap / thick * k)) {
                        let x = self.radius + hash(i, n + 101) * (self.w - self.radius * 2); var y = hash(i, n + 111) * P - P, r = 0
                        while y < H { let d = lean * y / P; g.stroke(Path { $0.move(to: pt(x - d, y)); $0.addLine(to: pt(x - d - 0.16 * long * k, y + long * k)) }, with: .color(Color(hex: r % 2 == 0 ? 0xCFE4F6 : 0x9CC0E0, alpha)), style: StrokeStyle(lineWidth: wide * k, lineCap: .round)); y += P * 2; r += 2 }
                        y = hash(i, n + 111) * P; while y < H { let d = lean * y / P; g.stroke(Path { $0.move(to: pt(x - d, y)); $0.addLine(to: pt(x - d - 0.16 * long * k, y + long * k)) }, with: .color(Color(hex: 0xCFE4F6, alpha)), style: StrokeStyle(lineWidth: wide * k, lineCap: .round)); y += P * 2 }
                    }
                } }
                loop(l, "position", P / (speed * k), [CGPoint(x: lean, y: -P), CGPoint(x: 0, y: 0)])
            }
        }
        clip.masksToBounds = true
    }
    private func splashes() {
        for i in 0..<Int(w / (34 * k)) {
            let r = 4 * k, l = Tone.light { sprite("splash", CGRect(x: -r - 1, y: -r * 0.4, width: r * 2 + 2, height: r * 0.8), radius + hash(i, 121) * (w - radius * 2), top + (1 + 9 * hash(i, 122)) * k) { g, _ in g.stroke(oval(0, 0, r, r * 0.26), with: .color(Color(hex: 0xE4F2FF)), lineWidth: 0.7) } }, sec = 1 + 0.7 * hash(i, 123)
            loop(l, "transform.scale", sec, off: hash(i, 124), [0.15, 1.0]); loop(l, "opacity", sec, off: hash(i, 124), [0.85, 0])
        }
    }
}

extension Skies {
    private static let shapes: [[(Double, Double, Double)]] = [
        [(-24, -2, 7), (-12, -6, 9), (2, -4, 8), (14, -3, 7), (25, -1, 5)],
        [(-30, -1, 5), (-19, -4, 7), (-6, -3, 6.4), (6, -7, 9), (20, -4, 8), (32, -1, 4.6)],
        [(-14, -2, 6), (-4, -6, 8.6), (8, -3, 6.6)],
        [(-34, -1, 4), (-22, -2, 6), (-9, -5, 8.4), (5, -2, 6), (17, -3, 6.4), (29, -1, 4)],
        [(-20, -3, 7.4), (-8, -2, 6), (4, -5, 8), (16, -2, 5.4)],
        [(-26, -1, 5), (-14, -7, 9.4), (1, -3, 7), (13, -6, 8.4), (26, -2, 6)]
    ]
    static func cloud(_ i: Ink, _ v: Int, _ isHeavy: Bool) {
        let shape = shapes[v % shapes.count], a = shape.first!.0 - 5, b = shape.last!.0 + 5
        let top: UInt32 = isHeavy ? 0xAEB9C6 : 0xFFFFFF, low: UInt32 = isHeavy ? 0x6F7D8E : 0xC4D3E2
        var p = Path(); for (x, y, r) in shape { p.addPath(oval(x, y, r, r * 0.92)) }; p.addPath(i.r(a, -3, b - a, 6, 3))
        i.v(p, [top, top, low]); i.clip(p) { for (x, y, r) in shape { i.glow(x - r * 0.25, y - r * 0.3, r * 1.05, isHeavy ? 0xC6D0DA : 0xFFFFFF, 0.75) }; i.v(i.r(a, -1, b - a, 5), [low, low], [0, 0.8]) }
    }
}
