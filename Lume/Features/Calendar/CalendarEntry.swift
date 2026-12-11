import Foundation
import SwiftData

/// A confirmed task or event flattened into what the Calendar shows.
struct CalendarEntry: Identifiable {
    let id: PersistentIdentifier
    let title: String
    let detail: String?
    let date: Date
    /// Tasks are date-only, so they are always all-day.
    let isAllDay: Bool
    let color: CategoryColor?
    let childID: PersistentIdentifier?
    let childName: String?
    let childImageName: String?
}

extension CalendarEntry {
    /// `nil` when the task has no due date: undated items are not placed on a day.
    init?(task: ParentTask, calendar: Calendar = .current) {
        guard let dueDate = task.dueDate else { return nil }
        let amount = task.amountPaise.map { paise in
            (Decimal(paise) / 100).formatted(.currency(code: task.currencyCode).precision(.fractionLength(0 ... 2)))
        }
        let parts = [task.detail, amount].compactMap(\.self)
        id = task.persistentModelID
        title = task.title
        detail = parts.isEmpty ? nil : parts.joined(separator: " · ")
        date = calendar.startOfDay(for: dueDate)
        isAllDay = true
        color = task.category?.colorKey
        childID = task.child?.persistentModelID
        childName = task.child?.name
        childImageName = task.child?.avatarName
    }

    /// `nil` when the event has no start date.
    init?(event: CalendarEvent) {
        guard let startDate = event.startDate else { return nil }
        id = event.persistentModelID
        title = event.title
        detail = event.detail
        date = startDate
        isAllDay = event.isAllDay
        color = event.category?.colorKey
        childID = event.child?.persistentModelID
        childName = event.child?.name
        childImageName = event.child?.avatarName
    }
}
