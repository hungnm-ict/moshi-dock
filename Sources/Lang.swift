import SwiftUI

enum Language: String, Codable, CaseIterable {
    case vi, en
    var title: String { self == .vi ? "Tiếng Việt" : "English" }
}

@Observable final class Lang {
    static let shared = Lang()
    var current = Language.vi
}

func tr(_ vi: @autoclosure () -> String, _ en: @autoclosure () -> String) -> String {
    return Lang.shared.current == .en ? en() : vi()
}

struct LanguagePicker: Seen {
    @Bindable var s = Store.shared
    var seen: some View {
        Picker(selection: $s.config.language) { ForEach(Language.allCases, id: \.self) { Text($0.title).tag($0) } } label: { Text(tr("Ngôn ngữ", "Language")) }
    }
}
