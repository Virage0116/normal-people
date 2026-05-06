import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(\.modelContext) private var context
    @EnvironmentObject private var router: CaptureRouter

    @Query private var subjects: [Subject]
    @Query(sort: \Response.createdAt, order: .reverse) private var responses: [Response]
    @Query(
        sort: [SortDescriptor(\Tag.activeFrom, order: .reverse), SortDescriptor(\Tag.createdAt, order: .reverse)]
    ) private var allTags: [Tag]

    @State private var composerText: String = ""
    @State private var showAudioCapture = false
    @State private var showTextCapture = false
    @State private var showPhotoCapture = false
    @State private var showScanCapture = false
    @State private var showVideoCapture = false
    @State private var showModalityWheel = false
    @State private var showNewThemeSheet = false
    @State private var newThemeInitialName: String = ""
    @State private var detailTag: Tag? = nil
    @State private var pendingPromptText: String? = nil
    @State private var detailResponse: Response? = nil

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                header
                Divider()
                ScrollView {
                    VStack(spacing: 24) {
                        themesStrip
                        captureNowButton
                        composer
                        if responses.isEmpty {
                            emptyState
                        } else {
                            recentStrip
                        }
                    }
                    .padding(.top, 16)
                    .padding(.horizontal)
                    .padding(.bottom, 32)
                }
            }
        }
        .sheet(isPresented: $showAudioCapture, onDismiss: {
            pendingPromptText = nil
        }) {
            if let subject = subjects.first {
                NavigationStack {
                    AudioCaptureView(
                        subject: subject,
                        promptText: pendingPromptText,
                        customPromptText: pendingPromptText
                    )
                }
            }
        }
        .sheet(isPresented: $showTextCapture, onDismiss: {
            pendingPromptText = nil
        }) {
            if let subject = subjects.first {
                NavigationStack {
                    TextCaptureView(
                        subject: subject,
                        promptText: pendingPromptText,
                        customPromptText: pendingPromptText
                    )
                }
            }
        }
        .sheet(isPresented: $showPhotoCapture, onDismiss: {
            pendingPromptText = nil
        }) {
            if let subject = subjects.first {
                PhotoCaptureView(
                    subject: subject,
                    promptText: pendingPromptText,
                    customPromptText: pendingPromptText
                )
            }
        }
        .sheet(isPresented: $showScanCapture, onDismiss: {
            pendingPromptText = nil
        }) {
            if let subject = subjects.first {
                ScanCaptureView(
                    subject: subject,
                    promptText: pendingPromptText,
                    customPromptText: pendingPromptText
                )
            }
        }
        .sheet(isPresented: $showVideoCapture, onDismiss: {
            pendingPromptText = nil
        }) {
            if let subject = subjects.first {
                VideoCaptureView(
                    subject: subject,
                    promptText: pendingPromptText,
                    customPromptText: pendingPromptText
                )
            }
        }
        .sheet(isPresented: $showNewThemeSheet) {
            NewThemeSheet(initialName: newThemeInitialName) { _ in
                newThemeInitialName = ""
            }
        }
        .sheet(item: $detailTag) { tag in
            NavigationStack {
                ThemeDetailView(tag: tag)
            }
        }
        .confirmationDialog("Capture", isPresented: $showModalityWheel, titleVisibility: .visible) {
            Button("Audio") { showAudioCapture = true }
            Button("Text") { showTextCapture = true }
            Button("Photo") { showPhotoCapture = true }
            Button("Scan a document") { showScanCapture = true }
            Button("Video") { showVideoCapture = true }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Pick a modality. Tap CAPTURE NOW for audio.")
        }
        .sheet(item: $detailResponse) { r in
            NavigationStack {
                ResponseDetailView(response: r)
            }
        }
        .onChange(of: router.pending) { _, action in
            handleRouter(action)
        }
        .onAppear {
            handleRouter(router.pending)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(subjects.first?.displayName ?? "Normal People")
                .font(.title2).bold()
            Text(lastCapturedString)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal)
        .padding(.vertical, 12)
    }

    private var activeCustomThemes: [Tag] {
        let now = Date()
        return allTags.filter { tag in
            guard tag.kind == .custom else { return false }
            if let from = tag.activeFrom, from > now { return false }
            if let until = tag.activeUntil, until < now { return false }
            return true
        }
    }

    private var themesStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(activeCustomThemes) { tag in
                    Button {
                        detailTag = tag
                    } label: {
                        Text(tag.label)
                            .font(.callout).bold()
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(
                                Capsule().fill(Color.accentColor.opacity(0.15))
                            )
                            .overlay(
                                Capsule().stroke(Color.accentColor.opacity(0.4), lineWidth: 1)
                            )
                            .foregroundStyle(Color.primary)
                    }
                    .buttonStyle(.plain)
                }
                Button {
                    newThemeInitialName = ""
                    showNewThemeSheet = true
                } label: {
                    Label("New theme", systemImage: "plus")
                        .font(.callout)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(
                            Capsule().stroke(Color.secondary.opacity(0.4), lineWidth: 1)
                        )
                        .foregroundStyle(Color.primary)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var captureNowButton: some View {
        Button {
            pendingPromptText = nil
            showAudioCapture = true
        } label: {
            VStack(spacing: 6) {
                Circle()
                    .fill(Color.red)
                    .frame(width: 140, height: 140)
                    .overlay(
                        VStack(spacing: 4) {
                            Image(systemName: "mic.fill")
                                .font(.system(size: 36))
                                .foregroundStyle(.white)
                            Text("CAPTURE NOW")
                                .font(.caption).bold()
                                .foregroundStyle(.white)
                        }
                    )
                Text("Tap for audio. Long press for more.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Capture now, audio")
        .accessibilityHint("Long press to choose photo, scan, or text.")
        .simultaneousGesture(
            LongPressGesture(minimumDuration: 0.4).onEnded { _ in
                pendingPromptText = nil
                showModalityWheel = true
            }
        )
    }

    private var composer: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("What's happening, or what do you want to ask?")
                .font(.callout)
                .foregroundStyle(.secondary)
            HStack(alignment: .top, spacing: 8) {
                TextField(
                    "e.g. ask Mom about Paris",
                    text: $composerText,
                    axis: .vertical
                )
                .lineLimit(1...3)
                .padding(.vertical, 10)
                .padding(.horizontal, 12)
                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 10))

                Button {
                    askNow()
                } label: {
                    Image(systemName: "mic.circle.fill")
                        .font(.system(size: 36))
                        .foregroundStyle(composerText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? Color.secondary : Color.red)
                }
                .disabled(composerText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .accessibilityLabel("Ask now, audio")
            }

            HStack(spacing: 12) {
                Button("Save as text") { saveAsText() }
                    .disabled(composerText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                Spacer()
            }
            .font(.callout)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Text("No captures yet.")
                .font(.headline)
            Text("Hit the red button above to record. Or type a question and tap the mic to ask now.")
                .font(.callout)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding(.top, 12)
    }

    private var recentStrip: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Recent")
                .font(.headline)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(responses.prefix(5)) { r in
                        Button {
                            detailResponse = r
                        } label: {
                            VStack(spacing: 6) {
                                Image(systemName: icon(for: r.modality))
                                    .font(.title2)
                                Text(shortCaption(r))
                                    .font(.caption2)
                                    .lineLimit(2)
                                    .multilineTextAlignment(.center)
                            }
                            .frame(width: 92, height: 92)
                            .padding(8)
                            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private var lastCapturedString: String {
        if let latest = responses.first {
            let formatter = RelativeDateTimeFormatter()
            formatter.unitsStyle = .full
            return "last captured \(formatter.localizedString(for: latest.createdAt, relativeTo: Date()))"
        }
        return "no captures yet"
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

    private func shortCaption(_ r: Response) -> String {
        if let custom = r.customPromptText, !custom.isEmpty { return custom }
        if let text = r.textContent, !text.isEmpty { return text }
        return r.modality.rawValue.capitalized
    }

    private func askNow() {
        let text = composerText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        pendingPromptText = text
        composerText = ""
        showAudioCapture = true
    }

    private func saveAsText() {
        let text = composerText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        pendingPromptText = nil
        // For "save as text" we treat the composer text as the answer itself.
        // (Use case: capturer is logging her own observation as a quick note.)
        guard let subject = subjects.first else { return }
        do {
            _ = try CaptureService.saveText(
                subject: subject,
                text: text,
                customPromptText: nil,
                context: context
            )
            composerText = ""
        } catch {
            // Surface errors via the detail flow. Keeping HomeView quiet for now.
            print("saveAsText failed: \(error)")
        }
    }

    private func handleRouter(_ action: CaptureRouter.PendingAction?) {
        guard let action else { return }
        switch action {
        case .openAudioCapture:
            pendingPromptText = nil
            showAudioCapture = true
        case .openTextCapture:
            pendingPromptText = nil
            showTextCapture = true
        case .openPhotoCapture:
            pendingPromptText = nil
            showPhotoCapture = true
        case .openScanCapture:
            pendingPromptText = nil
            showScanCapture = true
        case .openVideoCapture:
            pendingPromptText = nil
            showVideoCapture = true
        }
        router.clear()
    }
}
