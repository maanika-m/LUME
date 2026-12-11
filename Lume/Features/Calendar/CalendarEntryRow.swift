import SwiftData
import SwiftUI

/// Figma "Calendar / Timeline task": a time rail beside a card tinted with the category's calendar surface.
struct CalendarEntryRow: View {
    private static let cardMinHeight: CGFloat = 72
    private static let avatarSize: CGFloat = 30

    /// Wide enough for "10:00 AM" at the standard sizes.
    private static let railWidth: CGFloat = 62

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    let entry: CalendarEntry

    var body: some View {
        // At accessibility sizes the time moves above the card, so the card keeps the full width.
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Spacing.xs))
            : AnyLayout(HStackLayout(alignment: .top, spacing: Spacing.sm))
        layout {
            time
                .font(.lumeDetail.weight(.semibold))
                .foregroundStyle(Color.lumeTextPrimary)
                .frame(width: dynamicTypeSize.isAccessibilitySize ? nil : Self.railWidth, alignment: .leading)
                .padding(.top, dynamicTypeSize.isAccessibilitySize ? 0 : Spacing.gap)
            card
        }
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder private var time: some View {
        if entry.isAllDay {
            Text("All-day")
        } else {
            Text(entry.date, format: .dateTime.hour().minute())
        }
    }

    private var card: some View {
        HStack(spacing: Spacing.sm) {
            VStack(alignment: .leading, spacing: Spacing.tight) {
                Text(entry.title)
                    .font(.lumeTask)
                if let detail = entry.detail {
                    Text(detail)
                        .font(.lumeDetail)
                        .opacity(Opacity.secondaryOnCategory)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if let childName = entry.childName {
                ChildAvatar(name: childName, imageName: entry.childImageName, size: Self.avatarSize)
            }
        }
        .foregroundStyle(Color.lumeTextOnCategory)
        .padding(Spacing.gap)
        .frame(minHeight: Self.cardMinHeight)
        .background(entry.color?.calendarSurface ?? .lumeUncategorisedFill, in: .rect(cornerRadius: Radius.row))
    }
}

#if DEBUG
    #Preview("Dark, with a large-text row") {
        let events = (try? PreviewData.container.mainContext.fetch(FetchDescriptor<CalendarEvent>())) ?? []
        let tasks = (try? PreviewData.container.mainContext.fetch(FetchDescriptor<ParentTask>())) ?? []
        let entries = events.compactMap { CalendarEntry(event: $0) } + tasks.prefix(1)
            .compactMap { CalendarEntry(task: $0) }
        VStack(spacing: Spacing.gap) {
            ForEach(entries) { CalendarEntryRow(entry: $0) }
            ForEach(entries.prefix(1)) { CalendarEntryRow(entry: $0).dynamicTypeSize(.accessibility2) }
        }
        .padding()
        .background(Color.lumeBackground)
        .preferredColorScheme(.dark)
    }
#endif
