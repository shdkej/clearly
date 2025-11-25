import SwiftUI

struct EditShortcutView: View {
    @Environment(\.presentationMode) var presentationMode
    @ObservedObject var dataManager = DataManager.shared
    
    @State var title: String = ""
    @State var urlString: String = "https://"
    @State var colorHex: String = "0000FF"
    @State var delay: Double = 3.0
    
    var itemToEdit: ShortcutItem?
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Details")) {
                    TextField("Title", text: $title)
                    TextField("URL", text: $urlString)
                        .keyboardType(.URL)
                        .autocapitalization(.none)
                }
                
                Section(header: Text("Appearance")) {
                    ColorPicker("Color", selection: Binding(get: {
                        Color(hex: colorHex) ?? .blue
                    }, set: { newColor in
                        colorHex = newColor.toHex() ?? "0000FF"
                    }))
                }
                
                Section(header: Text("Meditation Delay")) {
                    Stepper(value: $delay, in: 0...60, step: 1) {
                        Text("\(Int(delay)) seconds")
                    }
                }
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
}
