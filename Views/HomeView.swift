import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(\.modelContext) private var context
    @Query private var subjects: [Subject]

    @State private var statusMessage: String = "Loading..."

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Text("Normal People")
                    .font(.largeTitle).bold()

                Text(statusMessage)
                    .font(.callout)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal)

                if let subject = subjects.first {
                    VStack(spacing: 4) {
                        Text(subject.displayName).font(.title2)
                        Text("subject id: \(subject.id.uuidString.prefix(8))...")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                    }
                }

                Spacer()
            }
            .padding(.top, 60)
        }
        .onAppear { runSmokeTest() }
    }

    private func runSmokeTest() {
        if subjects.isEmpty {
            let s = Subject(
                displayName: "Mom",
                relation: .mother,
                primaryLanguage: "zh",
                culturalContext: .asianChinese
            )
            context.insert(s)
            do {
                try context.save()
                statusMessage = "Created sample Subject. Persisted OK."
            } catch {
                statusMessage = "Save failed: \(error.localizedDescription)"
            }
        } else {
            statusMessage = "Loaded \(subjects.count) Subject row(s) from store."
        }
    }
}

#Preview {
    HomeView()
        .modelContainer(for: [
            Subject.self, Session.self, Response.self, Media.self,
            Tag.self, PromptTemplate.self, EngineState.self
        ], inMemory: true)
}
