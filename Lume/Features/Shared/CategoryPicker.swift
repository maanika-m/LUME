import SwiftData
import SwiftUI

/// Form row for choosing one of the parent's categories, in their order.
struct CategoryPicker: View {
    @Query(sort: \Category.sortOrder) private var categories: [Category]
    @Binding var selection: Category?

    var body: some View {
        Picker("Category", selection: $selection) {
            Text("Choose").tag(Category?.none)
            ForEach(categories) { category in
                Label(category.name, systemImage: category.symbolName).tag(Category?.some(category))
            }
        }
    }
}

#if DEBUG
    #Preview {
        @Previewable @State var selection: Category?
        Form { CategoryPicker(selection: $selection) }
            .modelContainer(PreviewData.container)
    }
#endif
