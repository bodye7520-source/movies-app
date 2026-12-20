import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'preferences_provider.dart';

/// `true` while the user is logged in. The flag is stored locally so the
/// session survives an app restart.
class AuthNotifier extends Notifier<bool> {
  static const _key = 'logged_in';

  @override
  bool build() => ref.watch(sharedPreferencesProvider).getBool(_key) ?? false;

  Future<void> login() async {
    state = true;
    await ref.read(sharedPreferencesProvider).setBool(_key, true);
  }

  Future<void> logout() async {
    state = false;
    await ref.read(sharedPreferencesProvider).setBool(_key, false);
  }
}

final authProvider = NotifierProvider<AuthNotifier, bool>(AuthNotifier.new);
