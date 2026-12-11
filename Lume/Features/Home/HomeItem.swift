import Foundation
import SwiftData

/// A task or event flattened into what a Home row shows.
struct HomeItem: Identifiable {
    let id: PersistentIdentifier
    let title: String
    let detail: String
    let date: Date
    let childID: PersistentIdentifier?
    let childName: String?
    let childImageName: String?
}

extension HomeItem {
    /// `nil` when the task has no due date: undated items are not placed on a day.
    /// Due dates are date-only, so the item sits at the start of its day, ahead of timed events.
    init?(task: ParentTask, calendar: Calendar = .current) {
        guard let dueDate = task.dueDate else { return nil }
        let amount = task.amountPaise.map { paise in
            (Decimal(paise) / 100).formatted(.currency(code: task.currencyCode).precision(.fractionLength(0 ... 2)))
        }
        id = task.persistentModelID
        title = task.title
        detail = [task.detail, amount].compactMap(\.self).joined(separator: " · ")
        date = calendar.startOfDay(for: dueDate)
        childID = task.child?.persistentModelID
        childName = task.child?.name
        childImageName = task.child?.avatarName
    }

    /// `nil` when the event has no start date.
    init?(event: CalendarEvent) {
        guard let startDate = event.startDate else { return nil }
        let time = event.isAllDay ? nil : startDate.formatted(date: .omitted, time: .shortened)
        id = event.persistentModelID
        title = event.title
        detail = [time, event.detail].compactMap(\.self).joined(separator: " · ")
        date = startDate
        childID = event.child?.persistentModelID
        childName = event.child?.name
        childImageName = event.child?.avatarName
    }
}

extension Category {
    /// Outstanding tasks and events in this category that fall on `day`, earliest first.
    func homeItems(on day: Date, calendar: Calendar = .current) -> [HomeItem] {
        let outstanding = tasks.filter { $0.completedAt == nil }.compactMap { HomeItem(task: $0, calendar: calendar) }
        return (outstanding + events.compactMap { HomeItem(event: $0) })
            .filter { calendar.isDate($0.date, inSameDayAs: day) }
            .sorted { ($0.date, $0.title) < ($1.date, $1.title) }
    }
}
