import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/favorites/favorites_page.dart';
import '../features/onboarding/onboarding_page.dart';
import '../features/onboarding/user_name_provider.dart';
import '../features/weather/city_detail_page.dart';
import '../features/weather/home_page.dart';
import 'widgets/main_shell.dart';
import 'widgets/message_view.dart';

final routerProvider = Provider<GoRouter>((ref) {
  // Tells go_router to re-run `redirect` whenever the saved name changes.
  final refresh = ValueNotifier<int>(0);
  ref.listen<String?>(userNameProvider, (previous, next) => refresh.value++);

  final router = GoRouter(
    initialLocation: '/',
    refreshListenable: refresh,
    // Route guard: no name saved -> always go to onboarding.
    redirect: (context, state) {
      final hasName = ref.read(userNameProvider) != null;
      final atOnboarding = state.matchedLocation == '/onboarding';

      if (!hasName && !atOnboarding) return '/onboarding';
      if (hasName && atOnboarding) return '/';
      return null;
    },
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingPage(),
      ),
      // Screens that share the bottom navigation bar.
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => const HomePage(),
          ),
          GoRoute(
            path: '/favorites',
            builder: (context, state) => const FavoritesPage(),
          ),
        ],
      ),
      // Data passing: name in the path, coordinates in the query string.
      GoRoute(
        path: '/city/:name',
        builder: (context, state) {
          final name = state.pathParameters['name'] ?? 'Unknown';
          final query = state.uri.queryParameters;
          final lat = double.tryParse(query['lat'] ?? '');
          final lon = double.tryParse(query['lon'] ?? '');

          if (lat == null || lon == null) {
            return Scaffold(
              appBar: AppBar(title: Text(name)),
              body: const MessageView(
                icon: Icons.location_off_outlined,
                message: 'This city has no location data.',
              ),
            );
          }

          return CityDetailPage(
            name: name,
            latitude: lat,
            longitude: lon,
            country: query['country'] ?? '',
          );
        },
      ),
    ],
  );

  ref.onDispose(router.dispose);
  ref.onDispose(refresh.dispose);
  return router;
});
