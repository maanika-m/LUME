import SwiftData
import SwiftUI

/// Figma "Home / Category Card": an inline accordion showing one category's items for a day.
struct HomeCategoryCard: View {
    /// How far the next card in the stack slides over this one.
    static let overlap: CGFloat = 40

    private static let topInset: CGFloat = 20
    private static let expandedBottomInset: CGFloat = 48
    private static let headerMinHeight: CGFloat = 72
    /// Pulls the count label up under the large number, as in Figma.
    private static let countLabelSpacing: CGFloat = -4
    private static let avatarOverlap: CGFloat = -5
    private static let minTapHeight: CGFloat = 44

    let name: String
    let color: CategoryColor
    let items: [HomeItem]
    let isExpanded: Bool
    let onToggle: () -> Void
    let onViewAll: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.gap) {
            Button(action: onToggle) { header }
                .buttonStyle(.plain)
                .disabled(items.isEmpty)
                .accessibilityLabel(Text("\(name), ^[\(items.count) task](inflect: true)"))
                .accessibilityValue(isExpanded ? Text("Expanded") : Text("Collapsed"))
            // An emptied card can't be toggled, so it must not stay open.
            if isExpanded, !items.isEmpty {
                rows
            }
        }
        .foregroundStyle(Color.lumeTextOnCategory)
        .padding(.horizontal, Spacing.cardInset)
        .padding(.top, Self.topInset)
        .padding(.bottom, isExpanded && !items.isEmpty ? Self.expandedBottomInset : Self.overlap)
        .background(color.fill, in: CategoryCardShape())
    }

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                HStack(spacing: Spacing.md) {
                    Text(name)
                        .font(.lumeCategory)
                        .lineLimit(1)
                    HStack(spacing: Self.avatarOverlap) {
                        ForEach(children) { item in
                            ChildAvatar(name: item.childName ?? "", imageName: item.childImageName)
                        }
                    }
                }
                if !items.isEmpty {
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.lumeDetail)
                }
            }
            .padding(.top, Spacing.sm)
            Spacer(minLength: Spacing.sm)
            VStack(spacing: Self.countLabelSpacing) {
                Text(items.count, format: .number.precision(.integerLength(2...)))
                    .font(.lumeCount)
                Text(items.count == 1 ? "TASK" : "TASKS")
                    .font(.lumeCountLabel)
                    .tracking(Tracking.countLabel)
            }
        }
        .frame(maxWidth: .infinity, minHeight: Self.headerMinHeight, alignment: .top)
        .contentShape(.rect)
    }

    private var rows: some View {
        VStack(alignment: .trailing, spacing: Spacing.sm) {
            ForEach(items) { item in
                HomeTaskRow(
                    title: item.title,
                    detail: item.detail,
                    date: item.date,
                    childName: item.childName,
                    childImageName: item.childImageName
                )
            }
            Button(action: onViewAll) {
                Text("View all")
                    .font(.lumeDetail.weight(.medium))
                    .opacity(Opacity.secondaryOnCategory)
                    .frame(minWidth: Self.minTapHeight, minHeight: Self.minTapHeight, alignment: .trailing)
                    .contentShape(.rect)
            }
            .accessibilityLabel(Text("View all \(name)"))
        }
    }

    /// One item per child, in first-seen order, for the header avatars.
    private var children: [HomeItem] {
        var seen = Set<PersistentIdentifier>()
        return items.filter { item in
            guard let childID = item.childID else { return false }
            return seen.insert(childID).inserted
        }
    }
}

#if DEBUG
    #Preview("Collapsed, expanded, empty") {
        let events = (try? PreviewData.container.mainContext.fetch(FetchDescriptor<CalendarEvent>())) ?? []
        let items = events.compactMap { HomeItem(event: $0) }
        ScrollView {
            VStack(spacing: Spacing.gap) {
                HomeCategoryCard(name: "Events", color: .rose, items: items, isExpanded: false) {} onViewAll: {}
                HomeCategoryCard(name: "Events", color: .rose, items: items, isExpanded: true) {} onViewAll: {}
                HomeCategoryCard(name: "Music", color: .aqua, items: [], isExpanded: false) {} onViewAll: {}
            }
            .padding()
        }
        .background(Color.lumeBackground)
    }
#endif
