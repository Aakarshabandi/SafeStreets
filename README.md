# 🛡️ SafeJourney - Safety-Focused Navigation App

A Flutter + Firebase mobile application that helps users find the **safest routes** between locations by considering crime hotspots, poor lighting areas, and danger zones - all updated in **real-time**.

## ✨ Features

### Core Features
- ✅ **Safe Route Navigation** - Calculates safest path avoiding danger zones
- ✅ **Real-Time Updates** - Firebase Firestore streams for live data
- ✅ **Safety Scoring** - 0-100 safety score with detailed breakdown
- ✅ **Interactive Map** - Google Maps with markers and route visualization
- ✅ **Crime Hotspot Detection** - Visual markers for high-risk areas
- ✅ **Lighting Issue Detection** - Identifies poorly lit streets

### Advanced Features (Hackathon WOW Factor)
- 🚨 **SOS Button** - Emergency alert with location sharing
- 📍 **Report Unsafe Spot** - User-generated danger zone reports
- 👩 **Women Safe Mode** - Enhanced safety scoring for women
- ⚠️ **Live Danger Alerts** - Real-time warnings when near high-risk zones
- 🌙 **Night Mode Detection** - Automatic night-time penalty adjustments

## 🏗️ Project Structure

```
lib/
├── models/
│   ├── hotspot.dart          # Hotspot data model
│   ├── route_info.dart       # Route information model
│   └── route_data.dart       # Additional route data
├── providers/
│   └── route_provider.dart   # State management
├── screens/
│   └── safe_journey_screen.dart  # Main screen
├── services/
│   ├── firestore_service.dart   # Firebase Firestore operations
│   ├── maps_service.dart         # Google Maps API integration
│   └── route_service.dart        # Route calculation
├── utils/
│   └── safety_score_calculator.dart  # Safety scoring algorithm
└── widgets/
    ├── location_input_field.dart
    ├── safety_score_card.dart
    ├── route_stats_card.dart
    ├── map_legend.dart
    └── report_unsafe_spot_dialog.dart
```

## 🚀 Quick Start

### 1. Install Dependencies
```bash
flutter pub get
```

### 2. Setup Firebase

**Option A: Emulator (Fastest for Demo)**
```bash
firebase emulators:start --only firestore
```

**Option B: Real Firebase**
```bash
flutterfire configure
```

### 3. Add Google Maps API Key

1. Get API key from [Google Cloud Console](https://console.cloud.google.com)
2. Add to `android/app/src/main/AndroidManifest.xml`:
   ```xml
   <meta-data
       android:name="com.google.android.geo.API_KEY"
       android:value="YOUR_API_KEY"/>
   ```
3. Update `lib/services/maps_service.dart` line 8

### 4. Run the App
```bash
flutter run
```

## 📱 Usage

1. **Enter Locations:**
   - Start: `narayanaguda`
   - Destination: `secunderabad`

2. **Find Route:**
   - Tap "Find Safe Route"
   - View safety score and route on map

3. **Advanced Features:**
   - Toggle "Women Safe Mode" for enhanced safety
   - Tap red SOS button for emergency
   - Tap orange button to report unsafe area
   - Watch for live danger alerts

## 🔥 Firebase Collections

- `crime_hotspots` - Crime incident data
- `lighting_issues` - Poor lighting areas

Sample data auto-initializes on first run.

## 🛠️ Technologies

- **Flutter** - Cross-platform framework
- **Firebase Firestore** - Real-time database
- **Google Maps** - Map display & routing
- **Provider** - State management
- **Geolocator** - Location services

## 📚 Documentation

- [SETUP_INSTRUCTIONS.md](SETUP_INSTRUCTIONS.md) - Complete setup guide
- [COMMANDS.md](COMMANDS.md) - Quick command reference

## 🎯 Hackathon Ready

This app is built specifically for hackathon demos with:
- Real-time Firebase integration
- Modern, polished UI
- Advanced safety features
- Easy setup and configuration

## 📝 License

MIT License - Feel free to use for your hackathon!

---

**Built with ❤️ for Safe Journeys**
