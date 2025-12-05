import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_core/firebase_core.dart';
import 'Screens/splash_screen.dart';
import 'Screens/login_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  final app = Firebase.app();
  debugPrint('✅ Firebase app: ${app.name}');
  runApp(const MaliApp());
}

class MaliApp extends StatelessWidget {
  const MaliApp({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF3E6E50),
        primary: const Color(0xFF3E6E50),
      ),
      textTheme: GoogleFonts.ibmPlexSansArabicTextTheme(),
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mali',
      theme: theme,
      home: const splash_screen(),
    );
  }
}

