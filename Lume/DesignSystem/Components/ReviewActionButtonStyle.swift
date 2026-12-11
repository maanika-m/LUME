import SwiftUI

/// The three action buttons on a review card: a filled primary, an outlined secondary, a plain third.
struct ReviewActionButtonStyle: ButtonStyle {
    enum Kind {
        case primary
        case secondary
        case plain
    }

    private static let minHeight: CGFloat = 48
    private static let borderWidth: CGFloat = 0.6
    private static let pressedOpacity = 0.6

    let kind: Kind

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.lumeTask)
            .foregroundStyle(kind == .primary ? Color.lumeTextOnInk : Color.lumeTextOnCategory)
            .padding(.horizontal, Spacing.rowInset)
            .frame(maxWidth: kind == .primary ? .infinity : nil, minHeight: Self.minHeight)
            .background(background, in: .capsule)
            .overlay {
                if kind == .secondary {
                    Capsule().strokeBorder(Color.lumeRowBorder, lineWidth: Self.borderWidth)
                }
            }
            .opacity(configuration.isPressed ? Self.pressedOpacity : 1)
            .contentShape(.capsule)
    }

    private var background: Color {
        switch kind {
        case .primary: .lumeTextOnCategory
        case .secondary: .lumeRowSurface
        case .plain: .clear
        }
    }
}

#Preview {
    HStack {
        Button("Confirm") {}.buttonStyle(ReviewActionButtonStyle(kind: .primary))
        Button("Edit") {}.buttonStyle(ReviewActionButtonStyle(kind: .secondary))
        Button("Reject") {}.buttonStyle(ReviewActionButtonStyle(kind: .plain))
    }
    .padding()
    .background(CategoryColor.aqua.fill)
}
