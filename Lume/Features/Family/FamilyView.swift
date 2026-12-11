import SwiftData
import SwiftUI

/// Family: the children, the services they could connect, and the app's preferences.
struct FamilyView: View {
    @Query(sort: \Child.name) private var children: [Child]
    @State private var isAddingChild = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.cardInset) {
                    if children.isEmpty {
                        emptyState
                    } else {
                        FamilyPortraits(children: children)
                        childrenSection
                    }
                    FamilyConnectionsSection()
                    FamilyPreferencesSection()
                }
                .padding(.horizontal, Spacing.screenInset)
                .padding(.bottom, Spacing.screenInset)
            }
            .background(Color.lumeBackground)
            .navigationTitle("Family")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isAddingChild = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("Add child")
                }
            }
            .navigationDestination(for: PersistentIdentifier.self) { ChildDetailView(childID: $0) }
            .navigationDestination(for: FamilyRoute.self) {
                ComingSoonView(title: $0.title, systemImage: $0.systemImage)
            }
            .sheet(isPresented: $isAddingChild) { ChildForm() }
        }
    }

    private var childrenSection: some View {
        FamilySection(
            "Children",
            accessory: Text("^[\(children.count) child](inflect: true)"),
            separatorInset: Spacing.rowInset + ChildAvatar.rowSize + Spacing.gap
        ) {
            ForEach(children) { child in
                NavigationLink(value: child.persistentModelID) {
                    ChildRow(child: child)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var emptyState: some View {
        ContentUnavailableView {
            Label("No children yet", systemImage: "person.2")
        } description: {
            Text("Add your children to sort notices, tasks and events by child.")
        } actions: {
            Button("Add child") { isAddingChild = true }
        }
    }
}

#if DEBUG
    #Preview("Light") {
        FamilyView().modelContainer(PreviewData.container)
    }

    #Preview("Dark") {
        FamilyView()
            .modelContainer(PreviewData.container)
            .preferredColorScheme(.dark)
    }

    #Preview("Large text") {
        FamilyView()
            .modelContainer(PreviewData.container)
            .dynamicTypeSize(.accessibility2)
    }

    #Preview("Empty") {
        FamilyView().modelContainer(for: LumeSchema.models, inMemory: true)
    }
#endif
