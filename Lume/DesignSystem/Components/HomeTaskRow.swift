import SwiftUI

/// Figma "Home / Task Row": one task or event inside an expanded category card.
struct HomeTaskRow: View {
    private static let minHeight: CGFloat = 76
    private static let borderWidth: CGFloat = 0.6

    let title: String
    let detail: String
    let date: Date
    var childName: String?
    var childImageName: String?

    var body: some View {
        HStack(spacing: Spacing.md) {
            if let childName {
                ChildAvatar(name: childName, imageName: childImageName)
            }
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(title)
                    .font(.lumeTask)
                if !detail.isEmpty {
                    Text(detail)
                        .font(.lumeCaption)
                        .opacity(Opacity.secondaryOnCategory)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            VStack(alignment: .trailing, spacing: Spacing.xxs) {
                Text(date, format: .dateTime.day().month(.abbreviated))
                    .font(.lumeCaptionStrong)
                Text("Due")
                    .font(.lumeMicro)
                    .opacity(Opacity.secondaryOnCategory)
            }
        }
        .foregroundStyle(Color.lumeTextOnCategory)
        .padding(.horizontal, Spacing.gap)
        .padding(.vertical, Spacing.md)
        .frame(minHeight: Self.minHeight)
        .background(Color.lumeRowSurface, in: .rect(cornerRadius: Radius.row))
        .overlay {
            RoundedRectangle(cornerRadius: Radius.row)
                .strokeBorder(Color.lumeRowBorder, lineWidth: Self.borderWidth)
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    VStack {
        HomeTaskRow(
            title: "Annual school fee",
            detail: "School fee payment · ₹8,500",
            date: .now,
            childName: "Diya"
        )
        HomeTaskRow(title: "Sports Day", detail: "10:00 AM · Sports ground", date: .now)
    }
    .padding()
    .background(CategoryColor.lime.fill)
}
