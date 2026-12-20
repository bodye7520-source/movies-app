import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movies_app/app.dart';
import 'package:movies_app/models/show_model.dart';
import 'package:movies_app/providers/auth_provider.dart';
import 'package:movies_app/providers/favorites_provider.dart';
import 'package:movies_app/providers/preferences_provider.dart';
import 'package:movies_app/providers/shows_provider.dart';
import 'package:movies_app/providers/theme_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A container that behaves like one app launch, backed by [prefs].
ProviderContainer _launch(SharedPreferences prefs) {
  final container = ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  );
  addTearDown(container.dispose);
  return container;
}

Future<SharedPreferences> _emptyPrefs() async {
  SharedPreferences.setMockInitialValues({});
  return SharedPreferences.getInstance();
}

void main() {
  const show = ShowModel(id: 1, name: 'A', summary: 's', imageUrl: '');

  test('favorites toggle and survive an app restart', () async {
    final prefs = await _emptyPrefs();

    final firstLaunch = _launch(prefs);
    await firstLaunch.read(favoritesProvider.notifier).toggle(show);
    expect(firstLaunch.read(favoritesProvider).map((e) => e.id), [1]);
    expect(firstLaunch.read(isFavoriteProvider(1)), isTrue);

    final secondLaunch = _launch(prefs);
    expect(secondLaunch.read(favoritesProvider).map((e) => e.id), [1]);

    await secondLaunch.read(favoritesProvider.notifier).toggle(show);
    expect(secondLaunch.read(favoritesProvider), isEmpty);
  });

  test('login state survives an app restart', () async {
    final prefs = await _emptyPrefs();

    final firstLaunch = _launch(prefs);
    expect(firstLaunch.read(authProvider), isFalse);
    await firstLaunch.read(authProvider.notifier).login();

    expect(_launch(prefs).read(authProvider), isTrue);
  });

  test('theme mode survives an app restart', () async {
    final prefs = await _emptyPrefs();

    final firstLaunch = _launch(prefs);
    expect(firstLaunch.read(themeModeProvider), ThemeMode.system);
    await firstLaunch.read(themeModeProvider.notifier).setMode(ThemeMode.dark);

    expect(_launch(prefs).read(themeModeProvider), ThemeMode.dark);
  });

  test('blank search text clears the query', () async {
    final container = _launch(await _emptyPrefs());
    container.read(searchQueryProvider.notifier).update('   ');
    expect(container.read(searchQueryProvider), '');
  });

  testWidgets('login form validates input', (tester) async {
    final prefs = await _emptyPrefs();

    await tester.pumpWidget(ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const MoviesApp(),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Welcome to Movies App'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Login'));
    await tester.pump();

    expect(find.text('Enter a valid email'), findsOneWidget);
    expect(find.text('Password must be at least 6 characters'), findsOneWidget);
  });
}
