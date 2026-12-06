import Foundation

/// 吸 4 秒，呼 6 秒，六次。各端都用这一份节奏，不进设置。
enum BreathRhythm {
    static let inhaleSeconds: Double = 4
    static let exhaleSeconds: Double = 6
    static let cycles = 6
    static let doneSeconds: Double = 1.2
}

enum BreathStep: Equatable {
    case idle
    case inhale
    case exhale
    case done
}
