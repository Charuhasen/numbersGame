import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/domain/auth_repository.dart';
import '../../features/auth/presentation/auth_providers.dart';
import '../../features/auth/presentation/auth_screen.dart';
import '../../shared/screens/home_placeholder_screen.dart';
import '../../shared/screens/splash_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authRepo = ref.read(authRepositoryProvider);
  final notifier = _AuthChangeNotifier(authRepo);
  ref.onDispose(notifier.dispose);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: notifier,
    redirect: (context, state) {
      final isAuthenticated = authRepo.isAuthenticated;
      final location = state.matchedLocation;

      // Splash → decide destination
      if (location == '/') {
        return isAuthenticated ? '/home' : '/auth';
      }

      // Not authenticated → force to auth
      if (!isAuthenticated && location != '/auth') {
        return '/auth';
      }

      // Authenticated but still on auth → send to home
      if (isAuthenticated && location == '/auth') {
        return '/home';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const SplashScreen(),
      ),
      GoRoute(
        path: '/auth',
        builder: (_, _) => const AuthScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (_, _) => const HomePlaceholderScreen(),
      ),
    ],
  );
});

/// Notifies [GoRouter] whenever auth state changes so the redirect callback
/// is re-evaluated.
class _AuthChangeNotifier extends ChangeNotifier {
  late final StreamSubscription<bool> _sub;

  _AuthChangeNotifier(AuthRepository authRepo) {
    _sub = authRepo.authStateChanges.listen((_) {
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}
