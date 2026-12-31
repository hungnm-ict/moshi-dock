import SwiftUI

// Theo dõi dữ liệu trên macOS 12 và 13. Bộ @Observable của Apple chỉ có từ macOS 14, nên bản Intel (cờ OLDOS) dùng bộ thay thế ở đây.
// Bản chip Apple vẫn dùng đồ của hệ thống. View nào cũng khai báo `Seen` với `seen` thay cho `View` với `body` để cả hai bản chung một mã.

protocol Seen: View {
    associatedtype Shown: View
    @ViewBuilder @MainActor var seen: Shown { get }
}


extension Seen { @MainActor var body: some View { seen } }

