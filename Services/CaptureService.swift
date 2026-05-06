import Foundation
import SwiftData
import UIKit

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
        customThemeTags: [Tag] = [],
        context: ModelContext
    ) throws {
        if let note, !note.isEmpty {
            response.sentimentNote = note
        } else {
            response.sentimentNote = nil
        }
        response.themes = themes

        // Replace any existing custom (kind == .custom) tag links with the
        // provided set. Preserves person/place tags from other flows.
        let preserved = response.tags.filter { $0.kind != .custom }
        response.tags = preserved + customThemeTags

        try context.save()
    }

    static func delete(response: Response, context: ModelContext) throws {
        MediaStore.deleteMedia(for: response.id)
        context.delete(response)
        try context.save()
    }

    // Saves a single photo as the original media for a new Response.
    // The image is stored as JPEG at quality 1.0 to preserve full
    // resolution. (A future pass can switch to AVCapturePhotoOutput for
    // byte true camera RAW; v1 considers a max quality JPEG "original".)
    @discardableResult
    static func savePhoto(
        subject: Subject,
        image: UIImage,
        prompt: PromptTemplate? = nil,
        customPromptText: String? = nil,
        context: ModelContext
    ) throws -> Response {
        let session = ensureSession(for: subject, context: context)
        let response = Response(
            session: session,
            subjectId: subject.id,
            modality: .photo,
            promptTemplateId: prompt?.id,
            customPromptText: customPromptText
        )
        context.insert(response)

        guard let data = image.jpegData(compressionQuality: 1.0) else {
            throw NSError(
                domain: "CaptureService",
                code: 1,
                userInfo: [NSLocalizedDescriptionKey: "Could not encode photo."]
            )
        }
        let url = try MediaStore.writeOriginal(data, for: response.id, ext: "jpg")
        let size = (try? MediaStore.fileSize(of: url)) ?? Int64(data.count)
        let checksum = (try? MediaStore.sha256(of: url)) ?? ""
        let dims = MediaStore.imageDimensions(at: url)

        let media = Media(
            response: response,
            kind: .photo,
            localPath: MediaStore.relativePath(for: url),
            mimeType: "image/jpeg",
            fileSizeBytes: size,
            checksum: checksum,
            capturedAt: Date(),
            isOriginal: true
        )
        media.width = dims?.width
        media.height = dims?.height
        context.insert(media)
        try context.save()
        return response
    }

    // Saves a recorded video file (typically dropped in tmp by
    // UIImagePickerController) as the original media for a new Response.
    // The file is moved, not copied or recompressed, to honor the
    // "originals are sacred" rule.
    @discardableResult
    static func saveVideo(
        subject: Subject,
        sourceURL: URL,
        prompt: PromptTemplate? = nil,
        customPromptText: String? = nil,
        context: ModelContext
    ) async throws -> Response {
        let session = ensureSession(for: subject, context: context)
        let response = Response(
            session: session,
            subjectId: subject.id,
            modality: .video,
            promptTemplateId: prompt?.id,
            customPromptText: customPromptText
        )
        context.insert(response)

        let ext = sourceURL.pathExtension.isEmpty ? "mov" : sourceURL.pathExtension
        let url = try MediaStore.moveOriginal(from: sourceURL, for: response.id, ext: ext)
        let size = (try? MediaStore.fileSize(of: url)) ?? 0
        let checksum = (try? MediaStore.sha256(of: url)) ?? ""
        let duration = await MediaStore.mediaDuration(at: url)
        let dims = await MediaStore.videoDimensions(at: url)

        let media = Media(
            response: response,
            kind: .video,
            localPath: MediaStore.relativePath(for: url),
            mimeType: ext.lowercased() == "mp4" ? "video/mp4" : "video/quicktime",
            fileSizeBytes: size,
            checksum: checksum,
            capturedAt: Date(),
            isOriginal: true
        )
        media.durationSec = duration
        media.width = dims?.width
        media.height = dims?.height
        context.insert(media)
        try context.save()
        return response
    }

    // Saves a multi page document scan as one Response with N Media rows.
    @discardableResult
    static func saveScan(
        subject: Subject,
        pages: [UIImage],
        prompt: PromptTemplate? = nil,
        customPromptText: String? = nil,
        context: ModelContext
    ) throws -> Response {
        guard !pages.isEmpty else {
            throw NSError(
                domain: "CaptureService",
                code: 2,
                userInfo: [NSLocalizedDescriptionKey: "No scanned pages."]
            )
        }
        let session = ensureSession(for: subject, context: context)
        let response = Response(
            session: session,
            subjectId: subject.id,
            modality: .scan,
            promptTemplateId: prompt?.id,
            customPromptText: customPromptText
        )
        context.insert(response)

        for (idx, page) in pages.enumerated() {
            guard let data = page.jpegData(compressionQuality: 1.0) else { continue }
            let url = try MediaStore.writeOriginalPage(data, for: response.id, pageIndex: idx, ext: "jpg")
            let size = (try? MediaStore.fileSize(of: url)) ?? Int64(data.count)
            let checksum = (try? MediaStore.sha256(of: url)) ?? ""
            let dims = MediaStore.imageDimensions(at: url)

            let media = Media(
                response: response,
                kind: .scan,
                localPath: MediaStore.relativePath(for: url),
                mimeType: "image/jpeg",
                fileSizeBytes: size,
                checksum: checksum,
                capturedAt: Date(),
                isOriginal: true
            )
            media.width = dims?.width
            media.height = dims?.height
            context.insert(media)
        }
        try context.save()
        return response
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
