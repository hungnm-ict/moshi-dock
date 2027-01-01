import AppKit
import ScreenCaptureKit

enum Still {
    static let wide = 72, tall = 45
    private static let marks = #"(?i)\b(mkv|mp4|avi|m2ts|x26[45]|h ?26[45]|hevc|blu-?ray|bd ?rip|br ?rip|web-?dl|web-?rip|hd ?rip|dvd ?rip|hdtv|1080p|720p|2160p|480p)\b"#

    static func name(_ raw: String) -> String? {
        let all = raw.replacingOccurrences(of: "[._]+", with: " ", options: .regularExpression).replacingOccurrences(of: #"^\s*\[[^\]]*\]"#, with: "", options: .regularExpression)
        guard let m = all.range(of: marks, options: .regularExpression) else { return nil }
        let edge = CharacterSet(charactersIn: " -(["), head = String(all[..<m.lowerBound])
        func tidy(_ s: some StringProtocol) -> String { s.trimmingCharacters(in: edge) }
        if let y = head.ranges(of: #/\b(19|20)\d\d\b/#).last, tidy(head[..<y.lowerBound]).count > 1 { return tidy(head[..<y.lowerBound]) + " (\(head[y]))" }
        return tidy(head).count > 1 ? tidy(head) : nil
    }

    private static func grey(_ i: CGImage, _ w: Int, _ h: Int) -> [UInt8] {
        var px = [UInt8](repeating: 0, count: w * h)
        px.withUnsafeMutableBytes { b in
            let c = CGContext(data: b.baseAddress, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue)
            c?.interpolationQuality = .high; c?.draw(i, in: CGRect(x: 0, y: 0, width: w, height: h))
        }
        return px
    }

    static func screen(_ frames: [CGImage], least: Double = 0.3) -> CGRect? {
        guard let last = frames.last, frames.count > 1 else { return nil }
        let maps = frames.map { grey($0, wide, tall) }
        var isLive = [Bool](repeating: false, count: wide * tall)
        for n in 1..<maps.count { for k in isLive.indices where abs(Int(maps[n][k]) - Int(maps[n - 1][k])) > 1 { isLive[k] = true } }
        let moved = isLive.filter { $0 }.count
        var best: (count: Int, x: ClosedRange<Int>, y: ClosedRange<Int>)?
        for start in isLive.indices where isLive[start] {
            var left = [start], count = 0, x = start % wide...start % wide, y = start / wide...start / wide
            isLive[start] = false
            while let k = left.popLast() {
                let cx = k % wide, cy = k / wide
                count += 1; x = min(x.lowerBound, cx)...max(x.upperBound, cx); y = min(y.lowerBound, cy)...max(y.upperBound, cy)
                for ny in max(0, cy - 2)...min(tall - 1, cy + 2) { for nx in max(0, cx - 2)...min(wide - 1, cx + 2) where isLive[ny * wide + nx] { isLive[ny * wide + nx] = false; left.append(ny * wide + nx) } }
            }
            if count > best?.count ?? 0 { best = (count, x, y) }
        }
        guard let best else { Peek.log.notice("still: \(frames.count) frames, nothing moves"); return nil }
        Peek.log.notice("still: \(frames.count) frames \(last.width)x\(last.height), moved \(moved), area x \(best.x.lowerBound) to \(best.x.upperBound), y \(best.y.lowerBound) to \(best.y.upperBound), cells \(best.count)")
        guard best.count * 4 >= best.x.count * best.y.count else { return nil }
        let w = Double(last.width) / Double(wide), h = Double(last.height) / Double(tall)
        let left = best.x.lowerBound + (best.x.lowerBound > 0 ? 1 : 0), right = best.x.upperBound + (best.x.upperBound < wide - 1 ? 0 : 1)
        let top = best.y.lowerBound + (best.y.lowerBound > 0 ? 1 : 0), low = best.y.upperBound + (best.y.upperBound < tall - 1 ? 0 : 1)
        let box = CGRect(x: Double(left) * w, y: Double(top) * h, width: Double(right - left) * w, height: Double(low - top) * h)
        guard box.width >= Double(last.width) * least, box.height >= Double(last.height) * 0.2, (1.2...2.9).contains(box.width / box.height) else { return nil }
        return box
    }

    static func trim(_ i: CGImage) -> CGImage? {
        let w = min(i.width, 320), h = max(1, i.height * w / i.width), px = grey(i, w, h)
        func isInk(row y: Int) -> Bool { (0..<w).contains { px[y * w + $0] > 16 } }
        func isInk(column x: Int) -> Bool { (0..<h).contains { px[$0 * w + x] > 16 } }
        guard let top = (0..<h).first(where: isInk(row:)), let low = (0..<h).last(where: isInk(row:)), let left = (0..<w).first(where: isInk(column:)), let right = (0..<w).last(where: isInk(column:)) else { return nil }
        let z = Double(i.width) / Double(w), x = left > 0 ? left + 2 : 0, y = top > 0 ? top + 2 : 0, endX = right < w - 1 ? right - 1 : w, endY = low < h - 1 ? low - 1 : h
        guard endX > x, endY > y else { return nil }
        return i.cropping(to: CGRect(x: Double(x) * z, y: Double(y) * z, width: Double(endX - x) * z, height: Double(endY - y) * z).integral)
    }

    static func light(_ i: CGImage) -> Int { let px = grey(i, 32, 20); return px.reduce(0) { $0 + Int($1) } / px.count }

    static func picture(_ frames: [CGImage], least: Double = 0.3) -> NSImage? {
        guard let box = screen(frames, least: least), let part = frames.compactMap({ $0.cropping(to: box.integral) }).max(by: { light($0) < light($1) }) else { return nil }
        let bright = light(part), cut = trim(part).flatMap { (1.2...2.9).contains(Double($0.width) / Double($0.height)) ? $0 : nil }, i = cut ?? part
        Peek.log.notice("still: light \(bright), \(i.width)x\(i.height)")
        guard bright >= 10, i.width >= 200, i.height >= 100 else { return nil }
        let z = min(1, 800 / Double(i.width)), size = CGSize(width: (Double(i.width) * z).rounded(), height: (Double(i.height) * z).rounded())
        guard let c = CGContext(data: nil, width: Int(size.width), height: Int(size.height), bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        c.interpolationQuality = .high; c.draw(i, in: CGRect(origin: .zero, size: size))
        return c.makeImage().map { NSImage(cgImage: $0, size: size) }
    }

    @MainActor static func take(_ app: String) async -> NSImage? {
        guard ScreenAccess.shared.granted, let pid = NSRunningApplication.runningApplications(withBundleIdentifier: app).first?.processIdentifier else { return nil }
        for id in Panes.onScreen(pid).prefix(3) {
            var frames: [CGImage] = []
            for n in 0..<8 {
                if n > 0 { try? await Task.sleep(for: .seconds(1)) }
                guard !Task.isCancelled else { return nil }
                guard let i = await Panes.frame(id) else { Peek.log.notice("still: no frame \(n)"); break }
                if let first = frames.first, first.width != i.width || first.height != i.height { break }
                frames.append(i)
                let soon = frames
                if n == 3, let got = await Task.detached(operation: { picture(soon, least: 0.55) }).value { return got }
            }
            let shots = frames
            if let got = await Task.detached(operation: { picture(shots) }).value { return got }
        }
        return nil
    }
}
