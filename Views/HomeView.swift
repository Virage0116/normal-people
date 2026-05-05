import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(\.modelContext) private var context
    @Query private var subjects: [Subject]
    @Query(sort: \Response.createdAt, order: .reverse) private var responses: [Response]

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                header
                Divider()
                ScrollView {
                    VStack(spacing: 24) {
                        captureNowPlaceholder
                        if responses.isEmpty {
                            emptyState
                        } else {
                            recentStrip
                        }
                    }
                    .padding(.top, 24)
                    .padding(.horizontal)
                }
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let subject = subjects.first {
                Text(subject.displayName)
                    .font(.title2).bold()
                Text(lastCapturedString)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                Text("Normal People")
                    .font(.title2).bold()
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal)
        .padding(.vertical, 12)
    }

    private var captureNowPlaceholder: some View {
        VStack(spacing: 8) {
            Circle()
                .fill(Color.red.opacity(0.85))
                .frame(width: 140, height: 140)
                .overlay(
                    VStack(spacing: 4) {
                        Image(systemName: "mic.fill")
                            .font(.system(size: 36))
                            .foregroundStyle(.white)
                        Text("CAPTURE NOW")
                            .font(.caption).bold()
                            .foregroundStyle(.white)
                    }
                )
                .opacity(0.5)
            Text("Wired in M2.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Text("No captures yet.")
                .font(.headline)
            Text("In M2, hitting the button above will start an audio recording in two seconds. For now this screen just confirms onboarding worked and the schema is in place.")
                .font(.callout)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding(.top, 12)
    }

    private var recentStrip: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Recent")
                .font(.headline)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(responses.prefix(5)) { r in
                        VStack {
                            Image(systemName: icon(for: r.modality))
                                .font(.title)
                            Text(r.modality.rawValue)
                                .font(.caption2)
                        }
                        .frame(width: 80, height: 80)
                        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12))
                    }
                }
            }
        }
    }

    private var lastCapturedString: String {
        if let latest = responses.first {
            let formatter = RelativeDateTimeFormatter()
            formatter.unitsStyle = .full
            return "last captured \(formatter.localizedString(for: latest.createdAt, relativeTo: Date()))"
        }
        return "no captures yet"
    }

    private func icon(for modality: Modality) -> String {
        switch modality {
        case .text: return "text.alignleft"
        case .audio: return "waveform"
        case .photo: return "photo"
        case .scan: return "doc.viewfinder"
        case .video: return "video"
        case .thumbnail: return "photo"
        }
    }
}

#Preview {
    HomeView()
        .modelContainer(for: [
            Subject.self, Session.self, Response.self, Media.self,
            Tag.self, PromptTemplate.self, EngineState.self
        ], inMemory: true)
}
