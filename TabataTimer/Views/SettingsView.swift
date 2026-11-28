import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    
    @Binding var prepareSeconds: Int
    @Binding var workSeconds: Int
    @Binding var restSeconds: Int
    @Binding var rounds: Int
    @Binding var cycles: Int
    @Binding var restBetweenCyclesSeconds: Int
    @Binding var cooldownSeconds: Int
    
    @State private var editingField: EditingField?
    
    private enum EditingField: Identifiable {
        case prepare, work, rest, rounds, cycles, restBetweenCycles, cooldown
        
        var id: Self { self }
    }
    
    private var config: WorkoutConfiguration {
        WorkoutConfiguration(
            prepareSeconds: prepareSeconds,
            workSeconds: workSeconds,
            restSeconds: restSeconds,
            rounds: rounds,
            cycles: cycles,
            restBetweenCyclesSeconds: restBetweenCyclesSeconds,
            cooldownSeconds: cooldownSeconds
        )
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                PhaseColors.background
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        sectionHeader("INTERVALS")
                        
                        settingsGroup
                    }
                    .padding(.horizontal)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("CANCEL") {
                        dismiss()
                    }
                    .foregroundColor(.gray)
                    .fontWeight(.semibold)
                }
                
                ToolbarItem(placement: .principal) {
                    Text("TABATA")
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("SAVE") {
                        dismiss()
                    }
                    .foregroundColor(PhaseColors.accentGreen)
                    .fontWeight(.bold)
                }
            }
            .toolbarBackground(PhaseColors.background, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
        }
        .sheet(item: $editingField) { field in
            editorSheet(for: field)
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
    
    private var settingsGroup: some View {
        VStack(spacing: 0) {
            TimerRowView(
                dotColor: .prepare,
                title: "PREPARE",
                subtitle: "Countdown before you start",
                value: formatTimeCompact(prepareSeconds),
                action: { editingField = .prepare }
            )
            
            Divider().background(Color.gray.opacity(0.3))
            
            TimerRowView(
                dotColor: .work,
                title: "WORK",
                subtitle: "Do exercises for this long",
                value: formatTimeCompact(workSeconds),
                action: { editingField = .work }
            )
            
            Divider().background(Color.gray.opacity(0.3))
            
            TimerRowView(
                dotColor: .rest,
                title: "REST",
                subtitle: "Rest for this long",
                value: formatTimeCompact(restSeconds),
                action: { editingField = .rest }
            )
            
            Divider().background(Color.gray.opacity(0.3))
            
            TimerRowView(
                dotColor: .rounds,
                title: "ROUNDS",
                subtitle: "One round is work + rest",
                value: "\(rounds)",
                action: { editingField = .rounds }
            )
            
            Divider().background(Color.gray.opacity(0.3))
            
            TimerRowView(
                dotColor: .cycles,
                title: "CYCLES",
                subtitle: "One cycle is \(rounds) rounds",
                value: "\(cycles)",
                action: { editingField = .cycles }
            )
            
            Divider().background(Color.gray.opacity(0.3))
            
            TimerRowView(
                dotColor: .restBetweenCycles,
                title: "REST BETWEEN CYCLES",
                subtitle: "Recovery interval",
                value: formatTimeCompact(restBetweenCyclesSeconds),
                action: { editingField = .restBetweenCycles }
            )
            
            Divider().background(Color.gray.opacity(0.3))
            
            TimerRowView(
                dotColor: .cooldown,
                title: "COOLDOWN",
                subtitle: "Cooldown after workout",
                value: formatTimeCompact(cooldownSeconds),
                action: { editingField = .cooldown }
            )
        }
        .background(PhaseColors.secondaryBackground)
        .cornerRadius(12)
    }
    
    @ViewBuilder
    private func editorSheet(for field: EditingField) -> some View {
        switch field {
        case .prepare:
            TimePickerView(title: "PREPARE", seconds: $prepareSeconds, maxMinutes: 10)
        case .work:
            TimePickerView(title: "WORK", seconds: $workSeconds, maxMinutes: 60)
        case .rest:
            TimePickerView(title: "REST", seconds: $restSeconds, maxMinutes: 10)
        case .rounds:
            CountPickerView(title: "ROUNDS", value: $rounds, range: 1...99)
        case .cycles:
            CountPickerView(title: "CYCLES", value: $cycles, range: 1...99)
        case .restBetweenCycles:
            TimePickerView(title: "REST BETWEEN CYCLES", seconds: $restBetweenCyclesSeconds, maxMinutes: 10)
        case .cooldown:
            TimePickerView(title: "COOLDOWN", seconds: $cooldownSeconds, maxMinutes: 10)
        }
    }
}

struct CountPickerView: View {
    @Environment(\.dismiss) private var dismiss
    
    let title: String
    @Binding var value: Int
    let range: ClosedRange<Int>
    
    var body: some View {
        NavigationStack {
            ZStack {
                PhaseColors.background
                    .ignoresSafeArea()
                
                Picker(title, selection: $value) {
                    ForEach(range, id: \.self) { num in
                        Text("\(num)")
                            .tag(num)
                            .foregroundColor(.white)
                    }
                }
                .pickerStyle(.wheel)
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
    SettingsView(
        prepareSeconds: .constant(5),
        workSeconds: .constant(180),
        restSeconds: .constant(30),
        rounds: .constant(4),
        cycles: .constant(1),
        restBetweenCyclesSeconds: .constant(30),
        cooldownSeconds: .constant(30)
    )
}
