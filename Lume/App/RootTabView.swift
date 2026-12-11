import SwiftData
import SwiftUI

/// The app's tabs. Figma's Add tab is deliberately left out: Add to Lume opens from a toolbar button.
struct RootTabView: View {
    var body: some View {
        TabView {
            Tab(String(localized: "Home"), systemImage: "house.fill") {
                HomeView()
            }
            Tab(String(localized: "Calendar"), systemImage: "calendar") {
                NavigationStack {
                    CalendarView()
                }
            }
            Tab(String(localized: "Family"), systemImage: "person.2") {
                FamilyView()
            }
        }
    }
}

#if DEBUG
    #Preview("Light") {
        RootTabView()
            .modelContainer(PreviewData.container)
    }

    #Preview("Dark") {
        RootTabView()
            .modelContainer(PreviewData.container)
            .preferredColorScheme(.dark)
    }
#endif
