import Foundation

enum Modality: String, Codable, CaseIterable {
    case text, audio, photo, scan, video, thumbnail
}

enum Depth: String, Codable, CaseIterable {
    case quick, medium, deep
}

enum Theme: String, Codable, CaseIterable {
    case childhood
    case family
    case career
    case beliefs
    case food
    case places
    case relationships
    case advice
    case dailyLife = "daily_life"
    case regrets
    case hopes
}

enum CulturalContext: String, Codable, CaseIterable {
    case western
    case asianChinese = "asian_chinese"
    case universal
}

enum Relation: String, Codable, CaseIterable {
    case mother, father
    case grandmother, grandfather
    case aunt, uncle
    case other
}

enum TagKind: String, Codable, CaseIterable {
    case person, place, theme, custom
}

enum SessionContext: String, Codable, CaseIterable {
    case withElder = "with_elder"
    case askingElderLater = "asking_elder_later"
    case browsing
}

enum MoodReading: String, Codable, CaseIterable {
    case low, medium, high, notAsked = "not_asked"
}

enum MediaKind: String, Codable, CaseIterable {
    case audio, photo, scan, video, thumbnail
}
