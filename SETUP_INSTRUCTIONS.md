# 🚀 SafeJourney - Complete Setup Instructions

## Prerequisites

- Flutter SDK 3.0 or higher
- Android Studio / VS Code with Flutter extensions
- Firebase account (free tier works)
- Google Cloud account (for Maps API)

---

## Step 1: Clean Up Project ✅

The project has been cleaned - all JS/Node files removed. Your project structure is now:

```
SafeStreets/
├── android/
├── ios/
├── lib/
│   ├── models/
│   ├── providers/
│   ├── screens/
│   ├── services/
│   ├── utils/
│   └── widgets/
├── pubspec.yaml
└── test/
```

---

## Step 2: Install Dependencies

```bash
flutter pub get
```

This installs all required packages:
- Firebase (core, firestore, auth)
- Google Maps Flutter
- Geolocator & Geocoding
- Provider (state management)
- Share Plus (for SOS)
- HTTP (for API calls)

---

## Step 3: Configure Firebase

### Option A: Firebase Emulator (Fastest for Demo)

```bash
# Install Firebase CLI
npm install -g firebase-tools

# Login to Firebase
firebase login

# Initialize Firebase in your project
firebase init firestore

# Start emulator
firebase emulators:start --only firestore
```

The emulator runs on `localhost:8080` and the app will connect automatically.

### Option B: Real Firebase (For Production)

1. **Create Firebase Project:**
   - Go to https://console.firebase.google.com
   - Click "Add Project"
   - Name it "SafeJourney" (or your choice)
   - Enable Google Analytics (optional)

2. **Enable Firestore:**
   - In Firebase Console → Firestore Database
   - Click "Create Database"
   - Start in **test mode** (for hackathon)
   - Choose a location

3. **Configure Flutter:**
   ```bash
   # Install FlutterFire CLI
   dart pub global activate flutterfire_cli

   # Configure Firebase for your Flutter app
   flutterfire configure
   ```
   
   - Select your Firebase project
   - Select platforms (Android, iOS, Web)
   - This generates `lib/firebase_options.dart`

4. **Update main.dart:**
   - Uncomment the import: `import 'firebase_options.dart';`
   - Uncomment the options parameter in `Firebase.initializeApp()`

---

## Step 4: Google Maps API Setup

### Get API Key:

1. Go to https://console.cloud.google.com
2. Create a new project or select existing
3. Enable APIs:
   - **Maps SDK for Android**
   - **Maps SDK for iOS** (if building for iOS)
   - **Directions API**
   - **Geocoding API**

4. Create API Key:
   - Go to "Credentials" → "Create Credentials" → "API Key"
   - Copy the key
   - (Optional) Restrict the key to your app's package name

### Add API Key to App:

**For Android:**
1. Open `android/app/src/main/AndroidManifest.xml`
2. Find the `<meta-data>` tag with `com.google.android.geo.API_KEY`
3. Replace `YOUR_GOOGLE_MAPS_API_KEY` with your actual key:

```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="YOUR_ACTUAL_API_KEY_HERE"/>
```

**For iOS:**
1. Open `ios/Runner/AppDelegate.swift`
2. Add your API key in `GMSServices.provideAPIKey("YOUR_KEY")`

**Update Maps Service:**
1. Open `lib/services/maps_service.dart`
2. Replace `YOUR_GOOGLE_MAPS_API_KEY` on line 8 with your actual key

---

## Step 5: Android Permissions

The app needs location permissions. They're already configured in `AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
```

For iOS, add to `ios/Runner/Info.plist`:
```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>We need your location to find safe routes</string>
```

---

## Step 6: Run the App

```bash
# Check Flutter setup
flutter doctor

# Get dependencies
flutter pub get

# Run on connected device/emulator
flutter run

# Or build APK
flutter build apk --release
```

---

## Step 7: Test the App

1. **Open the app** on your device/emulator
2. **Enter locations:**
   - Start: `narayanaguda`
   - Destination: `secunderabad`
3. **Tap "Find Safe Route"**
4. **See the results:**
   - Safety score displayed
   - Route on map
   - Markers for danger zones
   - Route analysis

---

## Step 8: Test Advanced Features

### 🚨 SOS Button:
- Tap the red SOS button
- Share the SOS message via any app

### 📍 Report Unsafe Spot:
- Tap the orange report button
- Fill in the form
- Submit - it saves to Firestore

### 👩 Women Safe Mode:
- Toggle the switch in the input card
- Route recalculates with higher penalties for lighting/crime

### ⚠️ Live Alerts:
- When moving along route (simulated)
- Alerts appear when near high-risk zones

---

## Firebase Collections Structure

The app uses these Firestore collections:

### `crime_hotspots`
```json
{
  "lat": 17.3850,
  "lng": 78.4867,
  "severity": 5,
  "type": "crime",
  "description": "Snatching reported",
  "timestamp": "2024-01-01T00:00:00Z"
}
```

### `lighting_issues`
```json
{
  "lat": 17.3900,
  "lng": 78.4900,
  "severity": 4,
  "type": "lighting",
  "description": "No street lights",
  "timestamp": "2024-01-01T00:00:00Z"
}
```

Sample data is auto-initialized on first run.

---

## Troubleshooting

### Firebase Not Connecting?
- Check `firebase_options.dart` exists (run `flutterfire configure`)
- Or use emulator: `firebase emulators:start --only firestore`
- Check internet connection

### Maps Not Showing?
- Verify API key is correct
- Check API is enabled in Google Cloud Console
- Enable billing (free tier available)
- Check internet connection

### Build Errors?
```bash
flutter clean
flutter pub get
flutter run
```

### Location Not Working?
- Grant location permissions in device settings
- Check `AndroidManifest.xml` has permissions
- For iOS, check `Info.plist`

---

## Quick Commands Reference

```bash
# Install dependencies
flutter pub get

# Configure Firebase
flutterfire configure

# Run app
flutter run

# Build release APK
flutter build apk --release

# Start Firebase emulator
firebase emulators:start --only firestore

# Check Flutter setup
flutter doctor

# Clean build
flutter clean
```

---

## 🎯 Hackathon Demo Checklist

- [ ] Firebase configured (emulator or real)
- [ ] Google Maps API key added
- [ ] App runs without errors
- [ ] Can find route between two locations
- [ ] Safety score displays correctly
- [ ] Markers show on map
- [ ] SOS button works
- [ ] Report unsafe spot works
- [ ] Women Safe Mode toggles
- [ ] Real-time updates work (add data in Firebase console)

---

## 📝 Important Notes

1. **API Keys:** Never commit API keys to version control. Use environment variables or secure storage.

2. **Firebase Rules:** For production, set up proper Firestore security rules.

3. **Billing:** Google Maps requires billing enabled (but has free tier).

4. **Testing:** Use Firebase emulator for offline testing during hackathon.

---

**Your SafeJourney app is ready! 🎉**

For questions, check the code comments or Firebase/Google Maps documentation.

