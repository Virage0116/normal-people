import Foundation
import CryptoKit
import AVFoundation

// File layout per data_model.md:
//   AppContainer/Documents/Media/{responseId}/original.{ext}
enum MediaStore {
    static var documentsURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
    }

    static func mediaDirectory(for responseId: UUID) -> URL {
        documentsURL.appendingPathComponent("Media", isDirectory: true)
            .appendingPathComponent(responseId.uuidString, isDirectory: true)
    }

    static func originalURL(for responseId: UUID, ext: String) -> URL {
        mediaDirectory(for: responseId).appendingPathComponent("original").appendingPathExtension(ext)
    }

    static func sha256(of url: URL) throws -> String {
        let data = try Data(contentsOf: url, options: .mappedIfSafe)
        let digest = SHA256.hash(data: data)
        return digest.map { String(format: "%02x", $0) }.joined()
    }

    static func fileSize(of url: URL) throws -> Int64 {
        let attrs = try FileManager.default.attributesOfItem(atPath: url.path)
        return (attrs[.size] as? NSNumber)?.int64Value ?? 0
    }

    static func relativePath(for absoluteURL: URL) -> String {
        // Store paths relative to the Documents directory so they survive container relocation.
        let docs = documentsURL.path
        let abs = absoluteURL.path
        if abs.hasPrefix(docs) {
            return String(abs.dropFirst(docs.count).drop(while: { $0 == "/" }))
        }
        return abs
    }

    static func absoluteURL(forRelative path: String) -> URL {
        documentsURL.appendingPathComponent(path)
    }

    static func audioDuration(at url: URL) async -> Double? {
        let asset = AVURLAsset(url: url)
        do {
            let duration = try await asset.load(.duration)
            let seconds = CMTimeGetSeconds(duration)
            return seconds.isFinite && seconds > 0 ? seconds : nil
        } catch {
            return nil
        }
    }

    static func deleteMedia(for responseId: UUID) {
        let dir = mediaDirectory(for: responseId)
        try? FileManager.default.removeItem(at: dir)
    }
}
