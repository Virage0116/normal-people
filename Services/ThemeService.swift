import Foundation
import SwiftData

@MainActor
enum ThemeService {

    // A custom theme is a Tag with kind == .custom. "Active" means we are
    // inside its active window: activeFrom is in the past (or null) and
    // activeUntil is in the future (or null = still active until archived).
    static func activeCustomThemes(context: ModelContext, on date: Date = Date()) -> [Tag] {
        let descriptor = FetchDescriptor<Tag>(
            sortBy: [
                SortDescriptor(\Tag.activeFrom, order: .reverse),
                SortDescriptor(\Tag.createdAt, order: .reverse)
            ]
        )
        let all = (try? context.fetch(descriptor)) ?? []
        return all.filter { tag in
            guard tag.kind == .custom else { return false }
            if let from = tag.activeFrom, from > date { return false }
            if let until = tag.activeUntil, until < date { return false }
            return true
        }
    }

    static func allCustomThemes(context: ModelContext) -> [Tag] {
        let descriptor = FetchDescriptor<Tag>(
            sortBy: [
                SortDescriptor(\Tag.activeFrom, order: .reverse),
                SortDescriptor(\Tag.createdAt, order: .reverse)
            ]
        )
        let all = (try? context.fetch(descriptor)) ?? []
        return all.filter { $0.kind == .custom }
    }

    @discardableResult
    static func createCustomTheme(
        label: String,
        activeFrom: Date? = nil,
        activeUntil: Date? = nil,
        context: ModelContext
    ) throws -> Tag {
        let trimmed = label.trimmingCharacters(in: .whitespacesAndNewlines)
        let tag = Tag(
            kind: .custom,
            label: trimmed,
            activeFrom: activeFrom,
            activeUntil: activeUntil
        )
        context.insert(tag)
        try context.save()
        return tag
    }

    // Archive = end the active window now. Keeps the tag and its responses.
    static func archive(_ tag: Tag, context: ModelContext) throws {
        guard tag.kind == .custom else { return }
        tag.activeUntil = Date()
        try context.save()
    }

    // Capturer authored prompts attached to a custom theme.
    static func userPrompts(for tag: Tag, context: ModelContext) -> [PromptTemplate] {
        let id = tag.id
        let descriptor = FetchDescriptor<PromptTemplate>(
            predicate: #Predicate { $0.isUserAuthored && $0.customThemeTagId == id }
        )
        return (try? context.fetch(descriptor)) ?? []
    }

    @discardableResult
    static func addUserPrompt(
        text: String,
        to tag: Tag,
        depth: Depth = .quick,
        modality: Modality = .audio,
        context: ModelContext
    ) throws -> PromptTemplate {
        let prompt = PromptTemplate(
            text: text.trimmingCharacters(in: .whitespacesAndNewlines),
            depth: depth,
            modality: modality,
            theme: nil,
            culturalContext: .universal,
            estimatedSeconds: 60,
            isUserAuthored: true,
            locale: "en"
        )
        prompt.customThemeTagId = tag.id
        context.insert(prompt)
        try context.save()
        return prompt
    }

    static func responses(under tag: Tag, context: ModelContext) -> [Response] {
        // Tag.responses is the many to many inverse of Response.tags.
        // Sort newest first.
        return tag.responses.sorted { $0.createdAt > $1.createdAt }
    }
}
