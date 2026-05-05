import Foundation
import SwiftData

@Model
final class PromptTemplate {
    @Attribute(.unique) var id: UUID
    var text: String
    var depth: Depth
    var modality: Modality
    var themeRaw: String?
    var customThemeTagId: UUID?
    var culturalContext: CulturalContext
    var estimatedSeconds: Int
    var isAnchor: Bool
    var isHeavy: Bool
    var isUserAuthored: Bool
    var locale: String

    init(
        id: UUID = UUID(),
        text: String,
        depth: Depth = .quick,
        modality: Modality = .text,
        theme: Theme? = nil,
        culturalContext: CulturalContext = .universal,
        estimatedSeconds: Int = 60,
        isAnchor: Bool = false,
        isHeavy: Bool = false,
        isUserAuthored: Bool = false,
        locale: String = "en"
    ) {
        self.id = id
        self.text = text
        self.depth = depth
        self.modality = modality
        self.themeRaw = theme?.rawValue
        self.culturalContext = culturalContext
        self.estimatedSeconds = estimatedSeconds
        self.isAnchor = isAnchor
        self.isHeavy = isHeavy
        self.isUserAuthored = isUserAuthored
        self.locale = locale
    }

    var theme: Theme? {
        get { themeRaw.flatMap(Theme.init(rawValue:)) }
        set { themeRaw = newValue?.rawValue }
    }
}
