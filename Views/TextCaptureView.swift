import SwiftUI
import SwiftData

struct TextCaptureView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    let subject: Subject
    let promptText: String?
    let prompt: PromptTemplate?
    let customPromptText: String?

    @State private var content: String = ""
    @State private var saveError: String?
    @State private var savedResponse: Response?
    @State private var showPostCapture = false

    init(
        subject: Subject,
        promptText: String? = nil,
        prompt: PromptTemplate? = nil,
        customPromptText: String? = nil
    ) {
        self.subject = subject
        self.promptText = promptText
        self.prompt = prompt
        self.customPromptText = customPromptText
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let promptText, !promptText.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Prompt").font(.caption).foregroundStyle(.secondary)
                    Text(promptText).font(.title3)
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12))
            }

            TextEditor(text: $content)
                .font(.body)
                .frame(maxWidth: .infinity, minHeight: 200, maxHeight: .infinity)
                .scrollContentBackground(.hidden)
                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12))
                .overlay(alignment: .topLeading) {
                    if content.isEmpty {
                        Text("Type or dictate the answer in their words.")
                            .foregroundStyle(.tertiary)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 14)
                            .allowsHitTesting(false)
                    }
                }

            if let saveError {
                Text(saveError).foregroundStyle(.red).font(.callout)
            }
        }
        .padding()
        .navigationTitle("Text capture")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button("Cancel", role: .cancel) { dismiss() }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button("Save") { save() }
                    .disabled(content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
        .sheet(isPresented: $showPostCapture, onDismiss: { dismiss() }) {
            if let r = savedResponse {
                NavigationStack {
                    PostCaptureView(response: r)
                }
            }
        }
    }

    private func save() {
        let text = content.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        do {
            let response = try CaptureService.saveText(
                subject: subject,
                text: text,
                prompt: prompt,
                customPromptText: customPromptText,
                context: context
            )
            savedResponse = response
            showPostCapture = true
        } catch {
            saveError = "Save failed: \(error.localizedDescription)"
        }
    }
}
