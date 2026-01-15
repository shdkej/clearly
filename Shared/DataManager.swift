import Foundation
import WidgetKit
import Combine
import SwiftUI

class DataManager: ObservableObject {
    static let shared = DataManager()
    
    // REPLACE WITH YOUR APP GROUP ID
    let appGroupId = "group.com.samsamuel.clearly"
    let storageKey = "savedShortcuts"
    let fontSettingsKey = "widgetFontSettings"
    
    private var isLoading = false

    @Published var shortcuts: [ShortcutItem] = [] {
        didSet {
            if !isLoading {
                save()
            }
        }
    }
    
    // 폰트 설정
    @Published var widgetFontName: String? {
        didSet {
            if !isLoading {
                saveFontSettings()
            }
        }
    }
    
    @Published var widgetFontWeightString: String = "semibold" {
        didSet {
            if !isLoading {
                saveFontSettings()
            }
        }
    }
    
    @Published var widgetFontDesignString: String = "default" {
        didSet {
            if !isLoading {
                saveFontSettings()
            }
        }
    }
    
    // 글자 크기 설정 (기본 크기의 배율)
    @Published var widgetFontSizeMultiplier: Double = 1.0 {
        didSet {
            if !isLoading {
                saveFontSettings()
            }
        }
    }
    
    // 정렬 방법: "leading", "center", "trailing"
    @Published var widgetAlignmentString: String = "center" {
        didSet {
            if !isLoading {
                saveFontSettings()
            }
        }
    }
    
    // 줄 간격 설정 (기본값은 위젯 크기에 따라 다름)
    @Published var widgetLineSpacing: Double = 0 {
        didSet {
            if !isLoading {
                saveFontSettings()
            }
        }
    }
    
    var widgetFontWeight: Font.Weight {
        switch widgetFontWeightString {
        case "ultraLight": return .ultraLight
        case "thin": return .thin
        case "light": return .light
        case "regular": return .regular
        case "medium": return .medium
        case "semibold": return .semibold
        case "bold": return .bold
        case "heavy": return .heavy
        case "black": return .black
        default: return .regular
        }
    }
    
    var widgetFontDesign: Font.Design {
        switch widgetFontDesignString {
        case "default": return .default
        case "serif": return .serif
        case "rounded": return .rounded
        case "monospaced": return .monospaced
        default: return .default
        }
    }
    
    private var userDefaults: UserDefaults? {
        UserDefaults(suiteName: appGroupId)
    }
    
    init() {
        load()
        loadFontSettings()
    }
    
    func load() {
        guard let data = userDefaults?.data(forKey: storageKey),
              let decoded = try? JSONDecoder().decode([ShortcutItem].self, from: data) else {
            return
        }
        isLoading = true
        self.shortcuts = decoded
        isLoading = false
    }
    
    func loadFontSettings() {
        guard let userDefaults = userDefaults else { return }
        isLoading = true
        widgetFontName = userDefaults.string(forKey: "\(fontSettingsKey)_name")
        widgetFontWeightString = userDefaults.string(forKey: "\(fontSettingsKey)_weight") ?? "semibold"
        widgetFontDesignString = userDefaults.string(forKey: "\(fontSettingsKey)_design") ?? "default"
        widgetFontSizeMultiplier = userDefaults.double(forKey: "\(fontSettingsKey)_sizeMultiplier")
        if widgetFontSizeMultiplier == 0 {
            widgetFontSizeMultiplier = 1.0
        }
        widgetAlignmentString = userDefaults.string(forKey: "\(fontSettingsKey)_alignment") ?? "center"
        widgetLineSpacing = userDefaults.double(forKey: "\(fontSettingsKey)_lineSpacing")
        isLoading = false
    }
    
    func saveFontSettings() {
        guard let userDefaults = userDefaults else { return }
        if let fontName = widgetFontName {
            userDefaults.set(fontName, forKey: "\(fontSettingsKey)_name")
        } else {
            userDefaults.removeObject(forKey: "\(fontSettingsKey)_name")
        }
        userDefaults.set(widgetFontWeightString, forKey: "\(fontSettingsKey)_weight")
        userDefaults.set(widgetFontDesignString, forKey: "\(fontSettingsKey)_design")
        userDefaults.set(widgetFontSizeMultiplier, forKey: "\(fontSettingsKey)_sizeMultiplier")
        userDefaults.set(widgetAlignmentString, forKey: "\(fontSettingsKey)_alignment")
        userDefaults.set(widgetLineSpacing, forKey: "\(fontSettingsKey)_lineSpacing")
        WidgetCenter.shared.reloadAllTimelines()
    }
    
    func save() {
        if let encoded = try? JSONEncoder().encode(shortcuts) {
            userDefaults?.set(encoded, forKey: storageKey)
            WidgetCenter.shared.reloadAllTimelines()
        }
    }
    
    func addShortcut(_ item: ShortcutItem) {
        shortcuts.append(item)
    }
    
    func deleteShortcut(at offsets: IndexSet) {
        shortcuts.remove(atOffsets: offsets)
    }
    
    func updateShortcut(_ item: ShortcutItem) {
        if let index = shortcuts.firstIndex(where: { $0.id == item.id }) {
            shortcuts[index] = item
        }
    }
}
