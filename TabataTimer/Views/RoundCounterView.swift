import SwiftUI

struct RoundCounterView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var targetRounds: Int
    
    var body: some View {
        NavigationStack {
            ZStack {
                PhaseColors.background
                    .ignoresSafeArea()
                
                VStack {
                    Text("Set your target number of rounds")
                        .font(.headline)
                        .foregroundColor(.gray)
                        .padding(.top, 32)
                    
                    Picker("Target Rounds", selection: $targetRounds) {
                        ForEach(1...100, id: \.self) { num in
                            Text("\(num)")
                                .tag(num)
                        }
                    }
                    .pickerStyle(.wheel)
                    
                    Spacer()
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("TARGET ROUNDS")
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(PhaseColors.accentGreen)
                    .fontWeight(.bold)
                }
            }
            .toolbarBackground(PhaseColors.background, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
        }
        .presentationDetents([.medium])
    }
}

#Preview {
    RoundCounterView(targetRounds: .constant(10))
}
