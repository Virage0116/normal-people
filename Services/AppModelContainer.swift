import Foundation
import SwiftData

enum AppModelContainer {
    static func make() -> ModelContainer {
        let schema = Schema([
            Subject.self,
            Session.self,
            Response.self,
            Media.self,
            Tag.self,
            PromptTemplate.self,
            EngineState.self
        ])

        // CloudKit private database sync.
        // The container identifier must match the entitlements file.
        // Real sync requires a paid Apple Developer account + provisioning.
        let config = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false,
            cloudKitDatabase: .private("iCloud.com.linhangren.NormalPeople")
        )

        do {
            return try ModelContainer(for: schema, configurations: [config])
        } catch {
            // Fallback: local only store, used when CloudKit is unavailable
            // (simulator without iCloud, or unsigned dev build).
            let local = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
            return try! ModelContainer(for: schema, configurations: [local])
        }
    }
}
