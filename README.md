# Tabata Timer

A native iOS interval/Tabata workout timer app built with SwiftUI for iOS 17+. Features configurable workout phases, voice cues, countdown beeps, continuous work rhythm beeps, and a clean dark-themed UI.

## Features

- **Configurable Tabata Timer**: Customize prepare, work, rest, rounds, cycles, rest-between-cycles, and cooldown durations
- **Audio Cues**: Voice announcements for phase changes ("Get ready", "Start", "Rest", "Cooldown", "Workout complete")
- **Countdown Beeps**: Audio beeps for the last 3 seconds of each phase
- **Work Rhythm Beep** (NEW): Optional continuous beeping during work phases with distinct tones:
  - **START**: Rising double beep (two quick ascending tones) when work begins
  - **DURING**: Soft tick every second throughout the work phase
  - **END**: Falling buzzer (descending tone) when work ends
  - Toggle visible on timer screen and in More → Sound settings
  - Uses AVAudioEngine with synthesized sine waves (plays over music, works with silent switch)
- **Keep Screen Awake**: Screen stays on during active workouts
- **Persistent Settings**: All configuration saved via UserDefaults
- **Wall-Clock Timing**: Accurate timing that doesn't drift
- **Background Audio**: Voice cues continue when screen locks (audio background mode enabled)
- **Dedicated Rest Screen**: Clear red visual indicator during rest phases
- **Completion Screen**: Celebratory screen when workout completes
- **Additional Tabs**:
  - **Rounds**: Simple round counter with configurable target
  - **Stopwatch**: Basic stopwatch with lap functionality
  - **More**: Sound settings toggles (voice/beeps/work rhythm) and app info

## Default Workout (14:05 total)

| Phase | Duration |
|-------|----------|
| Prepare | 0:05 |
| Work | 3:00 |
| Rest | 0:30 |
| Rounds | 4 |
| Cycles | 1 |
| Rest Between Cycles | 0:30 |
| Cooldown | 0:30 |

**Sequence**: Prepare → (Work → Rest) × 3 → Work → Cooldown = 5 + (180+30)×3 + 180 + 30 = 845 seconds (14:05)

> **Note**: Rest does NOT follow the final round of each cycle. This matches the 14:05 total shown in the reference screenshots.

## Installation (Free Apple ID)

### Prerequisites

- Mac with Xcode 15+ installed
- iPhone running iOS 17 or later
- Apple ID (free tier works)
- Lightning or USB-C cable to connect iPhone to Mac

### Step-by-Step Instructions

1. **Clone or download this repository**
   ```bash
   git clone https://github.com/uma3355/tabata-timer.git
   cd tabata-timer
   ```

2. **Open in Xcode**
   - Double-click `TabataTimer.xcodeproj` to open in Xcode
   - Or: `open TabataTimer.xcodeproj` from Terminal

3. **Configure Code Signing**
   - Select the **TabataTimer** project in the Navigator (left sidebar)
   - Select the **TabataTimer** target
   - Go to the **Signing & Capabilities** tab
   - Check **Automatically manage signing**
   - For **Team**, click the dropdown and select **Add an Account...**
   - Sign in with your Apple ID
   - Select your **Personal Team** (shows as "Your Name (Personal Team)")
   - Xcode will automatically generate a signing certificate

4. **Change Bundle Identifier** (Required for free accounts)
   - Still in Signing & Capabilities, find **Bundle Identifier**
   - Change `com.yourname.TabataTimer` to something unique, e.g.:
     - `com.johndoe.TabataTimer`
     - `com.myname123.TabataTimer`
   - The identifier must be globally unique across all apps

5. **Enable Developer Mode on iPhone** (iOS 16+)
   - On your iPhone, go to **Settings → Privacy & Security**
   - Scroll to bottom, tap **Developer Mode**
   - Toggle it **ON** and restart when prompted
   - After restart, tap **Turn On** when prompted

6. **Connect iPhone and Select as Destination**
   - Connect your iPhone to your Mac with a cable
   - Unlock your iPhone and **Trust** the computer if prompted
   - In Xcode's toolbar, click the device dropdown (shows "Any iOS Device" or similar)
   - Select your iPhone from the list

7. **Build and Run**
   - Click the **Play** button (▶) or press `Cmd + R`
   - First time: Xcode will register your device (may take a minute)
   - The app will install and launch on your iPhone

8. **Trust the Developer Certificate** (First time only)
   - If you see "Untrusted Developer" on your iPhone:
   - Go to **Settings → General → VPN & Device Management**
   - Tap your Apple ID email under "Developer App"
   - Tap **Trust "[your email]"**
   - Tap **Trust** again to confirm
   - Return to Home screen and tap the app icon

### Important Notes

- **7-Day Re-signing**: Free Apple ID provisioning profiles expire after 7 days. After expiration, reconnect your iPhone to your Mac and rebuild the app (Cmd + R).
- **3 App Limit**: Free accounts can have up to 3 apps installed at once.
- **Device Registration**: Each device must be registered to your account (Xcode does this automatically).

## Project Structure

```
TabataTimer/
├── TabataTimer.xcodeproj/     # Xcode project file
├── TabataTimer/               # Main app source code
│   ├── TabataTimerApp.swift   # App entry point
│   ├── ContentView.swift      # Tab bar navigation
│   ├── Info.plist             # App configuration (audio background mode)
│   ├── Assets.xcassets/       # App icons and colors
│   ├── Models/
│   │   ├── WorkoutConfiguration.swift  # Workout settings model
│   │   ├── WorkoutSequence.swift       # Phase sequence generation
│   │   └── WorkoutTimer.swift          # Timer state machine
│   ├── Views/
│   │   ├── TimerView.swift             # Main timer screen
│   │   ├── SettingsView.swift          # Edit workout settings
│   │   ├── CompletionView.swift        # Workout done screen
│   │   ├── RoundsView.swift            # Round counter tab
│   │   ├── StopwatchView.swift         # Stopwatch tab
│   │   ├── MoreView.swift              # Settings & about tab
│   │   ├── TimerRowView.swift          # Settings row component
│   │   ├── TimePickerView.swift        # Minutes/seconds picker
│   │   └── RoundCounterView.swift      # Round target picker
│   └── Utilities/
│       ├── AudioManager.swift          # Voice, beeps & work rhythm audio (AVAudioEngine)
│       └── PhaseColors.swift           # Color definitions
└── TabataTimerTests/
    └── WorkoutSequenceTests.swift      # Unit tests
```

## Running Tests

In Xcode:
- Press `Cmd + U` to run all tests
- Or: Product → Test

Tests cover:
- Total time calculation (verifies 14:05 default)
- Workout sequence generation
- Phase transitions
- Remaining counts (rounds/cycles left)
- Time formatting
- Edge cases (minimal/large workouts)

## Audio Implementation

The app uses **AVAudioEngine** with **AVAudioPlayerNode** for all generated tones:

- **Countdown beeps**: 880 Hz tone, 150ms duration
- **Work START tone**: Rising double beep (660 Hz → 880 Hz), two 80ms beeps with 50ms gap
- **Work DURING ticks**: Soft 440 Hz tick, 60ms duration, 0.25 amplitude (every second)
- **Work END tone**: Falling buzzer (440 Hz → 220 Hz), 300ms descending sweep

All tones are synthesized sine waves with envelope shaping (fade in/out) for clean sound. The audio session is configured with `.playback` category and `duckOthers`/`mixWithOthers` options, so sounds play:
- Over background music (ducking it slightly)
- With the silent switch on
- When the screen is locked (background audio mode)

## Limitations

- **No Watch App**: This is an iPhone-only app
- **No Widgets**: Basic single-app implementation
- **No CloudKit**: Settings stored locally only
- **System Speech**: Uses AVSpeechSynthesizer (no custom voice)
- **No Vibration Patterns**: Relies on audio cues only

## Troubleshooting

| Issue | Solution |
|-------|----------|
| "Untrusted Developer" | Settings → General → VPN & Device Management → Trust |
| "Could not launch" | Unlock iPhone, check cable, try again |
| "No provisioning profile" | Sign in with Apple ID in Xcode preferences |
| "App is damaged" | Delete app from iPhone, clean build (Cmd+Shift+K), rebuild |
| No sound | Check iPhone is not on silent, check in-app sound settings |
| App expired | Rebuild from Xcode (free profiles last 7 days) |
| Work beeps not playing | Enable "Work Rhythm Beep" toggle on timer screen or in More tab |

## License

This is a personal-use project. Feel free to modify for your own needs.
