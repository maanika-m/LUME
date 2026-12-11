import os
import SwiftData
import SwiftUI

/// Inbox: items waiting for the parent's review. Nothing here is a task or event until confirmed.
struct InboxView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query private var suggestions: [Suggestion]
    @State private var filter = ItemFilter()
    @State private var expandedIDs: Set<PersistentIdentifier> = []
    @State private var editing: Suggestion?
    @State private var saveFailed = false

    private var queue: [Suggestion] {
        filter.queue(from: suggestions)
    }

    private var hasPendingItems: Bool {
        suggestions.contains { $0.status == .suggested }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.rowInset) {
                Text("Inbox")
                    .font(.lumeToday)
                    .tracking(Tracking.today)
                    .foregroundStyle(Color.lumeTextPrimary)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.horizontal, Spacing.screenInset)
                ItemFilterBar(filter: $filter)
                content
                    .padding(.horizontal, Spacing.screenInset)
            }
            .padding(.bottom, Spacing.screenInset)
        }
        .background(Color.lumeBackground)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                AddToLumeToolbarButton()
            }
        }
        .sheet(item: $editing) { ReviewEditView(suggestion: $0) }
        .alert("Couldn't save. Please try again.", isPresented: $saveFailed) {}
    }

    @ViewBuilder private var content: some View {
        if queue.isEmpty {
            ContentUnavailableView(
                hasPendingItems ? "No matches" : "Nothing to review",
                systemImage: "tray",
                description: Text(
                    hasPendingItems
                        ? "No items match these filters."
                        : "Notices you add with the plus button appear here for review."
                )
            )
        } else {
            Text("^[\(queue.count) message](inflect: true) to review")
                .font(.lumeDetail)
                .foregroundStyle(Color.lumeTextSecondary)
            ForEach(queue) { suggestion in
                let id = suggestion.persistentModelID
                ReviewCard(suggestion: suggestion, isExpanded: expandedIDs.contains(id)) {
                    toggle(id)
                } onConfirm: {
                    confirm(suggestion)
                } onEdit: {
                    editing = suggestion
                } onReject: {
                    reject(suggestion)
                }
            }
        }
    }

    private func toggle(_ id: PersistentIdentifier) {
        withAnimation(reduceMotion ? nil : .snappy) {
            if expandedIDs.contains(id) {
                expandedIDs.remove(id)
            } else {
                expandedIDs.insert(id)
            }
        }
    }

    private func confirm(_ suggestion: Suggestion) {
        do {
            try suggestion.confirm(in: context)
            try context.save()
        } catch {
            context.rollback()
            saveFailed = true
            Logger.persistence.error("Confirm failed: \(Logger.code(of: error), privacy: .public)")
        }
    }

    private func reject(_ suggestion: Suggestion) {
        suggestion.reject()
        do {
            try context.save()
        } catch {
            context.rollback()
            saveFailed = true
            Logger.persistence.error("Reject failed: \(Logger.code(of: error), privacy: .public)")
        }
    }
}

#if DEBUG
    #Preview("Light") {
        NavigationStack { InboxView() }
            .modelContainer(PreviewData.container)
    }

    #Preview("Dark") {
        NavigationStack { InboxView() }
            .modelContainer(PreviewData.container)
            .preferredColorScheme(.dark)
    }

    #Preview("Large text") {
        NavigationStack { InboxView() }
            .modelContainer(PreviewData.container)
            .dynamicTypeSize(.accessibility2)
    }

    #Preview("Empty") {
        NavigationStack { InboxView() }
            .modelContainer(for: LumeSchema.models, inMemory: true)
    }
#endif
