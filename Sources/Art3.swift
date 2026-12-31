import Metal
import QuartzCore
import SwiftUI

extension Art {
    // MARK: Phố cổ (vẽ xong gom thành điểm ảnh)

    static let folkFrame = CGRect(x: -9, y: -28, width: 20, height: 30)
    static func folk(_ i: Ink, _ n: Int, _ step: Double) { switch n { case 0: person(i, 0xF7F3EE, 0xF7F3EE, hat: true, step: step, dress: true); case 1: person(i, 0xC2274E, 0xF7F3EE, step: step, dress: true); case 2: person(i, 0x3E6E9C, 0x2C2A33, step: step); default: person(i, 0x7A4E9C, 0x26222B, hat: true, step: step) } }

    // MARK: Hoa đào

    static func bloom(_ i: Ink, _ x: Double, _ y: Double, _ z: Double, _ rot: Double, _ q: Int) {
        i.at(x, y, z / 10, rot: rot) {
            for j in 0..<5 { i.at(0, 0, 1, rot: Double(j) * 1.2566) { let p = SVG.path("M0 0 C-5 -2.6 -6.2 -8 -3 -10.4 C-1.8 -11.2 -0.8 -10.8 0 -9.8 C0.8 -10.8 1.8 -11.2 3 -10.4 C6.2 -8 5 -2.6 0 0 Z"); i.v(p, q % 3 == 0 ? [0xFFE6EC, 0xF58FAE] : [0xFFCDDA, 0xEE6E95]); i.clip(p) { for n in -2...2 { i.l(0, 0, Double(n) * 1.7, -9.4, 0xD94A78, 0.28, 0.5) } }; i.s(p, 0xDB5A84, 0.35, 0.6) } }
            i.f(oval(0, 0, 1.7, 1.7), 0xC2274E); for j in 0..<9 { let a = Double(j) / 9 * 2 * .pi, r = 3.4 + 1 * hash(j, q); i.l(0, 0, cos(a) * r, sin(a) * r, 0xFFF0D0, 0.35); i.f(oval(cos(a) * r, sin(a) * r, 0.65, 0.65), 0xF7C23C) } }
    }
    static let branchFrame = CGRect(x: -12, y: -56, width: 300, height: 90)
    static func branch(_ i: Ink) {
        func wood(_ q: [(P, Double)]) { let p = ribbon(q); i.v(p, [0x8A5A44, 0x43271E]); i.clip(p) { for j in 0..<q.count - 1 { for n in 0..<7 { let m = lerp(q[j].0, q[j + 1].0, Double(n) / 7), w = q[j].1; i.l(m.x, m.y - w, m.x + 1, m.y + w * 0.4, 0x2A1610, 0.4, 0.6); i.l(m.x + 2, m.y - w * 0.7, m.x + 6, m.y - w * 0.8, 0xC79A84, 0.4, 0.5) } } } }
        wood([(pt(-8, 30), 5.4), (pt(6, 6), 4.6), (pt(34, -9), 3.8), (pt(74, -6), 3.1), (pt(118, -8), 2.5), (pt(164, -5), 2), (pt(210, -11), 1.5), (pt(262, -9), 0.8)])
        let twigs: [[(P, Double)]] = [[(pt(26, -8), 2.2), (pt(40, -22), 1.6), (pt(48, -40), 0.7)], [(pt(66, -7), 2), (pt(82, -24), 1.4), (pt(104, -34), 0.6)], [(pt(108, -8), 1.7), (pt(124, -26), 1.2), (pt(138, -46), 0.5)], [(pt(150, -6), 1.5), (pt(172, -20), 1), (pt(192, -38), 0.5)], [(pt(205, -11), 1.2), (pt(222, -24), 0.8), (pt(240, -30), 0.4)], [(pt(40, -20), 1), (pt(58, -28), 0.8), (pt(70, -42), 0.4)], [(pt(124, -24), 0.9), (pt(150, -34), 0.6), (pt(162, -46), 0.3)]]
        for t in twigs { wood(t) }
        func leaf(_ x: Double, _ y: Double, _ a: Double, _ L: Double) { i.at(x, y, L / 8, rot: a) { i.v("M0 0 C2 -2.6 6 -2.4 8 0 C6 1.6 2 1.6 0 0 Z", [0xA8D06A, 0x5E9A40]); i.l(0.4, 0, 7, -0.1, 0xE2F0B8, 0.3) } }
        for (x, y, a) in [(48.0, -40.0, -1.0), (105, -34, -0.3), (138, -46, -1.3), (192, -38, -0.8), (240, -30, -0.4), (262, -9, -0.2), (70, -42, -1), (162, -46, -0.6), (90, -7, 0.6), (180, -8, 0.7)] { leaf(x, y, a, 9); leaf(x, y, a - 0.8, 6.6) }
        let bl: [(Double, Double, Double)] = [(12, 0, 9), (30, -16, 8), (47, -31, 7.4), (56, -12, 7), (70, -36, 7.6), (82, -22, 8.6), (99, -31, 7), (96, -5, 7.4), (118, -18, 7.6), (133, -38, 8.4), (126, -4, 6), (150, -31, 7), (164, -16, 8), (187, -34, 8.2), (158, -43, 5.6), (184, -8, 7), (206, -16, 6.4), (224, -24, 7.6), (236, -9, 7.4), (256, -10, 6), (38, 0, 6)]
        for (j, b) in bl.enumerated() { bloom(i, b.0, b.1, b.2, Double(j) * 0.9, j) }
        for (x, y) in [(40.0, -44.0), (58, -26), (110, -37), (142, -50), (172, -26), (198, -42), (244, -33), (268, -10), (214, -30), (88, -14), (146, -9), (18, -14)] { i.f(oval(x, y + 1.6, 1.3, 1.2), 0x7A2A36); i.v(oval(x, y, 1.9, 2.4), [0xF9A3BC, 0xDB3F70]) }
        for (x, y) in [(76.0, -4.0), (172, -4)] { i.l(x, y, x, y + 7, 0xC8241F, 0.5); i.at(x, y + 6.4, 1) { i.v(i.r(-4, 0, 8, 11.6, 0.8), [0xE5382F, 0xA81A18]); i.f("M-4 0 L4 0 L0 4.4 Z", 0xC02620); i.s("M-4 0 L0 4.4 L4 0", 0xF2C94C, 0.4); i.f(oval(0, 5.6, 1.9, 1.9), 0xF7D25A); i.text("福", 0, 5.6, 2.6, 0xB01F1A); i.l(0, 11.6, 0, 15, 0xF2C94C, 0.8) } }
    }

    // MARK: Đà Nẵng về đêm

    static func city(_ i: Ink, _ s: Int) {
        for j in 0..<17 { let x = -146 + Double(j) * 17, H = 12 + 18 * hash(j, s) * sin((Double(j) + 1) / 18 * .pi); i.v(i.r(x, -H, 18, H + 1), [0x2C2F66, 0x1D1C48]); for q in 0..<12 where hash(q, j + s) < 0.45 { i.f(i.r(x + 2 + Double(q % 5) * 3, -H + 2 + Double(q / 5) * 4, 1.2, 1.4), 0xFFD98A, 0.6) } }
        let B: [(Double, Double, Double, Int)] = [(-112, 15, 26, 0), (-90, 13, 37, 1), (-66, 17, 30, 2), (-42, 12, 47, 3), (-22, 18, 34, 0), (2, 15, 53, 4), (24, 17, 31, 1), (48, 12, 42, 2), (68, 18, 27, 0), (94, 13, 34, 3), (114, 14, 20, 1)]
        for (n, b) in B.enumerated() { let (x, w, H, k) = b; let p: Path = k == 4 ? SVG.path("M\(x) 1 L\(x) \(-H * 0.9) C\(x + 2) \(-H) \(x + w * 0.5) \(-H * 1.02) \(x + w) \(-H * 0.8) L\(x + w) 1 Z") : k == 3 ? SVG.path("M\(x) 1 L\(x) \(-H + 6) L\(x + w / 2) \(-H) L\(x + w) \(-H + 6) L\(x + w) 1 Z") : i.r(x, -H, w, H + 1)
            i.v(p, [[0x4C5CA8, 0x23265C], [0x5A4A94, 0x2A2358], [0x3C6A94, 0x1E2E5A], [0x6A5490, 0x2E2558], [0x3E86B4, 0x1F3264]][k]); i.clip(p) { let nx = Int(w / 2.5); var y = -H + 4; var r = 0; while y < -1 { for q in 0..<nx { let h = hash(q + r * 17, n + s); if h < 0.62 { i.f(i.r(x + 1.2 + Double(q) * 2.5, y, 1.5, 1.7), h < 0.4 ? 0xFFE3A0 : h < 0.52 ? 0xA8E4FF : 0xFFB37A, 0.95) } }; y += 3; r += 1 }; i.f(i.r(x + w - 2.4, -H, 2.4, H), 0x0A0A24, 0.3); i.l(x + 0.4, -H, x + 0.4, 0, 0x9FB4FF, 0.5, 0.5) }
            if n % 3 == 0 { i.l(x + w / 2, -H, x + w / 2, -H - 5, 0x8A93C8, 0.5); i.glow(x + w / 2, -H - 5, 3, 0xFF4A4A, 0.9) }; if n % 4 == 1 { i.f(i.r(x + 2, -H - 2.4, w - 4, 2.4), 0xFF5FA2); i.glow(x + w / 2, -H, 9, 0xFF5FA2, 0.4) } }
        // Vòng quay
        i.at(132, -13, 1) { i.s("M0 0 L-6 14 M0 0 L6 14", 0x8A93C8, 0.8); i.s(oval(0, 0, 11, 11), 0x6BE4F0, 0.8); i.s(oval(0, 0, 8.6, 8.6), 0xFF7ABF, 0.4); for q in 0..<14 { let a = Double(q) / 14 * 2 * .pi; i.l(0, 0, cos(a) * 11, sin(a) * 11, 0xB9A8FF, 0.3); i.f(oval(cos(a) * 11, sin(a) * 11, 1.2, 1.2), [0xFFC24B, 0xFF5FA2, 0x6BF0A8][q % 3]) } }
        for j in 0..<40 { bush(i, -146 + Double(j) * 7.4, 1, 2.4, j, [0x14304A, 0x1E4A54, 0x3A7A64]) }
    }
}


/// Bảng hình thử của cả cảnh, vẽ ra tệp nên không cần mở dock.
enum SceneSheet {
    @MainActor static func write(_ path: String, _ t: Double, _ ids: [ThemeID]) {
        let v = VStack(spacing: 6) { ForEach(ids) { id in Scene(theme: Theme.all[id]!, w: Double(ProcessInfo.processInfo.environment["DOCK_W"] ?? "") ?? 1720, h: 54, k: 0.76, t: t, cars: 8) } }.padding(10).background(Color(hex: 0x7896AA))
        let r = Snap(v, 2); if let c = r.cgImage { try? NSBitmapImageRep(cgImage: c).representation(using: .png, properties: [:])?.write(to: URL(fileURLWithPath: path)) }
    }
    @MainActor static func stage(_ path: String, _ times: [Double], _ id: ThemeID, _ airs: [Air] = []) {
        let w = Double(ProcessInfo.processInfo.environment["DOCK_W"] ?? "") ?? 1400, k = 1.0, h = 79.0, H = Scene.head * k + h + 10, all = H * Double(times.count + 1), th = Theme.all[id]!
        let root = CALayer(); root.isGeometryFlipped = true; root.bounds = CGRect(x: 0, y: 0, width: w, height: all); root.anchorPoint = .zero; root.backgroundColor = CGColor(srgbRed: 0.47, green: 0.59, blue: 0.67, alpha: 1)
        func put(_ v: some View, _ y: Double) { let l = CALayer(); l.contents = Snap(v, 2).cgImage; l.anchorPoint = .zero; l.frame = CGRect(x: 0, y: y, width: w, height: Scene.head * k + h); root.addSublayer(l) }
        put(Scene(theme: th, w: w, h: h, k: k, t: times[0], cars: 5), 0)
        for (i, t) in times.enumerated() {
            let y = H * Double(i + 1), air = airs.indices.contains(i) ? airs[i] : nil; put(Scene(theme: th, w: w, h: h, k: k, still: true, air: air), y)
            let s = Stage(StageSpec(theme: id, radius: th.radius, width: w, height: h, scale: k, rate: 30, air: air), cars: 5).root; s.position = CGPoint(x: 0, y: y); s.speed = 0; s.timeOffset = t; root.addSublayer(s)
        }
        let W = Int(w * 2), T = Int(all * 2), dev = MTLCreateSystemDefaultDevice()!, d = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .bgra8Unorm, width: W, height: T, mipmapped: false); d.usage = [.renderTarget, .shaderRead]; d.storageMode = .shared
        let tex = dev.makeTexture(descriptor: d)!, r = CARenderer(mtlTexture: tex, options: [kCARendererColorSpace: CGColorSpace(name: CGColorSpace.sRGB)!])
        let top = CALayer(); top.bounds = CGRect(x: 0, y: 0, width: W, height: T); top.anchorPoint = .zero; root.transform = CATransform3DMakeScale(2, 2, 1); root.position = CGPoint(x: 0, y: T); root.transform = CATransform3DMakeScale(2, -2, 1); top.addSublayer(root); r.layer = top; r.bounds = top.bounds; CATransaction.flush()
        r.beginFrame(atTime: CACurrentMediaTime(), timeStamp: nil); r.addUpdate(r.bounds); r.render(); r.endFrame(); Thread.sleep(forTimeInterval: 0.3)
        var px = [UInt8](repeating: 0, count: W * T * 4); tex.getBytes(&px, bytesPerRow: W * 4, from: MTLRegionMake2D(0, 0, W, T), mipmapLevel: 0)
        let c = CGContext(data: &px, width: W, height: T, bitsPerComponent: 8, bytesPerRow: W * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue)!
        try? NSBitmapImageRep(cgImage: c.makeImage()!).representation(using: .png, properties: [:])?.write(to: URL(fileURLWithPath: path))
    }
    @MainActor static func low(_ path: String) {
        let w = 1400.0, h = 79.0, tall = Scene.head + h, ids = ThemeID.allCases
        let v = VStack(spacing: 6) { ForEach(ids) { id in
            let th = Theme.all[id]!, floor = Stage(StageSpec(theme: id, radius: th.radius, width: w, height: h, scale: 1, rate: 30), cars: 5).floor
            let bar = Snap(ZStack { Scene(theme: th, w: w, h: h, k: 1, still: true); if let c = floor?.contents { Image(decorative: c as! CGImage, scale: 2) } }.frame(width: w, height: tall), 1).cgImage!
            let alpha = NSBitmapImageRep(cgImage: bar).colorAt(x: Int(w / 2), y: Int(Scene.head + h / 2))?.alphaComponent ?? 0, isGlass = [.kinh, .kinhtrong, .suong].contains(id)
            let _ = print(alpha > 0.9 || isGlass ? "OK" : "TRỐNG", id.rawValue, alpha)
            Image(decorative: bar, scale: 1).frame(width: w, height: h, alignment: .bottom).clipped()
        } }.padding(10).background(Color(hex: 0x7896AA))
        if let c = Snap(v, 1).cgImage { try? NSBitmapImageRep(cgImage: c).representation(using: .png, properties: [:])?.write(to: URL(fileURLWithPath: path)) }
    }
    @MainActor static func panel(_ path: String) {
        let v = HStack(alignment: .top, spacing: 20) { PetPanel().padding(18).background(Color(hex: 0xF4F6F7), in: RoundedRectangle(cornerRadius: 22)); PetPanel(adopting: true).padding(18).background(Color(hex: 0x26282C), in: RoundedRectangle(cornerRadius: 22)).environment(\.colorScheme, .dark) }.padding(14).background(Color(hex: 0x7896AA))
        let r = Snap(v, 2); if let c = r.cgImage { try? NSBitmapImageRep(cgImage: c).representation(using: .png, properties: [:])?.write(to: URL(fileURLWithPath: path)) }
    }
    @MainActor static func swatches(_ path: String) {
        let v = LazyVGrid(columns: Array(repeating: GridItem(.fixed(250), spacing: 14), count: 6), spacing: 14) { ForEach(ThemeID.allCases) { ThemeSwatch(id: $0, selected: false) } }.padding(14).frame(width: 1640).background(.white)
        let r = Snap(v, 1.4); if let c = r.cgImage { try? NSBitmapImageRep(cgImage: c).representation(using: .png, properties: [:])?.write(to: URL(fileURLWithPath: path)) }
    }
}
