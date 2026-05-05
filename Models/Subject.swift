import Foundation
import SwiftData

@Model
final class Subject {
    @Attribute(.unique) var id: UUID
    var displayName: String
    var givenName: String?
    var birthYear: Int?
    var relation: Relation
    var primaryLanguage: String
    var culturalContext: CulturalContext
    var sensitivities: [String]

    // v1.5 reserved. Leave nil in v1.
    var photoFaceEmbedding: Data?
    var voiceEmbedding: Data?

    var createdAt: Date
    var updatedAt: Date

    @Relationship(deleteRule: .cascade, inverse: \Session.subject)
    var sessions: [Session] = []

    init(
        id: UUID = UUID(),
        displayName: String,
        givenName: String? = nil,
        birthYear: Int? = nil,
        relation: Relation = .mother,
        primaryLanguage: String = "en",
        culturalContext: CulturalContext = .western,
        sensitivities: [String] = []
    ) {
        self.id = id
        self.displayName = displayName
        self.givenName = givenName
        self.birthYear = birthYear
        self.relation = relation
        self.primaryLanguage = primaryLanguage
        self.culturalContext = culturalContext
        self.sensitivities = sensitivities
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}
