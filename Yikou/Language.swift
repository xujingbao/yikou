import AppKit
import SwiftUI

extension ThemeChoice {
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

extension Language {
    static let settingsWindowID = "yikou-settings"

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
