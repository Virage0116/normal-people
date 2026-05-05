import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) private var context
    @Query private var subjects: [Subject]

    // Placeholder state. Real handlers land in M6 (sync) and M7 (export).
    @State private var iCloudSyncEnabled: Bool = true
    @State private var faceIDLockEnabled: Bool = false
    @State private var dailyNudgeEnabled: Bool = true

    var body: some View {
        NavigationStack {
            Form {
                if let subject = subjects.first {
                    Section("Subject") {
                        LabeledContent("Name", value: subject.displayName)
                        if let given = subject.givenName, !given.isEmpty {
                            LabeledContent("Real name", value: given)
                        }
                        LabeledContent("Relation", value: subject.relation.rawValue.capitalized)
                        if let year = subject.birthYear {
                            LabeledContent("Birth year", value: String(year))
                        }
                        LabeledContent("Language", value: subject.primaryLanguage)
                        LabeledContent("Cultural context", value: subject.culturalContext.rawValue.replacingOccurrences(of: "_", with: " ").capitalized)
                    }
                }

                Section("iCloud") {
                    Toggle("Sync to iCloud", isOn: $iCloudSyncEnabled)
                        .disabled(true)
                    Text("Wired in M6. Off here is a placeholder.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Section("Privacy") {
                    Toggle("Lock app with Face ID", isOn: $faceIDLockEnabled)
                        .disabled(true)
                    Toggle("One daily nudge", isOn: $dailyNudgeEnabled)
                        .disabled(true)
                    Text("Wired in M6. Defaults shown.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Section("Export") {
                    Button {
                        // M7
                    } label: {
                        Label("Export everything as a bundle", systemImage: "square.and.arrow.up")
                    }
                    .disabled(true)
                    Text("Wired in M7.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Section("Quick capture shortcuts") {
                    VStack(alignment: .leading, spacing: 8) {
                        Label("Lock Screen widget", systemImage: "lock.iphone")
                            .font(.headline)
                        Text("Long press the Lock Screen, tap Customize, add Normal People → Capture now to a slot. Tap from Lock Screen to start audio capture.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        Label("Siri", systemImage: "waveform.circle")
                            .font(.headline)
                        Text("\"Hey Siri, start a Normal People capture.\" Or open the Shortcuts app and add the Start audio capture action.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        Label("Action Button (iPhone 15 Pro or later)", systemImage: "button.programmable")
                            .font(.headline)
                        Text("Settings → Action Button → Shortcut → pick \"Start audio capture.\" One press, recording starts.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                Section("About") {
                    LabeledContent("Version", value: appVersion)
                    LabeledContent("Build", value: appBuild)
                }
            }
            .navigationTitle("Settings")
        }
    }

    private var appVersion: String {
        Foundation.Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "?"
    }

    private var appBuild: String {
        Foundation.Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "?"
    }
}

#Preview {
    SettingsView()
        .modelContainer(for: [
            Subject.self, Session.self, Response.self, Media.self,
            Tag.self, PromptTemplate.self, EngineState.self
        ], inMemory: true)
}
