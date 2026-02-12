// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'cubits/auth_cubit.dart';
import 'screens/splash_screen.dart';
import 'services/auth_service.dart';
import 'services/theme_service.dart';

void main() async {
  debugPaintSizeEnabled = false;
  WidgetsFlutterBinding.ensureInitialized();

  await ThemeService().loadTheme();

  runApp(
    BlocProvider(
      create: (context) => AuthCubit(AuthService())..loadUser(),
      child: const MoodScribeApp(),
    ),
  );
}

class MoodScribeApp extends StatelessWidget {
  const MoodScribeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ThemeService(),
      builder: (context, child) {
        return MaterialApp(
          title: 'MoodScribe',
          debugShowCheckedModeBanner: false,
          themeMode: ThemeService().themeMode,

          // --- LIGHT THEME ---
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,
            scaffoldBackgroundColor: const Color(0xFFF4F6F9), // Cool White
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFFF72585), // Neon Pink
              brightness: Brightness.light,
              primary: const Color(0xFFF72585),
              secondary: const Color(0xFF3A0CA3), // Deep Indigo
              surface: const Color(0xFFFFFFFF),
            ),
            textTheme: GoogleFonts.poppinsTextTheme().apply(
              bodyColor: const Color(0xFF5C5E70), // Slate Grey
              displayColor: const Color(0xFF0B0C15), // Deep Navy
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFFFFFFFF),
              foregroundColor: Color(0xFF0B0C15),
              centerTitle: true,
              elevation: 0,
            ),
            snackBarTheme: SnackBarThemeData(
              behavior: SnackBarBehavior.floating, // Floats above bottom
              backgroundColor: const Color(0xFF3A0CA3),
              contentTextStyle: const TextStyle(color: Colors.white),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              elevation: 4,
            ),
            // ----------------------------------
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF72585),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          // --- DARK THEME ---
          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(0xFF0B0C15), // Deep Space Navy
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFFF72585), // Neon Pink
              brightness: Brightness.dark,
              primary: const Color(0xFFF72585),
              secondary: const Color(0xFF4CC9F0), // Electric Cyan
              surface: const Color(0xFF1F2235), // Lighter Navy
            ),
            textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme)
                .apply(
                  bodyColor: const Color(0xFFA0A0C0), // Cool Grey
                  displayColor: const Color(0xFFFFFFFF), // White
                ),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF1F2235),
              foregroundColor: Colors.white,
              centerTitle: true,
              elevation: 0,
            ),
            snackBarTheme: SnackBarThemeData(
              behavior: SnackBarBehavior.floating,
              backgroundColor: const Color(0xFF4CC9F0),
              contentTextStyle: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            // ----------------------------------------
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: const Color(0xFF1F2235),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              hintStyle: TextStyle(
                color: const Color(0xFFA0A0C0).withOpacity(0.5),
              ),
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF72585),
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          home: const SplashScreen(),
        );
      },
    );
  }
}
