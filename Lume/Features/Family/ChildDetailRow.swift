import SwiftUI

/// Figma "Family / School detail row": a small label over its value, and for a contact a phone number below.
/// A missing value reads "Not added"; a phone number that can be dialled is a link that calls it.
struct ChildDetailRow: View {
    let label: LocalizedStringResource
    let value: String?
    var phone: String?

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.tight) {
            VStack(alignment: .leading, spacing: Spacing.tight) {
                Text(label)
                    .font(.lumeFieldLabel)
                    .foregroundStyle(Color.lumeTextSecondary)
                Text(value ?? String(localized: "Not added"))
                    .font(.lumeFieldValue)
                    .foregroundStyle(value == nil ? Color.lumeTextSecondary : Color.lumeTextPrimary)
            }
            .accessibilityElement(children: .combine)
            if let phone {
                phoneView(phone)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Spacing.rowInset)
        .padding(.top, Spacing.gap)
        .padding(.bottom, phone == nil ? Spacing.gap : 0)
    }

    @ViewBuilder
    private func phoneView(_ phone: String) -> some View {
        if let url = PhoneNumber.dialURL(for: phone) {
            Link(destination: url) {
                HStack(spacing: Spacing.xs) {
                    // The symbol is what tells a sighted parent this is tappable; the number stays readable grey.
                    Image(systemName: "phone")
                        .foregroundStyle(.tint)
                    Text(phone)
                        .foregroundStyle(Color.lumeTextSecondary)
                }
                .font(.lumeFieldDetail)
                .frame(maxWidth: .infinity, minHeight: Spacing.minTapTarget, alignment: .leading)
                .contentShape(.rect)
            }
            .accessibilityLabel(Text("\(String(localized: label)) phone number"))
            .accessibilityValue(phone)
            .accessibilityHint("Calls this number")
        } else {
            Text(phone)
                .font(.lumeFieldDetail)
                .foregroundStyle(Color.lumeTextSecondary)
                .padding(.bottom, Spacing.gap)
        }
    }
}

#Preview("Light") {
    InsetGroup {
        ChildDetailRow(label: "School", value: "Delhi Public School, R.K. Puram")
        ChildDetailRow(label: "Class Teacher", value: "Mrs. Sunita Kapoor", phone: "00000 00001")
        ChildDetailRow(label: "Principal", value: nil)
    }
    .padding()
    .background(Color.lumeBackground)
}

#Preview("Dark, large text") {
    InsetGroup {
        ChildDetailRow(label: "Class Teacher", value: "Mrs. Sunita Kapoor", phone: "00000 00001")
    }
    .padding()
    .background(Color.lumeBackground)
    .preferredColorScheme(.dark)
    .dynamicTypeSize(.accessibility2)
}
