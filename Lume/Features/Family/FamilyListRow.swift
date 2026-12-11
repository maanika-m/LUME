import SwiftUI

/// Figma "Family / Connected feed row" and "Preference row": a symbol, a title and subtitle, and a trailing control.
struct FamilyListRow<Trailing: View>: View {
    let systemImage: String
    let title: LocalizedStringKey
    let subtitle: LocalizedStringKey
    @ViewBuilder var trailing: Trailing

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
            trailing
        }
        .padding(.horizontal, Spacing.rowInset)
        .padding(.vertical, Spacing.gap)
        .frame(minHeight: Spacing.familyRowHeight)
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }
}

#Preview("Light") {
    InsetGroup(separatorInset: FamilySection<EmptyView>.symbolRowInset) {
        FamilyListRow(systemImage: "bubble.left", title: "WhatsApp", subtitle: "School group forwarding") {
            FamilyDisclosure(status: "Not connected")
        }
        FamilyListRow(systemImage: "indianrupeesign", title: "Term Fees", subtitle: "Fee summaries for your children") {
            FamilyDisclosure()
        }
    }
    .padding()
    .background(Color.lumeBackground)
}

#Preview("Dark, large text") {
    InsetGroup(separatorInset: FamilySection<EmptyView>.symbolRowInset) {
        FamilyListRow(systemImage: "envelope", title: "Email", subtitle: "School circulars & messages") {
            FamilyDisclosure(status: "Not connected")
        }
    }
    .padding()
    .background(Color.lumeBackground)
    .preferredColorScheme(.dark)
    .dynamicTypeSize(.accessibility2)
}
