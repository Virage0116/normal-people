import Foundation
import SwiftData

@Model
final class Media {
    @Attribute(.unique) var id: UUID
    var response: Response?
    var kind: MediaKind
    var localPath: String
    var cloudKitAssetRef: String?
    var mimeType: String
    var durationSec: Double?
    var width: Int?
    var height: Int?
    var fileSizeBytes: Int64
    var checksum: String
    var capturedAt: Date
    var originalCapturedAt: Date?
    var isOriginal: Bool

    init(
        id: UUID = UUID(),
        response: Response? = nil,
        kind: MediaKind,
        localPath: String,
        mimeType: String,
        fileSizeBytes: Int64 = 0,
        checksum: String = "",
        capturedAt: Date = Date(),
        isOriginal: Bool = true
    ) {
        self.id = id
        self.response = response
        self.kind = kind
        self.localPath = localPath
        self.mimeType = mimeType
        self.fileSizeBytes = fileSizeBytes
        self.checksum = checksum
        self.capturedAt = capturedAt
        self.isOriginal = isOriginal
    }
}
