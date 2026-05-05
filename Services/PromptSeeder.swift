import Foundation
import SwiftData

// Loads Resources/prompts.json into PromptTemplate rows on first launch.
// Idempotent: skips seeding if any non user authored rows already exist.
enum PromptSeeder {
    private struct Bundle: Decodable {
        let version: Int
        let prompts: [Row]
    }

    private struct Row: Decodable {
        let id: UUID
        let text: String
        let depth: String
        let modality: String
        let theme: String?
        let culturalContext: String
        let estimatedSeconds: Int
        let isAnchor: Bool
        let isHeavy: Bool
        let isUserAuthored: Bool
        let locale: String
    }

    static func seedIfNeeded(context: ModelContext) {
        let descriptor = FetchDescriptor<PromptTemplate>(
            predicate: #Predicate { !$0.isUserAuthored }
        )
        let existing = (try? context.fetchCount(descriptor)) ?? 0
        guard existing == 0 else { return }

        guard let url = Foundation.Bundle.main.url(forResource: "prompts", withExtension: "json") else {
            print("PromptSeeder: prompts.json not found in bundle")
            return
        }

        do {
            let data = try Data(contentsOf: url)
            let bundle = try JSONDecoder().decode(Bundle.self, from: data)
            for row in bundle.prompts {
                guard
                    let depth = Depth(rawValue: row.depth),
                    let modality = Modality(rawValue: row.modality),
                    let cultural = CulturalContext(rawValue: row.culturalContext)
                else {
                    print("PromptSeeder: skipping row \(row.id), bad enum")
                    continue
                }
                let theme = row.theme.flatMap(Theme.init(rawValue:))
                let template = PromptTemplate(
                    id: row.id,
                    text: row.text,
                    depth: depth,
                    modality: modality,
                    theme: theme,
                    culturalContext: cultural,
                    estimatedSeconds: row.estimatedSeconds,
                    isAnchor: row.isAnchor,
                    isHeavy: row.isHeavy,
                    isUserAuthored: row.isUserAuthored,
                    locale: row.locale
                )
                context.insert(template)
            }
            try context.save()
            print("PromptSeeder: seeded \(bundle.prompts.count) prompts.")
        } catch {
            print("PromptSeeder: decode/save failed , \(error)")
        }
    }
}
