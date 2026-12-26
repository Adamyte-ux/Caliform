import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app_controller.dart';
import 'screens/app_shell.dart';
import 'screens/login_screen.dart';
import 'theme.dart';
import 'supabase_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (CaliformSupabaseConfig.isConfigured) {
    await Supabase.initialize(
      url: CaliformSupabaseConfig.url,
      publishableKey: CaliformSupabaseConfig.publishableKey,
    );
  } else {
    // No --dart-define values supplied (e.g. a fresh clone): start with a
    // placeholder client so the UI and local demo mode still launch.
    // Real sign-in requires SUPABASE_URL / SUPABASE_PUBLISHABLE_KEY.
    // See .env.example and dart-define.example.json.
    await Supabase.initialize(
      url: 'https://placeholder.supabase.co',
      publishableKey: 'placeholder-publishable-key',
    );
  }
  final controller = CaliformController(Supabase.instance.client);
  runApp(CaliformApp(controller: controller));
  unawaited(controller.load());
}

class CaliformApp extends StatelessWidget {
  const CaliformApp({super.key, required this.controller});

  final CaliformController controller;

  @override
  Widget build(BuildContext context) {
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: CaliformPalette.blue,
          brightness: Brightness.light,
          surface: CaliformPalette.card,
        ).copyWith(
          primary: CaliformPalette.blue,
          onPrimary: Colors.white,
          secondary: CaliformPalette.clay,
          onSecondary: Colors.white,
          error: CaliformPalette.danger,
          surface: CaliformPalette.card,
          onSurface: CaliformPalette.ink,
          outline: CaliformPalette.line,
        );

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) => MaterialApp(
        title: 'Caliform',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: colorScheme,
          scaffoldBackgroundColor: CaliformPalette.paper,
          fontFamily: 'sans-serif',
          appBarTheme: const AppBarTheme(
            backgroundColor: CaliformPalette.paper,
            foregroundColor: CaliformPalette.ink,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            centerTitle: false,
            titleTextStyle: TextStyle(
              color: CaliformPalette.ink,
              fontSize: 19,
              fontWeight: FontWeight.w800,
              fontFamily: 'sans-serif',
            ),
          ),
          cardTheme: CardThemeData(
            color: CaliformPalette.card,
            elevation: 0,
            margin: EdgeInsets.zero,
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: CaliformPalette.line),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: CaliformPalette.card,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 15,
            ),
            hintStyle: const TextStyle(color: CaliformPalette.muted),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: CaliformPalette.line),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: CaliformPalette.line),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: CaliformPalette.blue,
                width: 1.7,
              ),
            ),
          ),
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
              backgroundColor: CaliformPalette.blue,
              foregroundColor: Colors.white,
              minimumSize: const Size(0, 50),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              textStyle: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 15,
              ),
            ),
          ),
          outlinedButtonTheme: OutlinedButtonThemeData(
            style: OutlinedButton.styleFrom(
              foregroundColor: CaliformPalette.ink,
              minimumSize: const Size(0, 48),
              side: const BorderSide(color: CaliformPalette.line),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              textStyle: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          snackBarTheme: SnackBarThemeData(
            backgroundColor: CaliformPalette.ink,
            contentTextStyle: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          dividerColor: CaliformPalette.line,
        ),
        builder: (context, child) => Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        ),
        home: controller.isLoading
            ? const _StartupScreen()
            : controller.isSignedIn
            ? AppShell(controller: controller)
            : LoginScreen(controller: controller),
      ),
    );
  }
}

class _StartupScreen extends StatelessWidget {
  const _StartupScreen();

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: CaliformPalette.blue,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.fitness_center,
              color: Colors.white,
              size: 26,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'CALIform',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 22),
          const CircularProgressIndicator(color: CaliformPalette.blue),
        ],
      ),
    ),
  );
}
