import SwiftData
import SwiftUI

/// Figma "Family portraits": the family's avatars in an overlapping row, at the top of the screen.
struct FamilyPortraits: View {
    private static let limit = 4
    private static let overlap: CGFloat = -20

    let children: [Child]

    var body: some View {
        HStack(spacing: Self.overlap) {
            ForEach(children.prefix(Self.limit)) { child in
                ChildAvatar(
                    name: child.name,
                    imageName: child.avatarName,
                    size: ChildAvatar.portraitSize,
                    isOnCategoryFill: false
                )
                // Opaque, so the overlap shows the front portrait only, not two tints stacked.
                .background(Color.lumeBackground, in: .circle)
                .overlay { Circle().strokeBorder(Color.lumeBackground, lineWidth: Spacing.xxs) }
            }
        }
        .frame(maxWidth: .infinity)
        .accessibilityHidden(true)
    }
}

#if DEBUG
    #Preview {
        let children = (try? PreviewData.container.mainContext.fetch(FetchDescriptor<Child>())) ?? []
        FamilyPortraits(children: children)
            .padding()
            .background(Color.lumeBackground)
    }
#endif
