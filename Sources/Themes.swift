import SwiftUI

extension Color {
    init(hex: UInt32, _ a: Double = 1) {
        self.init(.sRGB, red: Double(hex >> 16 & 255) / 255, green: Double(hex >> 8 & 255) / 255, blue: Double(hex & 255) / 255, opacity: a)
    }
}

/// Màu nước theo giờ, nội suy giữa các mốc trong ngày.
enum Daylight {
    static var hour: Double {
        if let s = ProcessInfo.processInfo.environment["DOCK_HOUR"], let h = Double(s) { return h }
        let c = Calendar.current.dateComponents([.hour, .minute], from: Date())
        return Double(c.hour!) + Double(c.minute!) / 60
    }
}



extension Comparable { func clamped(_ a: Self, _ b: Self) -> Self { min(max(self, a), b) } }


struct RNG { var s: UInt64; mutating func next() -> Double { s = s &* 6364136223846793005 &+ 1442695040888963407; return Double(s >> 33) / Double(UInt64(1) << 31) } }
