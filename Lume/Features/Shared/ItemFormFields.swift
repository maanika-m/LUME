import SwiftData
import SwiftUI

/// Form sections for editing a task or event. Place inside a `Form`.
struct ItemFormFields: View {
    @Query(filter: #Predicate<Category> { $0.isEventDefault }) private var eventDefaults: [Category]
    @Binding var draft: ItemDraft

    var body: some View {
        Section {
            Picker("Type", selection: kind) {
                Text("Task").tag(SuggestionKind.task)
                Text("Event").tag(SuggestionKind.event)
            }
            .pickerStyle(.segmented)
            TextField("Title", text: $draft.title)
            TextField("Details (optional)", text: $draft.detail, axis: .vertical)
        }
        Section {
            ChildPicker(selection: $draft.child)
            CategoryPicker(selection: $draft.category)
        }
        Section {
            Toggle(draft.kind == .task ? "Due date" : "Date", isOn: hasDate)
            if draft.date != nil {
                DatePicker(
                    draft.kind == .task ? "Due" : "Starts",
                    selection: date,
                    displayedComponents: showsTime ? [.date, .hourAndMinute] : .date
                )
                if draft.kind == .event {
                    Toggle("All day", isOn: $draft.isAllDay)
                }
            }
            if draft.kind == .task {
                TextField("Amount in ₹ (optional)", text: $draft.amountText)
                    .keyboardType(.decimalPad)
            }
        }
        if !draft.problems.isEmpty {
            Section("Still needed") {
                ForEach(draft.problems, id: \.self) { problem in
                    Label(problem.message, systemImage: "exclamationmark.circle")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    private var showsTime: Bool {
        draft.kind == .event && !draft.isAllDay
    }

    private var kind: Binding<SuggestionKind> {
        Binding {
            draft.kind
        } set: { newKind in
            draft.setKind(newKind, eventDefault: eventDefaults.first)
        }
    }

    /// Turning the date on starts the picker at today for the parent to change; off means unknown.
    /// An event starts as all-day, so no time is recorded until the parent sets one.
    private var hasDate: Binding<Bool> {
        Binding {
            draft.date != nil
        } set: { isOn in
            draft.date = isOn ? Calendar.current.startOfDay(for: .now) : nil
            if isOn, draft.kind == .event {
                draft.isAllDay = true
            }
        }
    }

    private var date: Binding<Date> {
        Binding {
            draft.date ?? .distantPast
        } set: { newDate in
            draft.date = newDate
        }
    }
}

#if DEBUG
    #Preview("Task") {
        @Previewable @State var draft = ItemDraft()
        Form { ItemFormFields(draft: $draft) }
            .modelContainer(PreviewData.container)
    }

    #Preview("Event, dark") {
        @Previewable @State var draft = ItemDraft(kind: .event, title: "Sports Day")
        Form { ItemFormFields(draft: $draft) }
            .modelContainer(PreviewData.container)
            .preferredColorScheme(.dark)
    }
#endif
