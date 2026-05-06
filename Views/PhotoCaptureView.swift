import SwiftUI
import SwiftData
import UIKit

struct PhotoCaptureView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    let subject: Subject
    let promptText: String?
    let prompt: PromptTemplate?
    let customPromptText: String?

    @State private var savedResponse: Response?
    @State private var showPostCapture = false
    @State private var saveError: String?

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
            CameraPicker(sourceType: preferredSource) { result in
                switch result {
                case .image(let img):
                    handleImage(img)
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

    private func handleImage(_ image: UIImage) {
        do {
            let r = try CaptureService.savePhoto(
                subject: subject,
                image: image,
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

private struct CameraPicker: UIViewControllerRepresentable {
    enum Result {
        case image(UIImage)
        case cancelled
    }

    let sourceType: UIImagePickerController.SourceType
    let onResult: (Result) -> Void

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = sourceType
        picker.allowsEditing = false
        if sourceType == .camera {
            picker.cameraCaptureMode = .photo
        }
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
            if let img = info[.originalImage] as? UIImage {
                onResult(.image(img))
            } else {
                onResult(.cancelled)
            }
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            onResult(.cancelled)
        }
    }
}
