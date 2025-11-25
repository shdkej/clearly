import SwiftUI

struct ContentView: View {
    @ObservedObject var dataManager = DataManager.shared
    @State private var showingAddSheet = false
    @State private var editingItem: ShortcutItem?
    
    var body: some View {
        NavigationView {
            List {
                ForEach(dataManager.shortcuts) { item in
                    HStack {
                        Circle()
                            .fill(item.color)
                            .frame(width: 20, height: 20)
                        
                        VStack(alignment: .leading) {
                            Text(item.title)
                                .font(.headline)
                            Text(item.urlString)
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                        
                        Spacer()
                        
                        if item.delay > 0 {
                            Text("\(Int(item.delay))s")
                                .font(.caption)
                                .padding(4)
                                .background(Color.gray.opacity(0.2))
                                .cornerRadius(4)
                        }
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        editingItem = item
                    }
                }
                .onDelete(perform: delete)
            }
            .navigationTitle("Clearly")
            .navigationBarItems(trailing: Button(action: {
                showingAddSheet = true
            }) {
                Image(systemName: "plus")
            })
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
}
