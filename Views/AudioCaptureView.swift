import SwiftUI
import SwiftData

struct AudioCaptureView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    let subject: Subject
    let promptText: String?
    let prompt: PromptTemplate?
    let customPromptText: String?

    @StateObject private var recorder = AudioRecorder()

    @State private var pendingResponse: Response?
    @State private var permissionDenied = false
    @State private var startError: String?
    @State private var didAutoStart = false
    @State private var savedResponse: Response?
    @State private var showPostCapture = false

    init(
        subject: Subject,
        promptText: String? = nil,
        prompt: PromptTemplate? = nil,
        customPromptText: String? = nil
    ) {
        self.subject = subject
        self.promptText = promptText
        self.prompt = prompt
        self.customPromptText = customPromptText
    }

    var body: some View {
        VStack(spacing: 24) {
            if let promptText, !promptText.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Prompt")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(promptText)
                        .font(.title3)
                        .multilineTextAlignment(.leading)
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12))
                .padding(.horizontal)
            }

            Spacer(minLength: 0)

            timer
            waveform
            recordButton

            Spacer(minLength: 0)

            if let startError {
                Text(startError).foregroundStyle(.red).font(.callout)
            }
        }
        .padding(.vertical)
        .interactiveDismissDisabled(recorder.isRecording)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button(role: .cancel) {
                    if recorder.isRecording {
                        recorder.cancel()
                        if let r = pendingResponse {
                            try? CaptureService.delete(response: r, context: context)
                        }
                    }
                    dismiss()
                } label: {
                    Text("Cancel")
                }
            }
        }
        .navigationTitle(recorder.isRecording ? "Recording" : "Ready")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            guard !didAutoStart else { return }
            didAutoStart = true
            await tryAutoStart()
        }
        .alert("Microphone access needed", isPresented: $permissionDenied) {
            Button("OK", role: .cancel) { dismiss() }
        } message: {
            Text("Enable microphone access for Normal People in Settings → Privacy → Microphone.")
        }
        .sheet(isPresented: $showPostCapture, onDismiss: { dismiss() }) {
            if let r = savedResponse {
                NavigationStack {
                    PostCaptureView(response: r)
                }
            }
        }
    }

    private var timer: some View {
        Text(formattedTime(recorder.elapsed))
            .font(.system(size: 56, weight: .light, design: .monospaced))
            .foregroundStyle(recorder.isRecording ? .primary : .secondary)
    }

    private var waveform: some View {
        WaveformBars(level: recorder.peakLevel, isActive: recorder.isRecording)
            .frame(height: 60)
            .padding(.horizontal, 32)
    }

    private var recordButton: some View {
        Button {
            Task { await onMainButton() }
        } label: {
            ZStack {
                Circle()
                    .fill(recorder.isRecording ? Color.red.opacity(0.85) : Color.red)
                    .frame(width: 140, height: 140)
                if recorder.isRecording {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(.white)
                        .frame(width: 36, height: 36)
                } else {
                    Image(systemName: "mic.fill")
                        .font(.system(size: 44))
                        .foregroundStyle(.white)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(recorder.isRecording ? "Stop recording" : "Start recording")
    }

    private func tryAutoStart() async {
        let granted = await recorder.requestPermission()
        guard granted else {
            permissionDenied = true
            return
        }
        startRecording()
    }

    private func startRecording() {
        let prepared = CaptureService.prepareAudioCapture(
            subject: subject,
            prompt: prompt,
            customPromptText: customPromptText,
            context: context
        )
        pendingResponse = prepared.response
        do {
            try recorder.start(at: prepared.audioURL)
        } catch {
            startError = error.localizedDescription
            try? CaptureService.delete(response: prepared.response, context: context)
            pendingResponse = nil
        }
    }

    private func onMainButton() async {
        if recorder.isRecording {
            await stopAndFinalize()
        } else {
            startRecording()
        }
    }

    private func stopAndFinalize() async {
        guard let url = recorder.stop(), let r = pendingResponse else {
            dismiss()
            return
        }
        do {
            try await CaptureService.finalizeAudio(response: r, fileURL: url, context: context)
            savedResponse = r
            showPostCapture = true
        } catch {
            startError = "Save failed: \(error.localizedDescription)"
        }
    }

    private func formattedTime(_ t: TimeInterval) -> String {
        let total = Int(t)
        let m = total / 60
        let s = total % 60
        return String(format: "%02d:%02d", m, s)
    }
}

private struct WaveformBars: View {
    let level: Float
    let isActive: Bool

    @State private var seed: Int = 0
    private let barCount: Int = 32

    var body: some View {
        TimelineView(.animation(minimumInterval: 0.05, paused: !isActive)) { timeline in
            HStack(spacing: 3) {
                ForEach(0..<barCount, id: \.self) { i in
                    Capsule()
                        .fill(isActive ? Color.red : Color.secondary.opacity(0.4))
                        .frame(width: 4, height: barHeight(for: i, time: timeline.date))
                }
            }
            .frame(maxWidth: .infinity)
        }
    }

    private func barHeight(for index: Int, time: Date) -> CGFloat {
        let t = time.timeIntervalSinceReferenceDate
        let phase = sin(t * 6 + Double(index) * 0.6)
        let amplitude = CGFloat(level) * (0.6 + 0.4 * CGFloat(phase))
        let scaled = max(0.05, amplitude)
        return 8 + scaled * 50
    }
}
