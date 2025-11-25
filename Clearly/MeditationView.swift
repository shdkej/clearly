import SwiftUI

struct MeditationView: View {
    let url: URL
    let delay: Double
    @Binding var isPresented: Bool
    
    @State private var progress: CGFloat = 0.0
    @State private var scale: CGFloat = 0.8
    @State private var opacity: Double = 0.5
    
    var body: some View {
        ZStack {
            Color.black.edgesIgnoringSafeArea(.all)
            
            VStack {
                Spacer()
                
                ZStack {
                    Circle()
                        .fill(Color.blue.opacity(0.3))
                        .frame(width: 200, height: 200)
                        .scaleEffect(scale)
                        .opacity(opacity)
                    
                    Circle()
                        .stroke(Color.blue, lineWidth: 2)
                        .frame(width: 200, height: 200)
                        .scaleEffect(scale)
                        .opacity(opacity)
                    
                    Text("Breathe...")
                        .font(.title)
                        .foregroundColor(.white)
                        .opacity(opacity)
                }
                
                Spacer()
                
                ProgressView(value: progress, total: 1.0)
                    .progressViewStyle(LinearProgressViewStyle(tint: .blue))
                    .padding()
            }
        }
        .onAppear {
            startMeditation()
        }
    }
    
    func startMeditation() {
        // Animation loop
        withAnimation(Animation.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
            scale = 1.2
            opacity = 1.0
        }
        
        // Progress timer
        let step = 0.05
        let totalSteps = delay / step
        
        Timer.scheduledTimer(withTimeInterval: step, repeats: true) { timer in
            progress += 1.0 / totalSteps
            
            if progress >= 1.0 {
                timer.invalidate()
                openURL()
            }
        }
    }
    
    func openURL() {
        UIApplication.shared.open(url)
        isPresented = false
    }
}
