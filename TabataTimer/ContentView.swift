import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            TimerView()
                .tabItem {
                    Image(systemName: "timer")
                    Text("TABATA")
                }
                .tag(0)
            
            RoundsView()
                .tabItem {
                    Image(systemName: "repeat.circle")
                    Text("ROUNDS")
                }
                .tag(1)
            
            StopwatchView()
                .tabItem {
                    Image(systemName: "stopwatch")
                    Text("STOPWATCH")
                }
                .tag(2)
            
            MoreView()
                .tabItem {
                    Image(systemName: "ellipsis")
                    Text("MORE")
                }
                .tag(3)
        }
        .tint(PhaseColors.accentGreen)
    }
}

#Preview {
    ContentView()
        .environmentObject(AudioManager())
}
