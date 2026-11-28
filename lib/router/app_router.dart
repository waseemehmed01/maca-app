import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../screens/splash_screen.dart';
import '../screens/intro_slides_screen.dart';
import '../screens/auth_screen.dart';
import '../screens/profile_setup_screen.dart';
import '../screens/home_shell_screen.dart';

CustomTransitionPage<void> _macaTransition(
  GoRouterState state,
  Widget child,
) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 320),
    reverseTransitionDuration: const Duration(milliseconds: 260),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutExpo,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.06, 0),
            end: Offset.zero,
          ).animate(curved),
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.96, end: 1.0).animate(curved),
            child: child,
          ),
        ),
      );
    },
  );
}

final GoRouter appRouter = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(
      path: '/splash',
      pageBuilder: (context, state) =>
          _macaTransition(state, const SplashScreen()),
    ),
    GoRoute(
      path: '/intro',
      pageBuilder: (context, state) =>
          _macaTransition(state, const IntroSlidesScreen()),
    ),
    GoRoute(
      path: '/auth',
      pageBuilder: (context, state) =>
          _macaTransition(state, const AuthScreen()),
    ),
    GoRoute(
      path: '/setup',
      pageBuilder: (context, state) =>
          _macaTransition(state, const ProfileSetupScreen()),
    ),
    GoRoute(
      path: '/home',
      pageBuilder: (context, state) =>
          _macaTransition(state, const HomeShellScreen()),
    ),
  ],
);
