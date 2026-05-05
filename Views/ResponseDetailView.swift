import SwiftUI
import SwiftData

struct ResponseDetailView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @Bindable var response: Response

    @StateObject private var player = AudioPlayer()
    @State private var loadError: String?
    @State private var noteDraft: String = ""
    @State private var showDeleteConfirm = false
    @State private var selectedThemes: Set<Theme> = []

    var body: some View {
        Form {
            Section {
                metadataHeader
            }

            if let prompt = response.customPromptText, !prompt.isEmpty {
                Section("Prompt") {
                    Text(prompt)
                }
            }

            if response.modality == .audio {
                Section("Audio") {
                    audioPlayer
                }
            }

            if response.modality == .text || (response.textContent ?? "").isEmpty == false {
                Section("Content") {
                    Text(response.textContent ?? "")
                }
            }

            if let transcript = response.autoTranscript, !transcript.isEmpty {
                Section("Transcript") {
                    Text(transcript)
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }
            } else if response.modality == .audio {
                Section("Transcript") {
                    Text("Transcription wires in M5.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Section("Note") {
                TextField("Add a one line note", text: $noteDraft, axis: .vertical)
                    .lineLimit(1...4)
            }

            Section("Themes") {
                ForEach(Theme.allCases, id: \.self) { theme in
                    Toggle(themeLabel(theme), isOn: Binding(
                        get: { selectedThemes.contains(theme) },
                        set: { isOn in
                            if isOn { selectedThemes.insert(theme) } else { selectedThemes.remove(theme) }
                        }
                    ))
                }
            }

            Section {
                Button(role: .destructive) {
                    showDeleteConfirm = true
                } label: {
                    Label("Delete this capture", systemImage: "trash")
                }
            }

            if let loadError {
                Section { Text(loadError).foregroundStyle(.red) }
            }
        }
        .navigationTitle(captureTitle)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Save") { save() }
            }
        }
        .onAppear {
            noteDraft = response.sentimentNote ?? ""
            selectedThemes = Set(response.themes)
            loadAudioIfPresent()
        }
        .onDisappear {
            player.stop()
        }
        .confirmationDialog("Delete this capture?", isPresented: $showDeleteConfirm) {
            Button("Delete", role: .destructive) { delete() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Removes the file and metadata. Cannot be undone in this build.")
        }
    }

    private var metadataHeader: some View {
        VStack(alignment: .leading, spacing: 4) {
            Label(response.modality.rawValue.capitalized, systemImage: icon(for: response.modality))
                .font(.headline)
            Text(response.createdAt.formatted(date: .abbreviated, time: .shortened))
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private var audioPlayer: some View {
        VStack(spacing: 8) {
            HStack {
                Text(formatTime(player.currentTime)).font(.caption.monospacedDigit())
                Spacer()
                Text(formatTime(player.duration)).font(.caption.monospacedDigit())
            }
            Slider(
                value: Binding(
                    get: { player.currentTime },
                    set: { player.seek(to: $0) }
                ),
                in: 0...max(player.duration, 0.01)
            )
            HStack {
                Spacer()
                Button {
                    if player.isPlaying { player.pause() } else { player.play() }
                } label: {
                    Image(systemName: player.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                        .font(.system(size: 50))
                }
                .buttonStyle(.plain)
                Spacer()
            }
        }
    }

    private var captureTitle: String {
        switch response.modality {
        case .audio: return "Audio"
        case .text: return "Text"
        case .photo: return "Photo"
        case .scan: return "Scan"
        case .video: return "Video"
        case .thumbnail: return "Capture"
        }
    }

    private func loadAudioIfPresent() {
        guard response.modality == .audio,
              let media = response.media.first(where: { $0.kind == .audio })
        else { return }
        let url = MediaStore.absoluteURL(forRelative: media.localPath)
        do {
            try player.load(url: url)
        } catch {
            loadError = "Could not load audio: \(error.localizedDescription)"
        }
    }

    private func save() {
        do {
            try CaptureService.updateNoteAndThemes(
                response: response,
                note: noteDraft.trimmingCharacters(in: .whitespacesAndNewlines),
                themes: Array(selectedThemes),
                context: context
            )
            dismiss()
        } catch {
            loadError = "Save failed: \(error.localizedDescription)"
        }
    }

    private func delete() {
        do {
            try CaptureService.delete(response: response, context: context)
            dismiss()
        } catch {
            loadError = "Delete failed: \(error.localizedDescription)"
        }
    }

    private func icon(for modality: Modality) -> String {
        switch modality {
        case .text: return "text.alignleft"
        case .audio: return "waveform"
        case .photo: return "photo"
        case .scan: return "doc.viewfinder"
        case .video: return "video"
        case .thumbnail: return "photo"
        }
    }

    private func themeLabel(_ t: Theme) -> String {
        t.rawValue.replacingOccurrences(of: "_", with: " ").capitalized
    }

    private func formatTime(_ t: TimeInterval) -> String {
        guard t.isFinite else { return "00:00" }
        let total = Int(t)
        let m = total / 60
        let s = total % 60
        return String(format: "%02d:%02d", m, s)
    }
}
