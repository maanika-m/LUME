import os
import SwiftData
import SwiftUI

/// Adds a notice (pasted text, or a picked image or PDF) to the Inbox for review.
struct NoticeEntryView: View {
    private static let editorMinHeight: CGFloat = 140

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var draft: NoticeDraft
    @State private var saveFailed = false
    private let onDone: () -> Void

    init(attachment: NoticeAttachment?, onDone: @escaping () -> Void) {
        _draft = State(initialValue: NoticeDraft(attachment: attachment))
        self.onDone = onDone
    }

    var body: some View {
        Form {
            Section {
                content
                TextField("Title", text: $draft.title, prompt: titlePrompt)
            } footer: {
                VStack(alignment: .leading, spacing: Spacing.tight) {
                    if draft.resolvedTitle.isEmpty {
                        Text("Add a title to save.")
                    }
                    Text("This goes to your Inbox for you to review. Lume doesn't read dates or amounts from it yet.")
                }
            }
            Section("Optional") {
                ChildPicker(selection: $draft.child)
                CategoryPicker(selection: $draft.category)
            }
        }
        .scrollContentBackground(.hidden)
        .background(Color.lumeBackground)
        .navigationTitle(draft.attachment == nil ? "Paste message text" : "Add notice")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Save", action: save)
                    .disabled(!draft.canSave)
            }
        }
        .discardChangesGuard(hasChanges: draft.hasChanges(since: NoticeDraft(attachment: draft.attachment))) {
            dismiss()
        }
        .alert("Couldn't save. Please try again.", isPresented: $saveFailed) {}
    }

    @ViewBuilder private var content: some View {
        if let attachment = draft.attachment {
            Label(
                attachment.name ?? String(localized: "Photo"),
                systemImage: attachment.kind == .pdf ? "text.document" : "photo"
            )
        } else {
            TextEditor(text: $draft.text)
                .frame(minHeight: Self.editorMinHeight)
                .accessibilityLabel("Message text")
        }
    }

    private var titlePrompt: Text {
        draft.suggestedTitle.isEmpty ? Text("Title") : Text(draft.suggestedTitle)
    }

    private func save() {
        draft.save(in: context, now: .now)
        do {
            try context.save()
            onDone()
        } catch {
            context.rollback()
            saveFailed = true
            Logger.persistence.error("Notice save failed: \(Logger.code(of: error), privacy: .public)")
        }
    }
}

#if DEBUG
    #Preview("Paste text") {
        NavigationStack { NoticeEntryView(attachment: nil) {} }
            .modelContainer(PreviewData.container)
    }

    #Preview("PDF, dark") {
        let attachment = NoticeAttachment(kind: .pdf, data: Data(), name: "Fee circular.pdf")
        NavigationStack { NoticeEntryView(attachment: attachment) {} }
            .modelContainer(PreviewData.container)
            .preferredColorScheme(.dark)
    }
#endif
