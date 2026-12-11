/// Opacity steps for secondary text.
enum Opacity {
    /// Secondary text on a category fill or on a row over one. 0.75 keeps `.lumeTextOnCategory`
    /// at 5.1:1 or better on all four palette fills (WCAG AA needs 4.5:1).
    static let secondaryOnCategory = 0.75
    /// Figma "Selected surface" of a filter capsule: a faint fill with a strong outline.
    static let selectedFill = 0.05
    /// Days of the neighbouring months in the month grid.
    static let outsidePeriod = 0.6
    /// The tint behind a child's initial.
    static let avatarSurface = 0.12
    static let selectedBorder = 0.48
}
