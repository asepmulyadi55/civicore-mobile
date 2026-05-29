import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app/theme/app_colors.dart';
import '../../core/widgets/app_scaffold.dart';
import 'widgets/stat_card.dart';
import 'widgets/recent_activity_section.dart';
import 'widgets/quick_actions_section.dart';
import 'widgets/community_status_section.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppScaffold(
      title: 'Dashboard',
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Greeting ──────────────────────────────────────
            _GreetingHeader(isDark: isDark),

            const SizedBox(height: 24),

            // ── Stat cards 2×2 ────────────────────────────────
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.35,
              children: const [
                StatCard(
                  icon: Icons.account_balance_wallet_rounded,
                  label: 'Total Collections',
                  value: 'Rp 15,75 M',
                  color: AppColors.success,
                  badge: '12.5%',
                  isGrowthBadge: true,
                  growthPositive: true,
                ),
                StatCard(
                  icon: Icons.pending_actions_rounded,
                  label: 'Pending Approvals',
                  value: '3',
                  color: AppColors.warning,
                  badge: 'Needs Review',
                  badgeColor: AppColors.warning,
                ),
                StatCard(
                  icon: Icons.priority_high_rounded,
                  label: 'Unpaid Residents',
                  value: '7',
                  color: AppColors.error,
                  badge: 'Attention',
                  badgeColor: AppColors.error,
                ),
                StatCard(
                  icon: Icons.people_alt_rounded,
                  label: 'Active Residents',
                  value: '142',
                  color: AppColors.info,
                  badge: 'All Blocks',
                  badgeColor: AppColors.info,
                ),
              ],
            ),

            const SizedBox(height: 28),

            // ── Quick Actions ─────────────────────────────────
            const QuickActionsSection(),

            const SizedBox(height: 28),

            // ── Admin Memo ────────────────────────────────────
            _AdminMemo(isDark: isDark),

            const SizedBox(height: 28),

            // ── Recent Activity ───────────────────────────────
            const RecentActivitySection(),

            const SizedBox(height: 28),

            // ── Community Payment Status ──────────────────────
            const CommunityStatusSection(),
          ],
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────
// Private sub-widgets
// ──────────────────────────────────────────────────────────────

class _GreetingHeader extends StatelessWidget {
  final bool isDark;

  const _GreetingHeader({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Good morning,',
              style: GoogleFonts.inter(
                fontSize: 13,
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.55),
              ),
            ),
            const SizedBox(height: 3),
            Text(
              'Administrator 👋',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),

        // Avatar chip
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: AppColors.accent.withValues(alpha: isDark ? 0.18 : 0.12),
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.accent.withValues(alpha: 0.45),
              width: 1.5,
            ),
          ),
          child: Center(
            child: Text(
              'AD',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.accent,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AdminMemo extends StatelessWidget {
  final bool isDark;

  const _AdminMemo({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: isDark ? 0.10 : 0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.30)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline_rounded,
              color: AppColors.warning, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Admin Memo',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.warning,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Monthly fee collection for May 2025 is due on the 10th. '
                  'Please remind Block B and C coordinators to submit outstanding payments.',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    height: 1.55,
                    color: isDark
                        ? Colors.white70
                        : AppColors.textLight.withValues(alpha: 0.72),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
