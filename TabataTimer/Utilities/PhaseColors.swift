import SwiftUI

/// Color scheme for workout phases matching the app screenshots
extension WorkoutPhase {
    /// Primary color for each phase
    var color: Color {
        switch self {
        case .prepare:
            return PhaseColors.prepare
        case .work:
            return PhaseColors.work
        case .rest, .restBetweenCycles:
            return PhaseColors.rest
        case .cooldown:
            return PhaseColors.cooldown
        case .completed:
            return PhaseColors.work
        }
    }
    
    /// Text color for displaying on the phase background
    var textColor: Color {
        switch self {
        case .prepare:
            return .black
        case .work:
            return .black
        case .rest, .restBetweenCycles:
            return .white
        case .cooldown:
            return .white
        case .completed:
            return .black
        }
    }
}

/// Named colors matching the screenshot design
enum PhaseColors {
    static let prepare = Color(red: 1.0, green: 0.8, blue: 0.0)        // Yellow
    static let work = Color(red: 0.2, green: 0.85, blue: 0.3)          // Green
    static let rest = Color(red: 0.9, green: 0.25, blue: 0.25)         // Red
    static let cooldown = Color(red: 0.3, green: 0.5, blue: 0.95)      // Blue
    
    static let background = Color(red: 0.08, green: 0.08, blue: 0.1)   // Near-black
    static let secondaryBackground = Color(red: 0.12, green: 0.12, blue: 0.14)
    
    static let primaryText = Color.white
    static let secondaryText = Color.gray
    static let accentGreen = Color(red: 0.2, green: 0.85, blue: 0.3)
}

/// Dot colors for settings rows
enum SettingsDotColor {
    case prepare
    case work
    case rest
    case rounds
    case cycles
    case restBetweenCycles
    case cooldown
    
    var color: Color {
        switch self {
        case .prepare:
            return PhaseColors.prepare
        case .work:
            return PhaseColors.work
        case .rest:
            return PhaseColors.rest
        case .rounds:
            return PhaseColors.cooldown
        case .cycles:
            return PhaseColors.prepare
        case .restBetweenCycles:
            return PhaseColors.prepare
        case .cooldown:
            return PhaseColors.cooldown
        }
    }
}
