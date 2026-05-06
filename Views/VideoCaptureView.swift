import SwiftUI
import SwiftData
import UIKit
import UniformTypeIdentifiers

struct VideoCaptureView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    let subject: Subject
    let promptText: String?
    let prompt: PromptTemplate?
    let customPromptText: String?

    @State private var savedResponse: Response?
    @State private var showPostCapture = false
    @State private var saveError: String?

    // Per build_plan.md: 30 minute single clip cap; auto chunk after.
    // The auto chunk piece needs an AVCaptureSession (UIImagePickerController
    // cannot resume on its own); v1 ships with the cap and a TODO.
    private let maxClipSeconds: TimeInterval = 30 * 60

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
        ZStack {
            Color.black.ignoresSafeArea()
            VideoPicker(sourceType: preferredSource, maxDuration: maxClipSeconds) { result in
                switch result {
                case .video(let url):
                    Task { await handleVideo(url) }
                case .cancelled:
                    dismiss()
                }
            }
            .ignoresSafeArea()

            if let saveError {
                VStack {
                    Spacer()
                    Text(saveError)
                        .foregroundStyle(.white)
                        .padding()
                        .background(.black.opacity(0.6), in: RoundedRectangle(cornerRadius: 8))
                        .padding(.bottom, 32)
                }
            }
        }
        .sheet(isPresented: $showPostCapture, onDismiss: { dismiss() }) {
            if let r = savedResponse {
                NavigationStack {
                    PostCaptureView(response: r)
                }
            }
        }
    }

    private var preferredSource: UIImagePickerController.SourceType {
        UIImagePickerController.isSourceTypeAvailable(.camera) ? .camera : .photoLibrary
    }

    private func handleVideo(_ url: URL) async {
        do {
            let r = try await CaptureService.saveVideo(
                subject: subject,
                sourceURL: url,
                prompt: prompt,
                customPromptText: customPromptText,
                context: context
            )
            savedResponse = r
            showPostCapture = true
        } catch {
            saveError = "Save failed: \(error.localizedDescription)"
        }
    }
}

private struct VideoPicker: UIViewControllerRepresentable {
    enum Result {
        case video(URL)
        case cancelled
    }

    let sourceType: UIImagePickerController.SourceType
    let maxDuration: TimeInterval
    let onResult: (Result) -> Void

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = sourceType
        picker.mediaTypes = [UTType.movie.identifier]
        picker.videoQuality = .typeHigh
        picker.videoMaximumDuration = maxDuration
        if sourceType == .camera {
            picker.cameraCaptureMode = .video
        }
        picker.allowsEditing = false
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(onResult: onResult) }

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let onResult: (Result) -> Void
        init(onResult: @escaping (Result) -> Void) { self.onResult = onResult }

        func imagePickerController(
            _ picker: UIImagePickerController,
            didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]
        ) {
            if let url = info[.mediaURL] as? URL {
                onResult(.video(url))
            } else {
                onResult(.cancelled)
            }
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            onResult(.cancelled)
        }
    }
}
