import SwiftData
import SwiftUI

/// Figma "Family / Child row": a child's avatar, name and school, inside a navigation link.
struct ChildRow: View {
    let child: Child

    var body: some View {
        HStack(spacing: Spacing.gap) {
            ChildAvatar(
                name: child.name,
                imageName: child.avatarName,
                size: ChildAvatar.rowSize,
                isOnCategoryFill: false
            )
            .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Spacing.tight) {
                Text(child.name)
                    .font(.lumeTask)
                    .foregroundStyle(Color.lumeTextPrimary)
                if let school = child.school {
                    Text(school.name)
                        .font(.lumeDetail)
                        .foregroundStyle(Color.lumeTextSecondary)
                }
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            Image(systemName: "chevron.forward")
                .font(.lumeDetail)
                .foregroundStyle(Color.lumeTextSecondary)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, Spacing.rowInset)
        .padding(.vertical, Spacing.gap)
        .frame(minHeight: Spacing.familyRowHeight)
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }
}

#if DEBUG
    #Preview("Light and dark") {
        let children = (try? PreviewData.container.mainContext.fetch(FetchDescriptor<Child>())) ?? []
        VStack {
            InsetGroup {
                ForEach(children) { ChildRow(child: $0) }
            }
            InsetGroup {
                ForEach(children) { ChildRow(child: $0) }
            }
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility2)
        }
        .padding()
        .background(Color.lumeBackground)
    }
#endif
