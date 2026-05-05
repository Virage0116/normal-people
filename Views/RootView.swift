import SwiftUI
import SwiftData

struct RootView: View {
    @Environment(\.modelContext) private var context
    @Query private var subjects: [Subject]
    @State private var didSeedPrompts = false

    var body: some View {
        Group {
            if subjects.isEmpty {
                OnboardingView()
            } else {
                MainTabView()
            }
        }
        .task {
            if !didSeedPrompts {
                PromptSeeder.seedIfNeeded(context: context)
                didSeedPrompts = true
            }
        }
    }
}

#Preview {
    RootView()
        .modelContainer(for: [
            Subject.self, Session.self, Response.self, Media.self,
            Tag.self, PromptTemplate.self, EngineState.self
        ], inMemory: true)
}
