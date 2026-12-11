import os
import SwiftData
import SwiftUI

/// Adds a child, or edits one when `child` is given. Reached from Family and from the child pickers.
struct ChildForm: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var draft: ChildDraft
    @State private var saveFailed = false
    private let child: Child?
    private let original: ChildDraft
    private let onSave: (Child) -> Void

    init(child: Child? = nil, onSave: @escaping (Child) -> Void = { _ in }) {
        let original = child.map { ChildDraft(child: $0) } ?? ChildDraft()
        self.child = child
        self.original = original
        self.onSave = onSave
        _draft = State(initialValue: original)
    }

    var body: some View {
        NavigationStack {
            Form {
                childSection
                teacherSection
                schoolSection
                if draft.hasSchool {
                    contactSection("Principal", name: $draft.principalName, phone: $draft.principalPhone)
                    contactSection("School reception", name: $draft.receptionName, phone: $draft.receptionPhone)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.lumeBackground)
            .navigationTitle(child == nil ? "Add child" : "Edit child")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(child == nil ? "Add" : "Save", action: save)
                        .disabled(!draft.canSave)
                }
            }
            .discardChangesGuard(hasChanges: draft.hasChanges(since: original), alwaysShowsCancel: true) { dismiss() }
            .alert("Couldn't save the child. Please try again.", isPresented: $saveFailed) {}
        }
        .presentationDetents([.medium, .large])
    }

    private var childSection: some View {
        Section("Child") {
            TextField("Child's name", text: $draft.name)
                .textContentType(.givenName)
            TextField("Full name (optional)", text: $draft.fullName)
                .textContentType(.name)
            TextField("Class and section, like Class 7-B", text: $draft.classSection)
            TextField("House (optional)", text: $draft.house)
            TextField("Student ID (optional)", text: $draft.studentID)
            TextField("Bus route (optional)", text: $draft.busRoute)
        }
    }

    private var teacherSection: some View {
        contactSection("Class teacher", name: $draft.teacherName, phone: $draft.teacherPhone)
    }

    private var schoolSection: some View {
        Section {
            TextField("School (optional)", text: $draft.schoolName)
                .textContentType(.organizationName)
        } header: {
            Text("School")
        } footer: {
            Text("Principal and reception contacts are shared by every child at this school.")
        }
    }

    private func contactSection(
        _ title: LocalizedStringKey,
        name: Binding<String>,
        phone: Binding<String>
    ) -> some View {
        Section(title) {
            TextField("Name (optional)", text: name)
                .textContentType(.name)
            TextField("Phone number (optional)", text: phone)
                .keyboardType(.phonePad)
                .textContentType(.telephoneNumber)
        }
    }

    private func save() {
        guard draft.canSave else { return }
        do {
            let saved = try draft.save(editing: child, in: context)
            try context.save()
            onSave(saved)
            dismiss()
        } catch {
            context.rollback()
            saveFailed = true
            Logger.persistence.error("Saving a child failed: \(Logger.code(of: error), privacy: .public)")
        }
    }
}

#Preview("Add") {
    ChildForm()
        .modelContainer(for: LumeSchema.models, inMemory: true)
}

#if DEBUG
    #Preview("Edit, dark") {
        let children = (try? PreviewData.container.mainContext.fetch(FetchDescriptor<Child>())) ?? []
        ChildForm(child: children.first)
            .modelContainer(PreviewData.container)
            .preferredColorScheme(.dark)
    }
#endif
