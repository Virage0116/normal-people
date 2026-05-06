import SwiftUI
import SwiftData

@main
struct NormalPeopleApp: App {
    let container: ModelContainer
    @StateObject private var router = CaptureRouter.shared

    init() {
        self.container = AppModelContainer.make()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(router)
                .onOpenURL(perform: handleURL)
        }
        .modelContainer(container)
    }

    private func handleURL(_ url: URL) {
        // normalpeople://capture/audio
        // normalpeople://capture/text
        // normalpeople://capture/photo
        // normalpeople://capture/scan
        // normalpeople://capture/video
        guard url.scheme == "normalpeople" else { return }
        if url.host == "capture" {
            let action = url.pathComponents.dropFirst().first ?? ""
            switch action {
            case "audio": router.requestAudioCapture()
            case "text":  router.requestTextCapture()
            case "photo": router.requestPhotoCapture()
            case "scan":  router.requestScanCapture()
            case "video": router.requestVideoCapture()
            default:      router.requestAudioCapture()
            }
        } else {
            // tolerate normalpeople://capture-audio style
            let combined = (url.host ?? "") + url.path
            if combined.contains("audio") { router.requestAudioCapture() }
            else if combined.contains("text") { router.requestTextCapture() }
            else if combined.contains("photo") { router.requestPhotoCapture() }
            else if combined.contains("scan") { router.requestScanCapture() }
            else if combined.contains("video") { router.requestVideoCapture() }
        }
    }
}
