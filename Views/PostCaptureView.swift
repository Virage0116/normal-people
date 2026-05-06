import SwiftUI
import SwiftData

struct PostCaptureView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    let response: Response

    @State private var note: String = ""
    @State private var selectedThemes: Set<Theme> = []
    @State private var selectedCustomTagIds: Set<UUID> = []
    @State private var customTags: [Tag] = []
    @State private var saveError: String?

    private let themeOptions: [Theme] = Theme.allCases

    var body: some View {
        Form {
            Section {
                if response.modality == .audio {
                    Label("Audio captured", systemImage: "waveform")
                } else if response.modality == .text {
                    Label("Text captured", systemImage: "text.alignleft")
                } else {
                    Label(response.modality.rawValue.capitalized, systemImage: "checkmark.circle")
                }
                if let prompt = response.customPromptText, !prompt.isEmpty {
                    Text("Q: \(prompt)").font(.callout).foregroundStyle(.secondary)
                }
            }

            Section("One line note (optional)") {
                TextField("e.g. kitchen, after lunch, she was tired", text: $note, axis: .vertical)
                    .lineLimit(1...3)
            }

            if !customTags.isEmpty {
                Section("Custom themes") {
                    ForEach(customTags) { tag in
                        Toggle(tag.label, isOn: Binding(
                            get: { selectedCustomTagIds.contains(tag.id) },
                            set: { isOn in
                                if isOn { selectedCustomTagIds.insert(tag.id) }
                                else { selectedCustomTagIds.remove(tag.id) }
                            }
                        ))
                    }
                }
            }

            Section("Theme") {
                ForEach(themeOptions, id: \.self) { theme in
                    Toggle(themeLabel(theme), isOn: Binding(
                        get: { selectedThemes.contains(theme) },
                        set: { isOn in
                            if isOn { selectedThemes.insert(theme) }
                            else { selectedThemes.remove(theme) }
                        }
                    ))
                }
            }

            Section("People") {
                Text("Manual face/people tagging lands in M5.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            if let saveError {
                Section { Text(saveError).foregroundStyle(.red) }
            }
        }
        .navigationTitle("Saved")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button("Skip") { dismiss() }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button("Save") {
                    persist()
                }
            }
        }
        .onAppear {
            note = response.sentimentNote ?? ""
            selectedThemes = Set(response.themes)

            customTags = ThemeService.activeCustomThemes(context: context)
            let alreadyAttached = Set(response.tags.filter { $0.kind == .custom }.map(\.id))
            if !alreadyAttached.isEmpty {
                selectedCustomTagIds = alreadyAttached
            } else if let mostRecent = customTags.first {
                // Per build_plan: "Post capture theme tag defaults to most
                // recently active custom theme."
                selectedCustomTagIds = [mostRecent.id]
            }
        }
    }

    private func themeLabel(_ t: Theme) -> String {
        t.rawValue.replacingOccurrences(of: "_", with: " ").capitalized
    }

    private func persist() {
        do {
            let chosenCustom = customTags.filter { selectedCustomTagIds.contains($0.id) }
            try CaptureService.updateNoteAndThemes(
                response: response,
                note: note.trimmingCharacters(in: .whitespacesAndNewlines),
                themes: Array(selectedThemes),
                customThemeTags: chosenCustom,
                context: context
            )
            dismiss()
        } catch {
            saveError = "Save failed: \(error.localizedDescription)"
        }
    }
}
