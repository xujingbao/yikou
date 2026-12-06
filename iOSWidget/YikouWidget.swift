import SwiftUI
import WidgetKit

@main
struct YikouWidgetBundle: WidgetBundle {
    var body: some Widget {
        YikouWidget()
    }
}

struct YikouWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "YikouStart", provider: StillProvider()) { _ in
            YikouWidgetView()
                .containerBackground(for: .widget) { Color.black }
                .widgetURL(URL(string: "yikou://start"))
        }
        .configurationDisplayName(Language.s("一口", "Yikou"))
        .description(Language.s("点一下，跟着呼吸一分钟。", "Tap to breathe for one minute."))
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryCircular])
    }
}

private struct StillEntry: TimelineEntry {
    let date: Date
}

private struct StillProvider: TimelineProvider {
    func placeholder(in context: Context) -> StillEntry { StillEntry(date: .now) }

    func getSnapshot(in context: Context, completion: @escaping (StillEntry) -> Void) {
        completion(StillEntry(date: .now))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<StillEntry>) -> Void) {
        completion(Timeline(entries: [StillEntry(date: .now)], policy: .never))
    }
}

private struct YikouWidgetView: View {
    @Environment(\.widgetFamily) private var family
    private let skin = BreathSkin.teal

    var body: some View {
        switch family {
        case .accessoryCircular:
            ZStack {
                AccessoryWidgetBackground()
                Image(systemName: "wind")
                    .font(.title3)
            }
        case .systemMedium:
            HStack(spacing: 16) {
                BreathStill(skin: skin, side: 120)
                labels
                Spacer(minLength: 0)
            }
        default:
            ZStack(alignment: .bottomLeading) {
                BreathStill(skin: skin, side: 150)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                labels
            }
        }
    }

    private var labels: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(Language.s("一口", "Yikou"))
                .font(.headline)
            Text(Language.s("点一下开始", "Tap to start"))
                .font(.caption)
                .opacity(0.7)
        }
        .foregroundStyle(.white)
    }
}
