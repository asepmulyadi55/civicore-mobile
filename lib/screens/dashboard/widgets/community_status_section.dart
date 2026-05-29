import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../app/theme/app_colors.dart';

// ── Data model ────────────────────────────────────────────────

class _BlockStatus {
  final String name;
  final int paid;
  final int total;
  final Color color;

  const _BlockStatus({
    required this.name,
    required this.paid,
    required this.total,
    required this.color,
  });

  double get progress => paid / total;
  String get summary => '$paid/$total units paid';
  String get percentage => '${(progress * 100).round()}%';
}

const _blocks = <_BlockStatus>[
  _BlockStatus(
      name: 'Block A', paid: 18, total: 24, color: AppColors.success),
  _BlockStatus(
      name: 'Block B', paid: 12, total: 20, color: AppColors.warning),
  _BlockStatus(
      name: 'Block C', paid: 8,  total: 18, color: AppColors.error),
];

// ── Section widget ────────────────────────────────────────────

class CommunityStatusSection extends StatelessWidget {
  const CommunityStatusSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Community Payment Status',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                for (int i = 0; i < _blocks.length; i++) ...[
                  _BlockRow(block: _blocks[i]),
                  if (i < _blocks.length - 1) const SizedBox(height: 18),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ── Block row ─────────────────────────────────────────────────

class _BlockRow extends StatelessWidget {
  final _BlockStatus block;

  const _BlockRow({required this.block});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              block.name,
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
            Row(
              children: [
                Text(
                  block.summary,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.50),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  block.percentage,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: block.color,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: block.progress,
            minHeight: 8,
            backgroundColor: block.color.withValues(alpha: 0.12),
            valueColor: AlwaysStoppedAnimation<Color>(block.color),
          ),
        ),
      ],
    );
  }
}
