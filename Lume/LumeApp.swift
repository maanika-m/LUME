import SwiftData
import SwiftUI

@main
struct LumeApp: App {
    private let container: ModelContainer
    @AppStorage("appearance") private var appearance = AppearanceChoice.system

    init() {
        #if DEBUG
            // `-sampleData` runs the app on the in-memory sample family, for simulator review.
            if ProcessInfo.processInfo.arguments.contains("-sampleData") {
                container = PreviewData.container
                // Registered, not saved: it lasts for this launch only, so real runs keep their own name.
                UserDefaults.standard.register(defaults: ["parentName": PreviewData.parentName])
                return
            }
        #endif
        do {
            container = try ModelContainer(for: Schema(LumeSchema.models))
            try Category.seedDefaults(in: container.mainContext)
        } catch {
            fatalError("Could not open the Lume store: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .preferredColorScheme(appearance.colorScheme)
        }
        .modelContainer(container)
    }
}
