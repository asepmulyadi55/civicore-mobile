import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app/theme/app_colors.dart';
import '../../core/widgets/app_scaffold.dart';

// ── Static data ───────────────────────────────────────────────

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

// null = future, true = approved, false = unpaid
final _reportData = <Map<String, dynamic>>[
  {'unit': 'A-101', 'name': 'Ahmad Fauzi',    'data': [true, true, true, true, true, null, null, null, null, null, null, null]},
  {'unit': 'A-105', 'name': 'Dewi Kusuma',    'data': [true, true, true, true, false, null, null, null, null, null, null, null]},
  {'unit': 'B-203', 'name': 'Siti Rahayu',    'data': [true, true, false, false, false, null, null, null, null, null, null, null]},
  {'unit': 'B-205', 'name': 'Rina Marlina',   'data': [true, true, true, false, false, null, null, null, null, null, null, null]},
  {'unit': 'C-301', 'name': 'Budi Santoso',   'data': [true, true, true, true, true, null, null, null, null, null, null, null]},
  {'unit': 'C-302', 'name': 'Nurul Hidayah',  'data': [true, false, false, false, false, null, null, null, null, null, null, null]},
  {'unit': 'B-210', 'name': 'Rizky Pratama',  'data': [true, true, true, true, true, null, null, null, null, null, null, null]},
  {'unit': 'C-305', 'name': 'Dian Purnomo',   'data': [true, true, true, false, false, null, null, null, null, null, null, null]},
];

// ── Screen ────────────────────────────────────────────────────

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  String _selectedYear = '2025';
  String _selectedBlock = 'All';
  String _searchQuery = '';

  List<Map<String, dynamic>> get _filtered => _reportData.where((r) {
    return _searchQuery.isEmpty ||
        (r['name'] as String).toLowerCase().contains(_searchQuery.toLowerCase()) ||
        (r['unit'] as String).toLowerCase().contains(_searchQuery.toLowerCase());
  }).toList();

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;

    return AppScaffold(
      title: 'Reports',
      actions: [
        IconButton(
          onPressed: () {},
          icon: const Icon(Icons.download_rounded),
          tooltip: 'Export',
        ),
      ],
      body: Column(
        children: [
          // Filter bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                Expanded(child: TextField(
                  onChanged: (v) => setState(() => _searchQuery = v),
                  style: GoogleFonts.inter(fontSize: 14),
                  decoration: const InputDecoration(hintText: 'Search resident…', prefixIcon: Icon(Icons.search_rounded, size: 20), isDense: true, contentPadding: EdgeInsets.symmetric(vertical: 10)),
                )),
                const SizedBox(width: 8),
                SizedBox(width: 95, child: DropdownButtonFormField<String>(
                  initialValue: _selectedYear,
                  isDense: true,
                  decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10)),
                  style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurface),
                  items: const ['2025', '2024', '2023'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                  onChanged: (v) { if (v != null) setState(() => _selectedYear = v); },
                )),
                const SizedBox(width: 8),
                SizedBox(width: 105, child: DropdownButtonFormField<String>(
                  initialValue: _selectedBlock,
                  isDense: true,
                  decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10)),
                  style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurface),
                  items: const ['All', 'Block A', 'Block B', 'Block C'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                  onChanged: (v) { if (v != null) setState(() => _selectedBlock = v); },
                )),
              ],
            ),
          ),

          // Legend
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Row(
              children: [
                _LegendItem(color: AppColors.success, label: 'Approved'),
                const SizedBox(width: 12),
                _LegendItem(color: AppColors.error, label: 'Unpaid'),
                const SizedBox(width: 12),
                _LegendItem(color: Colors.grey, label: 'Future'),
              ],
            ),
          ),

          const Divider(height: 1),

          // Heatmap table (scrollable horizontally)
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: 88 + (_months.length * 40.0) + 52,
                child: Column(
                  children: [
                    // Header
                    _HeatHeader(),
                    // Rows
                    Expanded(
                      child: ListView.separated(
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (_, i) => _HeatRow(row: filtered[i]),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Footer
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              'Generated: May 30, 2025  ·  Year $_selectedYear  ·  ${filtered.length} records',
              style: GoogleFonts.inter(fontSize: 11, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.40)),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Sub-widgets ───────────────────────────────────────────────


class _LegendItem extends StatelessWidget {
  final Color color; final String label;
  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(width: 12, height: 12, decoration: BoxDecoration(color: color.withValues(alpha: 0.25), borderRadius: BorderRadius.circular(3), border: Border.all(color: color.withValues(alpha: 0.50)))),
      const SizedBox(width: 4),
      Text(label, style: GoogleFonts.inter(fontSize: 11, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.60))),
    ],
  );
}

class _HeatHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark ? AppColors.darkCard : Colors.white,
        border: Border(bottom: BorderSide(color: Theme.of(context).brightness == Brightness.dark ? AppColors.borderDark : AppColors.borderLight)),
      ),
      child: Row(
        children: [
          SizedBox(width: 88, child: Padding(padding: const EdgeInsets.only(left: 12), child: Text('Unit / Name', style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w600)))),
          ..._months.map((m) => SizedBox(width: 40, child: Center(child: Text(m, style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.50)))))),
          SizedBox(width: 52, child: Center(child: Text('Total', style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w600)))),
        ],
      ),
    );
  }
}

class _HeatRow extends StatelessWidget {
  final Map<String, dynamic> row;
  const _HeatRow({required this.row});

  @override
  Widget build(BuildContext context) {
    final data = row['data'] as List<bool?>;
    final total = data.where((d) => d == true).length;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 88,
            child: Padding(
              padding: const EdgeInsets.only(left: 12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(row['unit'] as String, style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600)),
                Text(row['name'] as String, style: GoogleFonts.inter(fontSize: 10, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.45)), overflow: TextOverflow.ellipsis),
              ]),
            ),
          ),
          ...data.map((d) {
            final Color cellColor;
            if (d == null) { cellColor = Colors.grey.withValues(alpha: 0.12); }
            else if (d) { cellColor = AppColors.success.withValues(alpha: 0.20); }
            else { cellColor = AppColors.error.withValues(alpha: 0.15); }

            return SizedBox(
              width: 40,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: Container(
                  height: 26,
                  decoration: BoxDecoration(color: cellColor, borderRadius: BorderRadius.circular(4)),
                  child: Center(child: Icon(
                    d == null ? Icons.remove : d ? Icons.check_rounded : Icons.close_rounded,
                    size: 12,
                    color: d == null ? Colors.grey : d ? AppColors.success : AppColors.error,
                  )),
                ),
              ),
            );
          }),
          SizedBox(
            width: 52,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(color: AppColors.success.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(12)),
                child: Text('$total/5', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.success)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
