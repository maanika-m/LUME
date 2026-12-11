import SwiftUI

/// Sizes without an exact system text style are fixed and do not scale with Dynamic Type yet.
/// `lumeTask` and `lumeBody` use subheadline (15pt, 1pt over Figma's 14) so that they do scale.
extension Font {
    static let lumeToday = Font.system(size: 46, weight: .bold)
    static let lumeCount = Font.largeTitle.weight(.semibold)
    static let lumeCaptureHeading = Font.title.bold()
    static let lumeCategory = Font.system(size: 26, weight: .semibold)
    static let lumeTitle3 = Font.title3
    static let lumeSectionTitle = Font.title3.weight(.semibold)
    static let lumeDateGroup = Font.system(size: 18, weight: .semibold)
    static let lumeTask = Font.subheadline.weight(.semibold)
    static let lumeBody = Font.subheadline
    static let lumeDetail = Font.caption
    static let lumeChip = Font.footnote.weight(.medium)
    static let lumeFieldLabel = Font.footnote
    static let lumeFieldValue = Font.body
    static let lumeFieldDetail = Font.subheadline
    static let lumeIdentityName = Font.title2.weight(.semibold)
    static let lumeDateNumber = Font.callout.weight(.medium)
    static let lumeCaption = Font.caption2
    static let lumeCaptionStrong = Font.caption2.weight(.semibold)
    static let lumeMicro = Font.system(size: 10, weight: .regular)
    static let lumeCountLabel = Font.system(size: 9, weight: .semibold)
}
