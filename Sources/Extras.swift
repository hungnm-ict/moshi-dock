import SwiftUI
import ServiceManagement

// Chỗ giao diện macOS 14 có mà macOS 12, 13 chưa có.

extension View {
    /// Gọi `f` lúc hiện ra và mỗi lần giá trị đổi, luôn với giá trị mới.
    @ViewBuilder func follow<V: Equatable>(_ v: V, _ f: @escaping (V) -> Void) -> some View {
        onChange(of: v, initial: true) { _, n in f(n) }
    }
    /// Báo cỡ thật của khung nhìn.
    @ViewBuilder func sized(_ f: @escaping (CGSize) -> Void) -> some View {
        onGeometryChange(for: CGSize.self, of: { $0.size }, action: f)
    }
    /// Đổi biểu tượng có chuyển động.
    @ViewBuilder func swapping() -> some View { contentTransition(.symbolEffect(.replace)) }
}


enum LoginItem {
    enum State { case off, on, waiting }
    static var state: State { switch SMAppService.mainApp.status { case .enabled: .on; case .requiresApproval: .waiting; default: .off } }
    static func set(_ on: Bool) throws { if on { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() } }
    static func open() { SMAppService.openSystemSettingsLoginItems() }
}



