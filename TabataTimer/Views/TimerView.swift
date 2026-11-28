import SwiftUI
import UIKit

struct TimerView: View {
    @EnvironmentObject var audioManager: AudioManager
    
    @AppStorage(StorageKeys.prepareSeconds) private var prepareSeconds = 5
    @AppStorage(StorageKeys.workSeconds) private var workSeconds = 180
    @AppStorage(StorageKeys.restSeconds) private var restSeconds = 30
    @AppStorage(StorageKeys.rounds) private var rounds = 4
    @AppStorage(StorageKeys.cycles) private var cycles = 1
    @AppStorage(StorageKeys.restBetweenCyclesSeconds) private var restBetweenCyclesSeconds = 30
    @AppStorage(StorageKeys.cooldownSeconds) private var cooldownSeconds = 30
    
    @StateObject private var timer = WorkoutTimer(config: WorkoutConfiguration())
    @State private var showingSettings = false
    
    private var config: WorkoutConfiguration {
        WorkoutConfiguration(
            prepareSeconds: prepareSeconds,
            workSeconds: workSeconds,
            restSeconds: restSeconds,
            rounds: rounds,
            cycles: cycles,
            restBetweenCyclesSeconds: restBetweenCyclesSeconds,
            cooldownSeconds: cooldownSeconds
        )
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                PhaseColors.background
                    .ignoresSafeArea()
                
                if timer.isCompleted {
                    CompletionView(onReset: {
                        timer.reset()
                    })
                } else {
                    VStack(spacing: 0) {
                        headerView
                        
                        Spacer(minLength: 0)
                        
                        currentPhaseView(geometry: geometry)
                        
                        if let nextStep = timer.nextStep {
                            nextPhasePreview(step: nextStep)
                        }
                        
                        Spacer(minLength: 0)
                        
                        workBeepToggle
                        
                        controlsView
                    }
                }
            }
        }
        .onAppear {
            timer.audioManager = audioManager
            timer.updateConfiguration(config)
        }
        .onChange(of: config) { _, newConfig in
            timer.updateConfiguration(newConfig)
        }
        .onChange(of: timer.isRunning) { _, isRunning in
            UIApplication.shared.isIdleTimerDisabled = isRunning
        }
        .sheet(isPresented: $showingSettings) {
            SettingsView(
                prepareSeconds: $prepareSeconds,
                workSeconds: $workSeconds,
                restSeconds: $restSeconds,
                rounds: $rounds,
                cycles: $cycles,
                restBetweenCyclesSeconds: $restBetweenCyclesSeconds,
                cooldownSeconds: $cooldownSeconds
            )
        }
    }
    
    private var headerView: some View {
        HStack {
            Button(action: { showingSettings = true }) {
                Image(systemName: "gearshape.fill")
                    .font(.title2)
                    .foregroundColor(.gray)
            }
            .padding()
            
            Spacer()
            
            VStack(spacing: 2) {
                Text("TABATA")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Text(formatTime(timer.totalSecondsRemaining))
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(PhaseColors.prepare)
            }
            
            Spacer()
            
            Button(action: { timer.reset() }) {
                Image(systemName: "arrow.counterclockwise.circle")
                    .font(.title2)
                    .foregroundColor(.gray)
            }
            .padding()
        }
        .padding(.horizontal)
    }
    
    private func currentPhaseView(geometry: GeometryProxy) -> some View {
        let phase = timer.currentPhase
        let isRest = phase.isRestPhase
        
        return VStack(spacing: 8) {
            Text(phase.displayName)
                .font(.system(size: 32, weight: .bold, design: .default))
                .tracking(2)
            
            Text(formatTime(timer.secondsRemainingInPhase))
                .font(.system(size: isRest ? 100 : 120, weight: .heavy, design: .rounded))
                .minimumScaleFactor(0.5)
                .lineLimit(1)
            
            if isRest {
                Text("Take a break")
                    .font(.title3)
                    .fontWeight(.medium)
                    .opacity(0.8)
            }
        }
        .foregroundColor(phase.textColor)
        .frame(maxWidth: .infinity)
        .frame(height: geometry.size.height * 0.35)
        .background(phase.color)
        .cornerRadius(20)
        .padding(.horizontal)
    }
    
    private func nextPhasePreview(step: WorkoutStep) -> some View {
        HStack {
            Text(step.phase.displayName)
                .font(.headline)
                .fontWeight(.bold)
            
            Text(step.displayDuration)
                .font(.headline)
                .fontWeight(.semibold)
        }
        .foregroundColor(step.phase.textColor)
        .padding(.horizontal, 24)
        .padding(.vertical, 12)
        .background(step.phase.color.opacity(0.8))
        .cornerRadius(12)
        .padding(.top, 12)
    }
    
    private var workBeepToggle: some View {
        HStack(spacing: 8) {
            Image(systemName: audioManager.workBeepEnabled ? "metronome.fill" : "metronome")
                .font(.caption)
                .foregroundColor(audioManager.workBeepEnabled ? PhaseColors.accentGreen : .gray)
            
            Text("Work Beep")
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(.gray)
            
            Toggle("", isOn: $audioManager.workBeepEnabled)
                .labelsHidden()
                .scaleEffect(0.8)
                .tint(PhaseColors.accentGreen)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(PhaseColors.secondaryBackground)
        .cornerRadius(20)
        .padding(.top, 8)
    }
    
    private var controlsView: some View {
        HStack(alignment: .center) {
            VStack(spacing: 4) {
                Text("\(timer.remainingCounts.roundsLeft)")
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .foregroundColor(PhaseColors.cooldown)
                
                Text("ROUNDS LEFT")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.gray)
            }
            .frame(maxWidth: .infinity)
            
            Button(action: { timer.togglePlayPause() }) {
                ZStack {
                    Circle()
                        .fill(PhaseColors.prepare)
                        .frame(width: 80, height: 80)
                    
                    if timer.isRunning {
                        Image(systemName: "pause.fill")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.black)
                    } else {
                        Image(systemName: "play.fill")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.black)
                            .offset(x: 3)
                    }
                }
            }
            .overlay(alignment: .bottom) {
                Text(timer.isRunning ? "PAUSE" : "START")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.gray)
                    .offset(y: 24)
            }
            
            VStack(spacing: 4) {
                Text("\(timer.remainingCounts.cyclesLeft)")
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .foregroundColor(PhaseColors.prepare)
                
                Text("CYCLES LEFT")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.gray)
            }
            .frame(maxWidth: .infinity)
        }
        .padding(.horizontal)
        .padding(.bottom, 32)
        .padding(.top, 24)
    }
}

#Preview {
    TimerView()
        .environmentObject(AudioManager())
}
