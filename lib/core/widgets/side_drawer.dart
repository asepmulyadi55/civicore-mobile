import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app/router/app_router.dart';
import '../../app/theme/app_colors.dart';

class SideDrawer extends StatelessWidget {
  const SideDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final currentRoute =
        ModalRoute.of(context)?.settings.name ?? AppRouter.dashboard;

    return Drawer(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _DrawerHeader(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: 8),
                children: [
                  // ── Dashboard ────────────────────────────────
                  _DrawerItem(
                    icon: Icons.dashboard_rounded,
                    label: 'Dashboard',
                    route: AppRouter.dashboard,
                    currentRoute: currentRoute,
                  ),

                  // ── Community ────────────────────────────────
                  const _DrawerGroupLabel(label: 'COMMUNITY'),
                  _DrawerItem(
                    icon: Icons.people_alt_rounded,
                    label: 'Residents',
                    route: AppRouter.residents,
                    currentRoute: currentRoute,
                  ),
                  _DrawerItem(
                    icon: Icons.domain_rounded,
                    label: 'Blocks',
                    route: AppRouter.blocks,
                    currentRoute: currentRoute,
                  ),
                  _DrawerItem(
                    icon: Icons.local_hospital_rounded,
                    label: 'Posyandu',
                    route: AppRouter.posyandu,
                    currentRoute: currentRoute,
                  ),
                  _DrawerItem(
                    icon: Icons.groups_rounded,
                    label: 'Organization',
                    route: AppRouter.organization,
                    currentRoute: currentRoute,
                  ),

                  // ── Finance ──────────────────────────────────
                  const _DrawerGroupLabel(label: 'FINANCE'),
                  _DrawerItem(
                    icon: Icons.account_balance_wallet_rounded,
                    label: 'Finance',
                    route: AppRouter.finance,
                    currentRoute: currentRoute,
                  ),
                  _DrawerItem(
                    icon: Icons.payment_rounded,
                    label: 'Payments',
                    route: AppRouter.payments,
                    currentRoute: currentRoute,
                  ),
                  _DrawerItem(
                    icon: Icons.bar_chart_rounded,
                    label: 'Reports',
                    route: AppRouter.reports,
                    currentRoute: currentRoute,
                  ),

                  // ── Administration ───────────────────────────
                  const _DrawerGroupLabel(label: 'ADMINISTRATION'),
                  _DrawerItem(
                    icon: Icons.manage_accounts_rounded,
                    label: 'User Management',
                    route: AppRouter.users,
                    currentRoute: currentRoute,
                  ),
                  _DrawerItem(
                    icon: Icons.admin_panel_settings_rounded,
                    label: 'Roles & Permissions',
                    route: AppRouter.roles,
                    currentRoute: currentRoute,
                  ),
                  _DrawerItem(
                    icon: Icons.perm_media_rounded,
                    label: 'Media Manager',
                    route: AppRouter.media,
                    currentRoute: currentRoute,
                  ),

                  const Divider(height: 24, indent: 20, endIndent: 20),

                  // ── Settings ─────────────────────────────────
                  _DrawerItem(
                    icon: Icons.settings_rounded,
                    label: 'Settings',
                    route: AppRouter.settings,
                    currentRoute: currentRoute,
                  ),

                  // ── Logout ───────────────────────────────────
                  _DrawerItem(
                    icon: Icons.logout_rounded,
                    label: 'Logout',
                    route: AppRouter.login,
                    currentRoute: currentRoute,
                    isLogout: true,
                  ),
                ],
              ),
            ),

            // ── Version footer ───────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: Text(
                'CiviCore v1.0.0 • Dwipapuri',
                style: GoogleFonts.inter(fontSize: 11, color: Colors.white24),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────
// Private sub-widgets
// ──────────────────────────────────────────────────────────────

class _DrawerHeader extends StatelessWidget {
  const _DrawerHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.accent,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.apartment_rounded,
              color: AppColors.primary,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Dwipapuri.',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              Text(
                'Community Management',
                style: GoogleFonts.inter(fontSize: 11, color: Colors.white54),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DrawerGroupLabel extends StatelessWidget {
  final String label;

  const _DrawerGroupLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 4),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: Colors.white30,
          letterSpacing: 1.4,
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String route;
  final String currentRoute;
  final bool isLogout;

  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.route,
    required this.currentRoute,
    this.isLogout = false,
  });

  bool get _isActive => !isLogout && currentRoute == route;

  Color _iconColor() {
    if (_isActive) return AppColors.accent;
    if (isLogout) return Colors.redAccent.shade100;
    return Colors.white60;
  }

  Color _textColor() {
    if (_isActive) return AppColors.accent;
    if (isLogout) return Colors.redAccent.shade100;
    return Colors.white70;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 1),
      child: Material(
        color: _isActive
            ? AppColors.accent.withValues(alpha: 0.14)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          splashColor: AppColors.accent.withValues(alpha: 0.12),
          onTap: () {
            Navigator.pop(context); // close drawer first
            if (isLogout) {
              Navigator.pushNamedAndRemoveUntil(
                  context, route, (_) => false);
            } else if (currentRoute != route) {
              Navigator.pushNamed(context, route);
            }
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            child: Row(
              children: [
                Icon(icon, size: 20, color: _iconColor()),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight:
                          _isActive ? FontWeight.w600 : FontWeight.w400,
                      color: _textColor(),
                    ),
                  ),
                ),
                if (_isActive)
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: AppColors.accent,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
