import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Reusable dashboard stat card.
/// Shows an icon, a value, a label, and an optional badge chip.
/// [isGrowthBadge] = true adds ↑/↓ arrow to the badge (for % growth).
class StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  /// Optional badge text shown in top-right corner.
  final String? badge;

  /// Override badge chip color (defaults to [color]).
  final Color? badgeColor;

  /// When true the badge shows an arrow icon (use for % growth figures).
  final bool isGrowthBadge;

  /// Direction of the growth arrow (only used when [isGrowthBadge] == true).
  final bool growthPositive;

  const StatCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    this.badge,
    this.badgeColor,
    this.isGrowthBadge = false,
    this.growthPositive = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF17221E) : Colors.white;
    final chipColor = badgeColor ?? color;

    return Card(
      color: cardColor,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Icon container
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),

                // Badge chip
                if (badge != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: chipColor.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isGrowthBadge) ...[
                          Icon(
                            growthPositive
                                ? Icons.arrow_upward_rounded
                                : Icons.arrow_downward_rounded,
                            size: 10,
                            color: chipColor,
                          ),
                          const SizedBox(width: 2),
                        ],
                        Text(
                          badge!,
                          style: GoogleFonts.inter(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: chipColor,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),

            const Spacer(),

            Text(
              value,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 11,
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.50),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
