import SwiftUI

/// The fixed palette a category can use. Parents pick from these, never a free color.
nonisolated enum CategoryColor: String, Codable, CaseIterable {
    case lime
    case rose
    case lavender
    case aqua
}

extension CategoryColor {
    /// Card fill. Text on it must use `.lumeTextOnCategory`.
    var fill: Color {
        switch self {
        case .lime: .lumeLime
        case .rose: .lumeRose
        case .lavender: .lumeLavender
        case .aqua: .lumeAqua
        }
    }

    /// Lighter surface used for calendar entries.
    var calendarSurface: Color {
        switch self {
        case .lime: .lumeCalendarLime
        case .rose: .lumeCalendarRose
        case .lavender: .lumeCalendarLavender
        case .aqua: .lumeCalendarAqua
        }
    }
}
