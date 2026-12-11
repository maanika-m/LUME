import CoreGraphics

enum Spacing {
    static let xxs: CGFloat = 2
    static let tight: CGFloat = 4
    static let xs: CGFloat = 6
    static let sm: CGFloat = 8
    static let md: CGFloat = 10
    static let gap: CGFloat = 12
    static let rowInset: CGFloat = 16
    static let screenInset: CGFloat = 20
    static let cardInset: CGFloat = 22
    static let captureRowHeight: CGFloat = 80
    static let familyRowHeight = captureRowHeight
    /// Width of the leading symbol in a Family row. Separators start after it.
    static let familyIconWidth: CGFloat = 28
    /// The smallest touch target Apple recommends.
    static let minTapTarget: CGFloat = 44
}
