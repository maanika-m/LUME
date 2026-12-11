import SwiftData
import SwiftUI

/// Two filter rows, children then categories, shared by the Inbox and the Calendar. Each scrolls sideways, so any
/// number fits.
struct ItemFilterBar: View {
    @Query(sort: \Child.name) private var children: [Child]
    @Query(sort: \Category.sortOrder) private var categories: [Category]
    @Binding var filter: ItemFilter

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if !children.isEmpty {
                row(label: "Filter by child") {
                    FilterChip(title: String(localized: "All"), isSelected: filter.child == nil) {
                        filter.child = nil
                    }
                    ForEach(children) { child in
                        FilterChip(title: child.name, isSelected: filter.child === child) {
                            filter.child = child
                        } leading: {
                            ChildAvatar(
                                name: child.name,
                                imageName: child.avatarName,
                                size: ChildAvatar.chipSize,
                                isOnCategoryFill: false
                            )
                            .accessibilityHidden(true)
                        }
                    }
                }
            }
            row(label: "Filter by category") {
                FilterChip(title: String(localized: "All"), isSelected: filter.category == nil) {
                    filter.category = nil
                }
                ForEach(categories) { category in
                    FilterChip(
                        title: category.name,
                        isSelected: filter.category === category,
                        fill: category.colorKey.fill
                    ) {
                        filter.category = category
                    }
                }
            }
        }
    }

    private func row(label: LocalizedStringKey, @ViewBuilder chips: () -> some View) -> some View {
        ScrollView(.horizontal) {
            HStack(spacing: Spacing.sm) {
                chips()
            }
            .padding(.horizontal, Spacing.screenInset)
        }
        .scrollIndicators(.hidden)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(label)
    }
}

#if DEBUG
    #Preview("Light") {
        @Previewable @State var filter = ItemFilter()
        ItemFilterBar(filter: $filter)
            .background(Color.lumeBackground)
            .modelContainer(PreviewData.container)
    }

    #Preview("Dark, large text") {
        @Previewable @State var filter = ItemFilter()
        ItemFilterBar(filter: $filter)
            .background(Color.lumeBackground)
            .modelContainer(PreviewData.container)
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility2)
    }
#endif
