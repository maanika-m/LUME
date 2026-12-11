import SwiftUI

/// Figma "Family / Preference row / Switch": a symbol, a title and subtitle, and a native switch.
struct FamilyToggleRow: View {
    let systemImage: String
    let title: LocalizedStringKey
    let subtitle: LocalizedStringKey
    @Binding var isOn: Bool

    var body: some View {
        HStack(spacing: Spacing.gap) {
            Image(systemName: systemImage)
                .font(.title3)
                // The slot is a fixed width so separators line up; the symbol stops growing at the largest standard
                // size.
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                .foregroundStyle(.tint)
                .frame(width: Spacing.familyIconWidth)
                .accessibilityHidden(true)
            // The switch's own label carries the text, so the whole row is one control for VoiceOver.
            Toggle(isOn: $isOn) {
                VStack(alignment: .leading, spacing: Spacing.tight) {
                    Text(title)
                        .font(.lumeTask)
                        .foregroundStyle(Color.lumeTextPrimary)
                    Text(subtitle)
                        .font(.lumeDetail)
                        .foregroundStyle(Color.lumeTextSecondary)
                }
            }
        }
        .padding(.horizontal, Spacing.rowInset)
        .padding(.vertical, Spacing.gap)
        .frame(minHeight: Spacing.familyRowHeight)
    }
}

#Preview {
    @Previewable @State var isOn = true
    InsetGroup(separatorInset: FamilySection<EmptyView>.symbolRowInset) {
        FamilyToggleRow(
            systemImage: "bell",
            title: "Notifications",
            subtitle: "School task reminders and updates",
            isOn: $isOn
        )
    }
    .padding()
    .background(Color.lumeBackground)
}
