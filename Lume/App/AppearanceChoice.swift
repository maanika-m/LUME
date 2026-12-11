import SwiftUI

/// The parent's light or dark choice. Until they flip the Dark mode switch it is `.system`, which follows the device.
enum AppearanceChoice: String {
    case system
    case light
    case dark

    /// What to hand `preferredColorScheme`. `nil` leaves the device setting in charge.
    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }

    /// Whether the app looks dark right now, which is what the switch shows.
    func isDark(systemScheme: ColorScheme) -> Bool {
        switch self {
        case .system: systemScheme == .dark
        case .light: false
        case .dark: true
        }
    }

    /// Flipping the switch always records an explicit choice, even back to what the device already had.
    func settingDark(_ isOn: Bool) -> AppearanceChoice {
        isOn ? .dark : .light
    }
}
