import SwiftUI

/// A child's portrait, or their initial when no image is set.
struct ChildAvatar: View {
    static let standardSize: CGFloat = 38
    static let rowSize: CGFloat = 40
    static let identitySize: CGFloat = 64
    static let portraitSize: CGFloat = 80
    static let chipSize: CGFloat = 22
    static let dateSize: CGFloat = 18
    /// The initial is sized from the circle, not from Dynamic Type, so it can never outgrow it.
    private static let initialScale: CGFloat = 0.4

    let name: String
    var imageName: String?
    var size = ChildAvatar.standardSize
    /// `false` on the screen background, where the initial must follow light and dark mode.
    var isOnCategoryFill = true

    private var ink: Color {
        isOnCategoryFill ? .lumeTextOnCategory : .lumeTextPrimary
    }

    var body: some View {
        Group {
            if let imageName {
                Image(imageName)
                    .resizable()
                    .scaledToFill()
            } else {
                Text(name.prefix(1).uppercased())
                    .font(.system(size: size * Self.initialScale, weight: .semibold))
                    .foregroundStyle(ink)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(ink.opacity(Opacity.avatarSurface))
            }
        }
        .frame(width: size, height: size)
        .clipShape(.circle)
        .accessibilityLabel(name)
    }
}

#Preview {
    HStack {
        ChildAvatar(name: "Aarav")
        ChildAvatar(name: "Diya")
    }
    .padding()
    .background(CategoryColor.rose.fill)
}
