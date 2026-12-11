import SwiftUI

/// Figma "Calendar / Filter capsule": a 44pt-tall filter button. A category chip passes its fill.
/// Selection is shown by a stronger outline, with no tick (a deliberate change from Figma).
struct FilterChip<Leading: View>: View {
    private let minTapSize: CGFloat = 44
    private let borderWidth: CGFloat = 0.6
    private let selectedBorderWidth: CGFloat = 1.2

    let title: String
    let isSelected: Bool
    var fill: Color?
    let action: () -> Void
    @ViewBuilder var leading: Leading

    var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.xs) {
                leading
                Text(title)
                    .font(.lumeChip)
                    .lineLimit(1)
            }
            .foregroundStyle(textColor)
            .padding(.horizontal, Spacing.gap)
            .padding(.vertical, Spacing.xs)
            .background(surface, in: .capsule)
            .overlay { Capsule().strokeBorder(border, lineWidth: borderWidthValue) }
            .frame(minWidth: minTapSize, minHeight: minTapSize)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    /// Category fills never change with appearance, so text on them stays dark.
    private var textColor: Color {
        fill == nil ? .lumeTextPrimary : .lumeTextOnCategory
    }

    private var surface: Color {
        if let fill {
            return fill
        }
        return isSelected ? textColor.opacity(Opacity.selectedFill) : .lumeBackground
    }

    private var border: Color {
        isSelected ? textColor.opacity(Opacity.selectedBorder) : .lumeFamilySeparator
    }

    private var borderWidthValue: CGFloat {
        isSelected ? selectedBorderWidth : borderWidth
    }
}

extension FilterChip where Leading == EmptyView {
    init(title: String, isSelected: Bool, fill: Color? = nil, action: @escaping () -> Void) {
        self.init(title: title, isSelected: isSelected, fill: fill, action: action) { EmptyView() }
    }
}

#Preview("Light") {
    HStack {
        FilterChip(title: "All", isSelected: true) {}
        FilterChip(title: "Aarav", isSelected: false) {} leading: {
            ChildAvatar(name: "Aarav", size: ChildAvatar.chipSize, isOnCategoryFill: false)
        }
        FilterChip(title: "Payments", isSelected: true, fill: CategoryColor.lime.fill) {}
    }
    .padding()
    .background(Color.lumeBackground)
}

#Preview("Dark") {
    HStack {
        FilterChip(title: "All", isSelected: true) {}
        FilterChip(title: "Forms", isSelected: false, fill: CategoryColor.lavender.fill) {}
    }
    .padding()
    .background(Color.lumeBackground)
    .preferredColorScheme(.dark)
}
