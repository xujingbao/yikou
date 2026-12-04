import SwiftUI

enum BreathSkin: String, CaseIterable, Identifiable {
    case teal
    case violet
    case amber
    case moss
    case ink

    var id: String { rawValue }

    static let storageKey = "yikou.skin"

    static var stored: BreathSkin {
        BreathSkin(rawValue: UserDefaults.standard.string(forKey: storageKey) ?? "") ?? .teal
    }

    func store() {
        if self == .teal {
            UserDefaults.standard.removeObject(forKey: Self.storageKey)
        } else {
            UserDefaults.standard.set(rawValue, forKey: Self.storageKey)
        }
    }

    var accent: Color { Color(red: glow.red, green: glow.green, blue: glow.blue) }

    var glow: RGB {
        switch self {
        case .violet: RGB(0.55, 0.32, 0.96)
        case .teal: RGB(0.16, 0.62, 0.66)
        case .amber: RGB(0.90, 0.48, 0.18)
        case .moss: RGB(0.30, 0.62, 0.36)
        case .ink: RGB(0.28, 0.42, 0.58)
        }
    }

    var deep: RGB {
        switch self {
        case .violet: RGB(0.48, 0.18, 0.86)
        case .teal: RGB(0.05, 0.40, 0.46)
        case .amber: RGB(0.72, 0.30, 0.08)
        case .moss: RGB(0.10, 0.40, 0.22)
        case .ink: RGB(0.12, 0.20, 0.32)
        }
    }

    var light: RGB {
        switch self {
        case .violet: RGB(0.89, 0.76, 1.0)
        case .teal: RGB(0.74, 0.96, 0.96)
        case .amber: RGB(1.0, 0.86, 0.64)
        case .moss: RGB(0.78, 0.96, 0.80)
        case .ink: RGB(0.78, 0.86, 0.94)
        }
    }

    func name(chinese: Bool) -> String {
        switch self {
        case .violet: chinese ? "紫" : "Violet"
        case .teal: chinese ? "青" : "Teal"
        case .amber: chinese ? "暖" : "Amber"
        case .moss: chinese ? "苔" : "Moss"
        case .ink: chinese ? "墨" : "Ink"
        }
    }
}

struct RGB {
    var red: Double
    var green: Double
    var blue: Double

    init(_ red: Double, _ green: Double, _ blue: Double) {
        self.red = red
        self.green = green
        self.blue = blue
    }

    func mix(_ other: RGB, _ amount: Double) -> Color {
        Color(
            red: red + (other.red - red) * amount,
            green: green + (other.green - green) * amount,
            blue: blue + (other.blue - blue) * amount
        )
    }
}
