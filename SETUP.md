# SafeJourney Flutter App - Quick Setup Guide

## 🚀 Fast Setup for Hackathon (10 minutes)

### Step 1: Install Flutter
If you don't have Flutter installed:
```bash
# Download from https://flutter.dev/docs/get-started/install
# Or use: flutter doctor
```

### Step 2: Install Dependencies
```bash
flutter pub get
```

### Step 3: Firebase Setup (Quick)

#### Option A: Use Firebase Emulator (Fastest for Demo)
```bash
# Install Firebase CLI
npm install -g firebase-tools

# Start emulator
firebase emulators:start --only firestore
```

#### Option B: Real Firebase (5 minutes)
1. Go to https://console.firebase.google.com
2. Create new project: "SafeJourney"
3. Enable Firestore Database
4. Run: `flutterfire configure` (installs firebase CLI if needed)
5. Select your project and platforms

### Step 4: Google Maps API Key
1. Go to https://console.cloud.google.com
2. Create project or select existing
3. Enable "Maps SDK for Android" and "Maps SDK for iOS"
4. Create API Key
5. Replace `YOUR_GOOGLE_MAPS_API_KEY` in:
   - `android/app/src/main/AndroidManifest.xml`
   - `ios/Runner/AppDelegate.swift` (for iOS)

### Step 5: Run the App
```bash
# For Android
flutter run

# For iOS (Mac only)
flutter run -d ios

# For Web (limited map support)
flutter run -d chrome
```

## 📱 Features Implemented

✅ **Real-time Firebase Updates**
- Crime data updates → route recalculates automatically
- User reports → instantly reflected
- Lighting changes → route adapts
- All data synced via Firestore streams

✅ **Safe Route Navigation**
- Calculates safest path
- Avoids danger zones
- Avoids poorly lit streets
- Avoids accident-prone areas
- Considers user reports

✅ **Dynamic Safety Scoring**
- Real-time safety score (0-100)
- Component breakdown:
  - Crime incidents
  - Poorly lit sections
  - Accident risks
  - User reports

✅ **Night Mode**
- Automatic night detection (7 PM - 6 AM)
- Enhanced penalties for poor lighting
- Dark map theme

✅ **Visual Features**
- Color-coded route segments
- Crime hotspot markers
- Lighting issue markers
- Danger zone indicators
- Interactive map

## 🔥 Firebase Collections Structure

The app uses these Firestore collections:

1. **crime_data**
   - `lat`, `lng`, `crimeCount`, `riskLevel`, `lastUpdated`

2. **user_reports**
   - `lat`, `lng`, `type`, `description`, `timestamp`

3. **poorly_lit_areas**
   - `lat`, `lng`, `severity`

4. **accident_zones**
   - `lat`, `lng`, `accidents`

## 🎯 Demo Flow

1. **Open app** → Shows map
2. **Enter locations** → "narayanaguda" to "secunderabad"
3. **Tap "Find Safe Route"** → Route appears with safety score
4. **Show real-time updates:**
   - Toggle Night Mode → Route recalculates
   - Tap "Report Unsafe Area" → Route updates automatically
   - Open Firebase console → Add crime data → See route update live!

## 💡 Pro Tips

- **For Hackathon Demo:** Use Firebase Emulator (no setup needed)
- **For Real Demo:** Use real Firebase (5 min setup)
- **Test Locations:** narayanaguda, secunderabad, hyderabad, begumpet
- **Real-time Magic:** Open Firebase console and add data → Watch app update!

## 🐛 Troubleshooting

**Firebase not connecting?**
- Check `firebase_options.dart` exists (run `flutterfire configure`)
- Or use emulator: `firebase emulators:start --only firestore`

**Maps not showing?**
- Check Google Maps API key is set
- Enable billing (free tier available)

**Build errors?**
- Run `flutter clean && flutter pub get`
- Check Flutter version: `flutter --version` (need 3.0+)

## 📝 Notes

- App works with Firebase Emulator (no internet needed for data)
- Google Maps requires internet connection
- Sample data auto-initializes on first run
- All updates are real-time via Firestore streams

---

**Ready for your hackathon! 🎉**

