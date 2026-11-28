import SwiftUI

struct CompletionView: View {
    let onReset: () -> Void
    
    @State private var showConfetti = false
    
    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            
            ZStack {
                Circle()
                    .fill(PhaseColors.accentGreen.opacity(0.2))
                    .frame(width: 180, height: 180)
                
                Circle()
                    .fill(PhaseColors.accentGreen.opacity(0.4))
                    .frame(width: 140, height: 140)
                
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 100))
                    .foregroundColor(PhaseColors.accentGreen)
            }
            .scaleEffect(showConfetti ? 1.0 : 0.5)
            .opacity(showConfetti ? 1.0 : 0.0)
            .animation(.spring(response: 0.6, dampingFraction: 0.7), value: showConfetti)
            
            VStack(spacing: 8) {
                Text("WORKOUT COMPLETE!")
                    .font(.title)
                    .fontWeight(.heavy)
                    .foregroundColor(.white)
                
                Text("Great job! You crushed it.")
                    .font(.headline)
                    .foregroundColor(.gray)
            }
            .opacity(showConfetti ? 1.0 : 0.0)
            .animation(.easeIn.delay(0.3), value: showConfetti)
            
            Spacer()
            
            Button(action: onReset) {
                HStack {
                    Image(systemName: "arrow.counterclockwise")
                    Text("Start Again")
                }
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(.black)
                .padding(.horizontal, 48)
                .padding(.vertical, 16)
                .background(PhaseColors.accentGreen)
                .cornerRadius(30)
            }
            .opacity(showConfetti ? 1.0 : 0.0)
            .animation(.easeIn.delay(0.5), value: showConfetti)
            
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(PhaseColors.background)
        .onAppear {
            showConfetti = true
        }
    }
}

#Preview {
    CompletionView(onReset: {})
}
