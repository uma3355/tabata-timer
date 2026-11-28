import SwiftUI

struct TimePickerView: View {
    @Environment(\.dismiss) private var dismiss
    
    let title: String
    @Binding var seconds: Int
    let maxMinutes: Int
    
    @State private var selectedMinutes: Int = 0
    @State private var selectedSeconds: Int = 0
    
    var body: some View {
        NavigationStack {
            ZStack {
                PhaseColors.background
                    .ignoresSafeArea()
                
                VStack {
                    HStack(spacing: 0) {
                        Picker("Minutes", selection: $selectedMinutes) {
                            ForEach(0...maxMinutes, id: \.self) { min in
                                Text("\(min)")
                                    .tag(min)
                            }
                        }
                        .pickerStyle(.wheel)
                        .frame(width: 80)
                        
                        Text("min")
                            .foregroundColor(.gray)
                            .padding(.trailing, 20)
                        
                        Picker("Seconds", selection: $selectedSeconds) {
                            ForEach(0..<60, id: \.self) { sec in
                                Text(String(format: "%02d", sec))
                                    .tag(sec)
                            }
                        }
                        .pickerStyle(.wheel)
                        .frame(width: 80)
                        
                        Text("sec")
                            .foregroundColor(.gray)
                    }
                    
                    Text(formatPreview())
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .padding(.top)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text(title)
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        seconds = selectedMinutes * 60 + selectedSeconds
                        dismiss()
                    }
                    .foregroundColor(PhaseColors.accentGreen)
                    .fontWeight(.bold)
                }
            }
            .toolbarBackground(PhaseColors.background, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
        }
        .onAppear {
            selectedMinutes = seconds / 60
            selectedSeconds = seconds % 60
        }
        .presentationDetents([.medium])
    }
    
    private func formatPreview() -> String {
        let total = selectedMinutes * 60 + selectedSeconds
        return formatTimeCompact(total)
    }
}

#Preview {
    TimePickerView(title: "WORK", seconds: .constant(180), maxMinutes: 60)
}
