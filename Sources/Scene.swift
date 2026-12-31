import SwiftUI

/// Nền dock của mọi theme trừ Bến sông. Khung vẽ cao hơn dock một đoạn `head` để cảnh có chỗ đứng trên mép.
struct Scene: Seen {
    static let head = 64.0, small = 320.0       // khung xem trước chỉ cần một đoạn nền
    var theme: Theme
    var w: Double; var h: Double; var k: Double
    var x0 = 0.0
    var t = 60.0, cars = 5
    var still = false           // chỉ vẽ nền đứng yên, phần động do DockLive vẽ
    var air: Air? = nil
    static func moves(_ id: ThemeID) -> Bool { ![.kinh, .kinhtrong, .suong, .muc, .phienda, .dan, .khay].contains(id) }

    var seen: some View {
        let shape = DockShape(radius: theme.radius * k)
        ZStack(alignment: .topLeading) {
            Group {
                switch theme.id {
                case .kinh: Color.clear.glass(shape.radius)
                case .kinhtrong: Color.clear.glass(shape.radius, isClear: true).overlay(shape.strokeBorder(.white.opacity(0.35), lineWidth: 1))
                case .suong: Color.clear.glass(shape.radius).overlay(shape.fill(LinearGradient(colors: [Color(hex: 0xF7FAFB, 0.86), Color(hex: 0xDCE7EB, 0.78)], startPoint: .top, endPoint: .bottom))).overlay(shape.strokeBorder(.white, lineWidth: 1.2))
                case .muc: shape.fill(Color(hex: 0x0D0E10)).overlay(shape.strokeBorder(.white.opacity(0.09)))
                default:
                    // Hoạ tiết đứng yên theo màn hình, chỉ khuôn dock nở ra nên không phải vẽ lại khi phóng to.
                    Tone.with(air) { Backdrop.image(theme.id, k, h, wide: w > Self.small || x0 != 0) }
                        .frame(width: w > Self.small || x0 != 0 ? 3400 : Self.small, height: h).offset(x: -x0.rounded(.down)).frame(width: w, alignment: .topLeading).clipShape(shape)
                }
            }
            .frame(width: w, height: h).offset(y: Self.head * k)
            if !still, Self.moves(theme.id) {
                Canvas { g, _ in Pen.framed(g, w, h, k) { Pen(g: $0, w: w, h: h, k: k, t: t, cars: cars, shape: shape).draw(theme) } }
                    .frame(width: w, height: h + Self.head * k)
            }
        }
        .frame(width: w, height: h + Self.head * k, alignment: .topLeading)
    }
}

func poly(_ p: [(Double, Double)]) -> Path { var q = Path(); for (i, a) in p.enumerated() { let c = CGPoint(x: a.0, y: a.1); if i == 0 { q.move(to: c) } else { q.addLine(to: c) } }; q.closeSubpath(); return q }
func box(_ x: Double, _ y: Double, _ w: Double, _ h: Double) -> Path { Path(CGRect(x: x, y: y, width: w, height: h)) }
func oval(_ cx: Double, _ cy: Double, _ rx: Double, _ ry: Double) -> Path { Path(ellipseIn: CGRect(x: cx - rx, y: cy - ry, width: rx * 2, height: ry * 2)) }
func hash(_ i: Int, _ s: Int = 0) -> Double { var z = UInt64(bitPattern: Int64(i)) &* 0x9E3779B97F4A7C15 &+ UInt64(bitPattern: Int64(s)) &* 0xD1B54A32D192ED03 &+ 0x2545F491; z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9; z = (z ^ (z >> 27)) &* 0x94D049BB133111EB; z ^= z >> 31; return Double(z >> 12) / Double(UInt64(1) << 52) }

// MARK: - Hoạ tiết tĩnh

struct Backdrop: Seen {
    var id: ThemeID; var k: Double
    private static var cache: [(key: String, img: Image)] = []
    static func purge() { cache = [] }
    /// Vẽ một lần thành ảnh. Nền có hàng nghìn nét (mũi len, vảy sóng), để GPU vẽ lại mỗi khung hình thì cảnh bị chậm.
    @MainActor static func image(_ id: ThemeID, _ k: Double, _ h: Double, wide: Bool = true) -> Image {
        let key = "\(id.rawValue)\(Tone.tag) \((k * 200).rounded()) \((h * 2).rounded()) \(wide)"
        if let c = cache.first(where: { $0.key == key }) { return c.img }
        guard var c = shot(id, k, h, wide ? 3400 : Scene.small) else { return Image(systemName: "square") }
        if !wide { // chép riêng đoạn đầu, không giữ lại ảnh lớn
            let W = Int(Scene.small * 2), x = CGContext(data: nil, width: W, height: c.height, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
            if let p = c.cropping(to: CGRect(x: 0, y: 0, width: W, height: c.height)), let x { x.draw(p, in: CGRect(x: 0, y: 0, width: W, height: c.height)); c = x.makeImage() ?? c }
        }
        let i = Image(decorative: c, scale: 2); cache.append((key, i)); let big = cache.indices.filter { cache[$0].key.hasSuffix("true") }; if big.count > 2 { cache.remove(at: big[0]) }
        if cache.count > 40 { cache.removeFirst(10) }; return i
    }
    @MainActor static func shot(_ id: ThemeID, _ k: Double, _ h: Double, _ w: Double) -> CGImage? {
        let full = Backdrop(id: id, k: k).frame(width: 3400, height: h)
        return Snap(full, 2).cgImage
    }
    func v(_ c: [UInt32], _ s: CGSize) -> GraphicsContext.Shading { .linearGradient(Gradient(colors: c.map { Color(hex: $0) }), startPoint: .zero, endPoint: CGPoint(x: 0, y: s.height)) }

    var seen: some View {
        Canvas { g, s in
            let all = box(0, 0, s.width, s.height), H = s.height; var r = RNG(s: 91)
            switch id {
            case .phienda: slab(g, s, [0xEFECE7, 0xE2DED7, 0xD3CEC5], 0.55)
            case .dan: slab(g, s, [0xF3F4F5, 0xE2E4E6, 0xD2D5D8], 0.5)
            case .khay: plank(g, s)
            case .gachbong: tiles(g, s)
            case .sonmai: g.fill(all, with: v([0xA82A1B, 0x7C1A14, 0x4A0E0D], s)); gold(g, s, &r)
            case .sapa: g.fill(all, with: v([0x8DB2B4, 0x4B757B], s))
            case .tau:
                g.fill(all, with: v([0x6FA354, 0x2F6B39], s))
                var x = -80.0; var i = 0
                while x < s.width { let b = (70 + r.next() * 90) * k, cs: [UInt32] = [0x86B95A, 0x5C9A48, 0xB9C45A, 0x3F8143, 0x9CCB6A], c = cs[i % 5]
                    let q = poly([(x, 0), (x + b, 0), (x + b - 26 * k, H), (x - 26 * k, H)]); g.fill(q, with: .color(Color(hex: c, 0.75)))
                    g.scoped { l in l.clip(to: q); var y = x - 30 * k; while y < x + b { l.stroke(Path { p in p.move(to: CGPoint(x: y + 26 * k, y: 0)); p.addLine(to: CGPoint(x: y, y: H)) }, with: .color(Color(hex: 0x1F4D2A, 0.25)), lineWidth: 1.2 * k); y += 6 * k } }
                    g.stroke(Path { p in p.move(to: CGPoint(x: x + b, y: 0)); p.addLine(to: CGPoint(x: x + b - 26 * k, y: H)) }, with: .color(Color(hex: 0xD9C48A)), lineWidth: 2.2 * k)
                    x += b; i += 1 }
                g.fill(box(0, H * 0.7, s.width, H * 0.3), with: .linearGradient(Gradient(colors: [.clear, Color(hex: 0x123A20, 0.7)]), startPoint: CGPoint(x: 0, y: H * 0.7), endPoint: CGPoint(x: 0, y: H)))
            case .caphe:
                let n = 3; for i in 0..<n { let y = Double(i) * H / 3, c: [UInt32] = [0x8A5631, 0x7A4828, 0x643A20]
                    g.fill(box(0, y, s.width, H / 3), with: .color(Color(hex: c[i])))
                    for j in 0..<5 { var p = Path(); let b = y + (Double(j) + 0.3 + r.next() * 0.5) * H / 15, ph = r.next() * 9; p.move(to: CGPoint(x: 0, y: b)); var x = 0.0; while x < s.width { x += 26; p.addLine(to: CGPoint(x: x, y: b + 1.5 * sin(x * 0.008 + ph) + 0.8 * sin(x * 0.021 + ph))) }; g.stroke(p, with: .color(Color(hex: 0x3A1F10, 0.3)), lineWidth: 0.9) }
                    var x = r.next() * 300; while x < s.width { g.fill(box(x, y, 1.4, H / 3), with: .color(Color(hex: 0x2A150A, 0.7))); for q in [-5.0, 5] { g.fill(oval(x + q * k, y + H / 6, 1.1 * k, 1.1 * k), with: .color(Color(hex: 0x2A150A, 0.6))) }; x += (260 + r.next() * 260) * k }
                    g.fill(box(0, y, s.width, 1.2), with: .color(Color(hex: 0x2A150A, 0.65))); g.fill(box(0, y + 1.2, s.width, 0.8), with: .color(.white.opacity(0.12))) }
            case .tet:
                g.fill(all, with: v([0xFCEFE6, 0xF5D9CB], s)); let q = 15 * k
                var y = 0.0, row = 0; while y < H + q { var x = row % 2 == 0 ? 0 : q; while x < s.width + q { for j in 1...3 { let z = q * Double(j) / 3; g.stroke(Path { p in p.addArc(center: CGPoint(x: x, y: y + q * 0.6), radius: z, startAngle: .degrees(180), endAngle: .degrees(360), clockwise: false) }, with: .color(Color(hex: 0xD9A05A, 0.3)), lineWidth: 0.8) }; x += q * 2 }; y += q * 0.62; row += 1 }
            case .hanoi: g.fill(all, with: v([0x86B08A, 0x4A8268, 0x24523F], s))
            default: break
            }
        }
    }

    private func slab(_ g: GraphicsContext, _ s: CGSize, _ cs: [UInt32], _ a: Double) {
        g.fill(box(0, 0, s.width, s.height), with: v(cs, s))
        g.fill(box(0, 0, s.width, s.height * 0.5), with: .linearGradient(Gradient(colors: [.white.opacity(a), .white.opacity(0)]), startPoint: .zero, endPoint: CGPoint(x: 0, y: s.height * 0.5)))
        g.fill(box(0, 0, s.width, 1), with: .color(.white.opacity(0.9))); g.fill(box(0, s.height - 1, s.width, 1), with: .color(.black.opacity(0.1)))
    }
    private func plank(_ g: GraphicsContext, _ s: CGSize) {
        let H = s.height; g.fill(box(0, 0, s.width, H), with: v([0x7E563B, 0x6A452E, 0x553522], s))
        for i in 0..<11 {
            var p = Path(); let y = (Double(i) + 0.3 + 0.5 * hash(i, 3)) * H / 11, wave = 0.0016 + 0.0012 * hash(i, 4), amp = (1.6 + 2.6 * hash(i, 5)) * k, phase = hash(i, 6) * 9; p.move(to: CGPoint(x: 0, y: y)); var x = 0.0
            while x < s.width { x += 30; p.addLine(to: CGPoint(x: x, y: y + amp * sin(x * wave * 2 + phase) + amp * 0.4 * sin(x * wave * 5 + phase))) }
            g.stroke(p, with: .color(i % 3 == 0 ? Color(hex: 0xC89468, 0.09) : Color(hex: 0x2A160B, 0.1)), lineWidth: (0.8 + 2.4 * hash(i, 7)) * k)
        }
        g.fill(box(0, 0, s.width, H * 0.42), with: .linearGradient(Gradient(colors: [Color(hex: 0xFFE4C4, 0.16), Color(hex: 0xFFE4C4, 0)]), startPoint: .zero, endPoint: CGPoint(x: 0, y: H * 0.42)))
        g.fill(box(0, 0, s.width, 1), with: .color(Color(hex: 0xFFE4C4, 0.35)))
    }
    private func gold(_ g: GraphicsContext, _ s: CGSize, _ r: inout RNG) {
        for _ in 0..<600 { let x = r.next() * s.width, y = r.next() * s.height, z = 0.5 + pow(r.next(), 4) * 4.5, a = r.next() * 3
            g.fill(poly([(x + cos(a) * z, y + sin(a) * z), (x + cos(a + 2) * z, y + sin(a + 2) * z), (x + cos(a + 4.4) * z * 0.7, y + sin(a + 4.4) * z * 0.7)]), with: .color(Color(hex: 0xE8B954, 0.35 + r.next() * 0.55))) }
    }
    /// Gạch bông: bốn viên xoay quanh một bông hoa, có đường chạy viền trên dưới.
    private func tiles(_ g: GraphicsContext, _ s: CGSize) {
        let q = (s.height - 14 * k) / 1.5, top = 5 * k, cream = Color(hex: 0xF1E4C8), teal = Color(hex: 0x1F6466), ochre = Color(hex: 0xDD9E35), brick = Color(hex: 0xB9482E)
        g.fill(box(0, 0, s.width, s.height), with: .color(teal))
        g.scoped { l in
            l.clip(to: box(0, top, s.width, s.height - 14 * k))
            var y = top, row = 0
            while y < s.height { var x = 0.0, col = 0
                while x < s.width {
                    let c = CGPoint(x: x + q / 2, y: y + q / 2)
                    l.fill(box(x, y, q, q), with: .color((row + col) % 2 == 0 ? cream : Color(hex: 0xE4D1AA)))
                    for (dx, dy) in [(0.0, 0.0), (q, 0), (0, q), (q, q)] { l.scoped { m in m.clip(to: box(x, y, q, q)); m.fill(oval(x + dx, y + dy, q * 0.36, q * 0.36), with: .color(teal)); m.fill(oval(x + dx, y + dy, q * 0.25, q * 0.25), with: .color(ochre)); m.fill(oval(x + dx, y + dy, q * 0.11, q * 0.11), with: .color(brick)) } }
                    for i in 0..<8 { let a = Double(i) * .pi / 4, L = i % 2 == 0 ? q * 0.4 : q * 0.27; var p = Path(); let e = CGPoint(x: c.x + cos(a) * L, y: c.y + sin(a) * L); p.move(to: c)
                        p.addQuadCurve(to: e, control: CGPoint(x: c.x + cos(a - 0.5) * L * 0.62, y: c.y + sin(a - 0.5) * L * 0.62)); p.addQuadCurve(to: c, control: CGPoint(x: c.x + cos(a + 0.5) * L * 0.62, y: c.y + sin(a + 0.5) * L * 0.62)); l.fill(p, with: .color(i % 2 == 0 ? brick : teal)) }
                    l.fill(oval(c.x, c.y, q * 0.07, q * 0.07), with: .color(ochre))
                    l.stroke(box(x, y, q, q), with: .color(Color(hex: 0x6E6048, 0.35)), lineWidth: 0.6)
                    x += q; col += 1 }
                y += q; row += 1 }
        }
        g.fill(box(0, top, s.width, 1), with: .color(cream)); g.fill(box(0, s.height - 9.5 * k, s.width, 1), with: .color(cream))
    }
}

// MARK: - Cảnh động

struct Pen {
    var g: GraphicsContext
    let w: Double, h: Double, k: Double, t: Double
    let cars: Int
    let shape: DockShape
    static let floor = 9
    var part: Int?
    func on(_ n: Int) -> Bool { part == nil || part == n }
    var live: Bool { part == nil }
    static func framed(_ g: GraphicsContext, _ w: Double, _ h: Double, _ k: Double, _ f: (GraphicsContext) -> Void) { g.scoped { l in l.clip(to: box(0, 0, w, h + Scene.head * k)); f(l) } }
    var top: Double { Scene.head * k }
    var bot: Double { top + h }
    var body: Path { shape.path(in: CGRect(x: 0, y: top, width: w, height: h)) }
    func c(_ x: UInt32, _ a: Double = 1) -> GraphicsContext.Shading { .color(Color(hex: x, a)) }
    func line(_ p: [(Double, Double)], _ s: GraphicsContext.Shading, _ lw: Double, _ gg: GraphicsContext? = nil) { var q = Path(); for (i, a) in p.enumerated() { let z = CGPoint(x: a.0, y: a.1); if i == 0 { q.move(to: z) } else { q.addLine(to: z) } }; (gg ?? g).stroke(q, with: s, style: StrokeStyle(lineWidth: lw, lineCap: .round, lineJoin: .round)) }
    func glow(_ x: Double, _ y: Double, _ r: Double, _ col: UInt32, _ a: Double, _ gg: GraphicsContext? = nil) { (gg ?? g).fill(oval(x, y, r, r), with: .radialGradient(Gradient(colors: [Color(hex: col, a), Color(hex: col, 0)]), center: CGPoint(x: x, y: y), startRadius: 0, endRadius: r)) }
    func rim(_ col: UInt32, _ a: Double, _ lw: Double = 1) { g.stroke(shape.inset(by: lw / 2).path(in: CGRect(x: 0, y: top, width: w, height: h)), with: c(col, a), lineWidth: lw) }
    func inside(_ f: (GraphicsContext) -> Void) { g.scoped { l in l.clip(to: body); f(l) } }
    /// 0 ở hai đầu bo góc, 1 ở giữa.
    func edge(_ x: Double, _ m: Double = 40) -> Double { min(1, max(0, min(x, w - x) - shape.radius * 0.6) / (m * k)) }

    func draw(_ th: Theme) {
        switch th.id {
        case .gachbong: rim(0x123F42, 1, 1.5)
        case .sonmai: sonmai()
        case .sapa: sapa()
        case .tau: tau()
        case .caphe: caphe()
        case .tet: tet()
        case .hanoi: hanoi()
        case .thanchi: thanchi()
        default: if Mural.ids.contains(th.id) { mural(th.id) }
        }
    }

    func sonmai() {
        inside { l in var r = RNG(s: 77)
            for side in [-1.0, 1.0] { for _ in 0..<Int(50) { let u = r.next() * r.next(), x = side < 0 ? u * h * 0.62 : w - u * h * 0.62, y = top + r.next() * h, z = 2 + r.next() * 4; var p: [(Double, Double)] = []
                for i in 0..<5 { let a = Double(i) / 5 * 2 * .pi + r.next() * 0.7, d = z * (0.6 + r.next() * 0.5); p.append((x + cos(a) * d, y + sin(a) * d)) }
                l.fill(poly(p), with: c(0xF3E6CB, 0.35 + 0.5 * (1 - u))) } } }
        rim(0xD9A94E, 0.75)
    }

    // MARK: Nhập vai

    func ridge(_ s: Double, _ amp: Double, _ y: Double, _ x: Double) -> Double { y - amp * (0.5 + 0.28 * sin(x / k * 0.011 * s + s * 3) + 0.16 * sin(x / k * 0.027 * s + s * 7) + 0.07 * sin(x / k * 0.071 + s)) }
    static func trainProgress(_ t: Double) -> Double? { let u = t.truncatingRemainder(dividingBy: 46); return u < 20 ? u / 20 : nil }
}
