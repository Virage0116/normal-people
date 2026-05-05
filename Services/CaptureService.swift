import Foundation
import SwiftData

@MainActor
enum CaptureService {

    // Creates a Response (without media) and returns the planned audio URL.
    // Caller should pass this URL to AudioRecorder.start(at:).
    static func prepareAudioCapture(
        subject: Subject,
        prompt: PromptTemplate? = nil,
        customPromptText: String? = nil,
        context: ModelContext
    ) -> (response: Response, audioURL: URL) {
        let session = ensureSession(for: subject, context: context)
        let response = Response(
            session: session,
            subjectId: subject.id,
            modality: .audio,
            promptTemplateId: prompt?.id,
            customPromptText: customPromptText
        )
        context.insert(response)
        let url = MediaStore.originalURL(for: response.id, ext: "m4a")
        return (response, url)
    }

    // Called after AudioRecorder.stop() returns a URL on disk.
    // Computes checksum + duration and attaches a Media row, then saves.
    static func finalizeAudio(
        response: Response,
        fileURL: URL,
        context: ModelContext
    ) async throws {
        let size = (try? MediaStore.fileSize(of: fileURL)) ?? 0
        let checksum = (try? MediaStore.sha256(of: fileURL)) ?? ""
        let duration = await MediaStore.audioDuration(at: fileURL)

        let media = Media(
            response: response,
            kind: .audio,
            localPath: MediaStore.relativePath(for: fileURL),
            mimeType: "audio/m4a",
            fileSizeBytes: size,
            checksum: checksum,
            capturedAt: Date(),
            isOriginal: true
        )
        media.durationSec = duration
        context.insert(media)
        try context.save()
    }

    // Creates and saves a text Response immediately.
    @discardableResult
    static func saveText(
        subject: Subject,
        text: String,
        prompt: PromptTemplate? = nil,
        customPromptText: String? = nil,
        themes: [Theme] = [],
        context: ModelContext
    ) throws -> Response {
        let session = ensureSession(for: subject, context: context)
        let response = Response(
            session: session,
            subjectId: subject.id,
            modality: .text,
            promptTemplateId: prompt?.id,
            customPromptText: customPromptText,
            textContent: text,
            themes: themes
        )
        context.insert(response)
        try context.save()
        return response
    }

    static func updateNoteAndThemes(
        response: Response,
        note: String?,
        themes: [Theme],
        context: ModelContext
    ) throws {
        if let note, !note.isEmpty {
            response.sentimentNote = note
        } else {
            response.sentimentNote = nil
        }
        response.themes = themes
        try context.save()
    }

    static func delete(response: Response, context: ModelContext) throws {
        MediaStore.deleteMedia(for: response.id)
        context.delete(response)
        try context.save()
    }

    // MARK: - Helpers

    private static func ensureSession(for subject: Subject, context: ModelContext) -> Session {
        // Reuse an open session from the last 30 minutes; otherwise start a new one.
        let cutoff = Date().addingTimeInterval(-30 * 60)
        let descriptor = FetchDescriptor<Session>(
            sortBy: [SortDescriptor(\.startedAt, order: .reverse)]
        )
        let recent = (try? context.fetch(descriptor)) ?? []
        if let open = recent.first(where: { $0.endedAt == nil && $0.startedAt > cutoff }) {
            return open
        }
        let s = Session(subject: subject, startedAt: Date())
        context.insert(s)
        return s
    }
}
