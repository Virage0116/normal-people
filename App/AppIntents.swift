import AppIntents
import Foundation

// "Hey Siri, start a Normal People capture."
struct StartAudioCaptureIntent: AppIntent {
    static var title: LocalizedStringResource = "Start audio capture"
    static var description: IntentDescription? = IntentDescription("Open Normal People and start recording audio.")
    static var openAppWhenRun: Bool = true

    @MainActor
    func perform() async throws -> some IntentResult {
        CaptureRouter.shared.requestAudioCapture()
        return .result()
    }
}

struct StartTextCaptureIntent: AppIntent {
    static var title: LocalizedStringResource = "Capture a text answer"
    static var description: IntentDescription? = IntentDescription("Open Normal People and start a text capture.")
    static var openAppWhenRun: Bool = true

    @MainActor
    func perform() async throws -> some IntentResult {
        CaptureRouter.shared.requestTextCapture()
        return .result()
    }
}

struct NormalPeopleShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: StartAudioCaptureIntent(),
            phrases: [
                "Start a \(.applicationName) capture",
                "Capture in \(.applicationName)",
                "Record in \(.applicationName)"
            ],
            shortTitle: "Start capture",
            systemImageName: "mic.fill"
        )
        AppShortcut(
            intent: StartTextCaptureIntent(),
            phrases: [
                "Write a \(.applicationName) note"
            ],
            shortTitle: "Write text capture",
            systemImageName: "text.alignleft"
        )
    }
}
