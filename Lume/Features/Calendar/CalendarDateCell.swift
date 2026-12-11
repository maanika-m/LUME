import SwiftUI

/// Figma "Calendar / Date cell": a day number over concentric category rings, with the children who have
/// something that day above it.
struct CalendarDateCell: View {
    /// Ring diameters from the centre out: the first category is the innermost.
    static let ringSizes: [CGFloat] = [28, 34, 40]

    private static let height: CGFloat = 64
    private static let numberSize: CGFloat = 40
    private static let avatarOverlap: CGFloat = -4.5
    private static let outlineWidth: CGFloat = 1.2
    private static let todayDotSize: CGFloat = 4

    let day: Date
    let isSelected: Bool
    let isToday: Bool
    /// `false` for the leading and trailing days of other months in the month grid.
    var isInPeriod = true
    let itemCount: Int
    let colors: [CategoryColor]
    let children: [CalendarEntry]
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: Spacing.xxs) {
                HStack(spacing: Self.avatarOverlap) {
                    ForEach(children) { child in
                        ChildAvatar(
                            name: child.childName ?? "",
                            imageName: child.childImageName,
                            size: ChildAvatar.dateSize,
                            isOnCategoryFill: false
                        )
                    }
                }
                .frame(height: ChildAvatar.dateSize)
                number
            }
            .frame(maxWidth: .infinity, minHeight: Self.height)
            .contentShape(.rect)
            .opacity(isInPeriod ? 1 : Opacity.outsidePeriod)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(day, format: .dateTime.weekday(.wide).day().month(.wide)))
        .accessibilityValue(isToday ? Text("Today, \(summary)") : summary)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }

    private var number: some View {
        Text(day, format: .dateTime.day())
            .font(isSelected ? .lumeDateNumber.bold() : .lumeDateNumber)
            .underline(isSelected)
            // The rings are a fixed size, so the number stops growing at the largest standard size.
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            .foregroundStyle(ink)
            .frame(width: Self.numberSize, height: Self.numberSize)
            .background { rings }
            .overlay(alignment: .bottom) {
                // Today is marked by a dot, not by colour alone, and it shows on busy days too.
                if isToday {
                    Circle()
                        .fill(ink)
                        .frame(width: Self.todayDotSize, height: Self.todayDotSize)
                        .padding(.bottom, Spacing.xxs)
                }
            }
    }

    /// Up to three category fills, the first innermost. A day with only uncategorised items, or a
    /// selected day with nothing on it, gets an outline.
    @ViewBuilder private var rings: some View {
        ForEach(Array(zip(colors, Self.ringSizes)).reversed(), id: \.0) { color, size in
            Circle()
                .fill(color.fill)
                .frame(width: size, height: size)
        }
        if colors.isEmpty, isSelected || itemCount > 0 {
            Circle()
                .strokeBorder(Color.lumeTextPrimary.opacity(Opacity.selectedBorder), lineWidth: Self.outlineWidth)
                .frame(width: Self.ringSizes[0], height: Self.ringSizes[0])
        }
    }

    /// Category fills never change with appearance, so a number on one stays dark.
    private var ink: Color {
        colors.isEmpty ? .lumeTextPrimary : .lumeTextOnCategory
    }

    private var summary: Text {
        let names = children.compactMap(\.childName).formatted(.list(type: .and))
        if itemCount == 0 {
            return Text("Nothing scheduled")
        }
        if names.isEmpty {
            return Text("^[\(itemCount) item](inflect: true)")
        }
        return Text("^[\(itemCount) item](inflect: true) for \(names)")
    }
}

#Preview("Light") {
    HStack {
        CalendarDateCell(
            day: .now,
            isSelected: true,
            isToday: true,
            itemCount: 3,
            colors: [.lime, .rose, .aqua],
            children: []
        ) {}
        CalendarDateCell(
            day: .now,
            isSelected: false,
            isToday: false,
            itemCount: 1,
            colors: [.lavender],
            children: []
        ) {}
        CalendarDateCell(day: .now, isSelected: true, isToday: false, itemCount: 0, colors: [], children: []) {}
        CalendarDateCell(
            day: .now,
            isSelected: false,
            isToday: true,
            isInPeriod: false,
            itemCount: 0,
            colors: [],
            children: []
        ) {}
    }
    .padding()
    .background(Color.lumeBackground)
}

#Preview("Dark, large text") {
    HStack {
        CalendarDateCell(
            day: .now,
            isSelected: true,
            isToday: true,
            itemCount: 2,
            colors: [.lime, .rose],
            children: []
        ) {}
        CalendarDateCell(day: .now, isSelected: false, isToday: true, itemCount: 0, colors: [], children: []) {}
    }
    .padding()
    .background(Color.lumeBackground)
    .preferredColorScheme(.dark)
    .dynamicTypeSize(.accessibility2)
}
