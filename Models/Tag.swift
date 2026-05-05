import Foundation
import SwiftData

@Model
final class Tag {
    @Attribute(.unique) var id: UUID
    var kind: TagKind
    var label: String

    // v1.5 reserved. Person face embedding for auto recognition.
    var faceEmbedding: Data?

    var placeLat: Double?
    var placeLon: Double?

    var activeFrom: Date?
    var activeUntil: Date?

    var createdAt: Date

    var responses: [Response] = []

    init(
        id: UUID = UUID(),
        kind: TagKind,
        label: String,
        activeFrom: Date? = nil,
        activeUntil: Date? = nil
    ) {
        self.id = id
        self.kind = kind
        self.label = label
        self.activeFrom = activeFrom
        self.activeUntil = activeUntil
        self.createdAt = Date()
    }
}
