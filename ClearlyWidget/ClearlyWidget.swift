import WidgetKit
import SwiftUI

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> SimpleEntry {
        SimpleEntry(date: Date(), shortcuts: [
            ShortcutItem(title: "Mail", urlString: "mailto:", colorHex: "007AFF", delay: 0),
            ShortcutItem(title: "Photos", urlString: "photos-redirect://", colorHex: "FF2D55", delay: 0),
            ShortcutItem(title: "Maps", urlString: "maps://", colorHex: "34C759", delay: 0),
            ShortcutItem(title: "Music", urlString: "music://", colorHex: "FA2D48", delay: 0)
        ])
    }

    func getSnapshot(in context: Context, completion: @escaping (SimpleEntry) -> ()) {
        DataManager.shared.load()
        let shortcuts = DataManager.shared.shortcuts
        let entry: SimpleEntry
        if shortcuts.isEmpty {
             entry = SimpleEntry(date: Date(), shortcuts: [
                ShortcutItem(title: "Mail", urlString: "mailto:", colorHex: "007AFF", delay: 0),
                ShortcutItem(title: "Photos", urlString: "photos-redirect://", colorHex: "FF2D55", delay: 0),
                ShortcutItem(title: "Maps", urlString: "maps://", colorHex: "34C759", delay: 0),
                ShortcutItem(title: "Music", urlString: "music://", colorHex: "FA2D48", delay: 0)
            ])
        } else {
            entry = SimpleEntry(date: Date(), shortcuts: shortcuts)
        }
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> ()) {
        // 데이터가 변경될 때 DataManager.save()에서 reloadAllTimelines 호출로 갱신됩니다.
        // 위젯 자체 타임라인은 .never로 유지
        DataManager.shared.load()
        let entries = [SimpleEntry(date: Date(), shortcuts: DataManager.shared.shortcuts)]
        let timeline = Timeline(entries: entries, policy: .never)
        completion(timeline)
    }
}

struct SimpleEntry: TimelineEntry {
    let date: Date
    let shortcuts: [ShortcutItem]
}

struct ClearlyWidgetEntryView : View {
    var entry: Provider.Entry
    @Environment(\.widgetFamily) var family

    var body: some View {
        GeometryReader { geometry in
            if entry.shortcuts.isEmpty {
                VStack {
                    Image(systemName: "plus.circle")
                        .font(.largeTitle)
                        .foregroundColor(.secondary)
                    Text("Add Shortcuts")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                let columns = [GridItem(.adaptive(minimum: 50, maximum: 100))]
                
                LazyVGrid(columns: columns, spacing: 8) {
                    ForEach(entry.shortcuts.prefix(maxItems)) { item in
                        if let destination = makeDeepLink(for: item) {
                            Link(destination: destination) {
                                ShortcutCell(item: item)
                            }
                        } else {
                            // URL 생성 실패 시 안전한 대체 UI (탭 비활성화)
                            ShortcutCell(item: item)
                                .opacity(0.6)
                                .overlay(
                                    Image(systemName: "exclamationmark.triangle.fill")
                                        .foregroundColor(.yellow)
                                        .offset(x: 18, y: -18)
                                )
                                .accessibilityLabel(Text("\(item.title), invalid URL"))
                        }
                    }
                }
                .padding()
            }
        }
        .widgetBackground(Color("WidgetBackground"))
    }
    
    // URLComponents를 사용해 안전하게 딥링크 생성
    func makeDeepLink(for item: ShortcutItem) -> URL? {
        var components = URLComponents()
        components.scheme = "clearly"
        components.host = "open"
        let urlQuery = URLQueryItem(name: "url", value: item.urlString)
        let delayQuery = URLQueryItem(name: "delay", value: String(item.delay))
        components.queryItems = [urlQuery, delayQuery]
        return components.url
    }
    
    var maxItems: Int {
        switch family {
        case .systemSmall: return 4
        case .systemMedium: return 8
        case .systemLarge: return 16
        default: return 4
        }
    }
}

private struct ShortcutCell: View {
    let item: ShortcutItem
    
    var body: some View {
        VStack {
            Circle()
                .fill(item.color)
                .frame(width: 40, height: 40)
                .overlay(
                    Text(String(item.title.prefix(1)))
                        .foregroundColor(.white)
                        .font(.headline)
                )
            
            Text(item.title)
                .font(.caption)
                .lineLimit(1)
                .foregroundColor(.primary)
        }
        .frame(maxWidth: .infinity)
    }
}

@main
struct ClearlyWidget: Widget {
    let kind: String = "ClearlyWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            ClearlyWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Clearly Shortcuts")
        .description("Quickly access your favorite apps with a mindful delay.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

extension View {
    func widgetBackground(_ backgroundView: some View) -> some View {
        if #available(iOS 17.0, *) {
            return containerBackground(for: .widget) {
                backgroundView
            }
        } else {
            return background(backgroundView)
        }
    }
}
