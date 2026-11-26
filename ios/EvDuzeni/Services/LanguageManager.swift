import Foundation
import SwiftUI

final class LanguageManager: ObservableObject {
    static let shared = LanguageManager()
    
    @Published var currentLanguage: String = "" {
        didSet {
            loadBundle()
        }
    }
    
    private(set) var bundle: Bundle = .main
    
    init() {
        let saved = UserDefaults.standard.string(forKey: "app_language") ?? ""
        self.currentLanguage = saved
        loadBundle()
    }
    
    func setLanguage(_ code: String) {
        self.currentLanguage = code
        UserDefaults.standard.set(code, forKey: "app_language")
        loadBundle()
    }
    
    private func loadBundle() {
        let code = effectiveLanguageCode
        let path = Bundle.main.path(forResource: code, ofType: "lproj")
        if let path = path, let customBundle = Bundle(path: path) {
            bundle = customBundle
        } else {
            bundle = .main
        }
    }
    
    var effectiveLanguageCode: String {
        if !currentLanguage.isEmpty {
            return currentLanguage
        }
        let preferred = Locale.preferredLanguages
        for pref in preferred {
            if Bundle.main.path(forResource: pref, ofType: "lproj") != nil {
                return pref
            }
            let prefix = pref.split(separator: "-").first.map(String.init) ?? pref
            if Bundle.main.path(forResource: prefix, ofType: "lproj") != nil {
                return prefix
            }
            if pref.starts(with: "zh-Hans") || pref == "zh-CN" { return "zh-Hans" }
            if pref.starts(with: "zh-Hant") || pref == "zh-TW" || pref == "zh-HK" { return "zh-Hant" }
            if pref.starts(with: "pt") { return "pt-PT" }
        }
        return "en"
    }
    
    func localizedString(_ key: String) -> String {
        return bundle.localizedString(forKey: key, value: key, table: nil)
    }
    
    func localizedString(_ key: String, _ args: CVarArg...) -> String {
        let format = bundle.localizedString(forKey: key, value: key, table: nil)
        return String(format: format, arguments: args)
    }
}

func loc(_ key: String) -> String {
    LanguageManager.shared.localizedString(key)
}

func locF(_ key: String, _ args: CVarArg...) -> String {
    let format = LanguageManager.shared.localizedString(key)
    return String(format: format, arguments: args)
}
