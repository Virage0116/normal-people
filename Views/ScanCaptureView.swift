import SwiftUI
import SwiftData
import UIKit
import VisionKit

struct ScanCaptureView: View {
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
            DocumentCameraView { result in
                switch result {
                case .pages(let images):
                    handlePages(images)
                case .cancelled:
                    dismiss()
                case .failure(let err):
                    saveError = err.localizedDescription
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

    private func handlePages(_ pages: [UIImage]) {
        guard !pages.isEmpty else { dismiss(); return }
        do {
            let r = try CaptureService.saveScan(
                subject: subject,
                pages: pages,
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

private struct DocumentCameraView: UIViewControllerRepresentable {
    enum Result {
        case pages([UIImage])
        case cancelled
        case failure(Error)
    }

    let onResult: (Result) -> Void

    func makeUIViewController(context: Context) -> VNDocumentCameraViewController {
        let vc = VNDocumentCameraViewController()
        vc.delegate = context.coordinator
        return vc
    }

    func updateUIViewController(_ uiViewController: VNDocumentCameraViewController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(onResult: onResult) }

    final class Coordinator: NSObject, VNDocumentCameraViewControllerDelegate {
        let onResult: (Result) -> Void
        init(onResult: @escaping (Result) -> Void) { self.onResult = onResult }

        func documentCameraViewController(
            _ controller: VNDocumentCameraViewController,
            didFinishWith scan: VNDocumentCameraScan
        ) {
            var images: [UIImage] = []
            images.reserveCapacity(scan.pageCount)
            for i in 0..<scan.pageCount {
                images.append(scan.imageOfPage(at: i))
            }
            onResult(.pages(images))
        }

        func documentCameraViewControllerDidCancel(_ controller: VNDocumentCameraViewController) {
            onResult(.cancelled)
        }

        func documentCameraViewController(
            _ controller: VNDocumentCameraViewController,
            didFailWithError error: Error
        ) {
            onResult(.failure(error))
        }
    }
}
