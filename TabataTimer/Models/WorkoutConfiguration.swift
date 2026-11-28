import Foundation
import SwiftUI

/// Configuration for a Tabata/interval workout with all timing parameters
struct WorkoutConfiguration: Codable, Equatable {
    var prepareSeconds: Int = 5
    var workSeconds: Int = 180        // 3:00
    var restSeconds: Int = 30
    var rounds: Int = 4
    var cycles: Int = 1
    var restBetweenCyclesSeconds: Int = 30
    var cooldownSeconds: Int = 30
    
    /// Whether rest follows the final round of each cycle
    /// Set to false to match the 14:05 total from the screenshot
    var restAfterFinalRound: Bool = false
    
    /// Total workout duration in seconds
    /// 
    /// Sequence: prepare -> (work -> rest) x rounds -> rest-between-cycles -> next cycle ... -> cooldown
    /// With restAfterFinalRound = false and defaults:
    /// - Prepare: 5s
    /// - Per cycle: (180 + 30) * 3 + 180 = 810s (3 work-rest pairs + final work without rest)
    /// - Rest between cycles: 0 (only 1 cycle)
    /// - Cooldown: 30s
    /// Total: 5 + 810 + 30 = 845s = 14:05 ✓
    var totalSeconds: Int {
        var total = prepareSeconds
        
        for cycleIndex in 0..<cycles {
            for roundIndex in 0..<rounds {
                total += workSeconds
                
                let isFinalRound = roundIndex == rounds - 1
                let shouldAddRest = !isFinalRound || restAfterFinalRound
                if shouldAddRest {
                    total += restSeconds
                }
            }
            
            let isFinalCycle = cycleIndex == cycles - 1
            if !isFinalCycle {
                total += restBetweenCyclesSeconds
            }
        }
        
        total += cooldownSeconds
        return total
    }
    
    /// Formatted total time string (e.g., "14:05")
    var totalTimeFormatted: String {
        formatTime(totalSeconds)
    }
}

/// Formats seconds into MM:SS or H:MM:SS format
func formatTime(_ seconds: Int) -> String {
    let hours = seconds / 3600
    let minutes = (seconds % 3600) / 60
    let secs = seconds % 60
    
    if hours > 0 {
        return String(format: "%d:%02d:%02d", hours, minutes, secs)
    } else {
        return String(format: "%02d:%02d", minutes, secs)
    }
}

/// Formats seconds into a compact display (e.g., ":05" for 5 seconds, "03:00" for 180 seconds)
func formatTimeCompact(_ seconds: Int) -> String {
    let minutes = seconds / 60
    let secs = seconds % 60
    
    if minutes == 0 {
        return String(format: ":%02d", secs)
    } else {
        return String(format: "%02d:%02d", minutes, secs)
    }
}

/// Keys for UserDefaults/AppStorage persistence
enum StorageKeys {
    static let prepareSeconds = "prepareSeconds"
    static let workSeconds = "workSeconds"
    static let restSeconds = "restSeconds"
    static let rounds = "rounds"
    static let cycles = "cycles"
    static let restBetweenCyclesSeconds = "restBetweenCyclesSeconds"
    static let cooldownSeconds = "cooldownSeconds"
    static let voiceEnabled = "voiceEnabled"
    static let beepsEnabled = "beepsEnabled"
    static let workBeepEnabled = "workBeepEnabled"
}
