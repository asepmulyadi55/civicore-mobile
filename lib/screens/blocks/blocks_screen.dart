import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app/theme/app_colors.dart';
import '../../core/widgets/app_scaffold.dart';

// ── Static data ───────────────────────────────────────────────

class _Block {
  final String name;
  final String description;
  final int totalUnits;
  final int ownerOccupied;
  final int rented;
  final int vacant;
  final bool isActive;
  final List<String> coordinators;
  final List<_Unit> units;

  const _Block({
    required this.name,
    required this.description,
    required this.totalUnits,
    required this.ownerOccupied,
    required this.rented,
    required this.vacant,
    required this.isActive,
    required this.coordinators,
    required this.units,
  });
}

class _Unit {
  final String number;
  final String status;
  final String residentName;

  const _Unit({required this.number, required this.status, required this.residentName});
}

final _blocks = <_Block>[
  _Block(
    name: 'Block A', description: 'North Wing — 24 units', totalUnits: 24,
    ownerOccupied: 18, rented: 4, vacant: 2, isActive: true,
    coordinators: ['Ahmad F.', 'Budi S.'],
    units: const [
      _Unit(number: 'A-101', status: 'Owner', residentName: 'Ahmad Fauzi'),
      _Unit(number: 'A-102', status: 'Owner', residentName: 'Siti Aminah'),
      _Unit(number: 'A-103', status: 'Rented', residentName: 'Rizky P.'),
      _Unit(number: 'A-104', status: 'Vacant', residentName: '—'),
      _Unit(number: 'A-105', status: 'Owner', residentName: 'Dewi Kusuma'),
      _Unit(number: 'A-106', status: 'Owner', residentName: 'Hendra W.'),
    ],
  ),
  _Block(
    name: 'Block B', description: 'East Wing — 20 units', totalUnits: 20,
    ownerOccupied: 12, rented: 5, vacant: 3, isActive: true,
    coordinators: ['Rina M.'],
    units: const [
      _Unit(number: 'B-201', status: 'Owner', residentName: 'Yusuf Halim'),
      _Unit(number: 'B-202', status: 'Rented', residentName: 'Siti Rahayu'),
      _Unit(number: 'B-203', status: 'Owner', residentName: 'Dian P.'),
      _Unit(number: 'B-204', status: 'Vacant', residentName: '—'),
      _Unit(number: 'B-205', status: 'Rented', residentName: 'Rina Marlina'),
    ],
  ),
  _Block(
    name: 'Block C', description: 'South Wing — 18 units', totalUnits: 18,
    ownerOccupied: 8, rented: 4, vacant: 6, isActive: true,
    coordinators: ['Nurul H.'],
    units: const [
      _Unit(number: 'C-301', status: 'Owner', residentName: 'Budi Santoso'),
      _Unit(number: 'C-302', status: 'Owner', residentName: 'Nurul Hidayah'),
      _Unit(number: 'C-303', status: 'Vacant', residentName: '—'),
      _Unit(number: 'C-304', status: 'Rented', residentName: 'Irfan M.'),
      _Unit(number: 'C-305', status: 'Owner', residentName: 'Dian Purnomo'),
    ],
  ),
];

// ── Screen ────────────────────────────────────────────────────

class BlocksScreen extends StatelessWidget {
  const BlocksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Blocks',
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddBlock(context),
        icon: const Icon(Icons.add_home_rounded),
        label: const Text('Add Block'),
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.primary,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        itemCount: _blocks.length,
        separatorBuilder: (_, _) => const SizedBox(height: 14),
        itemBuilder: (context, i) => _BlockCard(block: _blocks[i]),
      ),
    );
  }

  void _showAddBlock(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => const _AddBlockSheet(),
    );
  }
}

// ── Block card ────────────────────────────────────────────────

class _BlockCard extends StatelessWidget {
  final _Block block;

  const _BlockCard({required this.block});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showUnits(context),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row
              Row(
                children: [
                  Container(
                    width: 42, height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.domain_rounded, color: AppColors.primary, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(block.name, style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w700)),
                      Text(block.description, style: GoogleFonts.inter(fontSize: 12, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.50))),
                    ],
                  )),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: AppColors.success.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(20)),
                    child: Text('Active', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.success)),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Stats row
              Row(
                children: [
                  _UnitStat(label: 'Total', value: '${block.totalUnits}', color: AppColors.info),
                  _UnitStat(label: 'Owner', value: '${block.ownerOccupied}', color: AppColors.success),
                  _UnitStat(label: 'Rented', value: '${block.rented}', color: AppColors.warning),
                  _UnitStat(label: 'Vacant', value: '${block.vacant}', color: AppColors.textMuted),
                ],
              ),

              const SizedBox(height: 14),
              const Divider(height: 1),
              const SizedBox(height: 12),

              // Coordinators
              Row(
                children: [
                  const Icon(Icons.badge_rounded, size: 14, color: AppColors.textMuted),
                  const SizedBox(width: 6),
                  Text('Coordinators: ', style: GoogleFonts.inter(fontSize: 12, color: AppColors.textMuted)),
                  Expanded(
                    child: Text(
                      block.coordinators.join(', '),
                      style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  TextButton(
                    onPressed: () => _showUnits(context),
                    style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                    child: Text('View units', style: GoogleFonts.inter(fontSize: 12, color: AppColors.accent.withValues(alpha: 0.9))),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showUnits(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _UnitsSheet(block: block),
    );
  }
}

class _UnitStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _UnitStat({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(value, style: GoogleFonts.plusJakartaSans(fontSize: 20, fontWeight: FontWeight.w700, color: color)),
          Text(label, style: GoogleFonts.inter(fontSize: 11, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.45))),
        ],
      ),
    );
  }
}

// ── Units bottom sheet ────────────────────────────────────────

class _UnitsSheet extends StatelessWidget {
  final _Block block;

  const _UnitsSheet({required this.block});

  Color _statusColor(String s) => switch (s) {
    'Owner' => AppColors.info,
    'Rented' => AppColors.warning,
    _ => AppColors.textMuted,
  };

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.65,
      maxChildSize: 0.90,
      builder: (_, ctrl) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: Row(
              children: [
                Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
                const Spacer(),
                Text('${block.name} Units', style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w600)),
                const Spacer(),
                IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.separated(
              controller: ctrl,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              itemCount: block.units.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (_, i) {
                final unit = block.units[i];
                final color = _statusColor(unit.status);
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: BorderSide(color: Theme.of(context).brightness == Brightness.dark ? AppColors.borderDark : AppColors.borderLight),
                  ),
                  leading: Container(
                    width: 38, height: 38,
                    decoration: BoxDecoration(color: color.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(8)),
                    child: Center(child: Text(unit.number.split('-').last, style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w700, color: color))),
                  ),
                  title: Text(unit.number, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500)),
                  subtitle: Text(unit.residentName, style: GoogleFonts.inter(fontSize: 12, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.50))),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: color.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(20)),
                    child: Text(unit.status, style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w600, color: color)),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ── Add Block sheet ───────────────────────────────────────────

class _AddBlockSheet extends StatefulWidget {
  const _AddBlockSheet();

  @override
  State<_AddBlockSheet> createState() => _AddBlockSheetState();
}

class _AddBlockSheetState extends State<_AddBlockSheet> {
  int _totalUnits = 20;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.80,
        maxChildSize: 0.95,
        builder: (_, ctrl) => ListView(
          controller: ctrl,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 16),
            Text('Add Block', style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 20),

            _FL('Block Name'),
            TextFormField(
              style: GoogleFonts.inter(fontSize: 14),
              decoration: const InputDecoration(hintText: 'e.g. Block D', isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12)),
            ),
            const SizedBox(height: 14),

            _FL('Wing / Description'),
            TextFormField(
              style: GoogleFonts.inter(fontSize: 14),
              decoration: const InputDecoration(hintText: 'e.g. West Wing', isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12)),
            ),
            const SizedBox(height: 14),

            _FL('Total Units: $_totalUnits'),
            Slider(
              value: _totalUnits.toDouble(),
              min: 5, max: 50, divisions: 45,
              activeColor: AppColors.primary,
              label: '$_totalUnits units',
              onChanged: (v) => setState(() => _totalUnits = v.round()),
            ),
            const SizedBox(height: 6),

            _FL('Coordinator Name'),
            TextFormField(
              style: GoogleFonts.inter(fontSize: 14),
              decoration: const InputDecoration(hintText: 'Assign a coordinator', isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12)),
            ),
            const SizedBox(height: 14),

            _FL('Coordinator Phone'),
            TextFormField(
              style: GoogleFonts.inter(fontSize: 14),
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(hintText: '08xx-xxxx-xxxx', isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12)),
            ),
            const SizedBox(height: 14),

            _FL('Notes (optional)'),
            TextFormField(
              style: GoogleFonts.inter(fontSize: 14),
              maxLines: 3,
              decoration: const InputDecoration(hintText: 'Additional information…', isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12)),
            ),
            const SizedBox(height: 24),

            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Create Block'),
            ),
          ],
        ),
      ),
    );
  }
}

class _FL extends StatelessWidget {
  final String text;
  const _FL(this.text);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(text, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.60))),
  );
}
