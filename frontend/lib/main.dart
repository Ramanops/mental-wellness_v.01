import 'package:flutter/material.dart';
import 'services/api_client.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/journal_screen.dart';
import 'screens/mood_tracker_screen.dart';
import 'screens/meditation_screen.dart';
import 'screens/breathing_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ⭐ VERY IMPORTANT — initialize Dio interceptors before app starts
  ApiClient.initialize();

  runApp(const MentalWellnessApp());
}

class MentalWellnessApp extends StatelessWidget {
  const MentalWellnessApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mental Wellness',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),

      initialRoute: "/login",

      routes: {
        "/login": (context) => const LoginScreen(),
        "/home": (context) => const HomeScreen(),
        "/profile": (context) => const ProfileScreen(),
        "/journal": (context) => const JournalScreen(),
        "/mood": (context) => const MoodTrackerScreen(),
        "/meditation": (context) => const MeditationScreen(),
        "/breathing": (context) => const BreathingScreen(),
      },
    );
  }
}