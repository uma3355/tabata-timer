import Foundation
import AVFoundation

/// Manages audio cues for the workout timer
/// Plays voice announcements and countdown beeps
class AudioManager: NSObject, ObservableObject {
    @Published var voiceEnabled: Bool = true {
        didSet {
            UserDefaults.standard.set(voiceEnabled, forKey: StorageKeys.voiceEnabled)
        }
    }
    
    @Published var beepsEnabled: Bool = true {
        didSet {
            UserDefaults.standard.set(beepsEnabled, forKey: StorageKeys.beepsEnabled)
        }
    }
    
    private let synthesizer = AVSpeechSynthesizer()
    private var audioPlayer: AVAudioPlayer?
    
    override init() {
        super.init()
        
        voiceEnabled = UserDefaults.standard.object(forKey: StorageKeys.voiceEnabled) as? Bool ?? true
        beepsEnabled = UserDefaults.standard.object(forKey: StorageKeys.beepsEnabled) as? Bool ?? true
        
        configureAudioSession()
    }
    
    /// Configures audio session to play over music and with silent switch on
    func configureAudioSession() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(
                .playback,
                mode: .default,
                options: [.duckOthers, .mixWithOthers]
            )
            try session.setActive(true)
        } catch {
            print("Failed to configure audio session: \(error)")
        }
    }
    
    /// Speaks the voice cue for a workout phase
    func speakPhase(_ phase: WorkoutPhase) {
        guard voiceEnabled, let cue = phase.voiceCue else { return }
        speak(cue)
    }
    
    /// Speaks arbitrary text
    func speak(_ text: String) {
        guard voiceEnabled else { return }
        
        synthesizer.stopSpeaking(at: .immediate)
        
        let utterance = AVSpeechUtterance(string: text)
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate
        utterance.pitchMultiplier = 1.0
        utterance.volume = 1.0
        
        if let voice = AVSpeechSynthesisVoice(language: "en-US") {
            utterance.voice = voice
        }
        
        synthesizer.speak(utterance)
    }
    
    /// Plays a short beep sound for countdown
    func playBeep() {
        guard beepsEnabled else { return }
        
        generateAndPlayBeep()
    }
    
    /// Generates and plays a simple beep tone
    private func generateAndPlayBeep() {
        let sampleRate: Double = 44100
        let frequency: Double = 880
        let duration: Double = 0.15
        let amplitude: Float = 0.5
        
        let frameCount = Int(sampleRate * duration)
        var audioData = [Float](repeating: 0, count: frameCount)
        
        for i in 0..<frameCount {
            let t = Double(i) / sampleRate
            let envelope = min(1.0, min(t / 0.01, (duration - t) / 0.01))
            audioData[i] = amplitude * Float(sin(2 * .pi * frequency * t) * envelope)
        }
        
        var format = AudioStreamBasicDescription(
            mSampleRate: sampleRate,
            mFormatID: kAudioFormatLinearPCM,
            mFormatFlags: kAudioFormatFlagIsFloat | kAudioFormatFlagIsPacked,
            mBytesPerPacket: 4,
            mFramesPerPacket: 1,
            mBytesPerFrame: 4,
            mChannelsPerFrame: 1,
            mBitsPerChannel: 32,
            mReserved: 0
        )
        
        var buffer: CMBlockBuffer?
        let dataSize = frameCount * MemoryLayout<Float>.size
        
        audioData.withUnsafeMutableBufferPointer { ptr in
            CMBlockBufferCreateWithMemoryBlock(
                allocator: kCFAllocatorDefault,
                memoryBlock: ptr.baseAddress,
                blockLength: dataSize,
                blockAllocator: kCFAllocatorNull,
                customBlockSource: nil,
                offsetToData: 0,
                dataLength: dataSize,
                flags: 0,
                blockBufferOut: &buffer
            )
        }
        
        AudioServicesPlaySystemSound(1057)
    }
    
    /// Stops any currently playing audio
    func stop() {
        synthesizer.stopSpeaking(at: .immediate)
        audioPlayer?.stop()
    }
}
