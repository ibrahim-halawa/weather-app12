import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load saved data once, before the app starts, so the router
  // already knows whether the user finished onboarding.
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      // Riverpod 3 retries failed providers automatically. We turn that off
      // so network errors show immediately with our own Retry button.
      retry: (retryCount, error) => null,
      child: const WeatherApp(),
    ),
  );
}
