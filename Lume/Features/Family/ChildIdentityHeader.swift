import SwiftData
import SwiftUI

/// Figma "Family / Child identity": the avatar, the full name, and "Class 7-B · Blue House" when known.
struct ChildIdentityHeader: View {
    let child: Child

    var body: some View {
        VStack(spacing: Spacing.sm) {
            ChildAvatar(
                name: child.name,
                imageName: child.avatarName,
                size: ChildAvatar.identitySize,
                isOnCategoryFill: false
            )
            .accessibilityHidden(true)
            Text(child.displayFullName)
                .font(.lumeIdentityName)
                .foregroundStyle(Color.lumeTextPrimary)
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)
            if let classAndHouse = child.classAndHouse {
                Text(classAndHouse)
                    .font(.lumeBody)
                    .foregroundStyle(Color.lumeTextSecondary)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, Spacing.gap)
    }
}

#if DEBUG
    #Preview("Light") {
        let children = (try? PreviewData.container.mainContext.fetch(FetchDescriptor<Child>())) ?? []
        VStack {
            ForEach(children) { ChildIdentityHeader(child: $0) }
        }
        .padding()
        .background(Color.lumeBackground)
    }

    #Preview("Dark, large text") {
        let children = (try? PreviewData.container.mainContext.fetch(FetchDescriptor<Child>())) ?? []
        if let child = children.first {
            ChildIdentityHeader(child: child)
                .padding()
                .background(Color.lumeBackground)
                .preferredColorScheme(.dark)
                .dynamicTypeSize(.accessibility2)
        }
    }
#endif
