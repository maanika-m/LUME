import os
import SwiftData
import SwiftUI

/// Edits a review item. Saving keeps it in the queue; confirming turns it into a task or event.
struct ReviewEditView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var draft: ItemDraft
    @State private var saveFailed = false
    private let suggestion: Suggestion

    init(suggestion: Suggestion) {
        self.suggestion = suggestion
        _draft = State(initialValue: ItemDraft(suggestion: suggestion))
    }

    var body: some View {
        NavigationStack {
            Form {
                ItemFormFields(draft: $draft)
                Section {
                    Button("Save and confirm") { save(confirming: true) }
                        .disabled(!draft.canSave)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.lumeBackground)
            .navigationTitle("Review item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save(confirming: false) }
                        .disabled(!draft.canKeepInQueue)
                }
            }
            .discardChangesGuard(
                hasChanges: draft.hasChanges(since: ItemDraft(suggestion: suggestion)),
                alwaysShowsCancel: true
            ) {
                dismiss()
            }
            .alert("Couldn't save. Please try again.", isPresented: $saveFailed) {}
        }
    }

    private func save(confirming: Bool) {
        draft.apply(to: suggestion)
        do {
            if confirming {
                try suggestion.confirm(in: context)
            }
            try context.save()
            dismiss()
        } catch {
            context.rollback()
            saveFailed = true
            Logger.persistence.error("Review save failed: \(Logger.code(of: error), privacy: .public)")
        }
    }
}

#if DEBUG
    #Preview {
        let suggestions = (try? PreviewData.container.mainContext.fetch(FetchDescriptor<Suggestion>())) ?? []
        if let suggestion = suggestions.first {
            ReviewEditView(suggestion: suggestion)
                .modelContainer(PreviewData.container)
        }
    }
#endif
