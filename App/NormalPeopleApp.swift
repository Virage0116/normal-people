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
        guard url.scheme == "normalpeople" else { return }
        let path = url.host ?? "" + url.path
        if url.host == "capture" {
            let action = url.pathComponents.dropFirst().first ?? ""
            switch action {
            case "audio": router.requestAudioCapture()
            case "text":  router.requestTextCapture()
            default:      router.requestAudioCapture()
            }
        } else {
            // tolerate normalpeople://capture-audio style
            if path.contains("audio") { router.requestAudioCapture() }
            else if path.contains("text") { router.requestTextCapture() }
        }
    }
}
