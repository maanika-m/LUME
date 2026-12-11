import SwiftData
import SwiftUI

/// Home: tomorrow's tasks and events, grouped into one card per category.
struct HomeView: View {
    @Query(sort: \Category.sortOrder) private var categories: [Category]
    @Query private var suggestions: [Suggestion]
    @AppStorage("parentName") private var parentName = ""
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var expandedIDs: Set<PersistentIdentifier> = []
    @State private var path: [HomeRoute] = []

    private let dayFormat = Date.FormatStyle.dateTime.weekday(.wide).day().month(.wide)

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.md) {
                    greeting
                    dayHeading
                    cardStack
                }
                .padding(.horizontal, Spacing.screenInset)
                .padding(.bottom, Spacing.screenInset)
            }
            .background(Color.lumeBackground)
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    NavigationLink(value: HomeRoute.inbox) {
                        InboxToolbarIcon(pendingCount: suggestions.count { $0.status == .suggested })
                    }
                    AddToLumeToolbarButton()
                }
            }
            .navigationDestination(for: HomeRoute.self, destination: destination)
        }
    }

    private var greeting: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text(parentName.isEmpty ? String(localized: "Hi") : String(localized: "Hi, \(parentName)"))
                .font(.lumeToday)
                .tracking(Tracking.today)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .foregroundStyle(Color.lumeTextPrimary)
                .accessibilityAddTraits(.isHeader)
            Text(Date.now, format: dayFormat)
                .font(.lumeCaptionStrong)
                .tracking(Tracking.capsCaption)
                .textCase(.uppercase)
                .foregroundStyle(Color.lumeTextSecondary)
        }
        .padding(.bottom, Spacing.rowInset)
    }

    /// Side by side when it fits, stacked at large text sizes.
    private var dayHeading: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline) {
                dayTitle
                Spacer()
                dayDate
            }
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                dayTitle
                dayDate
            }
        }
    }

    private var dayTitle: some View {
        Text("Tomorrow")
            .font(.lumeSectionTitle)
            .foregroundStyle(Color.lumeTextPrimary)
            .lineLimit(1)
            .accessibilityAddTraits(.isHeader)
    }

    private var dayDate: some View {
        Text(tomorrow, format: dayFormat)
            .font(.lumeDetail)
            .foregroundStyle(Color.lumeTextSecondary)
            .lineLimit(1)
    }

    private var cardStack: some View {
        VStack(spacing: -HomeCategoryCard.overlap) {
            ForEach(categories) { category in
                let id = category.persistentModelID
                HomeCategoryCard(
                    name: category.name,
                    color: category.colorKey,
                    items: category.homeItems(on: tomorrow),
                    isExpanded: expandedIDs.contains(id)
                ) {
                    toggle(id)
                } onViewAll: {
                    path.append(.category(id))
                }
            }
        }
    }

    /// Display only. The fallback cannot happen for a one-day step in a real calendar.
    private var tomorrow: Date {
        Calendar.current.date(byAdding: .day, value: 1, to: .now) ?? .now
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

    @ViewBuilder
    private func destination(for route: HomeRoute) -> some View {
        switch route {
        case .inbox:
            InboxView()
        case let .category(id):
            let category = categories.first { $0.persistentModelID == id }
            ComingSoonView(title: category?.name ?? "", systemImage: category?.symbolName ?? "folder")
        }
    }
}

#if DEBUG
    #Preview("Light") {
        HomeView()
            .modelContainer(PreviewData.container)
    }

    #Preview("Dark") {
        HomeView()
            .modelContainer(PreviewData.container)
            .preferredColorScheme(.dark)
    }

    #Preview("Large text") {
        HomeView()
            .modelContainer(PreviewData.container)
            .dynamicTypeSize(.accessibility2)
    }
#endif
