import CoreGraphics
import Foundation

enum Moonlight {
    static func bathe(_ image: CGImage, _ air: Air, moon: Double, top: Double, scale: Double) -> CGImage {
        let lamps = Float(((air.dark - 0.35) / 0.55).clamped(0, 1)), full = 0.5 - 0.5 * cos(Double(air.moon) / 16 * 2 * .pi)
        let shine = Float(((air.dark - 0.3) / 0.6).clamped(0, 1) * (1 - 0.65 * air.gloom) * (0.7 + 0.3 * full))
        let w = image.width, h = image.height
        guard lamps > 0 || shine > 0, w > 8, h > 8,
              let canvas = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return image }
        canvas.draw(image, in: CGRect(x: 0, y: 0, width: w, height: h))
        guard let data = canvas.data else { return image }
        let px = data.assumingMemoryBound(to: UInt8.self)
        let near = halo(px, w, h, Int(max(1, 0.9 * scale))), wide = halo(px, w, h, Int(max(2, 2.6 * scale)))
        rim(px, w, h, shine, Float(moon), max(1, Int(0.8 * scale)))
        glow(px, w, h, lamps, near, wide, Int(top))
        return canvas.makeImage() ?? image
    }

    private static let cell = 4

    private static func halo(_ px: UnsafeMutablePointer<UInt8>, _ w: Int, _ h: Int, _ radius: Int) -> [SIMD3<Float>] {
        let across = w / cell, down = h / cell, share = 1 / Float(cell * cell * 255)
        var spots = [SIMD3<Float>](repeating: .zero, count: across * down)
        for y in 0..<down * cell {
            for x in 0..<across * cell {
                let i = (y * w + x) * 4, r = Float(px[i]), g = Float(px[i + 1]), b = Float(px[i + 2]), lit = (max(r, g) - 178) / 46
                guard lit > 0 else { continue }
                spots[y / cell * across + x / cell] += SIMD3(r, g, b) * (min(1, lit) * share)
            }
        }
        for _ in 0..<3 { spots = smear(smear(spots, across, down, radius, 1, across, down), across, down, radius, across, down, across) }
        return spots
    }

    private static func smear(_ from: [SIMD3<Float>], _ across: Int, _ down: Int, _ radius: Int, _ step: Int, _ length: Int, _ lines: Int) -> [SIMD3<Float>] {
        var out = from
        let jump = step == 1 ? across : 1, share = 1 / Float(radius * 2 + 1)
        for line in 0..<lines {
            let base = line * jump
            var sum = SIMD3<Float>.zero
            for i in 0..<min(length, radius) { sum += from[base + i * step] }
            for i in 0..<length {
                if i + radius < length { sum += from[base + (i + radius) * step] }
                if i - radius - 1 >= 0 { sum -= from[base + (i - radius - 1) * step] }
                out[base + i * step] = sum * share
            }
        }
        return out
    }

    private static func rim(_ px: UnsafeMutablePointer<UInt8>, _ w: Int, _ h: Int, _ shine: Float, _ moon: Float, _ reach: Int) {
        guard shine > 0 else { return }
        var cover = [UInt8](repeating: 0, count: w * h)
        for i in 0..<w * h { cover[i] = px[i * 4 + 3] }
        let pools = (0..<w).map { x -> Float in let d = (Float(x) - moon) / (Float(w) * 0.17); return exp(-d * d) }
        for y in 0..<h {
            for x in 0..<w {
                let i = y * w + x
                guard cover[i] > 0 else { continue }
                let side = min(w - 1, max(0, Float(x) < moon ? x + reach : x - reach)), above = y >= reach ? cover[(y - reach) * w + side] : 0
                let edge = Float(max(0, Int(cover[i]) - Int(above))) / 255, gain = 1 + shine * (0.06 + 0.3 * pools[x]), lift = edge * shine * (0.3 + 0.25 * pools[x]) * 255
                let most = Float(cover[i]), j = i * 4
                px[j] = UInt8(min(most, Float(px[j]) * gain + lift * 0.72)); px[j + 1] = UInt8(min(most, Float(px[j + 1]) * gain + lift * 0.84)); px[j + 2] = UInt8(min(most, Float(px[j + 2]) * gain + lift))
            }
        }
    }

    private static func glow(_ px: UnsafeMutablePointer<UInt8>, _ w: Int, _ h: Int, _ lamps: Float, _ near: [SIMD3<Float>], _ wide: [SIMD3<Float>], _ top: Int) {
        guard lamps > 0 else { return }
        let across = w / cell, down = h / cell, half = Float(cell) / 2, limit = SIMD3<Float>(repeating: 0.5)
        func blend(_ a: [SIMD3<Float>], _ i: Int, _ u: Float, _ v: Float) -> SIMD3<Float> {
            let high = a[i] * (1 - u) + a[i + 1] * u, low = a[i + across] * (1 - u) + a[i + across + 1] * u
            return high * (1 - v) + low * v
        }
        for y in 0..<h {
            let q = ((Float(y) - half) / Float(cell)).clamped(0, Float(down - 1) - 0.001), row = Int(q), v = q - Float(row)
            for x in 0..<w {
                let p = ((Float(x) - half) / Float(cell)).clamped(0, Float(across - 1) - 0.001), column = Int(p), u = p - Float(column), i = row * across + column
                let light = simd_min((blend(near, i, u, v) * 0.9 + blend(wide, i, u, v) * 1.5) * lamps, limit), most = light.max()
                guard most > 0.006 else { continue }
                let j = (y * w + x) * 4, a = Float(px[j + 3]) / 255, cover = y < top ? a + most * 0.8 * (1 - a) : a
                guard cover > 0 else { continue }
                for c in 0..<3 { let old = Float(px[j + c]) / 255; px[j + c] = UInt8(min(cover, old + light[c] * (1 - old)) * 255) }
                px[j + 3] = UInt8(min(1, cover) * 255)
            }
        }
    }

    private static func simd_min(_ a: SIMD3<Float>, _ b: SIMD3<Float>) -> SIMD3<Float> { a.replacing(with: b, where: a .> b) }
}
