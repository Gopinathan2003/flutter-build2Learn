# Voice Based Expense Tracker - Flutter App

A simple Flutter mobile app that converts your voice to text using speech recognition.

## 📋 Table of Contents
1. [Prerequisites](#prerequisites)
2. [Installation & Setup](#installation--setup)
3. [Running the App](#running-the-app)
4. [Viewing the UI](#viewing-the-ui)
5. [Project Structure Explained](#project-structure-explained)
6. [Code Explanation](#code-explanation)
7. [Troubleshooting](#troubleshooting)

---

## Prerequisites

Before running this app, you need:

1. **Flutter SDK** - Download from [flutter.dev](https://flutter.dev/docs/get-started/install)
2. **Android Studio** (for Android) or **Xcode** (for iOS/Mac)
3. **A physical device** (phone/tablet) or **emulator/simulator**

### Check if Flutter is Installed

Open your terminal and run:
```bash
flutter --version
```

If Flutter is not installed, follow the official installation guide for your operating system.

---

## Installation & Setup

### Step 1: Navigate to Project Directory

```bash
cd /home/gopuu/Project/Build2Learn/vbet
```

### Step 2: Install Dependencies

Flutter uses a file called `pubspec.yaml` to manage dependencies (external packages). To install them:

```bash
flutter pub get
```

This command reads `pubspec.yaml` and downloads the required packages (like `speech_to_text`).

### Step 3: Check Connected Devices

Before running, check what devices are available:

```bash
flutter devices
```

You should see something like:
- Physical devices (if connected via USB)
- Emulators (if running)
- Chrome (for web, but this app needs microphone access)

---

## Running the App

### Option 1: Run on Physical Device (Recommended)

1. **Enable Developer Mode** on your Android phone:
   - Go to Settings → About Phone
   - Tap "Build Number" 7 times
   - Go back to Settings → Developer Options
   - Enable "USB Debugging"

2. **Connect your phone** via USB cable

3. **Run the app**:
   ```bash
   flutter run
   ```

   Flutter will automatically detect your device and install the app.

### Option 2: Run on Android Emulator

1. **Start Android Studio** and open the AVD Manager (Android Virtual Device)

2. **Create/Start an emulator**:
   - Click "Create Virtual Device"
   - Choose a device (e.g., Pixel 5)
   - Select a system image (e.g., Android 11)
   - Click "Finish" and then "Play" to start the emulator

3. **Run the app**:
   ```bash
   flutter run
   ```

### Option 3: Run on iOS Simulator (Mac only)

1. **Open Xcode** and start a simulator:
   ```bash
   open -a Simulator
   ```

2. **Run the app**:
   ```bash
   flutter run
   ```

---

## Viewing the UI

Once the app is running, you'll see:

### Main Screen Layout:
```
┌─────────────────────────────┐
│  Voice Expense Tracker      │  ← App Bar (Top)
├─────────────────────────────┤
│                             │
│         [ 🎤 ]              │  ← Large Circular Mic Button
│                             │
│      "Tap to speak"         │  ← Status Text
│                             │
│   Last Recognized Text:     │  ← (Shows after first use)
│   ┌───────────────────┐     │
│   │  Your text here   │     │
│   └───────────────────┘     │
│                             │
└─────────────────────────────┘
```

### How to Use:
1. **Tap the blue mic button** - It turns red and starts listening
2. **Speak your expense** - e.g., "I spent 50 dollars on groceries"
3. **Stop speaking** - After 3 seconds of silence, it automatically stops
4. **View results** - A popup dialog shows the recognized text
5. **See on screen** - The text also appears below the button

---

## Project Structure Explained

```
vbet/
├── lib/
│   └── main.dart          ← Main application code (all your UI and logic)
├── android/                ← Android-specific configuration
│   └── app/
│       └── src/
│           └── main/
│               └── AndroidManifest.xml  ← Android permissions
├── pubspec.yaml           ← Dependencies and project metadata
├── analysis_options.yaml  ← Code linting rules
└── README.md              ← This file
```

### Key Files:

1. **`pubspec.yaml`** - Project configuration file
   - Lists all dependencies (packages your app uses)
   - Defines app name, version, etc.

2. **`lib/main.dart`** - Your main application code
   - Contains all the UI and functionality
   - This is where you write Flutter code

3. **`AndroidManifest.xml`** - Android permissions
   - Requests microphone permission
   - Required for speech recognition

---

## Code Explanation

### 1. Entry Point (`main()` function)

```dart
void main() {
  runApp(const VoiceExpenseTrackerApp());
}
```
- This is where your app starts
- `runApp()` launches the Flutter app
- `VoiceExpenseTrackerApp` is the root widget

### 2. App Widget (`VoiceExpenseTrackerApp`)

```dart
class VoiceExpenseTrackerApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Voice Expense Tracker',
      home: const VoiceExpenseTrackerScreen(),
    );
  }
}
```
- **StatelessWidget**: A widget that doesn't change (static)
- **MaterialApp**: Sets up Material Design theme
- **home**: The first screen to show

### 3. Main Screen (`VoiceExpenseTrackerScreen`)

This is a **StatefulWidget** because it needs to:
- Track if microphone is listening (`_isListening`)
- Store recognized text (`_recognizedText`)
- Update the UI when state changes

#### Key Variables:
```dart
final stt.SpeechToText _speech = stt.SpeechToText();  // Speech recognition engine
bool _isListening = false;                             // Is mic currently active?
String _recognizedText = '';                          // Current speech being recognized
String _lastRecognizedText = '';                      // Final recognized text
```

#### Important Methods:

**`_initializeSpeech()`** - Sets up speech recognition when app starts
- Checks if speech recognition is available on device
- Sets up error handlers

**`_startListening()`** - Starts recording when mic button is tapped
- Initializes speech recognition
- Sets `_isListening = true` (turns button red)
- Listens for up to 30 seconds
- Auto-stops after 3 seconds of silence (`pauseFor`)
- Updates text in real-time (`partialResults: true`)

**`_stopListening()`** - Manually stops recording
- Stops the speech recognition
- Saves the recognized text
- Shows dialog with results

**`_showRecognizedTextDialog()`** - Shows popup with recognized text
- Uses Flutter's `AlertDialog` widget
- Displays the text that was recognized

### 4. UI Building (`build()` method)

The UI is built using Flutter widgets arranged in a **Column** (vertical layout):

1. **AppBar** - Top bar with app title
2. **Circular Mic Button** - Custom container with:
   - `GestureDetector` - Detects taps
   - `Container` - Creates the circular shape
   - Changes color: Blue (idle) → Red (listening)
   - Icon changes: `mic_none` → `mic`
3. **Status Text** - Shows "Tap to speak" or "Listening..."
4. **Recognized Text Display** - Shows the last recognized text in a styled box

### 5. Widget Types Explained

- **Scaffold**: Basic app structure (app bar + body)
- **Column**: Arranges widgets vertically
- **Container**: Customizable box (size, color, decoration)
- **Text**: Displays text
- **GestureDetector**: Detects user taps/gestures
- **AlertDialog**: Popup dialog window

---

## How Speech Recognition Works

1. **User taps mic button** → `_startListening()` is called
2. **Speech engine starts** → Listens to microphone input
3. **Real-time updates** → As you speak, `onResult` callback fires with partial text
4. **Auto-stop detection** → After 3 seconds of silence, `finalResult` is true
5. **Text saved** → Final text is stored and displayed
6. **Dialog shown** → Popup appears with recognized text

---

## Troubleshooting

### Problem: "Speech recognition is not available"
**Solution**: 
- Make sure you're on a physical device or emulator (not web)
- Check that microphone permission is granted
- Some emulators don't support microphone - use a physical device

### Problem: "No devices found"
**Solution**:
- Connect your phone via USB
- Enable USB debugging
- Run `flutter devices` to check

### Problem: App crashes on startup
**Solution**:
- Run `flutter clean`
- Run `flutter pub get`
- Make sure all dependencies are installed

### Problem: Microphone permission denied
**Solution**:
- Go to device Settings → Apps → Voice Expense Tracker → Permissions
- Enable Microphone permission

### Problem: "Command not found: flutter"
**Solution**:
- Flutter is not installed or not in PATH
- Follow Flutter installation guide for your OS

---

## Next Steps to Learn Flutter

1. **Flutter Basics**: Learn about widgets, state management
2. **Dart Language**: Understand Dart syntax (similar to Java/JavaScript)
3. **Layouts**: Learn about Row, Column, Stack, etc.
4. **State Management**: Understand StatefulWidget vs StatelessWidget
5. **Packages**: Learn to use pub.dev packages

### Recommended Resources:
- [Flutter Official Docs](https://flutter.dev/docs)
- [Flutter Cookbook](https://flutter.dev/docs/cookbook)
- [Dart Language Tour](https://dart.dev/guides/language/language-tour)

---

## Quick Commands Reference

```bash
# Check Flutter installation
flutter doctor

# Install dependencies
flutter pub get

# List available devices
flutter devices

# Run the app
flutter run

# Stop the app (press 'q' in terminal or Ctrl+C)

# Hot reload (while app is running, press 'r' in terminal)
# This updates the UI without restarting

# Hot restart (while app is running, press 'R' in terminal)
# This restarts the app with latest changes
```

---

## Summary

This app demonstrates:
- ✅ Single-screen UI design
- ✅ Speech-to-text functionality
- ✅ State management (tracking listening state)
- ✅ User interaction (tap gestures)
- ✅ Dialog popups
- ✅ Real-time UI updates
- ✅ Error handling

The code is well-commented and follows Flutter best practices. You can modify it to add features like:
- Saving expenses to a database
- Categorizing expenses
- Showing expense history
- Adding expense amounts parsing

Happy coding! 🚀

