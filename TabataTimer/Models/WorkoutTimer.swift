import Foundation
import SwiftUI
import Combine

/// Observable timer that manages workout execution with wall-clock-based timing
@MainActor
class WorkoutTimer: ObservableObject {
    @Published private(set) var isRunning = false
    @Published private(set) var currentStepIndex = 0
    @Published private(set) var secondsRemainingInPhase: Int = 0
    @Published private(set) var totalSecondsElapsed: Int = 0
    @Published private(set) var isCompleted = false
    
    private var sequence: WorkoutSequence
    private var config: WorkoutConfiguration
    
    private var timer: Timer?
    private var phaseStartTime: Date?
    private var pausedSecondsRemaining: Int?
    
    var audioManager: AudioManager?
    
    var currentStep: WorkoutStep? {
        sequence.step(at: currentStepIndex)
    }
    
    var currentPhase: WorkoutPhase {
        currentStep?.phase ?? .completed
    }
    
    var nextStep: WorkoutStep? {
        sequence.nextStep(after: currentStepIndex)
    }
    
    var remainingCounts: (roundsLeft: Int, cyclesLeft: Int, currentRound: Int, currentCycle: Int) {
        sequence.remainingCounts(at: currentStepIndex)
    }
    
    var totalRounds: Int {
        config.rounds
    }
    
    var totalCycles: Int {
        config.cycles
    }
    
    var totalSeconds: Int {
        sequence.totalSeconds
    }
    
    var totalSecondsRemaining: Int {
        max(0, totalSeconds - totalSecondsElapsed)
    }
    
    private var isInWorkPhase: Bool {
        switch currentPhase {
        case .work:
            return true
        default:
            return false
        }
    }
    
    init(config: WorkoutConfiguration) {
        self.config = config
        self.sequence = WorkoutSequence(config: config)
        self.secondsRemainingInPhase = sequence.steps.first?.durationSeconds ?? 0
    }
    
    func updateConfiguration(_ config: WorkoutConfiguration) {
        let wasRunning = isRunning
        stop()
        
        self.config = config
        self.sequence = WorkoutSequence(config: config)
        reset()
        
        if wasRunning {
            start()
        }
    }
    
    func start() {
        guard !isCompleted else { return }
        guard let currentStep = currentStep else { return }
        
        isRunning = true
        
        if let pausedRemaining = pausedSecondsRemaining {
            phaseStartTime = Date().addingTimeInterval(-Double(currentStep.durationSeconds - pausedRemaining))
            pausedSecondsRemaining = nil
            
            if isInWorkPhase {
                audioManager?.resumeWorkBeep()
            }
        } else if phaseStartTime == nil {
            phaseStartTime = Date()
            playPhaseAudio()
            
            if isInWorkPhase {
                audioManager?.startWorkBeep()
            }
        }
        
        startTimer()
    }
    
    func pause() {
        isRunning = false
        pausedSecondsRemaining = secondsRemainingInPhase
        
        if isInWorkPhase {
            audioManager?.pauseWorkBeep()
        }
        
        stopTimer()
    }
    
    func togglePlayPause() {
        if isRunning {
            pause()
        } else {
            start()
        }
    }
    
    func stop() {
        isRunning = false
        audioManager?.pauseWorkBeep()
        stopTimer()
        pausedSecondsRemaining = nil
        phaseStartTime = nil
    }
    
    func reset() {
        stop()
        currentStepIndex = 0
        isCompleted = false
        totalSecondsElapsed = 0
        secondsRemainingInPhase = sequence.steps.first?.durationSeconds ?? 0
    }
    
    private func startTimer() {
        stopTimer()
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.tick()
            }
        }
    }
    
    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    private func tick() {
        guard isRunning, let currentStep = currentStep, let startTime = phaseStartTime else { return }
        
        let elapsedInPhase = Date().timeIntervalSince(startTime)
        let remaining = currentStep.durationSeconds - Int(elapsedInPhase)
        
        let previousRemaining = secondsRemainingInPhase
        secondsRemainingInPhase = max(0, remaining)
        
        let elapsedAtStart = sequence.elapsedAtStepStart(currentStepIndex)
        totalSecondsElapsed = elapsedAtStart + min(currentStep.durationSeconds, Int(elapsedInPhase))
        
        if remaining != previousRemaining && remaining >= 1 && remaining <= 3 {
            audioManager?.playBeep()
        }
        
        if remaining <= 0 {
            advancePhase()
        }
    }
    
    private func advancePhase() {
        let wasWorkPhase = isInWorkPhase
        
        if wasWorkPhase {
            audioManager?.stopWorkBeep()
        }
        
        currentStepIndex += 1
        
        if currentStepIndex >= sequence.steps.count {
            completeWorkout()
            return
        }
        
        phaseStartTime = Date()
        secondsRemainingInPhase = sequence.steps[currentStepIndex].durationSeconds
        
        playPhaseAudio()
        
        if isInWorkPhase {
            audioManager?.startWorkBeep()
        }
    }
    
    private func playPhaseAudio() {
        guard let phase = currentStep?.phase else { return }
        audioManager?.speakPhase(phase)
    }
    
    private func completeWorkout() {
        isRunning = false
        isCompleted = true
        stopTimer()
        audioManager?.speakPhase(.completed)
    }
}
