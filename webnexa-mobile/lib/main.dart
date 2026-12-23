import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:webnexa-mobile/core/router/app_router.dart';
import 'package:webnexa-mobile/core/supabase/supabase_config.dart';

void main() async {
  // Initialize Supabase first
  await initSupabase();

  // Run the app
  runApp(const WebNexaApp());
}

class WebNexaApp extends ConsumerWidget {
  const WebNexaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'WebNexa Manager',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          primary: Colors.indigo[900],
          secondary: Colors.indigo[300],
        ),
        scaffoldBackgroundColor: Colors.grey[50],
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          primary: Colors.indigo[900],
          secondary: Colors.indigo[300],
        ).copyWith(brightness: Brightness.dark),
      ),
      themeMode: ThemeMode.light,
      routerDelegate: router.delegate,
      routeInformationParser: router.routeInformationParser,
      routeInformationProvider: router.routeInformationProvider,
    );
  }
}