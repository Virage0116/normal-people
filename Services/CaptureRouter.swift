import Foundation
import Combine

// Lightweight in-memory router so external entry points (App Intents,
// URL scheme deep links, Lock Screen widget) can open the audio capture
// sheet from anywhere. HomeView observes this and presents the sheet.
@MainActor
final class CaptureRouter: ObservableObject {
    static let shared = CaptureRouter()

    enum PendingAction: Equatable {
        case openAudioCapture
        case openTextCapture
        case openPhotoCapture
        case openScanCapture
        case openVideoCapture
    }

    @Published var pending: PendingAction?

    func requestAudioCapture() {
        pending = .openAudioCapture
    }

    func requestTextCapture() {
        pending = .openTextCapture
    }

    func requestPhotoCapture() {
        pending = .openPhotoCapture
    }

    func requestScanCapture() {
        pending = .openScanCapture
    }

    func requestVideoCapture() {
        pending = .openVideoCapture
    }

    func clear() {
        pending = nil
    }
}
