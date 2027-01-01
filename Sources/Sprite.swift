import AppKit
import ImageIO
import SwiftUI

enum PetStyle: String, Codable, CaseIterable, Identifiable {
    case sticker, paper, pencil, ink, riso, pixel
    var id: String { rawValue }
    var title: String {
        switch self {
        case .sticker: "Sticker"
        case .paper: tr("Giấy cắt", "Paper cut")
        case .pencil: tr("Bút chì", "Pencil")
        case .ink: tr("Mực", "Ink")
        case .riso: "Riso"
        case .pixel: "Pixel"
        }
    }
    init(from decoder: Decoder) throws { self = PetStyle(rawValue: try decoder.singleValueContainer().decode(String.self)) ?? .sticker }
}

struct Cut: Decodable {
    var w: Double, h: Double, ax: Double
    var head: [Double]
    var eyes: [[Double]]?
    var lids: [String]?
    var bare: [Double]?
}

final class Cel {
    let cg: CGImage, image: Image, box: CGRect, cut: Cut
    init(_ cg: CGImage, _ box: CGRect, _ cut: Cut) { self.cg = cg; image = Image(decorative: cg, scale: 1).interpolation(.high); self.box = box; self.cut = cut }
}

enum Sprites {
    static let unit = 56.0 / 270
    static let headWidth: [PetKind: Double] = [.tabby: 160, .calico: 164, .corgi: 148, .octo: 190, .cloud: 168, .buffalo: 150, .capy: 150]
    private static let caps: [String: (size: Double, down: Double)] = ["nonla": (1, 17), "beanie": (1, 16), "crown": (0.9, 8), "noel": (1, 16), "chef": (1, 12), "nightcap": (1, 16)]
    private static let layers: [(part: String, mode: CGBlendMode)] = [("tuck", .destinationOut), ("shade", .sourceAtop), ("back", .destinationOver), ("front", .normal)]
    static let steps = 8
    static func isStepped(_ kind: PetKind, _ pose: String) -> Bool { pose == "walk" || pose == "run" && kind != .tabby }
    private static let root = ProcessInfo.processInfo.environment["DOCK_ASSETS"].map { URL(fileURLWithPath: $0) } ?? Bundle.main.resourceURL
    private static let table: [String: [String: Cut]] = {
        guard let url = root?.appendingPathComponent("sprites/sprites.json"), let data = try? Data(contentsOf: url) else { return [:] }
        return (try? JSONDecoder().decode([String: [String: Cut]].self, from: data)) ?? [:]
    }()
    private static let cels: NSCache<NSString, Cel> = { let c = NSCache<NSString, Cel>(); c.totalCostLimit = 24 << 20; return c }()
    private static let things: NSCache<NSString, CGImage> = { let c = NSCache<NSString, CGImage>(); c.totalCostLimit = 8 << 20; return c }()
    static func purge() { cels.removeAllObjects(); things.removeAllObjects() }

    static func cut(_ kind: PetKind, _ pose: String) -> (name: String, cut: Cut)? {
        guard let all = table[kind.rawValue] else { return nil }
        if let c = all[pose] { return (pose, c) }
        return all["front"].map { ("front", $0) }
    }

    static func thing(_ name: String, _ width: Int, _ height: Int? = nil) -> CGImage? {
        let height = height ?? width, key = "\(name)@\(width)x\(height)" as NSString
        if let hit = things.object(forKey: key) { return hit }
        guard let url = root?.appendingPathComponent("things/\(name).svg"), let art = NSImage(contentsOf: url), let c = canvas(width, height) else { return nil }
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(cgContext: c, flipped: false)
        art.draw(in: CGRect(x: 0, y: 0, width: width, height: height))
        NSGraphicsContext.restoreGraphicsState()
        guard let out = c.makeImage() else { return nil }
        things.setObject(out, forKey: key, cost: width * height * 4)
        return out
    }

    static func cel(_ kind: PetKind, _ pose: String, _ style: PetStyle, _ wear: [String] = [], isBlinking: Bool = false, height: Double = 270, step: Int = 0) -> Cel? {
        guard let (name, cut) = cut(kind, pose) else { return nil }
        let file = isStepped(kind, name) ? "\(name)-\(((step % steps) + steps) % steps)" : name
        let isPixel = style == .pixel, scale = height <= 84 ? (isPixel ? 1.0 / 3 : 0.3125) : height <= 150 ? (isPixel ? 2.0 / 3 : 0.5625) : 1.0, blinks = isBlinking && cut.lids != nil
        let fitting = wear.filter { fits($0, name, cut) }, worn = fitting.filter { caps[$0] != nil } + fitting.filter { caps[$0] == nil }
        let key = "\(kind.rawValue)-\(file)-\(style.rawValue)-\(worn.joined(separator: "+"))-\(blinks)-\(scale)" as NSString
        if let hit = cels.object(forKey: key) { return hit }
        guard let full = compose(kind, name, file, cut, style, worn, blinks) else { return nil }
        var (image, box) = full
        if scale < 1, let small = canvas(Int((Double(image.width) * scale).rounded()), Int((Double(image.height) * scale).rounded())) {
            small.interpolationQuality = isPixel ? .none : .high
            small.draw(image, in: CGRect(x: 0, y: 0, width: small.width, height: small.height))
            image = small.makeImage() ?? image
        }
        box = CGRect(x: box.minX - cut.ax, y: box.minY - cut.h, width: box.width, height: box.height)
        let cel = Cel(image, box, cut)
        cels.setObject(cel, forKey: key, cost: image.width * image.height * 4)
        return cel
    }

    private static func fits(_ item: String, _ pose: String, _ cut: Cut) -> Bool {
        switch Closet.slot(item) {
        case .face: cut.eyes != nil && pose != "laptop"
        case .ear: pose != "umbrella" && pose != "music"
        case .head: pose != "umbrella" && pose != "music"
        }
    }

    private static func canvas(_ w: Int, _ h: Int) -> CGContext? {
        CGContext(data: nil, width: max(1, w), height: max(1, h), bitsPerComponent: 8, bytesPerRow: max(1, w) * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
    }

    private static func compose(_ kind: PetKind, _ pose: String, _ file: String, _ cut: Cut, _ style: PetStyle, _ wear: [String], _ isBlinking: Bool) -> (CGImage, CGRect)? {
        guard let url = root?.appendingPathComponent("sprites/\(kind.rawValue)-\(file).webp"), let source = CGImageSourceCreateWithURL(url as CFURL, nil), let sheet = CGImageSourceCreateImageAtIndex(source, 0, nil) else { return nil }
        let top = wear.isEmpty ? 14.0 : 130, side = wear.isEmpty ? 14.0 : 70, foot = 14.0
        let w = Int(cut.w + side * 2), h = Int(cut.h + top + foot)
        guard let c = canvas(w, h) else { return nil }
        c.interpolationQuality = .high
        c.translateBy(x: 0, y: CGFloat(h)); c.scaleBy(x: 1, y: -1); c.translateBy(x: side, y: top)
        func put(_ i: CGImage, _ r: CGRect) {
            c.saveGState(); c.translateBy(x: r.minX, y: r.maxY); c.scaleBy(x: 1, y: -1); c.draw(i, in: CGRect(x: 0, y: 0, width: r.width, height: r.height)); c.restoreGState()
        }
        put(sheet, CGRect(x: 0, y: 0, width: cut.w, height: cut.h))
        let eyes = cut.eyes ?? [], tilt = eyes.count == 2 ? atan2(eyes[1][1] - eyes[0][1], eyes[1][0] - eyes[0][0]) : 0
        if isBlinking, let lids = cut.lids {
            for (i, e) in eyes.enumerated() {
                let rx = e[2] * 1.22, ry = e[3] * 1.2
                c.saveGState(); c.translateBy(x: e[0], y: e[1]); c.rotate(by: tilt)
                c.setFillColor(paint(lids[min(i, lids.count - 1)])); c.fillEllipse(in: CGRect(x: -rx, y: -ry, width: rx * 2, height: ry * 2))
                c.setStrokeColor(paint("#43261a")); c.setLineWidth(5); c.setLineCap(.round)
                c.move(to: CGPoint(x: -rx * 0.8, y: -ry * 0.05)); c.addQuadCurve(to: CGPoint(x: rx * 0.8, y: -ry * 0.05), control: CGPoint(x: 0, y: ry * 0.75)); c.strokePath()
                c.restoreGState()
            }
        }
        if let bare = cut.bare, wear.contains(where: { Closet.slot($0) == .head && $0 != "headphones" }) { c.clear(CGRect(x: bare[0], y: bare[1] - 2, width: bare[2], height: bare[3] + 2)) }
        for item in wear {
            if item == "headphones", eyes.count == 1 {
                let k = (headWidth[kind] ?? cut.head[2]) / 78, x = eyes[0][0] + (pose == "walk" ? -27 : 27) * k, y = eyes[0][1]
                let band = CGMutablePath(); band.move(to: CGPoint(x: x, y: y)); band.addQuadCurve(to: CGPoint(x: cut.head[0], y: cut.head[1]), control: CGPoint(x: x, y: cut.head[1] + 6 * k))
                let cup = CGRect(x: x - 10 * k, y: y - 13 * k, width: 20 * k, height: 26 * k), shine = CGMutablePath()
                shine.move(to: CGPoint(x: x - 5 * k, y: y - 5 * k)); shine.addQuadCurve(to: CGPoint(x: x - 5 * k, y: y + 5 * k), control: CGPoint(x: x - 7 * k, y: y))
                c.saveGState(); c.setLineCap(.round)
                for (path, color, width) in [(band, "#43261a", 9.6), (band, "#f08a7c", 5)] { c.addPath(path); c.setStrokeColor(paint(color)); c.setLineWidth(width * k); c.strokePath() }
                c.setFillColor(paint("#f08a7c")); c.fillEllipse(in: cup); c.setStrokeColor(paint("#43261a")); c.setLineWidth(2.8 * k); c.strokeEllipse(in: cup)
                c.addPath(shine); c.setStrokeColor(paint("#ffc2b6")); c.setLineWidth(2.4 * k); c.strokePath(); c.restoreGState()
                continue
            }
            if let cap = caps[item] {
                let k = (headWidth[kind] ?? cut.head[2]) / 78
                c.saveGState(); c.translateBy(x: cut.head[0], y: cut.head[1] + cap.down * k); c.rotate(by: tilt); c.scaleBy(x: k * cap.size, y: k * cap.size); c.translateBy(x: -60, y: -31)
                for layer in layers {
                    guard let art = thing("wear-\(item)-\(layer.part)", 350, 375) else { continue }
                    c.setBlendMode(layer.mode); put(art, CGRect(x: -10, y: -30, width: 140, height: 150))
                }
                c.restoreGState()
                continue
            }
            guard let art = thing("wear-\(item)", 350, 375) else { continue }
            c.saveGState()
            if Closet.slot(item) == .face, eyes.count == 2 {
                let k = hypot(eyes[1][0] - eyes[0][0], eyes[1][1] - eyes[0][1]) / 33
                c.translateBy(x: (eyes[0][0] + eyes[1][0]) / 2, y: (eyes[0][1] + eyes[1][1]) / 2); c.rotate(by: tilt); c.scaleBy(x: k, y: k); c.translateBy(x: -60, y: -54)
            } else if Closet.slot(item) == .face, let eye = eyes.first {
                let k = (headWidth[kind] ?? cut.head[2]) / 78, isRight = pose == "walk", back = isRight ? -1.0 : 1, lens = 60 + back * 16.5
                c.translateBy(x: eye[0], y: eye[1]); c.scaleBy(x: k, y: k); c.translateBy(x: -lens, y: -54)
                c.setStrokeColor(paint("#3a2f45")); c.setLineWidth(3.2); c.setLineCap(.round)
                c.move(to: CGPoint(x: lens + back * 13, y: 51)); c.addLine(to: CGPoint(x: lens + back * 27, y: 49)); c.strokePath()
                c.clip(to: CGRect(x: isRight ? -10 : 60, y: -30, width: 70, height: 150))
            } else {
                let k = (headWidth[kind] ?? cut.head[2]) / 78
                c.translateBy(x: cut.head[0], y: cut.head[1]); c.rotate(by: tilt); c.scaleBy(x: k, y: k); c.translateBy(x: -60, y: -22)
            }
            put(art, CGRect(x: -10, y: -30, width: 140, height: 150)); c.restoreGState()
        }
        if style != .sticker, let data = c.data { Brush(data.assumingMemoryBound(to: UInt8.self), w, h).apply(style) }
        guard let out = c.makeImage() else { return nil }
        return (out, CGRect(x: -side, y: -top, width: Double(w), height: Double(h)))
    }

    private static func paint(_ hex: String) -> CGColor {
        let v = UInt32(hex.dropFirst(), radix: 16) ?? 0
        return CGColor(srgbRed: CGFloat(v >> 16 & 255) / 255, green: CGFloat(v >> 8 & 255) / 255, blue: CGFloat(v & 255) / 255, alpha: 1)
    }
}

struct Brush {
    private let px: UnsafeMutablePointer<UInt8>, w: Int, h: Int
    init(_ px: UnsafeMutablePointer<UInt8>, _ w: Int, _ h: Int) { self.px = px; self.w = w; self.h = h }

    func apply(_ style: PetStyle) {
        switch style {
        case .sticker: break
        case .pixel: pixel(6)
        case .riso: riso()
        case .ink: ink()
        case .pencil: pencil()
        case .paper: paper()
        }
    }

    private func read(_ i: Int) -> (r: Double, g: Double, b: Double, a: Double) {
        let a = Double(px[i + 3]) / 255; guard a > 0 else { return (1, 1, 1, 0) }
        return (min(1, Double(px[i]) / 255 / a), min(1, Double(px[i + 1]) / 255 / a), min(1, Double(px[i + 2]) / 255 / a), a)
    }
    private func write(_ i: Int, _ r: Double, _ g: Double, _ b: Double, _ a: Double) {
        px[i] = UInt8((r * a).clamped(0, 1) * 255); px[i + 1] = UInt8((g * a).clamped(0, 1) * 255); px[i + 2] = UInt8((b * a).clamped(0, 1) * 255); px[i + 3] = UInt8(a.clamped(0, 1) * 255)
    }
    private func luma(_ c: (r: Double, g: Double, b: Double, a: Double)) -> Double { c.r * 0.3 + c.g * 0.59 + c.b * 0.11 }
    private func rise(_ a: Double, _ b: Double, _ x: Double) -> Double { let t = ((x - a) / (b - a)).clamped(0, 1); return t * t * (3 - 2 * t) }
    private func grain(_ x: Int, _ y: Int) -> Double { var n = UInt32(truncatingIfNeeded: x &* 374761393 &+ y &* 668265263); n = (n ^ (n >> 13)) &* 1274126177; return Double((n ^ (n >> 16)) & 1023) / 1023 }

    private func pixel(_ cell: Int) {
        let across = (w + cell - 1) / cell, down = (h + cell - 1) / cell
        var dots = [(r: Double, g: Double, b: Double)?](repeating: nil, count: across * down)
        for row in 0..<down {
            for column in 0..<across {
                var r = 0.0, g = 0.0, b = 0.0, a = 0.0, dark = 0.0, count = 0.0
                for y in row * cell..<min(h, (row + 1) * cell) { for x in column * cell..<min(w, (column + 1) * cell) {
                    let c = read((y * w + x) * 4); r += c.r * c.a; g += c.g * c.a; b += c.b * c.a; a += c.a; count += 1
                    if c.a > 0.5, luma(c) < 0.32 { dark += 1 }
                } }
                guard a / count > 0.45 else { continue }
                let c = (r: r / a, g: g / a, b: b / a, a: 1.0), tone = luma(c), k = max(0.12, (tone * 8).rounded() / 8) / max(0.05, tone)
                dots[row * across + column] = dark / count > 0.42 ? (0.24, 0.13, 0.1) : (min(1, c.r * k), min(1, c.g * k), min(1, c.b * k))
            }
        }
        func isBare(_ column: Int, _ row: Int) -> Bool { column < 0 || row < 0 || column >= across || row >= down || dots[row * across + column] == nil }
        for row in 0..<down { for column in 0..<across {
            var dot = dots[row * across + column]
            if dot != nil, isBare(column - 1, row) || isBare(column + 1, row) || isBare(column, row - 1) || isBare(column, row + 1) { dot = (0.24, 0.13, 0.1) }
            for y in row * cell..<min(h, (row + 1) * cell) { for x in column * cell..<min(w, (column + 1) * cell) { write((y * w + x) * 4, dot?.r ?? 0, dot?.g ?? 0, dot?.b ?? 0, dot == nil ? 0 : 1) } }
        } }
    }

    private func riso() {
        let old = copy()
        func at(_ x: Int, _ y: Int) -> (r: Double, g: Double, b: Double, a: Double) {
            let i = (min(h - 1, max(0, y)) * w + min(w - 1, max(0, x))) * 4, a = Double(old[i + 3]) / 255
            return a > 0 ? (Double(old[i]) / 255 / a, Double(old[i + 1]) / 255 / a, Double(old[i + 2]) / 255 / a, a) : (1, 1, 1, 0)
        }
        func dot(_ x: Int, _ y: Int, _ turn: Double, _ tone: Double) -> Double {
            let size = 6.4, u = (Double(x) * cos(turn) + Double(y) * sin(turn)) / size, v = (Double(y) * cos(turn) - Double(x) * sin(turn)) / size
            let d = hypot(u - u.rounded(), v - v.rounded()), r = (tone.clamped(0, 1) * 0.5).squareRoot() * 0.92
            return rise(r + 0.09, r - 0.09, d)
        }
        for y in 0..<h { for x in 0..<w {
            let c = at(x, y), m = at(x - 3, y + 1), k = at(x + 2, y - 1)
            let warm = m.a * dot(x, y, 0.26, rise(0.02, 0.85, 1 - m.g)), sun = c.a * dot(x, y, 1.3, rise(0.1, 1, 1 - c.b) * 0.9), cool = k.a * max(dot(x, y, 0.8, rise(0.25, 1, 1 - k.r) * 0.95), rise(0.42, 0.26, luma(k)))
            let cover = max(c.a, max(m.a, k.a) * 0.9)
            var r = 0.985, g = 0.965, b = 0.92
            r *= 1 - sun * 0.01; g *= 1 - sun * 0.14; b *= 1 - sun * 0.68
            r *= 1 - warm * 0.02; g *= 1 - warm * 0.62; b *= 1 - warm * 0.42
            r *= 1 - cool * 0.83; g *= 1 - cool * 0.66; b *= 1 - cool * 0.32
            write((y * w + x) * 4, r, g, b, cover)
        } }
        old.deallocate()
    }

    private func ink() {
        for y in 0..<h { for x in 0..<w {
            let i = (y * w + x) * 4, c = read(i); guard c.a > 0 else { continue }
            let l = luma(c) + (grain(x / 2, y / 2) - 0.5) * 0.06, top = max(c.r, c.g, c.b), low = min(c.r, c.g, c.b)
            var tone = 0.94 * rise(0.42, 0.2, l) + 0.3 * rise(0.66, 0.5, l) + 0.15 * rise(0.86, 0.72, l)
            let seal = rise(0.55, 0.7, top > 0 ? (top - low) / top : 0) * rise(0.16, 0.06, abs(c.g - c.b)) * (c.r == top ? 1 : 0) * rise(0.45, 0.6, c.r)
            tone = tone.clamped(0, 1)
            let r = 0.985 - tone * 0.87, g = 0.97 - tone * 0.84, b = 0.935 - tone * 0.77
            write(i, r + (0.76 - r) * seal, g + (0.2 - g) * seal, b + (0.16 - b) * seal, c.a)
        } }
    }

    private func pencil() {
        for y in 0..<h { for x in 0..<w {
            let i = (y * w + x) * 4, c = read(i); guard c.a > 0 else { continue }
            let l = luma(c), noise = grain(x, y), wave = 1.6 * sin(Double(y) * 0.09)
            let hatch = 0.5 + 0.5 * sin((Double(x) + Double(y) * 0.9 + wave) * 1.25), cross = 0.5 + 0.5 * sin((Double(x) - Double(y) * 0.8) * 1.15)
            let line = rise(0.44, 0.26, l), shade = rise(0.8, 0.45, l)
            let hue = ((0.34 + 0.5 * hatch * (0.55 + 0.45 * noise)) + shade * cross * 0.25).clamped(0, 0.95)
            var r = 0.99 + (c.r - 0.99) * hue, g = 0.98 + (c.g - 0.98) * hue, b = 0.95 + (c.b - 0.95) * hue
            let lead = line * (0.74 + 0.26 * noise)
            r += (0.27 - r) * lead; g += (0.26 - g) * lead; b += (0.3 - b) * lead
            write(i, r, g, b, c.a)
        } }
    }

    private func paper() {
        var near = [Float](repeating: 1000, count: w * h)
        for i in 0..<w * h where px[i * 4 + 3] > 127 { near[i] = 0 }
        for y in 0..<h { for x in 0..<w { let i = y * w + x; var v = near[i]
            if x > 0 { v = min(v, near[i - 1] + 1) }; if y > 0 { v = min(v, near[i - w] + 1); if x > 0 { v = min(v, near[i - w - 1] + 1.414) }; if x < w - 1 { v = min(v, near[i - w + 1] + 1.414) } }
            near[i] = v } }
        for y in stride(from: h - 1, through: 0, by: -1) { for x in stride(from: w - 1, through: 0, by: -1) { let i = y * w + x; var v = near[i]
            if x < w - 1 { v = min(v, near[i + 1] + 1) }; if y < h - 1 { v = min(v, near[i + w] + 1); if x < w - 1 { v = min(v, near[i + w + 1] + 1.414) }; if x > 0 { v = min(v, near[i + w - 1] + 1.414) } }
            near[i] = v } }
        for y in 0..<h { for x in 0..<w {
            let i = (y * w + x) * 4, c = read(i), fiber = (grain(x / 3, y) - 0.5) * 0.035, edge = rise(8.6, 7.2, Double(near[y * w + x]))
            func flat(_ v: Double) -> Double { let s = (v * 6).rounded() / 6; return (v * 0.25 + s * 0.75) * 0.96 + 0.04 + fiber }
            let shadow = y >= 4 && x >= 2 ? 0.28 * rise(11, 6, Double(near[(y - 4) * w + x - 2])) : 0
            let a = edge + shadow * (1 - edge); guard a > 0 else { write(i, 0, 0, 0, 0); continue }
            let white = 0.985 + fiber
            let r = white + (flat(c.r) - white) * c.a, g = white + (flat(c.g) - white) * c.a, b = white * 0.985 + (flat(c.b) - white * 0.985) * c.a
            write(i, r * edge / a, g * edge / a, b * edge / a, a)
        } }
    }

    private func copy() -> UnsafeMutablePointer<UInt8> { let p = UnsafeMutablePointer<UInt8>.allocate(capacity: w * h * 4); p.update(from: px, count: w * h * 4); return p }
}

extension GraphicsContext {
    func thing(_ name: String, _ r: CGRect, _ sharp: Double = 3) {
        guard let i = Sprites.thing(name, Int(r.width * sharp), Int(r.height * sharp)) else { return }
        draw(Image(decorative: i, scale: 1).interpolation(.high), in: r)
    }
}

struct ThingIcon: Seen {
    var name: String; var size: Double; var ratio = 1.0
    var seen: some View { Canvas { g, s in g.thing(name, CGRect(origin: .zero, size: s)) }.frame(width: size * ratio, height: size) }
}
