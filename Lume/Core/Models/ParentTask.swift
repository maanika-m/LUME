import Foundation
import SwiftData

@Model
final class ParentTask {
    var title: String
    var detail: String?
    /// The day the task is due. Date-only: the time of day is ignored and never shown.
    /// `nil` means the date is unknown. Never substitute today.
    var dueDate: Date?
    /// Money in paise, so ₹8,500 is 850_000.
    var amountPaise: Int?
    var currencyCode: String
    /// `nil` while the task is outstanding.
    var completedAt: Date?
    var category: Category?
    var child: Child?
    /// Set only at creation, together with `sourceTitle`, so the snapshot can't drift from the link.
    private(set) var source: Communication?
    /// Copy of the source title, kept if the communication is deleted.
    private(set) var sourceTitle: String?

    init(
        title: String,
        detail: String? = nil,
        dueDate: Date? = nil,
        amountPaise: Int? = nil,
        currencyCode: String = "INR",
        category: Category? = nil,
        child: Child? = nil,
        source: Communication? = nil
    ) {
        self.title = title
        self.detail = detail
        self.dueDate = dueDate
        self.amountPaise = amountPaise
        self.currencyCode = currencyCode
        self.category = category
        self.child = child
        self.source = source
        sourceTitle = source?.title
    }
}
