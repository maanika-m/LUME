import SwiftUI

/// Figma "Capture / Method row": the label for one way of adding to Lume.
struct AddOptionRow: View {
    private static let separatorHeight: CGFloat = 0.5

    /// Wide enough for the widest symbol, and grows with Dynamic Type so icons never run into the text.
    @ScaledMetric(relativeTo: .title2) private var iconWidth: CGFloat = 30

    let systemImage: String
    let title: LocalizedStringKey
    let subtitle: LocalizedStringKey
    var showsSeparator = true

    var body: some View {
        HStack(spacing: Spacing.gap) {
            Image(systemName: systemImage)
                .font(.title2)
                .foregroundStyle(.tint)
                .frame(width: iconWidth)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Spacing.tight) {
                Text(title)
                    .font(.lumeTask)
                    .foregroundStyle(Color.lumeTextPrimary)
                Text(subtitle)
                    .font(.lumeDetail)
                    .foregroundStyle(Color.lumeTextSecondary)
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            Image(systemName: "chevron.right")
                .font(.lumeDetail)
                .foregroundStyle(Color.lumeTextSecondary)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, Spacing.rowInset)
        .padding(.vertical, Spacing.gap)
        .frame(minHeight: Spacing.captureRowHeight)
        .overlay(alignment: .bottom) {
            if showsSeparator {
                Color.lumeFamilySeparator
                    .frame(height: Self.separatorHeight)
                    .padding(.leading, Spacing.rowInset + iconWidth + Spacing.gap)
                    .padding(.trailing, Spacing.rowInset)
            }
        }
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    AddOptionRow(
        systemImage: "square.and.pencil",
        title: "Add manually",
        subtitle: "Create a custom school task or reminder"
    )
    .background(Color.lumeFamilySurface)
    .padding()
    .background(Color.lumeBackground)
}
