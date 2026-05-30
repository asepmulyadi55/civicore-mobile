import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app/theme/app_colors.dart';
import '../../core/widgets/app_scaffold.dart';
import 'resident_overview_screen.dart';

// ── Static data ───────────────────────────────────────────────

class _Resident {
  final String name;
  final String block;
  final String unit;
  final String houseStatus;
  final String fee;
  final int familyCount;
  final bool isActive;

  const _Resident({
    required this.name,
    required this.block,
    required this.unit,
    required this.houseStatus,
    required this.fee,
    required this.familyCount,
    required this.isActive,
  });

  String get initials {
    final p = name.trim().split(' ');
    return p.length >= 2 ? '${p[0][0]}${p[1][0]}' : p[0][0].toUpperCase();
  }
}

const _residents = <_Resident>[
  _Resident(name: 'Ahmad Fauzi', block: 'Block A', unit: 'A-101', houseStatus: 'Owner', fee: 'Rp 150.000', familyCount: 4, isActive: true),
  _Resident(name: 'Siti Rahayu', block: 'Block B', unit: 'B-203', houseStatus: 'Rented', fee: 'Rp 125.000', familyCount: 2, isActive: true),
  _Resident(name: 'Budi Santoso', block: 'Block C', unit: 'C-301', houseStatus: 'Owner', fee: 'Rp 150.000', familyCount: 5, isActive: true),
  _Resident(name: 'Dewi Kusuma', block: 'Block A', unit: 'A-105', houseStatus: 'Owner', fee: 'Rp 150.000', familyCount: 3, isActive: true),
  _Resident(name: 'Rizky Pratama', block: 'Block B', unit: 'B-210', houseStatus: 'Rented', fee: 'Rp 125.000', familyCount: 1, isActive: true),
  _Resident(name: 'Nurul Hidayah', block: 'Block C', unit: 'C-302', houseStatus: 'Owner', fee: 'Rp 150.000', familyCount: 6, isActive: false),
  _Resident(name: 'Hendra Wijaya', block: 'Block A', unit: 'A-108', houseStatus: 'Vacant', fee: '-', familyCount: 0, isActive: false),
  _Resident(name: 'Rina Marlina', block: 'Block B', unit: 'B-205', houseStatus: 'Owner', fee: 'Rp 150.000', familyCount: 3, isActive: true),
  _Resident(name: 'Dian Purnomo', block: 'Block C', unit: 'C-305', houseStatus: 'Rented', fee: 'Rp 125.000', familyCount: 2, isActive: true),
  _Resident(name: 'Yusuf Halim', block: 'Block A', unit: 'A-110', houseStatus: 'Owner', fee: 'Rp 150.000', familyCount: 4, isActive: true),
];

const _avatarColors = [AppColors.info, AppColors.success, AppColors.violet, AppColors.warning, AppColors.error];

// ── Screen ────────────────────────────────────────────────────

class ResidentsScreen extends StatefulWidget {
  const ResidentsScreen({super.key});

  @override
  State<ResidentsScreen> createState() => _ResidentsScreenState();
}

class _ResidentsScreenState extends State<ResidentsScreen> {
  String _searchQuery = '';
  String _selectedBlock = 'All';
  String _selectedStatus = 'All';

  List<_Resident> get _filtered {
    return _residents.where((r) {
      final matchesSearch = _searchQuery.isEmpty ||
          r.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          r.unit.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesBlock =
          _selectedBlock == 'All' || r.block == _selectedBlock;
      final matchesStatus = _selectedStatus == 'All' ||
          (_selectedStatus == 'Active' && r.isActive) ||
          (_selectedStatus == 'Inactive' && !r.isActive);
      return matchesSearch && matchesBlock && matchesStatus;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;

    return AppScaffold(
      title: 'Residents',
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showResidentForm(context),
        icon: const Icon(Icons.person_add_rounded),
        label: const Text('Add Resident'),
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.primary,
      ),
      body: Column(
        children: [
          // ── Filter bar ────────────────────────────────────
          _FilterBar(
            onSearch: (v) => setState(() => _searchQuery = v),
            selectedBlock: _selectedBlock,
            onBlockChanged: (v) => setState(() => _selectedBlock = v),
            selectedStatus: _selectedStatus,
            onStatusChanged: (v) => setState(() => _selectedStatus = v),
          ),

          // ── Stats row ─────────────────────────────────────
          _StatsRow(total: _residents.length, active: _residents.where((r) => r.isActive).length),

          // ── List ──────────────────────────────────────────
          Expanded(
            child: filtered.isEmpty
                ? _EmptyState()
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, i) =>
                        _ResidentCard(resident: filtered[i], index: i),
                  ),
          ),
        ],
      ),
    );
  }

  void _showResidentForm(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const _ResidentFormSheet(),
    );
  }
}

// ── Filter bar ────────────────────────────────────────────────

class _FilterBar extends StatelessWidget {
  final ValueChanged<String> onSearch;
  final String selectedBlock;
  final ValueChanged<String> onBlockChanged;
  final String selectedStatus;
  final ValueChanged<String> onStatusChanged;

  const _FilterBar({
    required this.onSearch,
    required this.selectedBlock,
    required this.onBlockChanged,
    required this.selectedStatus,
    required this.onStatusChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Column(
        children: [
          // Search
          TextField(
            onChanged: onSearch,
            style: GoogleFonts.inter(fontSize: 14),
            decoration: InputDecoration(
              hintText: 'Search name or unit…',
              prefixIcon: const Icon(Icons.search_rounded, size: 20),
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
            ),
          ),
          const SizedBox(height: 8),
          // Chips row
          Row(
            children: [
              Expanded(
                child: _DropdownChip<String>(
                  value: selectedBlock,
                  items: const ['All', 'Block A', 'Block B', 'Block C'],
                  onChanged: onBlockChanged,
                  prefix: 'Block: ',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _DropdownChip<String>(
                  value: selectedStatus,
                  items: const ['All', 'Active', 'Inactive'],
                  onChanged: onStatusChanged,
                  prefix: 'Status: ',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DropdownChip<T> extends StatelessWidget {
  final T value;
  final List<T> items;
  final ValueChanged<T> onChanged;
  final String prefix;

  const _DropdownChip({
    required this.value,
    required this.items,
    required this.onChanged,
    required this.prefix,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          isDense: true,
          style: GoogleFonts.inter(
            fontSize: 13,
            color: Theme.of(context).colorScheme.onSurface,
          ),
          items: items.map((e) => DropdownMenuItem<T>(
            value: e,
            child: Text('$prefix$e', style: GoogleFonts.inter(fontSize: 13)),
          )).toList(),
          onChanged: (v) { if (v != null) onChanged(v); },
        ),
      ),
    );
  }
}

// ── Stats row ─────────────────────────────────────────────────

class _StatsRow extends StatelessWidget {
  final int total;
  final int active;

  const _StatsRow({required this.total, required this.active});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: Row(
        children: [
          Text('$total residents', style: GoogleFonts.inter(fontSize: 13, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.55))),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(color: AppColors.success.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(20)),
            child: Text('$active active', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.success)),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(color: AppColors.error.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(20)),
            child: Text('${total - active} inactive', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}

// ── Resident card ─────────────────────────────────────────────

class _ResidentCard extends StatelessWidget {
  final _Resident resident;
  final int index;

  const _ResidentCard({required this.resident, required this.index});

  Color get _avatarColor => _avatarColors[index % _avatarColors.length];

  String get _houseStatusLabel => switch (resident.houseStatus) {
    'Owner' => 'Owner-occupied',
    'Rented' => 'Rented',
    _ => 'Vacant',
  };

  Color get _houseStatusColor => switch (resident.houseStatus) {
    'Owner' => AppColors.info,
    'Rented' => AppColors.warning,
    _ => AppColors.textMuted,
  };

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showDetail(context),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // Avatar
              CircleAvatar(
                radius: 24,
                backgroundColor: _avatarColor.withValues(alpha: 0.15),
                child: Text(
                  resident.initials,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14, fontWeight: FontWeight.w700, color: _avatarColor,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            resident.name,
                            style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        _StatusBadge(isActive: resident.isActive),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${resident.block} · ${resident.unit}',
                      style: GoogleFonts.inter(fontSize: 12, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.50)),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        _InfoChip(label: _houseStatusLabel, color: _houseStatusColor),
                        const SizedBox(width: 6),
                        _InfoChip(label: '${resident.familyCount} members', color: AppColors.info),
                        const SizedBox(width: 6),
                        _InfoChip(label: resident.fee, color: AppColors.success),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.chevron_right_rounded, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.30)),
            ],
          ),
        ),
      ),
    );
  }

  void _showDetail(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ResidentOverviewScreen(
          args: ResidentOverviewArgs(
            name: resident.name,
            block: resident.block,
            unit: resident.unit,
            houseStatus: resident.houseStatus,
            fee: resident.fee,
            familyCount: resident.familyCount,
            isActive: resident.isActive,
            avatarColor: _avatarColor,
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final bool isActive;
  const _StatusBadge({required this.isActive});

  @override
  Widget build(BuildContext context) {
    final color = isActive ? AppColors.success : AppColors.textMuted;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(20)),
      child: Text(
        isActive ? 'Active' : 'Inactive',
        style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w600, color: color),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label;
  final Color color;
  const _InfoChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.09), borderRadius: BorderRadius.circular(6)),
      child: Text(label, style: GoogleFonts.inter(fontSize: 10, color: color, fontWeight: FontWeight.w500)),
    );
  }
}

// ── Add/Edit bottom sheet form ────────────────────────────────

class _ResidentFormSheet extends StatefulWidget {
  const _ResidentFormSheet();

  @override
  State<_ResidentFormSheet> createState() => _ResidentFormSheetState();
}

class _ResidentFormSheetState extends State<_ResidentFormSheet> {
  String _selectedBlock = 'Block A';
  String _selectedStatus = 'Owner';

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.75,
        maxChildSize: 0.92,
        builder: (_, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 16),
            Text('Register Resident', style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 20),
            _FormLabel('Full Name'),
            const SizedBox(height: 6),
            TextFormField(decoration: const InputDecoration(hintText: 'e.g. Ahmad Fauzi')),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _FormLabel('Block'),
                const SizedBox(height: 6),
                _DropdownChip<String>(value: _selectedBlock, items: const ['Block A', 'Block B', 'Block C'], onChanged: (v) => setState(() => _selectedBlock = v), prefix: ''),
              ])),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _FormLabel('Unit Number'),
                const SizedBox(height: 6),
                TextFormField(decoration: const InputDecoration(hintText: 'e.g. A-101')),
              ])),
            ]),
            const SizedBox(height: 16),
            _FormLabel('House Status'),
            const SizedBox(height: 6),
            _DropdownChip<String>(value: _selectedStatus, items: const ['Owner', 'Rented', 'Vacant'], onChanged: (v) => setState(() => _selectedStatus = v), prefix: ''),
            const SizedBox(height: 16),
            _FormLabel('Monthly Fee (Rp)'),
            const SizedBox(height: 6),
            TextFormField(keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: '150000')),
            const SizedBox(height: 28),
            SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Save Resident'))),
          ],
        ),
      ),
    );
  }
}

class _FormLabel extends StatelessWidget {
  final String text;
  const _FormLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(text, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.65)));
  }
}

// ── Empty state ───────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(Icons.people_outline_rounded, size: 56, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.25)),
        const SizedBox(height: 12),
        Text('No residents found', style: GoogleFonts.inter(fontSize: 14, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.45))),
      ]),
    );
  }
}
