import Foundation
import SwiftData

/// An item waiting for the parent's review. It becomes a task or event only when they confirm it.
@Model
final class Suggestion {
    var kind: SuggestionKind
    var status: SuggestionStatus
    var title: String
    var detail: String?
    /// `nil` means the date is unknown. Never substitute today.
    var date: Date?
    /// Events only. Tasks are always date-only.
    var isAllDay: Bool
    var amountPaise: Int?
    /// Orders the review queue, newest first.
    var createdAt: Date
    var category: Category?
    var child: Child?
    var source: Communication?

    init(
        kind: SuggestionKind = .task,
        title: String,
        detail: String? = nil,
        date: Date? = nil,
        isAllDay: Bool = false,
        amountPaise: Int? = nil,
        createdAt: Date,
        category: Category? = nil,
        child: Child? = nil,
        source: Communication? = nil
    ) {
        self.kind = kind
        status = .suggested
        self.title = title
        self.detail = detail
        self.date = date
        self.isAllDay = isAllDay
        self.amountPaise = amountPaise
        self.createdAt = createdAt
        self.category = category
        self.child = child
        self.source = source
    }
}
