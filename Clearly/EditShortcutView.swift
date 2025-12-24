import SwiftUI

struct EditShortcutView: View {
    @Environment(\.presentationMode) var presentationMode
    @ObservedObject var dataManager = DataManager.shared
    @Environment(\.colorScheme) private var colorScheme
    
    @State var title: String = ""
    @State var urlString: String = "https://"
    @State var colorHex: String = "0000FF"
    @State var delay: Double = 3.0
    
    var itemToEdit: ShortcutItem?
    
    var body: some View {
        NavigationView {
            ZStack {
                LinearGradient(colors: backgroundGradient, startPoint: .topLeading, endPoint: .bottomTrailing)
                    .ignoresSafeArea()
                
                Form {
                    Section(header: Text("Details").foregroundColor(secondaryText)) {
                        TextField("Title", text: $title)
                            .foregroundColor(primaryText)
                        TextField("URL", text: $urlString)
                            .keyboardType(.URL)
                            .autocapitalization(.none)
                            .foregroundColor(primaryText)
                    }
                    
                    Section(header: Text("Appearance").foregroundColor(secondaryText)) {
                        ColorPicker("Color", selection: Binding(get: {
                            Color(hex: colorHex) ?? .blue
                        }, set: { newColor in
                            colorHex = newColor.toHex() ?? "0000FF"
                        }))
                    }
                    
                    Section(header: Text("Meditation Delay").foregroundColor(secondaryText)) {
                        Stepper(value: $delay, in: 0...60, step: 1) {
                            Text("\(Int(delay)) seconds")
                                .foregroundColor(primaryText)
                        }
                    }
                }
                .scrollContentBackground(.hidden)
                .tint(accentColor)
                .listRowBackground(rowBackground)
            }
            .navigationTitle(itemToEdit == nil ? "Add Shortcut" : "Edit Shortcut")
            .navigationBarItems(
                leading: Button("Cancel") {
                    presentationMode.wrappedValue.dismiss()
                },
                trailing: Button("Save") {
                    save()
                }
                .disabled(title.isEmpty || urlString.isEmpty)
            )
            .onAppear {
                if let item = itemToEdit {
                    title = item.title
                    urlString = item.urlString
                    colorHex = item.colorHex
                    delay = item.delay
                }
            }
        }
    }
    
    func save() {
        if let item = itemToEdit {
            var updatedItem = item
            updatedItem.title = title
            updatedItem.urlString = urlString
            updatedItem.colorHex = colorHex
            updatedItem.delay = delay
            dataManager.updateShortcut(updatedItem)
        } else {
            let newItem = ShortcutItem(title: title, urlString: urlString, colorHex: colorHex, delay: delay)
            dataManager.addShortcut(newItem)
        }
        presentationMode.wrappedValue.dismiss()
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
    
    private var rowBackground: Color {
        colorScheme == .dark ? primaryText.opacity(0.02) : Color(red: 235/255, green: 232/255, blue: 226/255)
    }
    
    private var accentColor: Color {
        colorScheme == .dark ? .cyan : Color(red: 48/255, green: 116/255, blue: 143/255)
    }
}
