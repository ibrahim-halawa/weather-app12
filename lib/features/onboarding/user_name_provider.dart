import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';

/// Holds the user's name (null = onboarding not finished yet).
/// The value is saved with SharedPreferences, so it survives app restarts.
class UserNameNotifier extends Notifier<String?> {
  static const _key = 'user_name';

  @override
  String? build() {
    return ref.read(sharedPreferencesProvider).getString(_key);
  }

  Future<void> save(String name) async {
    await ref.read(sharedPreferencesProvider).setString(_key, name);
    state = name;
  }

  Future<void> clear() async {
    await ref.read(sharedPreferencesProvider).remove(_key);
    state = null;
  }
}

final userNameProvider = NotifierProvider<UserNameNotifier, String?>(
  UserNameNotifier.new,
);
