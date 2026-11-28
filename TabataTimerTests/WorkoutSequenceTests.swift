import XCTest
@testable import TabataTimer

final class WorkoutSequenceTests: XCTestCase {
    
    // MARK: - Total Time Calculation Tests
    
    func testDefaultConfigurationMatchesScreenshot() {
        let config = WorkoutConfiguration()
        
        XCTAssertEqual(config.prepareSeconds, 5, "Prepare should be 5 seconds")
        XCTAssertEqual(config.workSeconds, 180, "Work should be 180 seconds (3:00)")
        XCTAssertEqual(config.restSeconds, 30, "Rest should be 30 seconds")
        XCTAssertEqual(config.rounds, 4, "Rounds should be 4")
        XCTAssertEqual(config.cycles, 1, "Cycles should be 1")
        XCTAssertEqual(config.restBetweenCyclesSeconds, 30, "Rest between cycles should be 30 seconds")
        XCTAssertEqual(config.cooldownSeconds, 30, "Cooldown should be 30 seconds")
        
        XCTAssertEqual(config.totalSeconds, 845, "Total should be 845 seconds (14:05)")
        XCTAssertEqual(config.totalTimeFormatted, "14:05", "Formatted time should be 14:05")
    }
    
    func testTotalTimeWithSingleRound() {
        var config = WorkoutConfiguration()
        config.rounds = 1
        
        let expected = 5 + 180 + 30
        XCTAssertEqual(config.totalSeconds, expected, "Single round: prepare + work + cooldown")
    }
    
    func testTotalTimeWithMultipleCycles() {
        var config = WorkoutConfiguration()
        config.rounds = 2
        config.cycles = 2
        
        let perCycle = 180 + 30 + 180
        let total = 5 + perCycle + 30 + perCycle + 30
        XCTAssertEqual(config.totalSeconds, total, "Two cycles with rest between")
    }
    
    func testTotalTimeWithRestAfterFinalRound() {
        var config = WorkoutConfiguration()
        config.restAfterFinalRound = true
        
        let perCycle = (180 + 30) * 4
        let expected = 5 + perCycle + 30
        XCTAssertEqual(config.totalSeconds, expected, "With rest after final round")
    }
    
    func testTotalTimeWithZeroPrepare() {
        var config = WorkoutConfiguration()
        config.prepareSeconds = 0
        
        let perCycle = 180 + 30 + 180 + 30 + 180 + 30 + 180
        let expected = perCycle + 30
        XCTAssertEqual(config.totalSeconds, expected, "No prepare time")
    }
    
    func testTotalTimeWithZeroCooldown() {
        var config = WorkoutConfiguration()
        config.cooldownSeconds = 0
        
        let perCycle = 180 + 30 + 180 + 30 + 180 + 30 + 180
        let expected = 5 + perCycle
        XCTAssertEqual(config.totalSeconds, expected, "No cooldown")
    }
    
    // MARK: - Workout Sequence Generation Tests
    
    func testSequenceGenerationWithDefaultConfig() {
        let config = WorkoutConfiguration()
        let sequence = WorkoutSequence(config: config)
        
        XCTAssertEqual(sequence.steps.count, 9, "Default config should have 9 steps")
        
        XCTAssertEqual(sequence.steps[0].phase, .prepare, "First step should be prepare")
        XCTAssertEqual(sequence.steps[0].durationSeconds, 5, "Prepare should be 5 seconds")
        
        XCTAssertEqual(sequence.steps[1].phase, .work(round: 1, cycle: 1), "Second step should be work")
        XCTAssertEqual(sequence.steps[2].phase, .rest(round: 1, cycle: 1), "Third step should be rest")
        XCTAssertEqual(sequence.steps[3].phase, .work(round: 2, cycle: 1), "Fourth step should be work")
        XCTAssertEqual(sequence.steps[4].phase, .rest(round: 2, cycle: 1), "Fifth step should be rest")
        XCTAssertEqual(sequence.steps[5].phase, .work(round: 3, cycle: 1), "Sixth step should be work")
        XCTAssertEqual(sequence.steps[6].phase, .rest(round: 3, cycle: 1), "Seventh step should be rest")
        XCTAssertEqual(sequence.steps[7].phase, .work(round: 4, cycle: 1), "Eighth step should be work (final)")
        XCTAssertEqual(sequence.steps[8].phase, .cooldown, "Ninth step should be cooldown")
    }
    
    func testSequenceWithMultipleCycles() {
        var config = WorkoutConfiguration()
        config.rounds = 2
        config.cycles = 2
        
        let sequence = WorkoutSequence(config: config)
        
        var expectedSteps: [WorkoutPhase] = [.prepare]
        expectedSteps.append(.work(round: 1, cycle: 1))
        expectedSteps.append(.rest(round: 1, cycle: 1))
        expectedSteps.append(.work(round: 2, cycle: 1))
        expectedSteps.append(.restBetweenCycles(afterCycle: 1))
        expectedSteps.append(.work(round: 1, cycle: 2))
        expectedSteps.append(.rest(round: 1, cycle: 2))
        expectedSteps.append(.work(round: 2, cycle: 2))
        expectedSteps.append(.cooldown)
        
        XCTAssertEqual(sequence.steps.count, expectedSteps.count, "Should have correct number of steps")
        
        for (index, expectedPhase) in expectedSteps.enumerated() {
            XCTAssertEqual(sequence.steps[index].phase, expectedPhase, "Step \(index) should match")
        }
    }
    
    func testSequenceOmitsZeroDurationPhases() {
        var config = WorkoutConfiguration()
        config.prepareSeconds = 0
        config.cooldownSeconds = 0
        
        let sequence = WorkoutSequence(config: config)
        
        XCTAssertNotEqual(sequence.steps.first?.phase, .prepare, "Should not start with prepare")
        XCTAssertNotEqual(sequence.steps.last?.phase, .cooldown, "Should not end with cooldown")
    }
    
    func testSequenceWithRestAfterFinalRound() {
        var config = WorkoutConfiguration()
        config.rounds = 2
        config.restAfterFinalRound = true
        
        let sequence = WorkoutSequence(config: config)
        
        XCTAssertEqual(sequence.steps[4].phase, .rest(round: 2, cycle: 1), "Should have rest after final round")
        XCTAssertEqual(sequence.steps[5].phase, .cooldown, "Should end with cooldown")
    }
    
    // MARK: - Elapsed Time Calculation Tests
    
    func testElapsedAtStepStart() {
        let config = WorkoutConfiguration()
        let sequence = WorkoutSequence(config: config)
        
        XCTAssertEqual(sequence.elapsedAtStepStart(0), 0, "First step starts at 0")
        XCTAssertEqual(sequence.elapsedAtStepStart(1), 5, "Second step starts after prepare")
        XCTAssertEqual(sequence.elapsedAtStepStart(2), 5 + 180, "Third step starts after prepare + work")
    }
    
    // MARK: - Remaining Counts Tests
    
    func testRemainingCountsAtPrepare() {
        let config = WorkoutConfiguration()
        let sequence = WorkoutSequence(config: config)
        
        let counts = sequence.remainingCounts(at: 0)
        XCTAssertEqual(counts.roundsLeft, 4, "Should have 4 rounds left")
        XCTAssertEqual(counts.cyclesLeft, 1, "Should have 1 cycle left")
    }
    
    func testRemainingCountsDuringWorkout() {
        let config = WorkoutConfiguration()
        let sequence = WorkoutSequence(config: config)
        
        let counts = sequence.remainingCounts(at: 3)
        XCTAssertEqual(counts.currentRound, 2, "Should be on round 2")
        XCTAssertEqual(counts.roundsLeft, 3, "Should have 3 rounds left")
    }
    
    func testRemainingCountsAtCooldown() {
        let config = WorkoutConfiguration()
        let sequence = WorkoutSequence(config: config)
        
        let counts = sequence.remainingCounts(at: 8)
        XCTAssertEqual(counts.roundsLeft, 0, "Should have 0 rounds left")
        XCTAssertEqual(counts.cyclesLeft, 0, "Should have 0 cycles left")
    }
    
    // MARK: - Phase Properties Tests
    
    func testPhaseDisplayNames() {
        XCTAssertEqual(WorkoutPhase.prepare.displayName, "PREPARE")
        XCTAssertEqual(WorkoutPhase.work(round: 1, cycle: 1).displayName, "WORK")
        XCTAssertEqual(WorkoutPhase.rest(round: 1, cycle: 1).displayName, "REST")
        XCTAssertEqual(WorkoutPhase.restBetweenCycles(afterCycle: 1).displayName, "REST")
        XCTAssertEqual(WorkoutPhase.cooldown.displayName, "COOLDOWN")
        XCTAssertEqual(WorkoutPhase.completed.displayName, "DONE")
    }
    
    func testPhaseIsRest() {
        XCTAssertFalse(WorkoutPhase.prepare.isRestPhase)
        XCTAssertFalse(WorkoutPhase.work(round: 1, cycle: 1).isRestPhase)
        XCTAssertTrue(WorkoutPhase.rest(round: 1, cycle: 1).isRestPhase)
        XCTAssertTrue(WorkoutPhase.restBetweenCycles(afterCycle: 1).isRestPhase)
        XCTAssertFalse(WorkoutPhase.cooldown.isRestPhase)
        XCTAssertFalse(WorkoutPhase.completed.isRestPhase)
    }
    
    func testPhaseVoiceCues() {
        XCTAssertEqual(WorkoutPhase.prepare.voiceCue, "Get ready")
        XCTAssertEqual(WorkoutPhase.work(round: 1, cycle: 1).voiceCue, "Start")
        XCTAssertEqual(WorkoutPhase.rest(round: 1, cycle: 1).voiceCue, "Rest")
        XCTAssertEqual(WorkoutPhase.restBetweenCycles(afterCycle: 1).voiceCue, "Rest")
        XCTAssertEqual(WorkoutPhase.cooldown.voiceCue, "Cooldown")
        XCTAssertEqual(WorkoutPhase.completed.voiceCue, "Workout complete")
    }
    
    // MARK: - Time Formatting Tests
    
    func testFormatTime() {
        XCTAssertEqual(formatTime(0), "00:00")
        XCTAssertEqual(formatTime(5), "00:05")
        XCTAssertEqual(formatTime(65), "01:05")
        XCTAssertEqual(formatTime(845), "14:05")
        XCTAssertEqual(formatTime(3600), "1:00:00")
        XCTAssertEqual(formatTime(3665), "1:01:05")
    }
    
    func testFormatTimeCompact() {
        XCTAssertEqual(formatTimeCompact(0), ":00")
        XCTAssertEqual(formatTimeCompact(5), ":05")
        XCTAssertEqual(formatTimeCompact(30), ":30")
        XCTAssertEqual(formatTimeCompact(60), "01:00")
        XCTAssertEqual(formatTimeCompact(180), "03:00")
    }
    
    // MARK: - Edge Cases
    
    func testMinimalWorkout() {
        var config = WorkoutConfiguration()
        config.prepareSeconds = 1
        config.workSeconds = 1
        config.restSeconds = 1
        config.rounds = 1
        config.cycles = 1
        config.restBetweenCyclesSeconds = 0
        config.cooldownSeconds = 1
        
        let sequence = WorkoutSequence(config: config)
        
        XCTAssertEqual(sequence.steps.count, 3, "Minimal workout should have 3 steps")
        XCTAssertEqual(config.totalSeconds, 3, "Minimal workout should be 3 seconds")
    }
    
    func testLargeWorkout() {
        var config = WorkoutConfiguration()
        config.rounds = 20
        config.cycles = 5
        
        let sequence = WorkoutSequence(config: config)
        
        XCTAssertGreaterThan(sequence.steps.count, 100, "Large workout should have many steps")
        XCTAssertEqual(sequence.totalSeconds, config.totalSeconds, "Total seconds should match")
    }
    
    // MARK: - Storage Keys Tests
    
    func testStorageKeysExist() {
        XCTAssertEqual(StorageKeys.prepareSeconds, "prepareSeconds")
        XCTAssertEqual(StorageKeys.workSeconds, "workSeconds")
        XCTAssertEqual(StorageKeys.restSeconds, "restSeconds")
        XCTAssertEqual(StorageKeys.rounds, "rounds")
        XCTAssertEqual(StorageKeys.cycles, "cycles")
        XCTAssertEqual(StorageKeys.restBetweenCyclesSeconds, "restBetweenCyclesSeconds")
        XCTAssertEqual(StorageKeys.cooldownSeconds, "cooldownSeconds")
        XCTAssertEqual(StorageKeys.voiceEnabled, "voiceEnabled")
        XCTAssertEqual(StorageKeys.beepsEnabled, "beepsEnabled")
        XCTAssertEqual(StorageKeys.workBeepEnabled, "workBeepEnabled")
    }
    
    // MARK: - Work Phase Detection Tests
    
    func testWorkPhaseIsNotRestPhase() {
        let workPhase = WorkoutPhase.work(round: 1, cycle: 1)
        XCTAssertFalse(workPhase.isRestPhase, "Work phase should not be a rest phase")
    }
    
    func testWorkPhasesInSequence() {
        let config = WorkoutConfiguration()
        let sequence = WorkoutSequence(config: config)
        
        let workPhases = sequence.steps.filter { step in
            switch step.phase {
            case .work:
                return true
            default:
                return false
            }
        }
        
        XCTAssertEqual(workPhases.count, 4, "Default config should have 4 work phases")
    }
}
