import SwiftUI

enum Move {
    case still
    case bob(Double, Double)
    case strike(Double, Double)
    case drift(Double, Double, Double)
    case roam(Double, Double)
}

struct Actor {
    var key: String
    var x: Double
    var y: Double
    var frame: CGRect
    var steps = 1
    var every = 1.0
    var off = 0.0
    var move = Move.still
    var paint: (Ink, Int) -> Void

    static func pixel(_ key: String, _ frames: [Dots], _ u: Double, _ x: Double, _ y: Double, every: Double = 1, off: Double = 0, _ move: Move = .still) -> Actor {
        Actor(key: key, x: x, y: y, frame: frames[0].frame(u), steps: frames.count, every: every, off: off, move: move) { i, n in frames[n % frames.count].draw(i, 0, 0, u) }
    }
}

extension Dots {
    private var grid: [[Character]] {
        let n = width
        return rows.map { row in let line = Array(row); return line + Array(repeating: ".", count: n - line.count) }
    }
    func flipped() -> Dots { Dots(rows: grid.map { String($0.reversed()) }, colors: colors) }
    func outlined(_ color: UInt32) -> Dots {
        let g = grid, n = width, m = height
        func full(_ r: Int, _ c: Int) -> Bool { r >= 0 && r < m && c >= 0 && c < n && colors[g[r][c]] != nil }
        var out: [String] = []
        for r in -1...m {
            var line = ""
            for c in -1...n {
                if full(r, c) { line.append(g[r][c]); continue }
                let near = full(r - 1, c) || full(r + 1, c) || full(r, c - 1) || full(r, c + 1)
                line.append(near ? "#" : ".")
            }
            out.append(line)
        }
        var cs = colors; cs["#"] = color
        return Dots(rows: out, colors: cs)
    }

    static let letters: [Character: [String]] = [
        "0": ["www", "w.w", "w.w", "w.w", "www"], "1": [".w.", "ww.", ".w.", ".w.", "www"], "2": ["www", "..w", "www", "w..", "www"], "3": ["www", "..w", ".ww", "..w", "www"],
        "4": ["w.w", "w.w", "www", "..w", "..w"], "5": ["www", "w..", "www", "..w", "www"], "6": ["www", "w..", "www", "w.w", "www"], "7": ["www", "..w", "..w", ".w.", ".w."],
        "8": ["www", "w.w", "www", "w.w", "www"], "9": ["www", "w.w", "www", "..w", "www"], "A": ["www", "w.w", "www", "w.w", "w.w"], "U": ["w.w", "w.w", "w.w", "w.w", "www"],
        "T": ["www", ".w.", ".w.", ".w.", ".w."], "O": ["www", "w.w", "w.w", "w.w", "www"], "N": ["w..w", "ww.w", "w.ww", "w..w", "w..w"], "S": ["www", "w..", "www", "..w", "www"],
        "H": ["w.w", "w.w", "www", "w.w", "w.w"], "P": ["www", "w.w", "www", "w..", "w.."],
    ]
    static func word(_ text: String, _ color: UInt32) -> Dots {
        var rows = Array(repeating: "", count: 5)
        for ch in text { for r in 0..<5 { rows[r] += (letters[ch]?[r] ?? "...") + "." } }
        return Dots(rows: rows, colors: ["w": color])
    }
}

extension Mural {
    static func mosaic(_ i: Ink, _ x: Double, _ y: Double, _ u: Double, _ n: Int, _ m: Int, _ f: (Int, Int) -> UInt32?) {
        for r in 0..<m {
            var c = 0
            while c < n {
                guard let color = f(c, r) else { c += 1; continue }
                var e = c
                while e + 1 < n, f(e + 1, r) == color { e += 1 }
                i.f(box(x + Double(c) * u, y + Double(r) * u, Double(e - c + 1) * u, u), color)
                c = e + 1
            }
        }
    }

    static func cast(_ id: ThemeID) -> [Actor] {
        switch id {
        case .hamquy: diabloCast
        case .luuday: exileCast
        case .anhhung: questCast
        case .longdat: terrariaCast
        case .khoivuong: craftCast
        default: []
        }
    }
    static func castStill(_ id: ThemeID, _ i: Ink) {
        for a in cast(id) { i.at(a.x, a.y) { a.paint(i, 0) } }
    }
}

extension Stage {
    static let round = 12.0

    func cast() {
        let middle = X(0.5)
        for a in Mural.cast(spec.theme) {
            let x = middle + a.x * k, y = top + a.y * k
            let l = sprite("cast-" + a.key, scaled(a.frame, k), x, y, frames: a.steps, every: a.every, off: a.off) { g, u in
                g.withCGContext { c in c.scaleBy(x: self.k, y: self.k); a.paint(Ink(c: c), Int((u * Double(a.steps)).rounded())) }
            }
            act(l, a, x, y)
        }
    }

    private func act(_ l: CALayer, _ a: Actor, _ x: Double, _ y: Double) {
        let k = k
        switch a.move {
        case .still: break
        case .bob(let high, let sec): sampled(l, "position.y", sec, off: a.off, 10) { y - high * k * (0.5 + 0.5 * sin($0 * 2 * .pi)) }
        case .strike(let reach, let at):
            loop(l, "position.x", Stage.round, times: [0, at, at + 0.018, at + 0.04, at + 0.075, 1], [x, x, x + reach * k, x + reach * k, x, x])
            sampled(l, "position.y", 1.5, off: a.off, 8) { y - 1.1 * k * (0.5 + 0.5 * sin($0 * 2 * .pi)) }
        case .drift(let dx, let dy, let sec):
            sampled(l, "position", sec, off: a.off, 32) { CGPoint(x: x + dx * k * sin($0 * 2 * .pi), y: y + dy * k * sin($0 * 4 * .pi)) }
        case .roam(let to, let sec): walk(l, x, X(0.5) + to * k, sec, a.off)
        }
    }

    func popup(_ text: String, _ color: UInt32, _ x: Double, _ y: Double, at: Double) {
        let d = Dots.word(text, color).outlined(0x16121E), q = 1.05
        let l = sprite("pop-\(text)-\(color)", scaled(d.frame(q), k), X(0.5) + x * k, top + y * k) { g, _ in g.withCGContext { c in c.scaleBy(x: self.k, y: self.k); d.draw(Ink(c: c), 0, 0, q) } }
        loop(l, "position.y", Stage.round, times: [0, at, at + 0.02, at + 0.09, 1], [top + y * k, top + y * k, top + (y - 8) * k, top + (y - 11) * k, top + (y - 11) * k])
        loop(l, "opacity", Stage.round, times: [0, at, at + 0.004, at + 0.065, at + 0.09, 1], [0, 0, 1, 1, 0, 0])
    }
}
