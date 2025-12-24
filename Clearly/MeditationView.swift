import SwiftUI

struct MeditationView: View {
    let url: URL
    let delay: Double
    @Binding var isPresented: Bool
    
    @Environment(\.colorScheme) private var colorScheme
    @State private var progress: CGFloat = 0.0
    @State private var scale: CGFloat = 0.8
    @State private var opacity: Double = 0.5
    @State private var timer: Timer?
    
    var body: some View {
        ZStack {
            LinearGradient(colors: backgroundGradient, startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()
            
            AngularGradient(gradient: Gradient(colors: angularOverlay), center: .center, angle: .degrees(240))
                .blur(radius: 90)
                .ignoresSafeArea()
            
            VStack(spacing: 28) {
                VStack(spacing: 8) {
                    Text("하루의 호흡")
                        .font(.system(.largeTitle, design: .serif, weight: .semibold))
                        .kerning(1)
                        .foregroundColor(textColor)
                    Text(statusText)
                        .font(.footnote)
                        .foregroundColor(textColor.opacity(0.72))
                }
                
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                gradient: Gradient(colors: [accentColor.opacity(0.25), .clear]),
                                center: .center,
                                startRadius: 10,
                                endRadius: 120
                            )
                        )
                        .frame(width: 220, height: 220)
                        .blur(radius: 28)
                    
                    Circle()
                        .fill(
                            AngularGradient(
                                gradient: Gradient(colors: [accentColor.opacity(0.8), accentSecondary.opacity(0.7), accentColor.opacity(0.8)]),
                                center: .center
                            )
                        )
                        .overlay(
                            Circle()
                                .fill(textColor.opacity(0.12))
                                .blur(radius: 18)
                        )
                        .frame(width: 160, height: 160)
                        .scaleEffect(scale)
                        .opacity(opacity)
                    
                    Text(breathCue)
                        .font(.system(.title3, design: .rounded, weight: .medium))
                        .foregroundColor(textColor.opacity(0.9))
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                        .shadow(color: accentColor.opacity(0.3), radius: 20, x: 0, y: 10)
                }
                
                VStack(spacing: 12) {
                    ProgressView(value: progress, total: 1.0)
                        .progressViewStyle(LinearProgressViewStyle(tint: accentColor))
                        .frame(maxWidth: .infinity)
                        .padding(.horizontal)
                        .tint(accentColor)
                    
                    Text(timeHint)
                        .font(.caption)
                        .foregroundColor(textColor.opacity(0.6))
                }
            }
            .padding(.horizontal, 24)
        }
        .onAppear {
            startMeditation()
        }
        .onDisappear {
            timer?.invalidate()
        }
    }
    
    func startMeditation() {
        timer?.invalidate()
        progress = 0
        scale = 0.8
        opacity = 0.5
        
        // Animation loop
        withAnimation(Animation.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
            scale = 1.2
            opacity = 1.0
        }
        
        // Progress timer
        let step = 0.05
        let totalSteps = max(clampedDelay / step, 1)
        
        timer = Timer.scheduledTimer(withTimeInterval: step, repeats: true) { timer in
            progress += 1.0 / totalSteps
            
            if progress >= 1.0 {
                timer.invalidate()
                self.timer = nil
                openURL()
            }
        }
    }
    
    func openURL() {
        UIApplication.shared.open(url, options: [:]) { _ in
            isPresented = false
        }
    }
    
    private var clampedDelay: Double {
        max(delay, 0)
    }
    
    private var statusText: String {
        if clampedDelay <= 0.05 {
            return "곧 이동합니다"
        }
        return "마음이 준비될 때까지 잠시 머물러요"
    }
    
    private var timeHint: String {
        guard clampedDelay > 0 else { return "바로 연결돼요" }
        let remaining = max(clampedDelay - Double(progress) * clampedDelay, 0)
        let seconds = max(Int(ceil(remaining)), 0)
        return seconds > 0 ? "약 \(seconds)초 뒤에 열립니다" : "곧 열립니다"
    }
    
    private var breathCue: String {
        if progress < 0.33 {
            return "들이쉬기"
        } else if progress < 0.66 {
            return "머무르기"
        } else if progress < 1 {
            return "내쉬기"
        } else {
            return "이동 중"
        }
    }
    
    private var backgroundGradient: [Color] {
        if colorScheme == .dark {
            return [
                Color(red: 19/255, green: 22/255, blue: 40/255),
                Color(red: 11/255, green: 7/255, blue: 19/255)
            ]
        } else {
            return [
                Color(red: 240/255, green: 238/255, blue: 233/255),
                Color(red: 232/255, green: 230/255, blue: 224/255)
            ]
        }
    }
    
    private var angularOverlay: [Color] {
        if colorScheme == .dark {
            return [.purple.opacity(0.35), .blue.opacity(0.2), .clear]
        } else {
            return [accentColor.opacity(0.25), accentSecondary.opacity(0.2), .clear]
        }
    }
    
    private var textColor: Color {
        colorScheme == .dark ? .white : Color(red: 46/255, green: 44/255, blue: 38/255)
    }
    
    private var accentColor: Color {
        colorScheme == .dark ? Color.cyan : Color(red: 100/255, green: 170/255, blue: 190/255)
    }
    
    private var accentSecondary: Color {
        colorScheme == .dark ? Color.purple : Color(red: 215/255, green: 180/255, blue: 135/255)
    }
}
