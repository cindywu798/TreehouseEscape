import Foundation

enum KidsLang: String, CaseIterable, Codable, Identifiable {
    case en
    case zh

    var id: String { rawValue }

    var shortLabel: String {
        self == .en ? "EN" : "中文"
    }

    var displayName: String {
        self == .en ? "English" : "简体中文"
    }

    var toggled: KidsLang {
        self == .en ? .zh : .en
    }
}

struct KText: Hashable, Codable {
    let en: String
    let zh: String

    init(_ en: String, _ zh: String) {
        self.en = en
        self.zh = zh
    }

    func value(_ lang: KidsLang) -> String {
        lang == .en ? en : zh
    }
}
