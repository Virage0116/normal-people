import WidgetKit
import SwiftUI

struct CaptureProvider: TimelineProvider {
    func placeholder(in context: Context) -> CaptureEntry {
        CaptureEntry(date: Date())
    }

    func getSnapshot(in context: Context, completion: @escaping (CaptureEntry) -> Void) {
        completion(CaptureEntry(date: Date()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<CaptureEntry>) -> Void) {
        let entry = CaptureEntry(date: Date())
        completion(Timeline(entries: [entry], policy: .never))
    }
}

struct CaptureEntry: TimelineEntry {
    let date: Date
}

struct CaptureWidgetView: View {
    @Environment(\.widgetFamily) private var family

    var body: some View {
        switch family {
        case .accessoryCircular:
            ZStack {
                AccessoryWidgetBackground()
                Image(systemName: "mic.fill")
                    .font(.title2)
            }
            .widgetURL(URL(string: "normalpeople://capture/audio"))
        case .accessoryRectangular:
            HStack {
                Image(systemName: "mic.fill")
                    .font(.title2)
                VStack(alignment: .leading) {
                    Text("Normal People").font(.caption2).foregroundStyle(.secondary)
                    Text("Tap to capture").font(.headline)
                }
                Spacer()
            }
            .widgetURL(URL(string: "normalpeople://capture/audio"))
        default:
            ZStack {
                Color.red
                VStack(spacing: 4) {
                    Image(systemName: "mic.fill")
                        .font(.system(size: 36))
                        .foregroundStyle(.white)
                    Text("CAPTURE")
                        .font(.caption).bold()
                        .foregroundStyle(.white)
                }
            }
            .widgetURL(URL(string: "normalpeople://capture/audio"))
        }
    }
}

struct CaptureWidget: Widget {
    let kind: String = "CaptureWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: CaptureProvider()) { _ in
            CaptureWidgetView()
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Capture now")
        .description("One tap audio capture for Normal People.")
        .supportedFamilies([
            .accessoryCircular,
            .accessoryRectangular,
            .systemSmall
        ])
    }
}

@main
struct NormalPeopleWidgetBundle: WidgetBundle {
    var body: some Widget {
        CaptureWidget()
    }
}
