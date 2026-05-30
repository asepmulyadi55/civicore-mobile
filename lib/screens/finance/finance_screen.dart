import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app/theme/app_colors.dart';
import '../../core/widgets/app_scaffold.dart';

// ── Static data ───────────────────────────────────────────────

class _Transaction {
  final String date;
  final String description;
  final String category;
  final String type; // income / expense
  final String amount;

  const _Transaction({
    required this.date,
    required this.description,
    required this.category,
    required this.type,
    required this.amount,
  });
}

const _transactions = <_Transaction>[
  _Transaction(date: '01 May 2025', description: 'Monthly fee collection', category: 'Fee Collection', type: 'income', amount: '+Rp 15.750.000'),
  _Transaction(date: '03 May 2025', description: 'Water pump maintenance', category: 'Maintenance', type: 'expense', amount: '-Rp 850.000'),
  _Transaction(date: '05 May 2025', description: 'Security guard salary', category: 'Personnel', type: 'expense', amount: '-Rp 3.200.000'),
  _Transaction(date: '07 May 2025', description: 'Additional fee income', category: 'Fee Collection', type: 'income', amount: '+Rp 500.000'),
  _Transaction(date: '10 May 2025', description: 'Electricity bill', category: 'Utilities', type: 'expense', amount: '-Rp 1.200.000'),
  _Transaction(date: '12 May 2025', description: 'Cleaning supplies', category: 'Operational', type: 'expense', amount: '-Rp 320.000'),
  _Transaction(date: '15 May 2025', description: 'Garden maintenance', category: 'Maintenance', type: 'expense', amount: '-Rp 450.000'),
  _Transaction(date: '20 May 2025', description: 'Event donation received', category: 'Donation', type: 'income', amount: '+Rp 2.000.000'),
];

// ── Screen ────────────────────────────────────────────────────

class FinanceScreen extends StatefulWidget {
  const FinanceScreen({super.key});

  @override
  State<FinanceScreen> createState() => _FinanceScreenState();
}

class _FinanceScreenState extends State<FinanceScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  String _typeFilter = 'All';

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  List<_Transaction> get _filtered => _transactions.where((t) {
    if (_typeFilter == 'All') return true;
    return t.type.toLowerCase() == _typeFilter.toLowerCase();
  }).toList();

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Finance',
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Transaction'),
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.primary,
      ),
      body: Column(
        children: [
          // Tab bar
          Container(
            color: Theme.of(context).appBarTheme.backgroundColor,
            child: TabBar(
              controller: _tabs,
              labelColor: AppColors.accent,
              unselectedLabelColor: Colors.white60,
              indicatorColor: AppColors.accent,
              labelStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13),
              tabs: const [Tab(text: 'Dashboard'), Tab(text: 'Transactions'), Tab(text: 'Reports')],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [
                _DashboardTab(),
                _TransactionsTab(
                  typeFilter: _typeFilter,
                  onFilterChanged: (v) => setState(() => _typeFilter = v),
                  transactions: _filtered,
                ),
                _ReportHeatmapTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Dashboard tab ─────────────────────────────────────────────

class _DashboardTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _SummaryGrid(),
          const SizedBox(height: 20),
          _SimpleBalanceBar(),
        ],
      ),
    );
  }
}

class _SummaryGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cards = [
      _SummaryData('Balance', 'Rp 12.230.000', Icons.account_balance_rounded, AppColors.primary),
      _SummaryData('Income', 'Rp 18.250.000', Icons.trending_up_rounded, AppColors.success),
      _SummaryData('Expenses', 'Rp 6.020.000', Icons.trending_down_rounded, AppColors.error),
      _SummaryData('Pending', 'Rp 3.750.000', Icons.pending_actions_rounded, AppColors.warning),
    ];
    return GridView.count(
      crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.55,
      children: cards.map((c) => Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(c.icon, color: c.color, size: 22),
            const Spacer(),
            Text(c.value, style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w700)),
            Text(c.label, style: GoogleFonts.inter(fontSize: 11, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.50))),
          ]),
        ),
      )).toList(),
    );
  }
}

class _SummaryData { final String label, value; final IconData icon; final Color color; const _SummaryData(this.label, this.value, this.icon, this.color); }

class _SimpleBalanceBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Income vs Expenses — May 2025', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500)),
            const SizedBox(height: 16),
            _BarRow(label: 'Income', value: 18250000, max: 20000000, color: AppColors.success),
            const SizedBox(height: 10),
            _BarRow(label: 'Expenses', value: 6020000, max: 20000000, color: AppColors.error),
            const SizedBox(height: 10),
            _BarRow(label: 'Balance', value: 12230000, max: 20000000, color: AppColors.info),
          ],
        ),
      ),
    );
  }
}

class _BarRow extends StatelessWidget {
  final String label; final int value, max; final Color color;
  const _BarRow({required this.label, required this.value, required this.max, required this.color});

  @override
  Widget build(BuildContext context) {
    final pct = value / max;
    return Column(
      children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(label, style: GoogleFonts.inter(fontSize: 12)),
          Text('Rp ${(value / 1000000).toStringAsFixed(2)} M', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
        ]),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(value: pct, minHeight: 8, backgroundColor: color.withValues(alpha: 0.12), valueColor: AlwaysStoppedAnimation(color)),
        ),
      ],
    );
  }
}

// ── Transactions tab ──────────────────────────────────────────

class _TransactionsTab extends StatelessWidget {
  final String typeFilter;
  final ValueChanged<String> onFilterChanged;
  final List<_Transaction> transactions;

  const _TransactionsTab({required this.typeFilter, required this.onFilterChanged, required this.transactions});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Filter row
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: ['All', 'Income', 'Expense'].map((f) {
              final isSelected = typeFilter == f;
              final color = f == 'Income' ? AppColors.success : f == 'Expense' ? AppColors.error : AppColors.primary;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () => onFilterChanged(f),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: isSelected ? color : color.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: isSelected ? color : color.withValues(alpha: 0.25)),
                    ),
                    child: Text(f, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500, color: isSelected ? Colors.white : color)),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            itemCount: transactions.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (_, i) => _TransactionTile(tx: transactions[i]),
          ),
        ),
      ],
    );
  }
}

class _TransactionTile extends StatelessWidget {
  final _Transaction tx;
  const _TransactionTile({required this.tx});

  @override
  Widget build(BuildContext context) {
    final isIncome = tx.type == 'income';
    final color = isIncome ? AppColors.success : AppColors.error;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        child: Row(
          children: [
            Container(
              width: 38, height: 38,
              decoration: BoxDecoration(color: color.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(10)),
              child: Icon(isIncome ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded, color: color, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(tx.description, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500), overflow: TextOverflow.ellipsis),
              Text('${tx.category}  ·  ${tx.date}', style: GoogleFonts.inter(fontSize: 11, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.45))),
            ])),
            Text(tx.amount, style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w700, color: color)),
          ],
        ),
      ),
    );
  }
}

// ── Reports heatmap tab ───────────────────────────────────────

class _ReportHeatmapTab extends StatelessWidget {
  final _months = const ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

  final _heatData = const {
    'A-101': [true, true, true, true, true, false, false, false, false, false, false, false],
    'A-105': [true, true, true, true, false, false, false, false, false, false, false, false],
    'B-203': [true, true, true, false, false, false, false, false, false, false, false, false],
    'C-301': [true, true, true, true, true, false, false, false, false, false, false, false],
  };

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Table(
          defaultColumnWidth: const FixedColumnWidth(42),
          columnWidths: const {0: FixedColumnWidth(88)},
          children: [
            // Header row
            TableRow(children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text('Unit', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600)),
              ),
              ..._months.map((m) => Center(child: Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(m, style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.50))),
              ))),
            ]),
            // Data rows
            ..._heatData.entries.map((e) => TableRow(children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Text(e.key, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500)),
              ),
              ...List.generate(12, (i) {
                final now = DateTime.now();
                final isFuture = i > now.month - 1;
                final isPaid = e.value[i];
                Color cellColor;
                if (isFuture) { cellColor = Colors.grey.shade200; }
                else if (isPaid) { cellColor = AppColors.success.withValues(alpha: 0.20); }
                else { cellColor = AppColors.error.withValues(alpha: 0.15); }

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 3),
                  child: Container(
                    height: 28,
                    decoration: BoxDecoration(color: cellColor, borderRadius: BorderRadius.circular(4)),
                    child: Center(child: Icon(
                      isFuture ? Icons.remove : isPaid ? Icons.check_rounded : Icons.warning_rounded,
                      size: 12,
                      color: isFuture ? Colors.grey : isPaid ? AppColors.success : AppColors.error,
                    )),
                  ),
                );
              }),
            ])),
          ],
        ),
      ),
    );
  }
}
