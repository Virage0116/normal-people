import Foundation
import SwiftData

@Model
final class Session {
    @Attribute(.unique) var id: UUID
    var subject: Subject?
    var startedAt: Date
    var endedAt: Date?
    var locationLat: Double?
    var locationLon: Double?
    var moodReading: MoodReading
    var capturerNotes: String?
    var context: SessionContext
    var anchor: Bool

    @Relationship(deleteRule: .cascade, inverse: \Response.session)
    var responses: [Response] = []

    init(
        id: UUID = UUID(),
        subject: Subject? = nil,
        startedAt: Date = Date(),
        moodReading: MoodReading = .notAsked,
        context: SessionContext = .withElder,
        anchor: Bool = false
    ) {
        self.id = id
        self.subject = subject
        self.startedAt = startedAt
        self.moodReading = moodReading
        self.context = context
        self.anchor = anchor
    }
}
