import Foundation
import WidgetKit
import Combine
import SwiftUI

class DataManager: ObservableObject {
    static let shared = DataManager()
    
    // REPLACE WITH YOUR APP GROUP ID
    let appGroupId = "group.com.samnoh.clearly"
    let storageKey = "savedShortcuts"
    
    private var isLoading = false

    @Published var shortcuts: [ShortcutItem] = [] {
        didSet {
            if !isLoading {
                save()
            }
        }
    }
    
    private var userDefaults: UserDefaults? {
        UserDefaults(suiteName: appGroupId)
    }
    
    init() {
        load()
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
