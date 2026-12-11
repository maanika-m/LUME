import os
import SwiftData
import SwiftUI

/// Manual entry: the parent's own task or event, saved directly because they are confirming it themselves.
struct ManualEntryView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var draft = ItemDraft()
    @State private var saveFailed = false
    let onDone: () -> Void

    var body: some View {
        Form {
            ItemFormFields(draft: $draft)
        }
        .scrollContentBackground(.hidden)
        .background(Color.lumeBackground)
        .navigationTitle("Add manually")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Save", action: save)
                    .disabled(!draft.canSave)
            }
        }
        .discardChangesGuard(hasChanges: draft.hasChanges(since: ItemDraft())) { dismiss() }
        .alert("Couldn't save. Please try again.", isPresented: $saveFailed) {}
    }

    private func save() {
        do {
            try draft.insertItem(in: context, source: nil)
            try context.save()
            onDone()
        } catch {
            context.rollback()
            saveFailed = true
            Logger.persistence.error("Manual entry save failed: \(Logger.code(of: error), privacy: .public)")
        }
    }
}

#if DEBUG
    #Preview("Light") {
        NavigationStack { ManualEntryView {} }
            .modelContainer(PreviewData.container)
    }

    #Preview("Dark, large text") {
        NavigationStack { ManualEntryView {} }
            .modelContainer(PreviewData.container)
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility2)
    }
#endif
