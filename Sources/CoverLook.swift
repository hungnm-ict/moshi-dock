import AppKit
import CoreImage
import SwiftUI

struct CoverLook {
    let mood: NSImage
    let hue: Color?

    private static let side = 48
    private static let context = CIContext(options: [.useSoftwareRenderer: false])
    private static var icons: [String: CoverLook] = [:]

    static func app(_ path: String) -> CoverLook? {
        if let known = icons[path] { return known }
        let look = CoverLook(Apps.shared.icon(path)); icons[path] = look
        return look
    }

    init?(_ image: NSImage) {
        let n = Self.side, space = CGColorSpace(name: CGColorSpace.sRGB)!
        guard let whole = image.cgImage(forProposedRect: nil, context: nil, hints: nil),
              let c = CGContext(data: nil, width: n, height: n, bitsPerComponent: 8, bytesPerRow: n * 4, space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        c.setFillColor(CGColor(srgbRed: 0.16, green: 0.17, blue: 0.2, alpha: 1)); c.fill(CGRect(x: 0, y: 0, width: n, height: n))
        c.interpolationQuality = .medium; c.draw(whole, in: CGRect(x: 0, y: 0, width: n, height: n))
        guard let small = c.makeImage(), let data = c.data else { return nil }
        hue = Self.vivid(data.bindMemory(to: UInt8.self, capacity: n * n * 4), n * n)
        let box = CGRect(x: 0, y: 0, width: n, height: n), soft = CIImage(cgImage: small).clampedToExtent().applyingGaussianBlur(sigma: 7)
        guard let blurred = Self.context.createCGImage(soft, from: box) else { return nil }
        c.draw(blurred, in: box)
        Self.settle(data.bindMemory(to: UInt8.self, capacity: n * n * 4), n * n)
        guard let calm = c.makeImage() else { return nil }
        mood = NSImage(cgImage: calm, size: NSSize(width: n, height: n))
    }

    private static func settle(_ px: UnsafeMutablePointer<UInt8>, _ count: Int) {
        for i in 0..<count {
            var r = Double(px[i * 4]) / 255, g = Double(px[i * 4 + 1]) / 255, b = Double(px[i * 4 + 2]) / 255
            let light = 0.299 * r + 0.587 * g + 0.114 * b, goal = 0.06 + 0.27 * (1 - exp(-light / 0.3)), scale = goal / max(light, 0.02)
            func rich(_ v: Double) -> Double { ((goal + (v - light) * min(scale, 1.2) * 1.15)).clamped(0, 0.5) }
            r = rich(r); g = rich(g); b = rich(b)
            px[i * 4] = UInt8(r * 255); px[i * 4 + 1] = UInt8(g * 255); px[i * 4 + 2] = UInt8(b * 255); px[i * 4 + 3] = 255
        }
    }

    private static func vivid(_ px: UnsafeMutablePointer<UInt8>, _ count: Int) -> Color? {
        var weight = [Double](repeating: 0, count: 24), rich = weight
        for i in 0..<count {
            let r = Double(px[i * 4]) / 255, g = Double(px[i * 4 + 1]) / 255, b = Double(px[i * 4 + 2]) / 255
            let top = max(r, g, b), span = top - min(r, g, b)
            guard top > 0.2, span > 0.12 else { continue }
            var h = top == r ? (g - b) / span : top == g ? 2 + (b - r) / span : 4 + (r - g) / span
            h = (h / 6 + 1).truncatingRemainder(dividingBy: 1)
            let bin = Int(h * 24) % 24, s = span / top
            weight[bin] += s * top; rich[bin] += s * s * top
        }
        guard let best = weight.indices.max(by: { weight[$0] < weight[$1] }), weight[best] > Double(count) * 0.008 else { return nil }
        return Color(hue: (Double(best) + 0.5) / 24, saturation: (rich[best] / weight[best]).clamped(0.35, 0.62), brightness: 0.98)
    }
}
