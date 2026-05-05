import SwiftUI
import SwiftData

struct OnboardingView: View {
    @Environment(\.modelContext) private var context

    @State private var displayName: String = ""
    @State private var givenName: String = ""
    @State private var relation: Relation = .mother
    @State private var birthYearText: String = ""
    @State private var primaryLanguage: String = "en"
    @State private var culturalContext: CulturalContext = .western
    @State private var sensitivitiesText: String = ""

    @State private var saveError: String?

    private let languages: [(code: String, label: String)] = [
        ("en", "English"),
        ("zh", "中文"),
        ("es", "Español"),
        ("ja", "日本語"),
        ("fr", "Français"),
        ("other", "Other")
    ]

    private var canSave: Bool {
        !displayName.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Text("Tell us who you are capturing.")
                        .font(.headline)
                    Text("This is the elder whose stories you want to keep. They do not need to install anything.")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                } header: {
                    EmptyView()
                }

                Section("Subject") {
                    TextField("What you call them (e.g. Mom, Grandma Yu)", text: $displayName)
                        .textInputAutocapitalization(.words)
                    TextField("Real name (optional)", text: $givenName)
                        .textInputAutocapitalization(.words)
                    Picker("Relation", selection: $relation) {
                        Text("Mother").tag(Relation.mother)
                        Text("Father").tag(Relation.father)
                        Text("Grandmother").tag(Relation.grandmother)
                        Text("Grandfather").tag(Relation.grandfather)
                        Text("Aunt").tag(Relation.aunt)
                        Text("Uncle").tag(Relation.uncle)
                        Text("Other").tag(Relation.other)
                    }
                    TextField("Birth year (optional, e.g. 1948)", text: $birthYearText)
                        .keyboardType(.numberPad)
                }

                Section("Language and context") {
                    Picker("Primary language", selection: $primaryLanguage) {
                        ForEach(languages, id: \.code) { lang in
                            Text(lang.label).tag(lang.code)
                        }
                    }
                    Picker("Cultural context", selection: $culturalContext) {
                        Text("Western").tag(CulturalContext.western)
                        Text("Asian (Chinese)").tag(CulturalContext.asianChinese)
                    }
                    Text("This filters which prompts surface in the inspiration drawer. You can change it later.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Section("Anything to avoid?") {
                    TextField("Topics to skip, comma separated (e.g. the war, Dad's death)", text: $sensitivitiesText, axis: .vertical)
                        .lineLimit(2...4)
                    Text("These topics will not be suggested by the prompt engine.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                if let saveError {
                    Section {
                        Text(saveError).foregroundStyle(.red)
                    }
                }

                Section {
                    Button {
                        save()
                    } label: {
                        HStack {
                            Spacer()
                            Text("Continue")
                                .font(.headline)
                            Spacer()
                        }
                    }
                    .disabled(!canSave)
                }
            }
            .navigationTitle("Normal People")
        }
    }

    private func save() {
        let trimmed = displayName.trimmingCharacters(in: .whitespaces)
        let givenTrimmed = givenName.trimmingCharacters(in: .whitespaces)
        let birthYear = Int(birthYearText.trimmingCharacters(in: .whitespaces))
        let sensitivities = sensitivitiesText
            .split(whereSeparator: { $0 == "," || $0 == "\n" })
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }

        let subject = Subject(
            displayName: trimmed,
            givenName: givenTrimmed.isEmpty ? nil : givenTrimmed,
            birthYear: birthYear,
            relation: relation,
            primaryLanguage: primaryLanguage,
            culturalContext: culturalContext,
            sensitivities: sensitivities
        )
        context.insert(subject)
        do {
            try context.save()
        } catch {
            saveError = "Could not save: \(error.localizedDescription)"
        }
    }
}

#Preview {
    OnboardingView()
        .modelContainer(for: [
            Subject.self, Session.self, Response.self, Media.self,
            Tag.self, PromptTemplate.self, EngineState.self
        ], inMemory: true)
}
