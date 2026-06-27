# 🚀 SafeJourney - Ultra Quick Start

## For Hackathon Demo (5 minutes)

### Step 1: Install
```bash
flutter pub get
```

### Step 2: Firebase (Choose One)

**Fastest: Use Emulator**
```bash
npm install -g firebase-tools
firebase emulators:start --only firestore
```

**Or: Real Firebase**
```bash
flutterfire configure
```

### Step 3: Google Maps Key
1. Get from: https://console.cloud.google.com
2. Add to `android/app/src/main/AndroidManifest.xml`:
   ```xml
   <meta-data
       android:name="com.google.android.geo.API_KEY"
       android:value="YOUR_KEY"/>
   ```

### Step 4: Run
```bash
flutter run
```

## 🎯 Demo Script

1. **Open app** → Map shows
2. **Enter:** "narayanaguda" → "secunderabad"
3. **Tap:** "Find Safe Route"
4. **Show features:**
   - Safety score (41/100)
   - Color-coded route
   - Danger zones
   - Toggle Night Mode → Route updates!
   - Tap "Report Unsafe" → Route updates live!

## 🔥 Real-Time Demo

**Open Firebase Console:**
1. Go to Firestore Database
2. Add document to `crime_data` collection:
   ```json
   {
     "lat": 17.3900,
     "lng": 78.4900,
     "crimeCount": 20,
     "riskLevel": "high"
   }
   ```
3. **Watch app route update automatically!** 🎉

## 💡 Pro Tips

- **Emulator = No Internet Needed** (for data)
- **Sample data** auto-loads on first run
- **All updates are real-time** via Firestore streams
- **Works offline** with cached data

---

**Ready to demo! 🚀**
