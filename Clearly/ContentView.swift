import SwiftUI

struct ContentView: View {
    @ObservedObject var dataManager = DataManager.shared
    @State private var showingAddSheet = false
    @State private var editingItem: ShortcutItem?
    
    var body: some View {
        NavigationView {
            ZStack {
                LinearGradient(
                    colors: [
                        Color(red: 16/255, green: 18/255, blue: 34/255),
                        Color(red: 9/255, green: 7/255, blue: 14/255)
                    ],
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
                                        .foregroundColor(.white)
                                    Text(item.urlString)
                                        .font(.caption)
                                        .foregroundColor(.white.opacity(0.65))
                                }
                                
                                Spacer()
                                
                                if item.delay > 0 {
                                    Text("\(Int(item.delay))s")
                                        .font(.caption2)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(Color.white.opacity(0.08))
                                        .cornerRadius(8)
                                        .foregroundColor(.white.opacity(0.85))
                                }
                            }
                            .contentShape(Rectangle())
                            .onTapGesture {
                                editingItem = item
                            }
                            .listRowBackground(Color.white.opacity(0.02))
                        }
                        .onDelete(perform: delete)
                    } header: {
                        Text("바로가기")
                            .foregroundColor(.white.opacity(0.7))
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
                            .foregroundColor(.white.opacity(0.9))
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingAddSheet = true
                    }) {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(.white.opacity(0.9))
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
        .preferredColorScheme(.dark)
    }
    
    func delete(at offsets: IndexSet) {
        dataManager.deleteShortcut(at: offsets)
    }
}
