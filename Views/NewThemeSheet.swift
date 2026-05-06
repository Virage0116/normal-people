import SwiftUI
import SwiftData

struct NewThemeSheet: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    var initialName: String = ""
    var onCreated: ((Tag) -> Void)? = nil

    @State private var name: String = ""
    @State private var hasWindow: Bool = false
    @State private var startDate: Date = Date()
    @State private var endDate: Date = Calendar.current.date(byAdding: .day, value: 14, to: Date()) ?? Date()
    @State private var saveError: String?

    var body: some View {
        NavigationStack {
            Form {
                Section("Theme") {
                    TextField("e.g. Paris trip with Mom", text: $name)
                        .textInputAutocapitalization(.sentences)
                }

                Section {
                    Toggle("Has an active window", isOn: $hasWindow)
                    if hasWindow {
                        DatePicker("Starts", selection: $startDate, displayedComponents: .date)
                        DatePicker("Ends", selection: $endDate, in: startDate..., displayedComponents: .date)
                    }
                } footer: {
                    Text("Active themes show as chips on the home screen and become the default tag for new captures.")
                }

                if let saveError {
                    Section { Text(saveError).foregroundStyle(.red) }
                }
            }
            .navigationTitle("New theme")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") { save() }
                        .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .onAppear {
                if name.isEmpty { name = initialName }
            }
        }
    }

    private func save() {
        do {
            let tag = try ThemeService.createCustomTheme(
                label: name,
                activeFrom: hasWindow ? startDate : nil,
                activeUntil: hasWindow ? endDate : nil,
                context: context
            )
            onCreated?(tag)
            dismiss()
        } catch {
            saveError = "Save failed: \(error.localizedDescription)"
        }
    }
}
