import Foundation

/// The Calendar's three layouts, from the Figma view menu.
enum CalendarMode: String, CaseIterable, Identifiable {
    case day
    case week
    case month

    var id: Self {
        self
    }

    var title: String {
        switch self {
        case .day: String(localized: "Daily")
        case .week: String(localized: "Weekly")
        case .month: String(localized: "Monthly")
        }
    }

    var systemImage: String {
        switch self {
        case .day: "rectangle"
        case .week: "rectangle.split.3x1"
        case .month: "square.grid.3x3"
        }
    }

    /// Whole phrases, not stitched from parts, so they can be translated correctly.
    var previousLabel: String {
        switch self {
        case .day: String(localized: "Previous day")
        case .week: String(localized: "Previous week")
        case .month: String(localized: "Previous month")
        }
    }

    var nextLabel: String {
        switch self {
        case .day: String(localized: "Next day")
        case .week: String(localized: "Next week")
        case .month: String(localized: "Next month")
        }
    }

    private var step: Calendar.Component {
        switch self {
        case .day: .day
        case .week: .weekOfYear
        case .month: .month
        }
    }

    /// The days this layout shows around `anchor`: one day, its week, or the whole weeks covering its month.
    func days(around anchor: Date, calendar: Calendar = .current) -> [Date] {
        let day = calendar.startOfDay(for: anchor)
        guard self != .day, let period = calendar.dateInterval(of: step, for: day),
              let first = calendar.dateInterval(of: .weekOfYear, for: period.start)?.start,
              let lastDay = calendar.date(byAdding: .day, value: -1, to: period.end),
              let end = calendar.dateInterval(of: .weekOfYear, for: lastDay)?.end,
              let count = calendar.dateComponents([.day], from: first, to: end).day
        else { return [day] }
        return (0 ..< count).compactMap { calendar.date(byAdding: .day, value: $0, to: first) }
    }

    /// `anchor` moved one step back or forward: a day, a week or a month.
    func shift(_ anchor: Date, by amount: Int, calendar: Calendar = .current) -> Date {
        calendar.date(byAdding: step, value: amount, to: anchor) ?? anchor
    }
}
