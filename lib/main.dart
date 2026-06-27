import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'screens/safe_journey_screen.dart';
import 'providers/route_provider.dart';
import 'services/firestore_service.dart';

// Import firebase_options.dart after running: flutterfire configure
// Uncomment the line below after running flutterfire configure:
// import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  // After running 'flutterfire configure', uncomment the options parameter:
  try {
    await Firebase.initializeApp(
      // Uncomment after running: flutterfire configure
      // options: DefaultFirebaseOptions.currentPlatform,
    );

    // Initialize sample data
    final firestoreService = FirestoreService();
    await firestoreService.initializeSampleData();
  } catch (e) {
    print('Firebase initialization error: $e');
    print('Note: Run "flutterfire configure" to set up Firebase');
    print('Or use Firebase emulator for demo: firebase emulators:start --only firestore');
  }

  runApp(const SafeJourneyApp());
}

class SafeJourneyApp extends StatelessWidget {
  const SafeJourneyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) {
            final provider = RouteProvider();
            provider.initialize();
            return provider;
          },
        ),
      ],
      child: MaterialApp(
        title: 'SafeJourney',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.purple,
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.purple,
            brightness: Brightness.light,
          ),
        ),
        darkTheme: ThemeData(
          primarySwatch: Colors.purple,
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.purple,
            brightness: Brightness.dark,
          ),
        ),
        home: const SafeJourneyScreen(),
      ),
    );
  }
}
