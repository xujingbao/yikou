import AppKit
import SwiftUI

enum LanguageChoice: String, CaseIterable {
    case system
    case zh
    case en
}

enum ThemeChoice: String, CaseIterable, Identifiable {
    case system
    case light
    case dark

    var id: String { rawValue }

    static let storageKey = "yikou.theme"

    static var stored: ThemeChoice {
        ThemeChoice(rawValue: UserDefaults.standard.string(forKey: storageKey) ?? "") ?? .system
    }

    func store() {
        if self == .system {
            UserDefaults.standard.removeObject(forKey: Self.storageKey)
        } else {
            UserDefaults.standard.set(rawValue, forKey: Self.storageKey)
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }

    var nsAppearance: NSAppearance? {
        switch self {
        case .system: nil
        case .light: NSAppearance(named: .aqua)
        case .dark: NSAppearance(named: .darkAqua)
        }
    }

    func apply() {
        let appearance = nsAppearance
        for window in NSApp.windows {
            window.appearance = appearance
        }
    }
}

enum Language {
    static let storageKey = "yikou.language"
    static let settingsWindowID = "yikou-settings"

    static var choice: LanguageChoice {
        get { LanguageChoice(rawValue: UserDefaults.standard.string(forKey: storageKey) ?? "") ?? .system }
        set {
            if newValue == .system {
                UserDefaults.standard.removeObject(forKey: storageKey)
            } else {
                UserDefaults.standard.set(newValue.rawValue, forKey: storageKey)
            }
        }
    }

    static func chinese(_ choice: LanguageChoice) -> Bool {
        switch choice {
        case .zh:
            true
        case .en:
            false
        case .system:
            Locale.preferredLanguages.first?.hasPrefix("zh") == true
        }
    }

    static var chinese: Bool { chinese(choice) }

    static func s(_ zh: String, _ en: String) -> String {
        chinese ? zh : en
    }

    static func retitle() {
        let settings = s("一口设置", "Yikou Settings")
        let breath = s("一口", "Yikou")
        for window in NSApp.windows {
            if window.identifier?.rawValue == settingsWindowID || window.title == "一口设置" || window.title == "Yikou Settings" {
                window.identifier = NSUserInterfaceItemIdentifier(settingsWindowID)
                window.title = settings
            } else if window.title == "一口" || window.title == "Yikou" {
                window.title = breath
            }
        }
    }
}
