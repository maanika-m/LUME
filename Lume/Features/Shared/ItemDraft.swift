import Foundation
import SwiftData

/// The editable values of a task or event. Manual entry and Inbox review both edit one of these.
struct ItemDraft: Equatable {
    enum Problem: Error, CaseIterable {
        case missingTitle
        case missingChild
        case missingCategory
        case missingEventDate
        case invalidAmount
    }

    var kind: SuggestionKind = .task
    var title = ""
    var detail = ""
    /// `nil` means unknown. Only the parent sets it.
    var date: Date?
    var isAllDay = false
    /// Rupees as typed. Tasks only.
    var amountText = ""
    var child: Child?
    var category: Category?
}

extension ItemDraft {
    init(suggestion: Suggestion) {
        kind = suggestion.kind
        title = suggestion.title
        detail = suggestion.detail ?? ""
        date = suggestion.date
        isAllDay = suggestion.isAllDay
        amountText = suggestion.amountPaise.map { paise in
            (Decimal(paise) / 100).formatted(.number.grouping(.never).precision(.fractionLength(0 ... 2)))
        } ?? ""
        child = suggestion.child
        category = suggestion.category
    }

    private var trimmedTitle: String {
        title.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var trimmedAmount: String {
        amountText.trimmingCharacters(in: .whitespaces)
    }

    /// `nil` when no amount was typed, when it isn't a plain positive amount, or for events.
    var amountPaise: Int? {
        kind == .task ? Self.paise(from: trimmedAmount) : nil
    }

    /// Paise for a typed rupee amount. Accepts only digits, the locale's grouping separator and one
    /// decimal separator with up to two decimals. Anything else is `nil`, never a best guess.
    static func paise(from text: String, locale: Locale = .current) -> Int? {
        let ungrouped = text.replacingOccurrences(of: locale.groupingSeparator ?? ",", with: "")
        let parts = ungrouped.components(separatedBy: locale.decimalSeparator ?? ".")
        guard parts.count <= 2, let rupees = wholeNumber(parts[0]) else { return nil }
        let decimals = parts.count == 2 ? parts[1] : ""
        guard decimals.count <= 2, let fraction = wholeNumber(decimals.padding(
            toLength: 2,
            withPad: "0",
            startingAt: 0
        ))
        else { return nil }
        let (scaled, overflowed) = rupees.multipliedReportingOverflow(by: 100)
        let (paise, overflowedAgain) = scaled.addingReportingOverflow(fraction)
        guard !overflowed, !overflowedAgain, paise > 0 else { return nil }
        return paise
    }

    /// The value of a string made only of digits, in any script. `nil` if empty, mixed or too large.
    private static func wholeNumber(_ digits: String) -> Int? {
        guard !digits.isEmpty else { return nil }
        var value = 0
        for character in digits {
            guard let digit = character.wholeNumberValue else { return nil }
            let (scaled, overflowed) = value.multipliedReportingOverflow(by: 10)
            let (next, overflowedAgain) = scaled.addingReportingOverflow(digit)
            guard !overflowed, !overflowedAgain else { return nil }
            value = next
        }
        return value
    }

    /// Everything that still stops this draft from becoming a task or event.
    var problems: [Problem] {
        var found: [Problem] = []
        if trimmedTitle.isEmpty {
            found.append(.missingTitle)
        }
        if child == nil {
            found.append(.missingChild)
        }
        if category == nil {
            found.append(.missingCategory)
        }
        if kind == .event, date == nil {
            found.append(.missingEventDate)
        }
        if kind == .task, !trimmedAmount.isEmpty, amountPaise == nil {
            found.append(.invalidAmount)
        }
        return found
    }

    var canSave: Bool {
        problems.isEmpty
    }

    /// Whether anything was typed or changed since `original`. The child is ignored: it can be
    /// preselected for the parent, and is one tap to choose again.
    func hasChanges(since original: ItemDraft) -> Bool {
        var comparable = self
        comparable.child = original.child
        return comparable != original
    }

    /// A review item can go back to the queue unfinished, but not untitled or with an amount that can't be read.
    var canKeepInQueue: Bool {
        !problems.contains(.missingTitle) && !problems.contains(.invalidAmount)
    }

    /// Switching to an event picks the default event category, but never overrides the parent's choice.
    mutating func setKind(_ newKind: SuggestionKind, eventDefault: Category?) {
        kind = newKind
        if newKind == .event, category == nil {
            category = eventDefault
        }
    }

    /// Copies the edits back onto a suggestion that stays in the review queue.
    func apply(to suggestion: Suggestion) {
        suggestion.kind = kind
        suggestion.title = trimmedTitle
        suggestion.detail = detail.isEmpty ? nil : detail
        suggestion.date = date
        suggestion.isAllDay = kind == .event && isAllDay
        suggestion.amountPaise = amountPaise
        suggestion.child = child
        suggestion.category = category
    }

    /// Creates the task or event. Throws the first problem if the draft is incomplete.
    func insertItem(in context: ModelContext, source: Communication?, calendar: Calendar = .current) throws {
        if let problem = problems.first {
            throw problem
        }
        switch kind {
        case .task:
            context.insert(ParentTask(
                title: trimmedTitle,
                detail: detail.isEmpty ? nil : detail,
                dueDate: date.map { calendar.startOfDay(for: $0) },
                amountPaise: amountPaise,
                category: category,
                child: child,
                source: source
            ))
        case .event:
            context.insert(CalendarEvent(
                title: trimmedTitle,
                detail: detail.isEmpty ? nil : detail,
                startDate: date,
                isAllDay: isAllDay,
                category: category,
                child: child,
                source: source
            ))
        }
    }
}

extension ItemDraft.Problem {
    var message: String {
        switch self {
        case .missingTitle: String(localized: "Add a title")
        case .missingChild: String(localized: "Choose a child")
        case .missingCategory: String(localized: "Choose a category")
        case .missingEventDate: String(localized: "Events need a date")
        case .invalidAmount: String(localized: "The amount should be a number, like 8500")
        }
    }
}
