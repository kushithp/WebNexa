import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:webnexa_mobile/core/router/app_router.dart' show appRouter;
import 'package:webnexa_mobile/core/supabase/supabase_config.dart';

void main() async {
  // Initialize Supabase first
  await initSupabase();

  // Run the app wrapped in ProviderScope for Riverpod
  runApp(const ProviderScope(child: WebNexaApp()));
}

// Brand Colors
const Color midnightNavy = Color(0xFF101D36);
const Color electricBlue = Color(0xFF4263EB);
const Color softIndigo = Color(0xFFA5B4FC);
const Color cloudWhite = Color(0xFFF5F7FB);

class WebNexaApp extends ConsumerWidget {
  const WebNexaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'WebNexa Manager',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: electricBlue,
          primary: midnightNavy,
          secondary: softIndigo,
          surface: cloudWhite,
          background: cloudWhite,
        ).copyWith(
          error: const Color(0xFFDC2626),
          onPrimary: Colors.white,
          onSecondary: midnightNavy,
          onSurface: midnightNavy,
          onBackground: midnightNavy,
        ),
        scaffoldBackgroundColor: cloudWhite,
        appBarTheme: AppBarTheme(
          backgroundColor: midnightNavy,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Colors.white,
            fontFamily: 'Inter',
          ),
        ),
        cardTheme: CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          color: Colors.white,
          surfaceTintColor: Colors.transparent,
          shadowColor: midnightNavy.withOpacity(0.08),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: electricBlue,
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              fontFamily: 'Inter',
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: electricBlue,
            side: const BorderSide(color: electricBlue, width: 1.5),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              fontFamily: 'Inter',
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: cloudWhite,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: softIndigo.withOpacity(0.5)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: softIndigo.withOpacity(0.5)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: electricBlue, width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFDC2626)),
          ),
          labelStyle: TextStyle(color: midnightNavy.withOpacity(0.6), fontFamily: 'Inter'),
          hintStyle: TextStyle(color: Colors.grey[400], fontFamily: 'Inter'),
        ),
        textTheme: const TextTheme(
          displayLarge: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.bold, color: midnightNavy),
          displayMedium: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.bold, color: midnightNavy),
          displaySmall: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600, color: midnightNavy),
          headlineLarge: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600, color: midnightNavy),
          headlineMedium: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600, color: midnightNavy),
          headlineSmall: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600, color: midnightNavy),
          titleLarge: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600, color: midnightNavy),
          titleMedium: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w500, color: midnightNavy),
          titleSmall: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w500, color: midnightNavy),
          bodyLarge: TextStyle(fontFamily: 'Inter', fontSize: 16, color: midnightNavy),
          bodyMedium: TextStyle(fontFamily: 'Inter', fontSize: 14, color: midnightNavy),
          bodySmall: TextStyle(fontFamily: 'Inter', fontSize: 12, color: Colors.grey),
          labelLarge: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600, color: midnightNavy),
        ),
        iconTheme: const IconThemeData(color: midnightNavy),
        floatingActionButtonTheme: FloatingActionButtonThemeData(
          backgroundColor: electricBlue,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        bottomNavigationBarTheme: BottomNavigationBarThemeData(
          backgroundColor: Colors.white,
          selectedItemColor: electricBlue,
          unselectedItemColor: Colors.grey[400],
          type: BottomNavigationBarType.fixed,
          elevation: 8,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: electricBlue,
          primary: electricBlue,
          secondary: softIndigo,
          surface: const Color(0xFF1E2A4A),
          background: midnightNavy,
        ).copyWith(
          brightness: Brightness.dark,
          error: const Color(0xFFEF4444),
        ),
      ),
      themeMode: ThemeMode.light,
      routerConfig: appRouter,
    );
  }
}