import SwiftUI
import SwiftData

struct ThemeDetailView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    let tag: Tag

    @State private var prompts: [PromptTemplate] = []
    @State private var responses: [Response] = []
    @State private var newPromptText: String = ""
    @State private var showArchiveConfirm = false
    @State private var detailResponse: Response?

    var body: some View {
        Form {
            Section("Theme") {
                LabeledContent("Name", value: tag.label)
                if let from = tag.activeFrom {
                    LabeledContent("Starts", value: dateString(from))
                }
                if let until = tag.activeUntil {
                    LabeledContent("Ends", value: dateString(until))
                }
                if isActive {
                    Label("Active", systemImage: "circle.fill")
                        .foregroundStyle(.green)
                        .font(.callout)
                } else {
                    Label("Archived", systemImage: "archivebox")
                        .foregroundStyle(.secondary)
                        .font(.callout)
                }
            }

            Section("Capturer prompts") {
                if prompts.isEmpty {
                    Text("No prompts yet. Add one below.")
                        .foregroundStyle(.secondary)
                        .font(.callout)
                } else {
                    ForEach(prompts) { p in
                        Text(p.text)
                    }
                }
                HStack {
                    TextField("e.g. Ask Mom about the bridge by the hotel", text: $newPromptText, axis: .vertical)
                        .lineLimit(1...3)
                    Button {
                        addPrompt()
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                    }
                    .disabled(newPromptText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }

            Section("Captures") {
                if responses.isEmpty {
                    Text("No captures under this theme yet.")
                        .foregroundStyle(.secondary)
                        .font(.callout)
                } else {
                    ForEach(responses) { r in
                        Button {
                            detailResponse = r
                        } label: {
                            HStack {
                                Image(systemName: icon(for: r.modality))
                                    .foregroundStyle(.secondary)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(caption(for: r))
                                        .lineLimit(2)
                                        .foregroundStyle(.primary)
                                    Text(r.createdAt, style: .date)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            if isActive {
                Section {
                    Button("Archive theme", role: .destructive) {
                        showArchiveConfirm = true
                    }
                }
            }
        }
        .navigationTitle(tag.label)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $detailResponse) { r in
            NavigationStack {
                ResponseDetailView(response: r)
            }
        }
        .confirmationDialog(
            "Archive this theme?",
            isPresented: $showArchiveConfirm,
            titleVisibility: .visible
        ) {
            Button("Archive", role: .destructive) { archive() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Captures stay attached. The theme just stops showing as a chip.")
        }
        .onAppear { reload() }
    }

    private var isActive: Bool {
        if let until = tag.activeUntil, until < Date() { return false }
        if let from = tag.activeFrom, from > Date() { return false }
        return true
    }

    private func reload() {
        prompts = ThemeService.userPrompts(for: tag, context: context)
        responses = ThemeService.responses(under: tag, context: context)
    }

    private func addPrompt() {
        let text = newPromptText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        do {
            _ = try ThemeService.addUserPrompt(text: text, to: tag, context: context)
            newPromptText = ""
            reload()
        } catch {
            // Silent fail for now; the form is forgiving and the user can retry.
        }
    }

    private func archive() {
        try? ThemeService.archive(tag, context: context)
        dismiss()
    }

    private func dateString(_ d: Date) -> String {
        d.formatted(date: .abbreviated, time: .omitted)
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

    private func caption(for r: Response) -> String {
        if let custom = r.customPromptText, !custom.isEmpty { return custom }
        if let text = r.textContent, !text.isEmpty { return text }
        return r.modality.rawValue.capitalized
    }
}
