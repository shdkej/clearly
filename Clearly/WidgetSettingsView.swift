import SwiftUI

struct WidgetSettingsView: View {
    @ObservedObject var dataManager = DataManager.shared
    @Environment(\.dismiss) var dismiss
    
    let fontWeights = ["ultraLight", "thin", "light", "regular", "medium", "semibold", "bold", "heavy", "black"]
    let fontDesigns = ["default", "serif", "rounded", "monospaced"]
    let alignments = ["leading", "center", "trailing"]
    
    var body: some View {
        Form {
                Section(header: Text("폰트 설정")) {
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
                        Spacer()
                        TextField("폰트 이름 (선택사항)", text: Binding(
                            get: { dataManager.widgetFontName ?? "" },
                            set: { dataManager.widgetFontName = $0.isEmpty ? nil : $0 }
                        ))
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .frame(width: 200)
                    }
                }
                
                Section(header: Text("글자 크기")) {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("크기 배율")
                            Spacer()
                            Text("\(dataManager.widgetFontSizeMultiplier, specifier: "%.1f")x")
                                .foregroundColor(.secondary)
                        }
                        
                        Slider(value: $dataManager.widgetFontSizeMultiplier, in: 0.5...2.0, step: 0.1)
                        
                        Text("기본 크기 기준으로 조정됩니다")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                Section(header: Text("정렬")) {
                    Picker("정렬 방법", selection: $dataManager.widgetAlignmentString) {
                        ForEach(alignments, id: \.self) { alignment in
                            Text(alignmentDisplayName(alignment)).tag(alignment)
                        }
                    }
                }
                
                Section(header: Text("줄 간격")) {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("간격")
                            Spacer()
                            if dataManager.widgetLineSpacing > 0 {
                                Text("\(Int(dataManager.widgetLineSpacing))pt")
                                    .foregroundColor(.secondary)
                            } else {
                                Text("기본값")
                                    .foregroundColor(.secondary)
                            }
                        }
                        
                        Slider(value: $dataManager.widgetLineSpacing, in: 0...30, step: 1)
                        
                        Text("0으로 설정하면 위젯 크기에 따라 자동으로 조정됩니다")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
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
}

