import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'models/show_model.dart';
import 'providers/auth_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/details_screen.dart';
import 'screens/favorites_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'theme/app_theme.dart';

/// The router is created once. Login/logout re-runs `redirect` through
/// [GoRouter.refreshListenable] instead of rebuilding the whole router.
final routerProvider = Provider<GoRouter>((ref) {
  final authChanges = ValueNotifier<bool>(ref.read(authProvider));
  ref.listen<bool>(authProvider, (_, next) => authChanges.value = next);
  ref.onDispose(authChanges.dispose);

  return GoRouter(
    initialLocation: '/home',
    refreshListenable: authChanges,
    redirect: (context, state) {
      final loggedIn = ref.read(authProvider);
      final atLogin = state.matchedLocation == '/login';
      if (!loggedIn && !atLogin) return '/login';
      if (loggedIn && atLogin) return '/home';
      return null;
    },
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Page not found')),
      body: Center(
        child: FilledButton(
          onPressed: () => context.go('/home'),
          child: const Text('Back to home'),
        ),
      ),
    ),
    routes: [
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
      GoRoute(path: '/favorites', builder: (_, __) => const FavoritesScreen()),
      GoRoute(
        path: '/details/:id',
        builder: (_, state) {
          final extra = state.extra;
          return DetailsScreen(
            id: int.tryParse(state.pathParameters['id'] ?? '') ?? -1,
            initial: extra is ShowModel ? extra : null,
          );
        },
      ),
    ],
  );
});

class MoviesApp extends ConsumerWidget {
  const MoviesApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Movies App',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ref.watch(themeModeProvider),
      routerConfig: ref.watch(routerProvider),
    );
  }
}
