import SwiftUI
import SwiftData

@main
struct NormalPeopleApp: App {
    let container: ModelContainer

    init() {
        self.container = AppModelContainer.make()
    }

    var body: some Scene {
        WindowGroup {
            HomeView()
        }
        .modelContainer(container)
    }
}
