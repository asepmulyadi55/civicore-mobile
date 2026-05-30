import 'package:flutter/material.dart';
import '../../screens/splash/splash_screen.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/dashboard/dashboard_screen.dart';
import '../../screens/residents/residents_screen.dart';
import '../../screens/blocks/blocks_screen.dart';
import '../../screens/posyandu/posyandu_screen.dart';
import '../../screens/organization/organization_screen.dart';
import '../../screens/finance/finance_screen.dart';
import '../../screens/payments/payments_screen.dart';
import '../../screens/reports/reports_screen.dart';
import '../../screens/users/users_screen.dart';
import '../../screens/roles/roles_screen.dart';
import '../../screens/media/media_screen.dart';
import '../../screens/settings/settings_screen.dart';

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
    residents:    (_) => const ResidentsScreen(),
    blocks:       (_) => const BlocksScreen(),
    posyandu:     (_) => const PosyanduScreen(),
    organization: (_) => const OrganizationScreen(),
    finance:      (_) => const FinanceScreen(),
    payments:     (_) => const PaymentsScreen(),
    reports:      (_) => const ReportsScreen(),
    users:        (_) => const UsersScreen(),
    roles:        (_) => const RolesScreen(),
    media:        (_) => const MediaScreen(),
    settings:     (_) => const SettingsScreen(),
  };
}
