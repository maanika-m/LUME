import os
import SwiftData
import SwiftUI

/// Child Details: who the child is, their school, and the way to edit or delete them.
struct ChildDetailView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query private var children: [Child]
    @State private var isEditing = false
    @State private var isConfirmingDelete = false
    @State private var deleteFailed = false
    let childID: PersistentIdentifier

    /// Looked up by id on every render, so the screen stays safe while a deleted child is leaving it.
    private var child: Child? {
        children.first { $0.persistentModelID == childID }
    }

    var body: some View {
        ScrollView {
            if let child {
                VStack(spacing: Spacing.cardInset) {
                    ChildIdentityHeader(child: child)
                    schoolSection(of: child)
                    deleteButton
                }
                .padding(.horizontal, Spacing.screenInset)
                .padding(.bottom, Spacing.screenInset)
            }
        }
        .background(Color.lumeBackground)
        .navigationTitle("Child Details")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if child != nil {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Edit") { isEditing = true }
                }
            }
        }
        .sheet(isPresented: $isEditing) {
            if let child {
                ChildForm(child: child)
            }
        }
        .confirmationDialog(
            "Delete this child?",
            isPresented: $isConfirmingDelete,
            titleVisibility: .visible,
            presenting: child
        ) { child in
            Button("Delete \(child.name)", role: .destructive) { delete(child) }
        } message: { child in
            deletionMessage(for: child)
        }
        .alert("Couldn't delete. Please try again.", isPresented: $deleteFailed) {}
    }

    private func schoolSection(of child: Child) -> some View {
        let school = child.school
        return FamilySection("School Details") {
            ChildDetailRow(label: "School", value: school?.name)
            ChildDetailRow(label: "Student ID", value: child.studentID)
            ChildDetailRow(label: "Class Teacher", value: child.teacherName, phone: child.teacherPhone)
            ChildDetailRow(label: "Principal", value: school?.principalName, phone: school?.principalPhone)
            ChildDetailRow(label: "School Reception", value: school?.receptionName, phone: school?.receptionPhone)
            ChildDetailRow(label: "Bus Route", value: child.busRoute)
        }
    }

    private var deleteButton: some View {
        InsetGroup {
            Button(role: .destructive) {
                isConfirmingDelete = true
            } label: {
                Text("Delete child")
                    .foregroundStyle(Color.lumeDestructiveText)
                    .frame(maxWidth: .infinity, minHeight: Spacing.minTapTarget)
                    .contentShape(.rect)
            }
        }
    }

    private func deletionMessage(for child: Child) -> Text {
        let count = child.dependentItemCount
        if count == 0 {
            return Text("This can't be undone.")
        }
        return Text(
            "Their ^[\(count) item](inflect: true) will be deleted too. This can't be undone."
        )
    }

    private func delete(_ child: Child) {
        child.delete(from: context)
        do {
            try context.save()
            dismiss()
        } catch {
            context.rollback()
            deleteFailed = true
            Logger.persistence.error("Deleting a child failed: \(Logger.code(of: error), privacy: .public)")
        }
    }
}

#if DEBUG
    #Preview("Light") {
        let children = (try? PreviewData.container.mainContext.fetch(FetchDescriptor<Child>())) ?? []
        if let child = children.first {
            NavigationStack { ChildDetailView(childID: child.persistentModelID) }
                .modelContainer(PreviewData.container)
        }
    }

    #Preview("Dark, large text") {
        let children = (try? PreviewData.container.mainContext.fetch(FetchDescriptor<Child>())) ?? []
        if let child = children.first {
            NavigationStack { ChildDetailView(childID: child.persistentModelID) }
                .modelContainer(PreviewData.container)
                .preferredColorScheme(.dark)
                .dynamicTypeSize(.accessibility2)
        }
    }
#endif
