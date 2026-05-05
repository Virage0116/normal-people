import Foundation
import SwiftData

// Per subject state for the task engine. Not synced (regenerable).
@Model
final class EngineState {
    @Attribute(.unique) var subjectId: UUID
    var lastDeepSessionAt: Date?
    var lastSessionAt: Date?
    var recentPromptIds: [UUID]
    var themeCountsRaw: [String: Int]
    var modalityCountsRaw: [String: Int]
    var upcomingVisitStarts: [Date]
    var upcomingVisitEnds: [Date]

    init(subjectId: UUID) {
        self.subjectId = subjectId
        self.recentPromptIds = []
        self.themeCountsRaw = [:]
        self.modalityCountsRaw = [:]
        self.upcomingVisitStarts = []
        self.upcomingVisitEnds = []
    }
}
