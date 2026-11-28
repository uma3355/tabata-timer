import SwiftUI

struct RoundsView: View {
    @State private var roundCount = 0
    @State private var targetRounds = 10
    @State private var showingSettings = false
    
    var body: some View {
        ZStack {
            PhaseColors.background
                .ignoresSafeArea()
            
            VStack(spacing: 32) {
                Text("ROUND COUNTER")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .padding(.top)
                
                Spacer()
                
                ZStack {
                    Circle()
                        .stroke(PhaseColors.cooldown.opacity(0.3), lineWidth: 20)
                        .frame(width: 250, height: 250)
                    
                    Circle()
                        .trim(from: 0, to: CGFloat(roundCount) / CGFloat(targetRounds))
                        .stroke(PhaseColors.cooldown, style: StrokeStyle(lineWidth: 20, lineCap: .round))
                        .frame(width: 250, height: 250)
                        .rotationEffect(.degrees(-90))
                        .animation(.spring, value: roundCount)
                    
                    VStack(spacing: 4) {
                        Text("\(roundCount)")
                            .font(.system(size: 80, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)
                        
                        Text("of \(targetRounds)")
                            .font(.title3)
                            .foregroundColor(.gray)
                    }
                }
                
                Spacer()
                
                HStack(spacing: 24) {
                    Button(action: { 
                        if roundCount > 0 { 
                            roundCount -= 1 
                        }
                    }) {
                        Image(systemName: "minus.circle.fill")
                            .font(.system(size: 60))
                            .foregroundColor(roundCount > 0 ? PhaseColors.rest : .gray)
                    }
                    .disabled(roundCount == 0)
                    
                    Button(action: { 
                        if roundCount < targetRounds {
                            roundCount += 1
                        }
                    }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 60))
                            .foregroundColor(roundCount < targetRounds ? PhaseColors.accentGreen : .gray)
                    }
                    .disabled(roundCount >= targetRounds)
                }
                
                HStack(spacing: 32) {
                    Button(action: { roundCount = 0 }) {
                        VStack {
                            Image(systemName: "arrow.counterclockwise")
                                .font(.title2)
                            Text("Reset")
                                .font(.caption)
                        }
                        .foregroundColor(.gray)
                    }
                    
                    Button(action: { showingSettings = true }) {
                        VStack {
                            Image(systemName: "gearshape")
                                .font(.title2)
                            Text("Target")
                                .font(.caption)
                        }
                        .foregroundColor(.gray)
                    }
                }
                .padding(.bottom, 32)
            }
        }
        .sheet(isPresented: $showingSettings) {
            RoundCounterView(targetRounds: $targetRounds)
        }
    }
}

#Preview {
    RoundsView()
}
