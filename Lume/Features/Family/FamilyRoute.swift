import SwiftUI

/// The Family screens that are not built yet. Each opens a "coming soon" page.
enum FamilyRoute: Hashable {
    case whatsApp
    case email
    case calendarSync
    case termFees

    var title: String {
        switch self {
        case .whatsApp: String(localized: "WhatsApp")
        case .email: String(localized: "Email")
        case .calendarSync: String(localized: "Calendar Sync")
        case .termFees: String(localized: "Term Fees")
        }
    }

    var systemImage: String {
        switch self {
        case .whatsApp: "bubble.left"
        case .email: "envelope"
        case .calendarSync: "calendar.badge.clock"
        case .termFees: "indianrupeesign"
        }
    }
}
