import SwiftUI

struct WidgetSettingsView: View {
    @ObservedObject var dataManager = DataManager.shared
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @AppStorage("appColorScheme", store: UserDefaults(suiteName: DataManager.shared.appGroupId)) private var appColorScheme: String = "system"
    
    let fontWeights = ["ultraLight", "thin", "light", "regular", "medium", "semibold", "bold", "heavy", "black"]
    let fontDesigns = ["default", "serif", "rounded", "monospaced"]
    let alignments = ["leading", "center", "trailing"]
    
    var body: some View {
        ZStack {
            LinearGradient(colors: backgroundGradient, startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()
            
            Form {
                    Section(header: Text("테마").foregroundColor(secondaryText)) {
                        Picker("색상 모드", selection: $appColorScheme) {
                            Text("시스템").tag("system")
                            Text("라이트").tag("light")
                            Text("다크").tag("dark")
                        }
                        .pickerStyle(SegmentedPickerStyle())
                    }
                
                    Section(header: Text("폰트 설정").foregroundColor(secondaryText)) {
                        Picker("폰트 굵기", selection: $dataManager.widgetFontWeightString) {
                            ForEach(fontWeights, id: \.self) { weight in
                                Text(weightDisplayName(weight)).tag(weight)
                            }
                        }
                        
                        Picker("폰트 디자인", selection: $dataManager.widgetFontDesignString) {
                            ForEach(fontDesigns, id: \.self) { design in
                                Text(designDisplayName(design)).tag(design)
                            }
                        }
                        
                        HStack {
                            Text("커스텀 폰트")
                                .foregroundColor(primaryText)
                            Spacer()
                            TextField("폰트 이름 (선택사항)", text: Binding(
                                get: { dataManager.widgetFontName ?? "" },
                                set: { dataManager.widgetFontName = $0.isEmpty ? nil : $0 }
                            ))
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .frame(width: 200)
                            .foregroundColor(primaryText)
                        }
                    }
                    
                    Section(header: Text("글자 크기").foregroundColor(secondaryText)) {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("크기 배율")
                                    .foregroundColor(primaryText)
                                Spacer()
                                Text("\(dataManager.widgetFontSizeMultiplier, specifier: "%.1f")x")
                                    .foregroundColor(secondaryText)
                            }
                            
                            Slider(value: $dataManager.widgetFontSizeMultiplier, in: 0.5...2.0, step: 0.1)
                            
                            Text("기본 크기 기준으로 조정됩니다")
                                .font(.caption)
                                .foregroundColor(secondaryText)
                        }
                    }
                    
                    Section(header: Text("정렬").foregroundColor(secondaryText)) {
                        Picker("정렬 방법", selection: $dataManager.widgetAlignmentString) {
                            ForEach(alignments, id: \.self) { alignment in
                                Text(alignmentDisplayName(alignment)).tag(alignment)
                            }
                        }
                    }
                    
                    Section(header: Text("줄 간격").foregroundColor(secondaryText)) {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("간격")
                                    .foregroundColor(primaryText)
                                Spacer()
                                if dataManager.widgetLineSpacing > 0 {
                                    Text("\(Int(dataManager.widgetLineSpacing))pt")
                                        .foregroundColor(secondaryText)
                                } else {
                                    Text("기본값")
                                        .foregroundColor(secondaryText)
                                }
                            }
                            
                            Slider(value: $dataManager.widgetLineSpacing, in: 0...30, step: 1)
                            
                            Text("0으로 설정하면 위젯 크기에 따라 자동으로 조정됩니다")
                                .font(.caption)
                                .foregroundColor(secondaryText)
                        }
                    }
            }
            .scrollContentBackground(.hidden)
            .tint(accentColor)
            .listRowBackground(rowBackground)
        }
        .navigationTitle("위젯 설정")
        .navigationBarItems(trailing: Button("완료") {
            dismiss()
        })
    }
    
    func weightDisplayName(_ weight: String) -> String {
        switch weight {
        case "ultraLight": return "매우 얇게"
        case "thin": return "얇게"
        case "light": return "가볍게"
        case "regular": return "보통"
        case "medium": return "중간"
        case "semibold": return "세미볼드"
        case "bold": return "굵게"
        case "heavy": return "매우 굵게"
        case "black": return "검정"
        default: return weight
        }
    }
    
    func designDisplayName(_ design: String) -> String {
        switch design {
        case "default": return "기본"
        case "serif": return "세리프"
        case "rounded": return "둥근"
        case "monospaced": return "고정폭"
        default: return design
        }
    }
    
    func alignmentDisplayName(_ alignment: String) -> String {
        switch alignment {
        case "leading": return "왼쪽"
        case "center": return "가운데"
        case "trailing": return "오른쪽"
        default: return alignment
        }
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
