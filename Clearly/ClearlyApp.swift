import SwiftUI

@main
struct ClearlyApp: App {
    @State private var meditationTarget: URL?
    @State private var meditationDelay: Double = 0
    @State private var isMeditating = false
    @AppStorage("appColorScheme", store: UserDefaults(suiteName: DataManager.shared.appGroupId)) private var appColorScheme: String = "system"
    
    var body: some Scene {
        WindowGroup {
            ZStack {
                ContentView()
                
                if isMeditating, let url = meditationTarget {
                    MeditationView(url: url, delay: meditationDelay, isPresented: $isMeditating)
                }
            }
            .onOpenURL { url in
                handleURL(url)
            }
            .preferredColorScheme(resolvedColorScheme)
        }
    }
    
    func handleURL(_ url: URL) {
        guard url.scheme == "clearly" else { return }
        
        // Format: clearly://open?url=...&delay=...
        
        guard let components = URLComponents(url: url, resolvingAgainstBaseURL: true),
              let queryItems = components.queryItems else { return }
        
        if let urlString = queryItems.first(where: { $0.name == "url" })?.value,
           let targetURL = URL(string: urlString) {
            
            let delayString = queryItems.first(where: { $0.name == "delay" })?.value ?? "0"
            let delay = Double(delayString) ?? 0
            
            meditationTarget = targetURL
            meditationDelay = delay
            isMeditating = true
        }
    }
    
    private var resolvedColorScheme: ColorScheme? {
        switch appColorScheme {
        case "light": return .light
        case "dark": return .dark
        default: return nil
        }
    }
}
