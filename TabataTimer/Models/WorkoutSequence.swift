import Foundation

/// Represents a phase/interval in the workout
enum WorkoutPhase: Equatable, Hashable {
    case prepare
    case work(round: Int, cycle: Int)
    case rest(round: Int, cycle: Int)
    case restBetweenCycles(afterCycle: Int)
    case cooldown
    case completed
    
    var displayName: String {
        switch self {
        case .prepare:
            return "PREPARE"
        case .work:
            return "WORK"
        case .rest:
            return "REST"
        case .restBetweenCycles:
            return "REST"
        case .cooldown:
            return "COOLDOWN"
        case .completed:
            return "DONE"
        }
    }
    
    var isRestPhase: Bool {
        switch self {
        case .rest, .restBetweenCycles:
            return true
        default:
            return false
        }
    }
    
    var voiceCue: String? {
        switch self {
        case .prepare:
            return "Get ready"
        case .work:
            return "Start"
        case .rest, .restBetweenCycles:
            return "Rest"
        case .cooldown:
            return "Cooldown"
        case .completed:
            return "Workout complete"
        }
    }
}

/// Represents a single step in the workout sequence with its duration
struct WorkoutStep: Equatable {
    let phase: WorkoutPhase
    let durationSeconds: Int
    
    var displayDuration: String {
        formatTime(durationSeconds)
    }
}

/// Generates the complete sequence of workout steps from a configuration
struct WorkoutSequence {
    let steps: [WorkoutStep]
    let totalSeconds: Int
    
    init(config: WorkoutConfiguration) {
        var steps: [WorkoutStep] = []
        
        if config.prepareSeconds > 0 {
            steps.append(WorkoutStep(phase: .prepare, durationSeconds: config.prepareSeconds))
        }
        
        for cycleIndex in 0..<config.cycles {
            for roundIndex in 0..<config.rounds {
                let cycle = cycleIndex + 1
                let round = roundIndex + 1
                
                if config.workSeconds > 0 {
                    steps.append(WorkoutStep(phase: .work(round: round, cycle: cycle), durationSeconds: config.workSeconds))
                }
                
                let isFinalRound = roundIndex == config.rounds - 1
                let shouldAddRest = !isFinalRound || config.restAfterFinalRound
                if shouldAddRest && config.restSeconds > 0 {
                    steps.append(WorkoutStep(phase: .rest(round: round, cycle: cycle), durationSeconds: config.restSeconds))
                }
            }
            
            let isFinalCycle = cycleIndex == config.cycles - 1
            if !isFinalCycle && config.restBetweenCyclesSeconds > 0 {
                steps.append(WorkoutStep(phase: .restBetweenCycles(afterCycle: cycleIndex + 1), durationSeconds: config.restBetweenCyclesSeconds))
            }
        }
        
        if config.cooldownSeconds > 0 {
            steps.append(WorkoutStep(phase: .cooldown, durationSeconds: config.cooldownSeconds))
        }
        
        self.steps = steps
        self.totalSeconds = config.totalSeconds
    }
    
    /// Returns the step at a given index, or nil if out of bounds
    func step(at index: Int) -> WorkoutStep? {
        guard index >= 0 && index < steps.count else { return nil }
        return steps[index]
    }
    
    /// Returns the next step preview, or nil if at the end
    func nextStep(after index: Int) -> WorkoutStep? {
        step(at: index + 1)
    }
    
    /// Computes elapsed seconds at the start of a given step index
    func elapsedAtStepStart(_ index: Int) -> Int {
        guard index > 0 else { return 0 }
        return steps.prefix(index).reduce(0) { $0 + $1.durationSeconds }
    }
    
    /// Computes remaining rounds and cycles at a given step
    func remainingCounts(at index: Int) -> (roundsLeft: Int, cyclesLeft: Int, currentRound: Int, currentCycle: Int) {
        guard let step = step(at: index) else {
            return (0, 0, 0, 0)
        }
        
        var currentRound = 1
        var currentCycle = 1
        var totalRounds = 0
        var totalCycles = 0
        
        for s in steps {
            switch s.phase {
            case .work(let round, let cycle):
                totalRounds = max(totalRounds, round)
                totalCycles = max(totalCycles, cycle)
            default:
                break
            }
        }
        
        switch step.phase {
        case .prepare:
            return (totalRounds, totalCycles, 1, 1)
        case .work(let round, let cycle), .rest(let round, let cycle):
            currentRound = round
            currentCycle = cycle
            let roundsLeftInCycle = totalRounds - round + 1
            let cyclesLeft = totalCycles - cycle + 1
            return (roundsLeftInCycle, cyclesLeft, round, cycle)
        case .restBetweenCycles(let afterCycle):
            let cyclesLeft = totalCycles - afterCycle
            return (totalRounds, cyclesLeft, 1, afterCycle + 1)
        case .cooldown:
            return (0, 0, totalRounds, totalCycles)
        case .completed:
            return (0, 0, totalRounds, totalCycles)
        }
    }
}
