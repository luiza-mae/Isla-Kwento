# Isla Kwento

Isla Kwento is an offline Grade 1 mathematics adventure built with Flutter and Dart. Designed for landscape mobile play, it teaches early number skills and addition up to 20 through interactive activities, illustrated objects, guided practice and assessments.

## Game features

- Eight sessions covering number recognition, counting, comparison, ordering and addition.
- Four learning themes — House Building, Toy Room, Pet Care and Cooking.
- Easy, Medium, Hard and Extreme difficulty options.
- Interactive tutorials with an animated guide and optional voice narration.
- Animated buttons and objects, drag-and-drop activities, and red or green answer feedback.
- Random-theme assessments that match the session and selected difficulty.
- Offline progress saved by learner name, session, theme and difficulty.

Learners begin with Session 1 and House Building. Completing each theme unlocks the next theme at the selected difficulty. After all four themes are complete, the assessment opens. A first-answer score of at least 75% unlocks the following session.

## Sessions

| Session | Activity |
| --- | --- |
| 1 | Listen and Find the Number |
| 2 | Count the Objects |
| 3 | Compare the Groups |
| 4 | Order the Numbers |
| 5 | Add the Groups |
| 6 | Match the Equation |
| 7 | Build the Sum |
| 8 | Solve the Story |

## Setup instructions

### Prerequisites

- Git.
- Flutter SDK with Dart. The project was verified with Flutter 3.41.7 and Dart 3.11.5.
- Android Studio or an Android SDK with an emulator or physical Android device.
- A Java 17-compatible Android build environment.

The Android project is included. The iOS folder contains a platform placeholder and would need to be configured with Flutter and Xcode on macOS for an iOS build.

### Clone and install dependencies

```bash
git clone https://github.com/luiza-mae/Isla-Kwento.git
cd Isla-Kwento
flutter doctor
flutter pub get
```

### Run the game

Start an Android emulator or connect a device with USB debugging enabled.

```bash
flutter devices
flutter run
```

Enter a learner name on the startup screen, choose Play, and open Session 1. Voice narration can be controlled in Settings. Spoken audio uses the device's text-to-speech service, subject to the voices installed on the device.

### Build an Android APK

```bash
flutter build apk --release
```

The APK is generated at `build/app/outputs/flutter-apk/app-release.apk`. The current release configuration uses debug signing for local testing.

### Validate the project

```bash
flutter analyze
flutter test
```

## Project structure

```text
isla_kwento/
├── android/           Android project and build configuration
├── ios/               iOS platform placeholder
├── assets/
│   ├── image/         Game screens, sprites, themed backgrounds and UI art
│   ├── fonts/         Bundled typography
│   └── data/          Local game resources
├── lib/
│   ├── app/           App configuration and visual theme
│   ├── game/          Problem generation, difficulty and progress logic
│   ├── screens/       Game screens, sessions, tutorials and dialogs
│   ├── services/      Local storage
│   ├── models/        Game data models
│   ├── data/          Game content configuration
│   ├── widgets/       Shared UI components
│   ├── level2/        Activity components
│   ├── level3/        Activity components and narration service
│   └── main.dart      Landscape application entry point
├── test/              Unit and widget tests
├── pubspec.yaml       Dependencies and asset registration
└── pubspec.lock       Resolved dependency versions
```

After installing the required development dependencies, the game uses its bundled assets and local storage to play offline.
