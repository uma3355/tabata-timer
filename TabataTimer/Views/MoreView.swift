import SwiftUI

struct MoreView: View {
    @EnvironmentObject var audioManager: AudioManager
    
    var body: some View {
        ZStack {
            PhaseColors.background
                .ignoresSafeArea()
            
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text("SETTINGS")
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 24)
                        .padding(.bottom, 32)
                    
                    sectionHeader("SOUND")
                    
                    VStack(spacing: 0) {
                        Toggle(isOn: $audioManager.voiceEnabled) {
                            HStack(spacing: 12) {
                                Image(systemName: "speaker.wave.3.fill")
                                    .foregroundColor(PhaseColors.accentGreen)
                                    .frame(width: 24)
                                
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Voice Cues")
                                        .font(.body)
                                        .fontWeight(.semibold)
                                        .foregroundColor(.white)
                                    
                                    Text("Announce phase changes")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }
                            }
                        }
                        .tint(PhaseColors.accentGreen)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                        
                        Divider().background(Color.gray.opacity(0.3))
                        
                        Toggle(isOn: $audioManager.beepsEnabled) {
                            HStack(spacing: 12) {
                                Image(systemName: "bell.fill")
                                    .foregroundColor(PhaseColors.prepare)
                                    .frame(width: 24)
                                
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Countdown Beeps")
                                        .font(.body)
                                        .fontWeight(.semibold)
                                        .foregroundColor(.white)
                                    
                                    Text("Beep for last 3 seconds")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }
                            }
                        }
                        .tint(PhaseColors.accentGreen)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                    }
                    .background(PhaseColors.secondaryBackground)
                    .cornerRadius(12)
                    
                    sectionHeader("ABOUT")
                    
                    VStack(spacing: 0) {
                        infoRow(icon: "info.circle.fill", title: "Version", value: "1.0")
                        
                        Divider().background(Color.gray.opacity(0.3))
                        
                        infoRow(icon: "swift", title: "Built with", value: "SwiftUI")
                        
                        Divider().background(Color.gray.opacity(0.3))
                        
                        infoRow(icon: "iphone", title: "Requires", value: "iOS 17+")
                    }
                    .background(PhaseColors.secondaryBackground)
                    .cornerRadius(12)
                    
                    Text("Tabata Timer - A simple interval workout timer for your training sessions.")
                        .font(.caption)
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 24)
                        .padding(.horizontal)
                }
                .padding(.horizontal)
            }
        }
    }
    
    private func sectionHeader(_ title: String) -> some View {
        Text(title)
            .font(.caption)
            .fontWeight(.semibold)
            .foregroundColor(.gray)
            .padding(.top, 24)
            .padding(.bottom, 8)
            .padding(.leading, 4)
    }
    
    private func infoRow(icon: String, title: String, value: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(PhaseColors.cooldown)
                .frame(width: 24)
            
            Text(title)
                .font(.body)
                .foregroundColor(.white)
            
            Spacer()
            
            Text(value)
                .font(.body)
                .foregroundColor(.gray)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
}

#Preview {
    MoreView()
        .environmentObject(AudioManager())
}
