import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart'; // NEW IMPORT for State Management
import 'firebase_options.dart';
import 'screens/login_screen.dart';
import 'providers/settings_provider.dart'; // NEW IMPORT for Settings Logic

void main() async {
  // Ensure Flutter bindings are initialized before Firebase
  WidgetsFlutterBinding.ensureInitialized();

  // 2. INITIALIZE FIREBASE WITH YOUR GENERATED OPTIONS
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    // WRAP THE APP IN THE SETTINGS PROVIDER
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // LISTEN TO THE SETTINGS PROVIDER
    final settings = Provider.of<SettingsProvider>(context);

    return MaterialApp(
      title: 'CaptionCrafter AI',
      debugShowCheckedModeBanner: false, // Removes the little "Debug" banner

      // --- LIGHT THEME CONFIGURATION ---
      theme: ThemeData(
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF3F51B5), // Indigo
          primary: const Color(0xFF3F51B5),
          secondary: const Color(0xFF00BCD4), // Cyan
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
        ),
      ),

      // --- DARK THEME CONFIGURATION ---
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF3F51B5),
          primary: const Color(0xFF3F51B5),
          secondary: const Color(0xFF00BCD4),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF121212), // Deep Dark Grey
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1E1E1E), // Slightly lighter grey for headers
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Color(0xFF1E1E1E),
          selectedItemColor: Color(0xFF3F51B5),
          unselectedItemColor: Colors.grey,
        ),
        cardColor: const Color(0xFF1E1E1E),
      ),

      // --- DYNAMIC THEME SWITCHING ---
      // This line checks your Provider to decide which mode to show
      themeMode: settings.isDarkMode ? ThemeMode.dark : ThemeMode.light,

      // Start the app on the Login Screen
      home: const LoginScreen(),
    );
  }
}