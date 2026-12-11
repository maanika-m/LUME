import SwiftUI

extension Color {
    static let lumeBackground = Color("Background")
    static let lumeTextPrimary = Color("TextPrimary")
    static let lumeTextSecondary = Color("TextSecondary")
    static let lumeGreen = Color("AccentGreen")
    /// Count badge fill. White text on it is 5.4:1 in both appearances.
    static let lumeBadge = Color("Badge")
    /// Text of a destructive button. System red is 3.6:1 on the light surface; this is 5.4:1 there and 6.6:1 in dark
    /// mode.
    static let lumeDestructiveText = Color("DestructiveText")
    /// Text on the pastel category and calendar fills. Stays dark in both appearances.
    static let lumeTextOnCategory = Color("TextOnCategory")

    // Category palette. Use through `CategoryColor`, not directly in feature views.
    static let lumeLime = Color("CategoryLime")
    static let lumeRose = Color("CategoryRose")
    static let lumeLavender = Color("CategoryLavender")
    static let lumeAqua = Color("CategoryAqua")

    static let lumeCalendarLime = Color("CalendarLime")
    static let lumeCalendarRose = Color("CalendarRose")
    static let lumeCalendarLavender = Color("CalendarLavender")
    static let lumeCalendarAqua = Color("CalendarAqua")

    /// Translucent surfaces drawn on top of a category fill. Same in both appearances, like the fills.
    static let lumeRowSurface = Color.white.opacity(0.32)
    static let lumeRowBorder = Color.white.opacity(0.42)
    /// Card fill for an item with no category yet. Light in both appearances, so `.lumeTextOnCategory` works on it.
    static let lumeUncategorisedFill = Color.white.opacity(0.72)
    /// Text on a dark or strongly coloured fill: the primary review button and the count badge.
    static let lumeTextOnInk = Color.white

    static let lumeFamilySurface = Color("FamilySurface")
    static let lumeFamilySeparator = Color("FamilySeparator")
    static let lumeCaptureGrabber = Color("CaptureGrabber")
    static let lumeCaptureCloseSurface = Color("CaptureCloseSurface")
    static let lumeCaptureTipSurface = Color("CaptureTipSurface")
}
