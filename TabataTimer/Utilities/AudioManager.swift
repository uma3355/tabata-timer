import Foundation
import AVFoundation

/// Manages audio cues for the workout timer
/// Plays voice announcements, countdown beeps, and continuous work beeps using AVAudioEngine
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
    
    @Published var workBeepEnabled: Bool = false {
        didSet {
            UserDefaults.standard.set(workBeepEnabled, forKey: StorageKeys.workBeepEnabled)
        }
    }
    
    private let synthesizer = AVSpeechSynthesizer()
    
    private var audioEngine: AVAudioEngine?
    private var playerNode: AVAudioPlayerNode?
    private var workBeepTimer: Timer?
    private var isWorkBeepActive = false
    
    override init() {
        super.init()
        
        voiceEnabled = UserDefaults.standard.object(forKey: StorageKeys.voiceEnabled) as? Bool ?? true
        beepsEnabled = UserDefaults.standard.object(forKey: StorageKeys.beepsEnabled) as? Bool ?? true
        workBeepEnabled = UserDefaults.standard.object(forKey: StorageKeys.workBeepEnabled) as? Bool ?? false
        
        configureAudioSession()
        setupAudioEngine()
    }
    
    deinit {
        stopWorkBeep()
        audioEngine?.stop()
    }
    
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
    
    private func setupAudioEngine() {
        audioEngine = AVAudioEngine()
        playerNode = AVAudioPlayerNode()
        
        guard let engine = audioEngine, let player = playerNode else { return }
        
        engine.attach(player)
        
        let format = AVAudioFormat(standardFormatWithSampleRate: 44100, channels: 1)!
        engine.connect(player, to: engine.mainMixerNode, format: format)
        
        do {
            try engine.start()
        } catch {
            print("Failed to start audio engine: \(error)")
        }
    }
    
    private func ensureEngineRunning() {
        guard let engine = audioEngine else {
            setupAudioEngine()
            return
        }
        
        if !engine.isRunning {
            do {
                try engine.start()
            } catch {
                print("Failed to restart audio engine: \(error)")
            }
        }
    }
    
    func speakPhase(_ phase: WorkoutPhase) {
        guard voiceEnabled, let cue = phase.voiceCue else { return }
        speak(cue)
    }
    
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
    
    func playBeep() {
        guard beepsEnabled else { return }
        playTone(frequency: 880, duration: 0.15, amplitude: 0.5)
    }
    
    // MARK: - Work Beep System
    
    /// Plays the distinctive START tone (rising double beep)
    func playWorkStartTone() {
        guard workBeepEnabled else { return }
        ensureEngineRunning()
        
        let buffer = generateRisingDoubleBeep()
        playBuffer(buffer)
    }
    
    /// Plays the distinctive END tone (falling low buzzer)
    func playWorkEndTone() {
        guard workBeepEnabled else { return }
        ensureEngineRunning()
        
        let buffer = generateFallingBuzzer()
        playBuffer(buffer)
    }
    
    /// Plays a single soft tick for the continuous work rhythm
    private func playWorkTick() {
        guard workBeepEnabled, isWorkBeepActive else { return }
        ensureEngineRunning()
        
        let buffer = generateSoftTick()
        playBuffer(buffer)
    }
    
    /// Starts the continuous beeping during work phase (every second)
    func startWorkBeep() {
        guard workBeepEnabled else { return }
        
        stopWorkBeep()
        isWorkBeepActive = true
        
        playWorkStartTone()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { [weak self] in
            guard let self = self, self.isWorkBeepActive else { return }
            
            self.workBeepTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
                self?.playWorkTick()
            }
        }
    }
    
    /// Stops the continuous work beeping and plays end tone
    func stopWorkBeep() {
        let wasActive = isWorkBeepActive
        isWorkBeepActive = false
        workBeepTimer?.invalidate()
        workBeepTimer = nil
        
        if wasActive && workBeepEnabled {
            playWorkEndTone()
        }
    }
    
    /// Stops the continuous work beeping without playing end tone (for pause)
    func pauseWorkBeep() {
        isWorkBeepActive = false
        workBeepTimer?.invalidate()
        workBeepTimer = nil
    }
    
    /// Resumes continuous work beeping (after pause)
    func resumeWorkBeep() {
        guard workBeepEnabled else { return }
        
        isWorkBeepActive = true
        
        workBeepTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.playWorkTick()
        }
    }
    
    // MARK: - Tone Generation
    
    private func playTone(frequency: Double, duration: Double, amplitude: Float) {
        ensureEngineRunning()
        
        let buffer = generateToneBuffer(frequency: frequency, duration: duration, amplitude: amplitude)
        playBuffer(buffer)
    }
    
    private func playBuffer(_ buffer: AVAudioPCMBuffer?) {
        guard let buffer = buffer, let player = playerNode else { return }
        
        if player.isPlaying {
            player.stop()
        }
        
        player.scheduleBuffer(buffer, at: nil, options: [], completionHandler: nil)
        player.play()
    }
    
    private func generateToneBuffer(frequency: Double, duration: Double, amplitude: Float, fadeIn: Double = 0.01, fadeOut: Double = 0.01) -> AVAudioPCMBuffer? {
        let sampleRate: Double = 44100
        let frameCount = AVAudioFrameCount(sampleRate * duration)
        
        guard let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1),
              let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else {
            return nil
        }
        
        buffer.frameLength = frameCount
        
        guard let channelData = buffer.floatChannelData?[0] else { return nil }
        
        for i in 0..<Int(frameCount) {
            let t = Double(i) / sampleRate
            
            var envelope: Double = 1.0
            if t < fadeIn {
                envelope = t / fadeIn
            } else if t > duration - fadeOut {
                envelope = (duration - t) / fadeOut
            }
            
            channelData[i] = amplitude * Float(sin(2 * .pi * frequency * t) * envelope)
        }
        
        return buffer
    }
    
    /// Rising double beep: two quick ascending tones
    private func generateRisingDoubleBeep() -> AVAudioPCMBuffer? {
        let sampleRate: Double = 44100
        let beepDuration: Double = 0.08
        let gap: Double = 0.05
        let totalDuration = beepDuration * 2 + gap
        let frameCount = AVAudioFrameCount(sampleRate * totalDuration)
        
        guard let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1),
              let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else {
            return nil
        }
        
        buffer.frameLength = frameCount
        guard let channelData = buffer.floatChannelData?[0] else { return nil }
        
        let freq1: Double = 660
        let freq2: Double = 880
        let amplitude: Float = 0.6
        
        for i in 0..<Int(frameCount) {
            let t = Double(i) / sampleRate
            var sample: Float = 0
            
            if t < beepDuration {
                let envelope = min(1.0, min(t / 0.01, (beepDuration - t) / 0.01))
                sample = amplitude * Float(sin(2 * .pi * freq1 * t) * envelope)
            } else if t >= beepDuration + gap && t < totalDuration {
                let localT = t - beepDuration - gap
                let envelope = min(1.0, min(localT / 0.01, (beepDuration - localT) / 0.01))
                sample = amplitude * Float(sin(2 * .pi * freq2 * localT) * envelope)
            }
            
            channelData[i] = sample
        }
        
        return buffer
    }
    
    /// Falling buzzer: descending tone
    private func generateFallingBuzzer() -> AVAudioPCMBuffer? {
        let sampleRate: Double = 44100
        let duration: Double = 0.3
        let frameCount = AVAudioFrameCount(sampleRate * duration)
        
        guard let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1),
              let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else {
            return nil
        }
        
        buffer.frameLength = frameCount
        guard let channelData = buffer.floatChannelData?[0] else { return nil }
        
        let startFreq: Double = 440
        let endFreq: Double = 220
        let amplitude: Float = 0.5
        
        for i in 0..<Int(frameCount) {
            let t = Double(i) / sampleRate
            let progress = t / duration
            
            let freq = startFreq + (endFreq - startFreq) * progress
            
            var envelope: Double = 1.0
            if t < 0.02 {
                envelope = t / 0.02
            } else if t > duration - 0.05 {
                envelope = (duration - t) / 0.05
            }
            
            channelData[i] = amplitude * Float(sin(2 * .pi * freq * t) * envelope)
        }
        
        return buffer
    }
    
    /// Soft tick: short, quiet, low-frequency pulse
    private func generateSoftTick() -> AVAudioPCMBuffer? {
        let sampleRate: Double = 44100
        let duration: Double = 0.06
        let frameCount = AVAudioFrameCount(sampleRate * duration)
        
        guard let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1),
              let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else {
            return nil
        }
        
        buffer.frameLength = frameCount
        guard let channelData = buffer.floatChannelData?[0] else { return nil }
        
        let frequency: Double = 440
        let amplitude: Float = 0.25
        
        for i in 0..<Int(frameCount) {
            let t = Double(i) / sampleRate
            
            let envelope = min(1.0, min(t / 0.005, (duration - t) / 0.02))
            
            channelData[i] = amplitude * Float(sin(2 * .pi * frequency * t) * envelope)
        }
        
        return buffer
    }
    
    func stop() {
        synthesizer.stopSpeaking(at: .immediate)
        pauseWorkBeep()
        playerNode?.stop()
    }
}
