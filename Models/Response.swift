import Foundation
import SwiftData

@Model
final class Response {
    @Attribute(.unique) var id: UUID
    var session: Session?
    var subjectId: UUID
    var promptTemplateId: UUID?
    var customPromptText: String?
    var modality: Modality
    var textContent: String?
    var autoTranscript: String?
    var themesRaw: [String]
    var sentimentNote: String?
    var isPrivate: Bool
    var createdAt: Date

    @Relationship(deleteRule: .cascade, inverse: \Media.response)
    var media: [Media] = []

    @Relationship(inverse: \Tag.responses)
    var tags: [Tag] = []

    init(
        id: UUID = UUID(),
        session: Session? = nil,
        subjectId: UUID,
        modality: Modality = .audio,
        promptTemplateId: UUID? = nil,
        customPromptText: String? = nil,
        textContent: String? = nil,
        themes: [Theme] = [],
        isPrivate: Bool = false
    ) {
        self.id = id
        self.session = session
        self.subjectId = subjectId
        self.modality = modality
        self.promptTemplateId = promptTemplateId
        self.customPromptText = customPromptText
        self.textContent = textContent
        self.themesRaw = themes.map(\.rawValue)
        self.isPrivate = isPrivate
        self.createdAt = Date()
    }

    var themes: [Theme] {
        get { themesRaw.compactMap(Theme.init(rawValue:)) }
        set { themesRaw = newValue.map(\.rawValue) }
    }
}
