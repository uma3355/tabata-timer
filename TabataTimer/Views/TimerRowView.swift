import SwiftUI

struct TimerRowView: View {
    let dotColor: SettingsDotColor
    let title: String
    let subtitle: String
    let value: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Circle()
                    .fill(dotColor.color)
                    .frame(width: 10, height: 10)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.gray)
                        .textCase(.uppercase)
                }
                
                Spacer()
                
                Text(value)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .monospacedDigit()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    ZStack {
        PhaseColors.background
            .ignoresSafeArea()
        
        VStack(spacing: 0) {
            TimerRowView(
                dotColor: .prepare,
                title: "PREPARE",
                subtitle: "Countdown before you start",
                value: ":05",
                action: {}
            )
            
            Divider().background(Color.gray.opacity(0.3))
            
            TimerRowView(
                dotColor: .work,
                title: "WORK",
                subtitle: "Do exercises for this long",
                value: "03:00",
                action: {}
            )
        }
        .background(PhaseColors.secondaryBackground)
        .cornerRadius(12)
        .padding()
    }
}
