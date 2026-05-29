import 'package:flutter/material.dart';
import '../../screens/splash/splash_screen.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/dashboard/dashboard_screen.dart';
import '../../screens/placeholder_screen.dart';

class AppRouter {
  AppRouter._();

  // ── Route name constants ──────────────────────────────────────
  static const String splash       = '/';
  static const String login        = '/login';
  static const String dashboard    = '/dashboard';
  static const String residents    = '/residents';
  static const String blocks       = '/blocks';
  static const String posyandu     = '/posyandu';
  static const String organization = '/organization';
  static const String finance      = '/finance';
  static const String payments     = '/payments';
  static const String reports      = '/reports';
  static const String users        = '/users';
  static const String roles        = '/roles';
  static const String media        = '/media';
  static const String settings     = '/settings';

  // ── Route map ────────────────────────────────────────────────
  static Map<String, WidgetBuilder> get routes => {
    splash:       (_) => const SplashScreen(),
    login:        (_) => const LoginScreen(),
    dashboard:    (_) => const DashboardScreen(),
    residents:    (_) => const PlaceholderScreen(title: 'Residents'),
    blocks:       (_) => const PlaceholderScreen(title: 'Blocks'),
    posyandu:     (_) => const PlaceholderScreen(title: 'Posyandu'),
    organization: (_) => const PlaceholderScreen(title: 'Organization'),
    finance:      (_) => const PlaceholderScreen(title: 'Finance'),
    payments:     (_) => const PlaceholderScreen(title: 'Payments'),
    reports:      (_) => const PlaceholderScreen(title: 'Reports'),
    users:        (_) => const PlaceholderScreen(title: 'User Management'),
    roles:        (_) => const PlaceholderScreen(title: 'Roles & Permissions'),
    media:        (_) => const PlaceholderScreen(title: 'Media Manager'),
    settings:     (_) => const PlaceholderScreen(title: 'Settings'),
  };
}
