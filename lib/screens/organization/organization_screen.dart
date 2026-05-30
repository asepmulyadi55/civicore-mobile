import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app/theme/app_colors.dart';
import '../../core/widgets/app_scaffold.dart';

// ── Static data ───────────────────────────────────────────────

class _OrgPeriod {
  final String label;
  final bool isActive;
  const _OrgPeriod(this.label, this.isActive);
}

class _OrgPosition {
  final String name;
  final String title;
  final String phone;
  final String? parentTitle;
  final bool isRoot;

  const _OrgPosition({
    required this.name,
    required this.title,
    required this.phone,
    this.parentTitle,
    this.isRoot = false,
  });
}

final _periods = const [
  _OrgPeriod('2024 – 2026', true),
  _OrgPeriod('2022 – 2024', false),
  _OrgPeriod('2020 – 2022', false),
];

final _positions = const [
  _OrgPosition(name: 'H. Muhamad Ridwan', title: 'Chairperson', phone: '0812-3456-7890', isRoot: true),
  _OrgPosition(name: 'Ir. Suharto', title: 'Vice Chairperson', phone: '0813-2345-6789', parentTitle: 'Chairperson'),
  _OrgPosition(name: 'Dewi Ratnasari, S.E.', title: 'Secretary', phone: '0857-1234-5678', parentTitle: 'Chairperson'),
  _OrgPosition(name: 'Ahmad Fauzi', title: 'Treasurer', phone: '0878-9012-3456', parentTitle: 'Chairperson'),
  _OrgPosition(name: 'Budi Santoso', title: 'Block A Coordinator', phone: '0812-8765-4321', parentTitle: 'Vice Chairperson'),
  _OrgPosition(name: 'Rina Marlina', title: 'Block B Coordinator', phone: '0813-9876-5432', parentTitle: 'Vice Chairperson'),
  _OrgPosition(name: 'Nurul Hidayah', title: 'Block C Coordinator', phone: '0878-6543-2109', parentTitle: 'Vice Chairperson'),
  _OrgPosition(name: 'Hendra Wijaya', title: 'Security Head', phone: '0812-3333-4444', parentTitle: 'Chairperson'),
];

// ── Screen ────────────────────────────────────────────────────

class OrganizationScreen extends StatefulWidget {
  const OrganizationScreen({super.key});

  @override
  State<OrganizationScreen> createState() => _OrganizationScreenState();
}

class _OrganizationScreenState extends State<OrganizationScreen> {
  int _selectedPeriod = 0;

  @override
  Widget build(BuildContext context) {
    final root = _positions.firstWhere((p) => p.isRoot);
    final others = _positions.where((p) => !p.isRoot).toList();

    return AppScaffold(
      title: 'Organization',
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Period tabs
            Text('Period', style: GoogleFonts.inter(fontSize: 12, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.50))),
            const SizedBox(height: 8),
            Row(
              children: List.generate(_periods.length, (i) {
                final p = _periods[i];
                final isSelected = i == _selectedPeriod;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedPeriod = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primary : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: isSelected ? AppColors.primary : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.20)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (p.isActive) ...[
                            Container(width: 6, height: 6, decoration: const BoxDecoration(color: AppColors.success, shape: BoxShape.circle)),
                            const SizedBox(width: 6),
                          ],
                          Text(
                            p.label,
                            style: GoogleFonts.inter(
                              fontSize: 12, fontWeight: FontWeight.w500,
                              color: isSelected ? Colors.white : Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),

            const SizedBox(height: 24),

            // Root (Chairperson)
            Center(child: _OrgCard(position: root, isRoot: true)),

            // Connector line
            Center(child: Container(width: 2, height: 28, color: AppColors.primary.withValues(alpha: 0.25))),

            // Other positions
            ...others.map((p) => _OrgRow(position: p)),
          ],
        ),
      ),
    );
  }
}

// ── Org card ──────────────────────────────────────────────────

class _OrgCard extends StatelessWidget {
  final _OrgPosition position;
  final bool isRoot;

  const _OrgCard({required this.position, this.isRoot = false});

  String get _initials {
    final parts = position.name.replaceAll(RegExp(r'[^a-zA-Z\s]'), '').trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}';
    return parts[0][0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: isRoot ? double.infinity : null,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isRoot
            ? (isDark ? AppColors.darkCard : AppColors.primary)
            : (isDark ? AppColors.darkCard : Colors.white),
        borderRadius: BorderRadius.circular(14),
        border: isRoot ? null : Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
        boxShadow: isRoot ? [BoxShadow(color: AppColors.primary.withValues(alpha: 0.20), blurRadius: 16, offset: const Offset(0, 4))] : null,
      ),
      child: Row(
        mainAxisSize: isRoot ? MainAxisSize.max : MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: isRoot ? 26 : 20,
            backgroundColor: isRoot ? AppColors.accent.withValues(alpha: 0.20) : AppColors.primary.withValues(alpha: 0.10),
            child: Text(
              _initials,
              style: GoogleFonts.plusJakartaSans(
                fontSize: isRoot ? 15 : 12,
                fontWeight: FontWeight.w700,
                color: isRoot ? AppColors.accent : AppColors.primary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(position.name, style: GoogleFonts.inter(fontSize: isRoot ? 14 : 13, fontWeight: FontWeight.w600, color: isRoot ? Colors.white : Theme.of(context).colorScheme.onSurface)),
              const SizedBox(height: 2),
              Text(position.title, style: GoogleFonts.inter(fontSize: 12, color: isRoot ? Colors.white60 : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.50))),
              const SizedBox(height: 2),
              Text(position.phone, style: GoogleFonts.inter(fontSize: 11, color: isRoot ? AppColors.accent.withValues(alpha: 0.80) : AppColors.info)),
            ]),
          ),
        ],
      ),
    );
  }
}

class _OrgRow extends StatelessWidget {
  final _OrgPosition position;
  const _OrgRow({required this.position});

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Row(
        children: [
          const SizedBox(width: 28),
          Container(width: 24, height: 2, color: AppColors.primary.withValues(alpha: 0.18)),
          Expanded(child: _OrgCard(position: position)),
        ],
      ),
      const SizedBox(height: 10),
    ]);
  }
}
