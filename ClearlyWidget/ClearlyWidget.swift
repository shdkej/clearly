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
    @Environment(\.colorScheme) var colorScheme
    @AppStorage("appColorScheme", store: UserDefaults(suiteName: DataManager.shared.appGroupId)) private var appColorScheme: String = "system"

    var body: some View {
        GeometryReader { geometry in
            if entry.shortcuts.isEmpty {
                VStack {
                    Image(systemName: "plus.circle")
                        .font(.largeTitle)
                        .foregroundColor(primaryText.opacity(0.6))
                    Text("Add Shortcuts")
                        .font(.caption)
                        .foregroundColor(primaryText.opacity(0.6))
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                VStack(spacing: itemSpacing) {
                    ForEach(entry.shortcuts.prefix(maxItems)) { item in
                        if let destination = makeDeepLink(for: item) {
                            Link(destination: destination) {
                                Text(item.title)
                                    .font(widgetFont)
                                    .foregroundColor(primaryText)
                                    .frame(maxWidth: .infinity, alignment: widgetAlignment)
                                    .lineLimit(1)
                            }
                        } else {
                            Text(item.title)
                                .font(widgetFont)
                                .foregroundColor(primaryText.opacity(0.6))
                                .frame(maxWidth: .infinity, alignment: widgetAlignment)
                                .lineLimit(1)
                                .accessibilityLabel(Text("\(item.title), invalid URL"))
                        }
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: widgetAlignment)
                .padding(.vertical, verticalPadding)
            }
        }
        .widgetBackground(widgetBackground)
    }
    
    var baseFontSize: CGFloat {
        switch family {
        case .systemSmall: return 20
        case .systemMedium: return 24
        case .systemLarge: return 28
        default: return 20
        }
    }
    
    var fontSize: CGFloat {
        DataManager.shared.loadFontSettings()
        return baseFontSize * CGFloat(DataManager.shared.widgetFontSizeMultiplier)
    }
    
    var widgetFont: Font {
        DataManager.shared.loadFontSettings()
        let weight = DataManager.shared.widgetFontWeight
        let design = DataManager.shared.widgetFontDesign
        
        // 커스텀 폰트가 설정되어 있으면 사용, 없으면 시스템 폰트 사용
        if let fontName = DataManager.shared.widgetFontName, !fontName.isEmpty {
            // 커스텀 폰트는 weight를 적용할 수 없으므로 폰트 이름만 사용
            return Font.custom(fontName, size: fontSize)
        } else {
            // 시스템 폰트는 weight와 design을 적용 가능
            return Font.system(size: fontSize, weight: weight, design: design)
        }
    }
    
    var widgetAlignment: Alignment {
        DataManager.shared.loadFontSettings()
        switch DataManager.shared.widgetAlignmentString {
        case "leading": return .leading
        case "trailing": return .trailing
        default: return .center
        }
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
        case .systemSmall: return 6
        case .systemMedium: return 10
        case .systemLarge: return 15
        default: return 6
        }
    }
    
    var itemSpacing: CGFloat {
        DataManager.shared.loadFontSettings()
        let baseSpacing: CGFloat
        switch family {
        case .systemSmall: baseSpacing = 8
        case .systemMedium: baseSpacing = 10
        case .systemLarge: baseSpacing = 12
        default: baseSpacing = 8
        }
        // 사용자가 설정한 줄 간격이 있으면 적용, 없으면 기본값 사용
        let customSpacing = DataManager.shared.widgetLineSpacing
        return customSpacing > 0 ? CGFloat(customSpacing) : baseSpacing
    }
    
    var verticalPadding: CGFloat {
        switch family {
        case .systemSmall: return 12
        case .systemMedium: return 16
        case .systemLarge: return 20
        default: return 12
        }
    }
    
    private var effectiveColorScheme: ColorScheme {
        switch appColorScheme {
        case "light": return .light
        case "dark": return .dark
        default: return colorScheme
        }
    }
    
    private var primaryText: Color {
        effectiveColorScheme == .dark ? .white : Color(red: 46/255, green: 44/255, blue: 38/255)
    }
    
    private var widgetBackground: some View {
        let darkColor = Color(red: 0.094, green: 0.094, blue: 0.094)
        let lightColor = Color(red: 0.941, green: 0.933, blue: 0.914)
        return (effectiveColorScheme == .dark ? darkColor : lightColor)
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
