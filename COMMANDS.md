# 🚀 SafeJourney - Quick Commands

## Initial Setup

```bash
# 1. Install dependencies
flutter pub get

# 2. Configure Firebase (choose one):
# Option A: Use emulator (fastest)
firebase emulators:start --only firestore

# Option B: Real Firebase
flutterfire configure

# 3. Run the app
flutter run
```

## Development Commands

```bash
# Run on specific device
flutter run -d <device-id>

# List available devices
flutter devices

# Run in release mode
flutter run --release

# Build APK
flutter build apk --release

# Build iOS (Mac only)
flutter build ios --release
```

## Firebase Commands

```bash
# Start Firebase emulator
firebase emulators:start --only firestore

# View emulator UI
# Open: http://localhost:4000

# Stop emulator
# Press Ctrl+C
```

## Troubleshooting Commands

```bash
# Clean build
flutter clean

# Get packages again
flutter pub get

# Check Flutter setup
flutter doctor

# Check for issues
flutter doctor -v

# Analyze code
flutter analyze

# Format code
flutter format lib/
```

## Testing Commands

```bash
# Run tests
flutter test

# Run with coverage
flutter test --coverage
```

## Build Commands

```bash
# Android APK
flutter build apk --release

# Android App Bundle (for Play Store)
flutter build appbundle --release

# iOS (Mac only)
flutter build ios --release

# Web
flutter build web --release
```

## Quick Start (All-in-One)

```bash
# Complete setup in one go:
flutter pub get && flutterfire configure && flutter run
```

---

**Ready to build! 🎉**

