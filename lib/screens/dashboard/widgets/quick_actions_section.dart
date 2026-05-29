import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../app/theme/app_colors.dart';

// ── Data model ────────────────────────────────────────────────

class _Action {
  final IconData icon;
  final String label;
  final Color color;

  const _Action({
    required this.icon,
    required this.label,
    required this.color,
  });
}

const _quickActions = <_Action>[
  _Action(
    icon: Icons.person_add_rounded,
    label: 'Register\nResident',
    color: AppColors.info,
  ),
  _Action(
    icon: Icons.add_card_rounded,
    label: 'New\nPayment',
    color: AppColors.success,
  ),
  _Action(
    icon: Icons.campaign_rounded,
    label: 'Broadcast',
    color: AppColors.warning,
  ),
  _Action(
    icon: Icons.summarize_rounded,
    label: 'Generate\nReport',
    color: AppColors.violet,
  ),
];

// ── Section widget ────────────────────────────────────────────

class QuickActionsSection extends StatelessWidget {
  const QuickActionsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            for (int i = 0; i < _quickActions.length; i++) ...[
              Expanded(child: _ActionButton(action: _quickActions[i])),
              if (i < _quickActions.length - 1) const SizedBox(width: 10),
            ],
          ],
        ),
      ],
    );
  }
}

// ── Button tile ───────────────────────────────────────────────

class _ActionButton extends StatelessWidget {
  final _Action action;

  const _ActionButton({required this.action});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      onTap: () {},
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding:
            const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
        decoration: BoxDecoration(
          color: action.color.withValues(alpha: isDark ? 0.15 : 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: action.color.withValues(alpha: 0.22)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(action.icon, color: action.color, size: 24),
            const SizedBox(height: 7),
            Text(
              action.label,
              style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: action.color,
                height: 1.3,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
