import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/auth/onboarding_screen.dart';
import 'screens/home/home_shell.dart';
import 'screens/home/feed_screen.dart';
import 'screens/home/explore_screen.dart';
import 'screens/home/subscriptions_screen.dart';
import 'screens/home/profile_screen.dart';
import 'screens/upload/upload_screen.dart';

final _supabase = Supabase.instance.client;

final appRouter = GoRouter(
  initialLocation: '/login',
  redirect: (context, state) {
    final session = _supabase.auth.currentSession;
    final isAuth = session != null;
    final isAuthRoute = state.matchedLocation == '/login' ||
        state.matchedLocation == '/signup' ||
        state.matchedLocation == '/onboarding';

    if (!isAuth && !isAuthRoute) return '/login';
    if (isAuth && state.matchedLocation == '/login') return '/feed';
    if (isAuth && state.matchedLocation == '/signup') return '/feed';
    return null;
  },
  refreshListenable: GoRouterRefreshStream(
    _supabase.auth.onAuthStateChange,
  ),
  routes: [
    GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
    GoRoute(path: '/signup', builder: (_, __) => const SignupScreen()),
    GoRoute(path: '/onboarding', builder: (_, __) => const OnboardingScreen()),
    ShellRoute(
      builder: (context, state, child) => HomeShell(child: child),
      routes: [
        GoRoute(path: '/feed', builder: (_, __) => const FeedScreen()),
        GoRoute(path: '/explore', builder: (_, __) => const ExploreScreen()),
        GoRoute(
            path: '/subscriptions',
            builder: (_, __) => const SubscriptionsScreen()),
        GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen()),
      ],
    ),
    GoRoute(path: '/upload', builder: (_, __) => const UploadScreen()),
  ],
);

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<AuthState> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final dynamic _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
