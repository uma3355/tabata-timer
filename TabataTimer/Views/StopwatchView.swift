import SwiftUI

struct StopwatchView: View {
    @State private var elapsedTime: TimeInterval = 0
    @State private var isRunning = false
    @State private var timer: Timer?
    @State private var startTime: Date?
    @State private var pausedTime: TimeInterval = 0
    @State private var laps: [TimeInterval] = []
    
    var body: some View {
        ZStack {
            PhaseColors.background
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                Text("STOPWATCH")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .padding(.top)
                
                Spacer()
                
                Text(formatStopwatchTime(elapsedTime))
                    .font(.system(size: 72, weight: .bold, design: .monospaced))
                    .foregroundColor(.white)
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
                    .padding(.horizontal)
                
                HStack(spacing: 48) {
                    Button(action: {
                        if isRunning {
                            addLap()
                        } else {
                            reset()
                        }
                    }) {
                        ZStack {
                            Circle()
                                .fill(PhaseColors.secondaryBackground)
                                .frame(width: 80, height: 80)
                            
                            Text(isRunning ? "Lap" : "Reset")
                                .font(.headline)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                        }
                    }
                    
                    Button(action: toggleTimer) {
                        ZStack {
                            Circle()
                                .fill(isRunning ? PhaseColors.rest : PhaseColors.accentGreen)
                                .frame(width: 80, height: 80)
                            
                            Text(isRunning ? "Stop" : "Start")
                                .font(.headline)
                                .fontWeight(.bold)
                                .foregroundColor(isRunning ? .white : .black)
                        }
                    }
                }
                
                if !laps.isEmpty {
                    ScrollView {
                        VStack(spacing: 0) {
                            ForEach(Array(laps.enumerated().reversed()), id: \.offset) { index, lapTime in
                                HStack {
                                    Text("Lap \(index + 1)")
                                        .font(.body)
                                        .foregroundColor(.gray)
                                    
                                    Spacer()
                                    
                                    Text(formatStopwatchTime(lapTime))
                                        .font(.body)
                                        .fontWeight(.semibold)
                                        .foregroundColor(.white)
                                        .monospacedDigit()
                                }
                                .padding(.vertical, 12)
                                .padding(.horizontal, 16)
                                
                                if index > 0 {
                                    Divider().background(Color.gray.opacity(0.3))
                                }
                            }
                        }
                        .background(PhaseColors.secondaryBackground)
                        .cornerRadius(12)
                        .padding(.horizontal)
                    }
                    .frame(maxHeight: 200)
                }
                
                Spacer()
            }
        }
    }
    
    private func toggleTimer() {
        if isRunning {
            pauseTimer()
        } else {
            startTimer()
        }
    }
    
    private func startTimer() {
        isRunning = true
        startTime = Date()
        
        timer = Timer.scheduledTimer(withTimeInterval: 0.01, repeats: true) { _ in
            if let start = startTime {
                elapsedTime = pausedTime + Date().timeIntervalSince(start)
            }
        }
    }
    
    private func pauseTimer() {
        isRunning = false
        pausedTime = elapsedTime
        timer?.invalidate()
        timer = nil
        startTime = nil
    }
    
    private func reset() {
        isRunning = false
        timer?.invalidate()
        timer = nil
        elapsedTime = 0
        pausedTime = 0
        startTime = nil
        laps.removeAll()
    }
    
    private func addLap() {
        laps.append(elapsedTime)
    }
    
    private func formatStopwatchTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        let hundredths = Int((time.truncatingRemainder(dividingBy: 1)) * 100)
        return String(format: "%02d:%02d.%02d", minutes, seconds, hundredths)
    }
}

#Preview {
    StopwatchView()
}
