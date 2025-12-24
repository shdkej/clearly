import SwiftUI

struct ContentView: View {
    @ObservedObject var dataManager = DataManager.shared
    @State private var showingAddSheet = false
    @State private var editingItem: ShortcutItem?
    @Environment(\.colorScheme) private var colorScheme
    
    var body: some View {
        NavigationView {
            ZStack {
                LinearGradient(
                    colors: backgroundGradient,
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                List {
                    Section {
                        ForEach(dataManager.shortcuts) { item in
                            HStack {
                                Circle()
                                    .fill(item.color)
                                    .frame(width: 18, height: 18)
                                    .shadow(color: item.color.opacity(0.5), radius: 6, x: 0, y: 4)
                                
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(item.title)
                                        .font(.headline)
                                        .foregroundColor(primaryText)
                                    Text(item.urlString)
                                        .font(.caption)
                                        .foregroundColor(secondaryText)
                                }
                                
                                Spacer()
                                
                                if item.delay > 0 {
                                    Text("\(Int(item.delay))s")
                                        .font(.caption2)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(badgeBackground)
                                        .cornerRadius(8)
                                        .foregroundColor(primaryText.opacity(0.85))
                                }
                            }
                            .contentShape(Rectangle())
                            .onTapGesture {
                                editingItem = item
                            }
                            .listRowBackground(rowBackground)
                        }
                        .onDelete(perform: delete)
                    } header: {
                        Text("바로가기")
                            .foregroundColor(secondaryText)
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Clearly")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    NavigationLink(destination: WidgetSettingsView()) {
                        Image(systemName: "gearshape.fill")
                            .foregroundColor(primaryText.opacity(0.9))
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingAddSheet = true
                    }) {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(primaryText.opacity(0.9))
                    }
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                EditShortcutView()
            }
            .sheet(item: $editingItem) { item in
                EditShortcutView(itemToEdit: item)
            }
        }
    }
    
    func delete(at offsets: IndexSet) {
        dataManager.deleteShortcut(at: offsets)
    }
    
    private var backgroundGradient: [Color] {
        if colorScheme == .dark {
            return [
                Color(red: 16/255, green: 18/255, blue: 34/255),
                Color(red: 9/255, green: 7/255, blue: 14/255)
            ]
        } else {
            return [
                Color(red: 240/255, green: 238/255, blue: 233/255),
                Color(red: 232/255, green: 230/255, blue: 224/255)
            ]
        }
    }
    
    private var primaryText: Color {
        colorScheme == .dark ? .white : Color(red: 46/255, green: 44/255, blue: 38/255)
    }
    
    private var secondaryText: Color {
        primaryText.opacity(0.65)
    }
    
    private var badgeBackground: Color {
        colorScheme == .dark ? primaryText.opacity(0.08) : Color(red: 226/255, green: 222/255, blue: 214/255)
    }
    
    private var rowBackground: Color {
        colorScheme == .dark ? primaryText.opacity(0.02) : Color(red: 235/255, green: 232/255, blue: 226/255)
    }
}
