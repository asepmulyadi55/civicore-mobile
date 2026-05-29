import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../app/theme/app_colors.dart';

// ── Data model ────────────────────────────────────────────────

enum ActivityStatus { success, pending, overdue }

class _ActivityItem {
  final String name;
  final String activityType;
  final String unit;
  final String timeAgo;
  final ActivityStatus status;

  const _ActivityItem({
    required this.name,
    required this.activityType,
    required this.unit,
    required this.timeAgo,
    required this.status,
  });
}

// ── Static data ───────────────────────────────────────────────

const _items = <_ActivityItem>[
  _ActivityItem(
    name: 'Ahmad Fauzi',
    activityType: 'Monthly Fee Paid',
    unit: 'Block A-101',
    timeAgo: '10 min ago',
    status: ActivityStatus.success,
  ),
  _ActivityItem(
    name: 'Siti Rahayu',
    activityType: 'Registration Request',
    unit: 'Block B-203',
    timeAgo: '25 min ago',
    status: ActivityStatus.pending,
  ),
  _ActivityItem(
    name: 'Budi Santoso',
    activityType: 'Monthly Fee Paid',
    unit: 'Block C-301',
    timeAgo: '1 hr ago',
    status: ActivityStatus.success,
  ),
  _ActivityItem(
    name: 'Dewi Kusuma',
    activityType: 'Late Payment Alert',
    unit: 'Block A-105',
    timeAgo: '2 hr ago',
    status: ActivityStatus.overdue,
  ),
  _ActivityItem(
    name: 'Rizky Pratama',
    activityType: 'Monthly Fee Paid',
    unit: 'Block B-210',
    timeAgo: '3 hr ago',
    status: ActivityStatus.success,
  ),
  _ActivityItem(
    name: 'Nurul Hidayah',
    activityType: 'Registration Request',
    unit: 'Block C-302',
    timeAgo: '5 hr ago',
    status: ActivityStatus.pending,
  ),
];

// ── Section widget ────────────────────────────────────────────

class RecentActivitySection extends StatelessWidget {
  const RecentActivitySection({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Activity',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            TextButton(
              onPressed: () {},
              style: TextButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              ),
              child: Text(
                'View all',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: isDark ? AppColors.accent : AppColors.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Card(
          child: Column(
            children: [
              for (int i = 0; i < _items.length; i++) ...[
                _ActivityTile(item: _items[i]),
                if (i < _items.length - 1)
                  const Divider(height: 1, indent: 64, endIndent: 16),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

// ── Tile ──────────────────────────────────────────────────────

class _ActivityTile extends StatelessWidget {
  final _ActivityItem item;

  const _ActivityTile({required this.item});

  Color get _statusColor => switch (item.status) {
        ActivityStatus.success => AppColors.success,
        ActivityStatus.pending => AppColors.warning,
        ActivityStatus.overdue => AppColors.error,
      };

  String get _statusLabel => switch (item.status) {
        ActivityStatus.success => 'Success',
        ActivityStatus.pending => 'Pending',
        ActivityStatus.overdue => 'Overdue',
      };

  String get _initials {
    final parts = item.name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}';
    return parts[0][0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final color = _statusColor;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          // Avatar
          CircleAvatar(
            radius: 22,
            backgroundColor: color.withValues(alpha: 0.12),
            child: Text(
              _initials,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),

          const SizedBox(width: 12),

          // Name + detail
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${item.activityType}  ·  ${item.unit}',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.50),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          // Status badge + time
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _statusLabel,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                item.timeAgo,
                style: GoogleFonts.inter(
                  fontSize: 11,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.38),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
