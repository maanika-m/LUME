import SwiftUI

/// Figma "Inset grouped list": rows on the Family surface, with an inset separator between them.
struct InsetGroup<Content: View>: View {
    private static var separatorHeight: CGFloat {
        0.5
    }

    /// Where each separator starts, so it lines up with the row text rather than the avatar.
    var separatorInset = Spacing.rowInset
    @ViewBuilder var content: Content

    var body: some View {
        VStack(spacing: 0) {
            Group(subviews: content) { rows in
                ForEach(rows) { row in
                    row
                    if row.id != rows.last?.id {
                        Color.lumeFamilySeparator
                            .frame(height: Self.separatorHeight)
                            .padding(.leading, separatorInset)
                            .padding(.trailing, Spacing.rowInset)
                    }
                }
            }
        }
        .background(Color.lumeFamilySurface, in: .rect(cornerRadius: Radius.group))
    }
}

#Preview("Light") {
    InsetGroup {
        Text("First row").padding()
        Text("Second row").padding()
    }
    .padding()
    .background(Color.lumeBackground)
}

#Preview("Dark") {
    InsetGroup {
        Text("First row").padding()
        Text("Second row").padding()
    }
    .padding()
    .background(Color.lumeBackground)
    .preferredColorScheme(.dark)
}
