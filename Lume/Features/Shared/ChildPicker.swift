import SwiftData
import SwiftUI

/// Form rows for choosing a child. With no children yet, it offers to add the first one.
struct ChildPicker: View {
    @Query(sort: \Child.name) private var children: [Child]
    @Binding var selection: Child?
    @State private var isAddingChild = false
    @State private var hasPreselected = false

    var body: some View {
        if !children.isEmpty {
            Picker("Child", selection: $selection) {
                Text("Choose").tag(Child?.none)
                ForEach(children) { child in
                    Text(child.name).tag(Child?.some(child))
                }
            }
            .onAppear(perform: selectOnlyChild)
        }
        // The sheet hangs off this one row, so it is only ever presented once.
        Button {
            isAddingChild = true
        } label: {
            Label {
                children.isEmpty ? Text("Add a child") : Text("Add child…")
            } icon: {
                Image(systemName: "person.badge.plus")
            }
        }
        .sheet(isPresented: $isAddingChild) {
            ChildForm { selection = $0 }
        }
    }

    /// With a single child there is nothing to choose between. Runs once, so the parent can still clear it.
    private func selectOnlyChild() {
        guard !hasPreselected else { return }
        hasPreselected = true
        if selection == nil, children.count == 1 {
            selection = children.first
        }
    }
}

#if DEBUG
    #Preview("With children") {
        @Previewable @State var selection: Child?
        Form { ChildPicker(selection: $selection) }
            .modelContainer(PreviewData.container)
    }

    #Preview("No children, dark, large text") {
        @Previewable @State var selection: Child?
        Form { ChildPicker(selection: $selection) }
            .modelContainer(for: Child.self, inMemory: true)
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility2)
    }
#endif
