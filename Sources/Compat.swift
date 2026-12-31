import AppKit
import AVFoundation
import ScreenCaptureKit
import SwiftUI


enum Smooth: String, Codable, CaseIterable { case calm, full
    var title: String { switch self { case .calm: tr("30 hình một giây", "30 frames per second"); case .full: tr("60 hình một giây", "60 frames per second") } }
    var rate: Float { self == .calm ? 30 : 60 }
}

// MARK: - Kính

extension View {
    func glass(_ radius: Double, isClear: Bool = false) -> some View { glassEffect(isClear ? .clear : .regular, in: .rect(cornerRadius: radius)) }
}

// MARK: - Quay màn hình

/// Ghi hình và tiếng của một `SCStream` ra tệp mp4.
protocol Reel: AnyObject {
    func attach(_ s: SCStream) throws
    /// Gọi sau khi luồng hình đã chạy.
    func rolling() async throws
    /// Luồng đã dừng, chốt tệp.
    func close()
}
struct ReelSetup { var url: URL, width: Int, height: Int, system: Bool, mic: AVCaptureDevice?, hevc: Bool; var done: () -> Void, broke: (Error) -> Void }

enum Reels {
    static func make(_ q: ReelSetup, _ c: SCStreamConfiguration) throws -> Reel { NewReel(q, c) }
}

private final class NewReel: NSObject, Reel, SCRecordingOutputDelegate {
    private let q: ReelSetup; private var out: SCRecordingOutput!
    init(_ q: ReelSetup, _ c: SCStreamConfiguration) {
        self.q = q; super.init()
        if let m = q.mic { c.captureMicrophone = true; c.microphoneCaptureDeviceID = m.uniqueID }
        let o = SCRecordingOutputConfiguration(); o.outputURL = q.url; o.outputFileType = .mp4; o.videoCodecType = q.hevc ? .hevc : .h264
        out = SCRecordingOutput(configuration: o, delegate: self)
    }
    func attach(_ s: SCStream) throws { try s.addRecordingOutput(out) }
    func rolling() async throws {}
    func close() {}
    func recordingOutputDidFinishRecording(_ o: SCRecordingOutput) { DispatchQueue.main.async { self.q.done() } }
    func recordingOutput(_ o: SCRecordingOutput, didFailWithError e: Error) { DispatchQueue.main.async { self.q.broke(e) } }
}

/// Vẽ một khung nhìn ra ảnh. ImageRenderer có từ macOS 13; macOS 12 thì vẽ qua NSHostingView.
@MainActor struct Snap {
    let cgImage: CGImage?
    init(_ v: some View, _ z: Double) {
        let r = ImageRenderer(content: v); r.scale = z; cgImage = r.cgImage
    }
}

extension NSHostingView {
    /// Khung do cửa sổ quyết định, không để nội dung đẩy cỡ cửa sổ. macOS 12 không có mục này và cũng không cần khi đặt khung bằng tay.
    func loose() { sizingOptions = [] }
}

final class Beat: NSObject {
    private let go: (Beat) -> Void
    private var link: CADisplayLink?
    private(set) var timestamp = 0.0
    var isPaused = false { didSet { if isPaused != oldValue { link?.isPaused = isPaused } } }
    var preferredFrameRateRange = CAFrameRateRange(minimum: 60, maximum: 120, preferred: 120) { didSet { link?.preferredFrameRateRange = preferredFrameRateRange } }

    init(_ v: NSView, _ f: @escaping (Beat) -> Void) {
        go = f; super.init()
        let l = v.displayLink(target: self, selector: #selector(tick(_:))); l.add(to: .main, forMode: .common); link = l
    }
    @objc private func tick(_ l: CADisplayLink) { timestamp = l.timestamp; go(self) }
    func invalidate() { isPaused = true; link?.invalidate(); link = nil }
}
