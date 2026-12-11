import Foundation
import SwiftData

/// The filtered tasks and events, grouped by day. Built once per render, then read by every date cell.
struct CalendarSchedule {
    /// How many category rings and child avatars a date cell has room for.
    static let markerLimit = CalendarDateCell.ringSizes.count

    private let entriesByDay: [Date: [CalendarEntry]]
    private let calendar: Calendar

    init(tasks: [ParentTask], events: [CalendarEvent], filter: ItemFilter, calendar: Calendar = .current) {
        let taskEntries = tasks
            .filter { filter.matches(child: $0.child, category: $0.category) }
            .compactMap { CalendarEntry(task: $0, calendar: calendar) }
        let eventEntries = events
            .filter { filter.matches(child: $0.child, category: $0.category) }
            .compactMap { CalendarEntry(event: $0) }
        // Sorted once here, so every date cell and agenda row reads a plain lookup.
        entriesByDay = Dictionary(grouping: taskEntries + eventEntries) { calendar.startOfDay(for: $0.date) }
            .mapValues { entries in
                entries.sorted { first, second in
                    if first.isAllDay != second.isAllDay {
                        return first.isAllDay
                    }
                    return (first.date, first.title) < (second.date, second.title)
                }
            }
        self.calendar = calendar
    }

    /// That day's entries: all-day first, then by time, then by title so the order is stable.
    func entries(on day: Date) -> [CalendarEntry] {
        entriesByDay[calendar.startOfDay(for: day)] ?? []
    }

    /// The distinct category colours on that day, for the date cell's rings.
    func colors(on day: Date) -> [CategoryColor] {
        var seen = Set<CategoryColor>()
        let distinct = entries(on: day).compactMap(\.color).filter { seen.insert($0).inserted }
        return Array(distinct.prefix(Self.markerLimit))
    }

    /// One entry per child with something on that day, for the date cell's avatars.
    func children(on day: Date) -> [CalendarEntry] {
        var seen = Set<PersistentIdentifier>()
        let distinct = entries(on: day).filter { entry in
            guard let childID = entry.childID else { return false }
            return seen.insert(childID).inserted
        }
        return Array(distinct.prefix(Self.markerLimit))
    }
}
