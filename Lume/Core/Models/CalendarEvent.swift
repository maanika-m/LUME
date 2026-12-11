import Foundation
import SwiftData

@Model
final class CalendarEvent {
    var title: String
    var detail: String?
    /// `nil` means the date is unknown. Never substitute today.
    var startDate: Date?
    var isAllDay: Bool
    /// New events start in the category marked `isEventDefault`.
    var category: Category?
    var child: Child?
    /// Set only at creation, together with `sourceTitle`, so the snapshot can't drift from the link.
    private(set) var source: Communication?
    /// Copy of the source title, kept if the communication is deleted.
    private(set) var sourceTitle: String?

    init(
        title: String,
        detail: String? = nil,
        startDate: Date? = nil,
        isAllDay: Bool = false,
        category: Category? = nil,
        child: Child? = nil,
        source: Communication? = nil
    ) {
        self.title = title
        self.detail = detail
        self.startDate = startDate
        self.isAllDay = isAllDay
        self.category = category
        self.child = child
        self.source = source
        sourceTitle = source?.title
    }
}
