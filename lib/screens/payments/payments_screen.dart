import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app/theme/app_colors.dart';
import '../../core/widgets/app_scaffold.dart';

// ── Data ──────────────────────────────────────────────────────

enum PayStatus { pending, approved, rejected, unpaid }

class _Payment {
  final String resident;
  final String unit;
  final String block;
  final String months;
  final String amount;
  final PayStatus status;
  final String submittedAt;

  const _Payment({
    required this.resident,
    required this.unit,
    required this.block,
    required this.months,
    required this.amount,
    required this.status,
    required this.submittedAt,
  });

  String get initials {
    final p = resident.trim().split(' ');
    return p.length >= 2 ? '${p[0][0]}${p[1][0]}' : p[0][0].toUpperCase();
  }
}

const _payments = <_Payment>[
  _Payment(resident: 'Ahmad Fauzi', unit: 'A-101', block: 'Block A', months: 'May 2025', amount: 'Rp 150.000', status: PayStatus.approved, submittedAt: '01 May 2025'),
  _Payment(resident: 'Siti Rahayu', unit: 'B-203', block: 'Block B', months: 'May 2025', amount: 'Rp 125.000', status: PayStatus.pending, submittedAt: '02 May 2025'),
  _Payment(resident: 'Budi Santoso', unit: 'C-301', block: 'Block C', months: 'May 2025', amount: 'Rp 150.000', status: PayStatus.approved, submittedAt: '01 May 2025'),
  _Payment(resident: 'Dewi Kusuma', unit: 'A-105', block: 'Block A', months: 'Apr–May 2025', amount: 'Rp 300.000', status: PayStatus.pending, submittedAt: '28 Apr 2025'),
  _Payment(resident: 'Rizky Pratama', unit: 'B-210', block: 'Block B', months: 'May 2025', amount: 'Rp 125.000', status: PayStatus.approved, submittedAt: '03 May 2025'),
  _Payment(resident: 'Nurul Hidayah', unit: 'C-302', block: 'Block C', months: 'May 2025', amount: 'Rp 150.000', status: PayStatus.rejected, submittedAt: '01 May 2025'),
  _Payment(resident: 'Hendra Wijaya', unit: 'A-108', block: 'Block A', months: 'May 2025', amount: 'Rp 150.000', status: PayStatus.unpaid, submittedAt: '—'),
  _Payment(resident: 'Rina Marlina', unit: 'B-205', block: 'Block B', months: 'Mar–May 2025', amount: 'Rp 375.000', status: PayStatus.pending, submittedAt: '29 Apr 2025'),
];

extension _PayStatusExt on PayStatus {
  String get label => switch (this) {
    PayStatus.pending => 'Pending',
    PayStatus.approved => 'Approved',
    PayStatus.rejected => 'Rejected',
    PayStatus.unpaid => 'Unpaid',
  };
  Color get color => switch (this) {
    PayStatus.pending => AppColors.warning,
    PayStatus.approved => AppColors.success,
    PayStatus.rejected => AppColors.error,
    PayStatus.unpaid => AppColors.textMuted,
  };
  IconData get icon => switch (this) {
    PayStatus.pending => Icons.hourglass_top_rounded,
    PayStatus.approved => Icons.check_circle_outline_rounded,
    PayStatus.rejected => Icons.cancel_outlined,
    PayStatus.unpaid => Icons.radio_button_unchecked_rounded,
  };
}

// ── Screen ────────────────────────────────────────────────────

class PaymentsScreen extends StatefulWidget {
  const PaymentsScreen({super.key});

  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen> {
  String _searchQuery = '';
  PayStatus? _selectedStatus;
  String _selectedBlock = 'All';

  List<_Payment> get _filtered => _payments.where((p) {
    final matchSearch = _searchQuery.isEmpty || p.resident.toLowerCase().contains(_searchQuery.toLowerCase()) || p.unit.toLowerCase().contains(_searchQuery.toLowerCase());
    final matchStatus = _selectedStatus == null || p.status == _selectedStatus;
    final matchBlock = _selectedBlock == 'All' || p.block == _selectedBlock;
    return matchSearch && matchStatus && matchBlock;
  }).toList();

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;

    return AppScaffold(
      title: 'Payments',
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showRecordPaymentSheet(context),
        icon: const Icon(Icons.add_card_rounded),
        label: const Text('Record Payment'),
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.primary,
      ),
      body: Column(
        children: [
          _PaymentStatsRow(),
          _FilterSection(
            searchQuery: _searchQuery,
            onSearch: (v) => setState(() => _searchQuery = v),
            selectedStatus: _selectedStatus,
            onStatusChanged: (v) => setState(() => _selectedStatus = v),
            selectedBlock: _selectedBlock,
            onBlockChanged: (v) => setState(() => _selectedBlock = v),
          ),
          Expanded(
            child: filtered.isEmpty
                ? Center(child: Text('No payments found', style: GoogleFonts.inter(fontSize: 14, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.45))))
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (_, i) => _PaymentCard(payment: filtered[i], index: i),
                  ),
          ),
        ],
      ),
    );
  }

  void _showRecordPaymentSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => const _RecordPaymentSheet(),
    );
  }
}

// ── Stats row ─────────────────────────────────────────────────

class _PaymentStatsRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final stats = [
      (label: 'Total', value: '${_payments.length}', color: AppColors.info),
      (label: 'Pending', value: '${_payments.where((p) => p.status == PayStatus.pending).length}', color: AppColors.warning),
      (label: 'Approved', value: '${_payments.where((p) => p.status == PayStatus.approved).length}', color: AppColors.success),
      (label: 'Unpaid', value: '${_payments.where((p) => p.status == PayStatus.unpaid).length}', color: AppColors.error),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(
        children: stats.map((s) => Expanded(child: Column(children: [
          Text(s.value, style: GoogleFonts.plusJakartaSans(fontSize: 20, fontWeight: FontWeight.w700, color: s.color)),
          Text(s.label, style: GoogleFonts.inter(fontSize: 10, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.45))),
        ]))).toList(),
      ),
    );
  }
}

// ── Filters ───────────────────────────────────────────────────

class _FilterSection extends StatelessWidget {
  final String searchQuery;
  final ValueChanged<String> onSearch;
  final PayStatus? selectedStatus;
  final ValueChanged<PayStatus?> onStatusChanged;
  final String selectedBlock;
  final ValueChanged<String> onBlockChanged;

  const _FilterSection({
    required this.searchQuery, required this.onSearch,
    required this.selectedStatus, required this.onStatusChanged,
    required this.selectedBlock, required this.onBlockChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Column(
        children: [
          TextField(
            onChanged: onSearch,
            style: GoogleFonts.inter(fontSize: 14),
            decoration: const InputDecoration(hintText: 'Search resident or unit…', prefixIcon: Icon(Icons.search_rounded, size: 20), isDense: true, contentPadding: EdgeInsets.symmetric(vertical: 10)),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 34,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _FilterChip(label: 'All', isSelected: selectedStatus == null, color: AppColors.primary, onTap: () => onStatusChanged(null)),
                const SizedBox(width: 6),
                ...PayStatus.values.map((s) => Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: _FilterChip(label: s.label, isSelected: selectedStatus == s, color: s.color, onTap: () => onStatusChanged(selectedStatus == s ? null : s)),
                )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label; final bool isSelected; final Color color; final VoidCallback onTap;
  const _FilterChip({required this.label, required this.isSelected, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: isSelected ? color : color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isSelected ? color : color.withValues(alpha: 0.25)),
      ),
      child: Text(label, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500, color: isSelected ? Colors.white : color)),
    ),
  );
}

// ── Payment card ──────────────────────────────────────────────

const _payAvatarColors = [AppColors.info, AppColors.success, AppColors.violet, AppColors.warning, AppColors.error];

class _PaymentCard extends StatelessWidget {
  final _Payment payment;
  final int index;

  const _PaymentCard({required this.payment, required this.index});

  Color get _avatarColor => _payAvatarColors[index % _payAvatarColors.length];

  @override
  Widget build(BuildContext context) {
    final st = payment.status;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showDetail(context),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: _avatarColor.withValues(alpha: 0.12),
                child: Text(payment.initials, style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w700, color: _avatarColor)),
              ),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(payment.resident, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500)),
                const SizedBox(height: 2),
                Text('${payment.block} · ${payment.unit}', style: GoogleFonts.inter(fontSize: 11, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.45))),
                const SizedBox(height: 4),
                Text(payment.months, style: GoogleFonts.inter(fontSize: 11, color: AppColors.info)),
              ])),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(payment.amount, style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: st.color.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(20)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(st.icon, size: 10, color: st.color),
                    const SizedBox(width: 3),
                    Text(st.label, style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w600, color: st.color)),
                  ]),
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  void _showDetail(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _PaymentDetailSheet(payment: payment),
    );
  }
}

// ── Detail sheet ──────────────────────────────────────────────

class _PaymentDetailSheet extends StatelessWidget {
  final _Payment payment;
  const _PaymentDetailSheet({required this.payment});

  @override
  Widget build(BuildContext context) {
    final st = payment.status;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.55,
      maxChildSize: 0.85,
      builder: (_, ctrl) => ListView(
        controller: ctrl,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)))),
          const SizedBox(height: 16),
          Text('Payment Detail', style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 20),
          _DetailRow(icon: Icons.person_rounded, label: 'Resident', value: payment.resident),
          _DetailRow(icon: Icons.domain_rounded, label: 'Unit', value: '${payment.block} · ${payment.unit}'),
          _DetailRow(icon: Icons.calendar_month_rounded, label: 'Period', value: payment.months),
          _DetailRow(icon: Icons.payments_rounded, label: 'Amount', value: payment.amount),
          _DetailRow(icon: Icons.access_time_rounded, label: 'Submitted', value: payment.submittedAt),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                Icon(st.icon, size: 18, color: st.color),
                const SizedBox(width: 12),
                Expanded(child: Text('Status', style: GoogleFonts.inter(fontSize: 13, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.55)))),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: st.color.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(20)),
                  child: Text(st.label, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: st.color)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (payment.status == PayStatus.pending)
            Row(children: [
              Expanded(child: OutlinedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.cancel_outlined, size: 16),
                label: const Text('Reject'),
                style: OutlinedButton.styleFrom(foregroundColor: AppColors.error, side: const BorderSide(color: AppColors.error)),
              )),
              const SizedBox(width: 12),
              Expanded(child: ElevatedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.check_circle_outline_rounded, size: 16),
                label: const Text('Approve'),
              )),
            ]),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon; final String label, value;
  const _DetailRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Row(children: [
      Icon(icon, size: 18, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.40)),
      const SizedBox(width: 12),
      Expanded(child: Text(label, style: GoogleFonts.inter(fontSize: 13, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.55)))),
      Text(value, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500)),
    ]),
  );
}

// ── Record Payment sheet ──────────────────────────────────────

class _RecordPaymentSheet extends StatefulWidget {
  const _RecordPaymentSheet();

  @override
  State<_RecordPaymentSheet> createState() => _RecordPaymentSheetState();
}

class _RecordPaymentSheetState extends State<_RecordPaymentSheet> {
  String _block = 'Block A';
  String _month = 'May 2025';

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
            Text('Record Payment', style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text('Manually record a payment submission', style: GoogleFonts.inter(fontSize: 12, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.50))),
            const SizedBox(height: 20),

            // Resident search
            _FL('Resident Name'),
            TextFormField(
              style: GoogleFonts.inter(fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Search resident…',
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                prefixIcon: const Icon(Icons.search_rounded, size: 18),
                suffixIcon: const Icon(Icons.arrow_drop_down_rounded),
              ),
            ),
            const SizedBox(height: 14),

            // Block + Unit row
            Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _FL('Block'),
                DropdownButtonFormField<String>(
                  initialValue: _block,
                  decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12)),
                  items: const ['Block A', 'Block B', 'Block C'].map((b) => DropdownMenuItem(value: b, child: Text(b, style: TextStyle(fontSize: 14)))).toList(),
                  onChanged: (v) { if (v != null) setState(() => _block = v); },
                ),
              ])),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _FL('Unit'),
                TextFormField(
                  style: GoogleFonts.inter(fontSize: 14),
                  decoration: const InputDecoration(hintText: 'A-101', isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12)),
                ),
              ])),
            ]),
            const SizedBox(height: 14),

            // Month
            _FL('Payment Period'),
            DropdownButtonFormField<String>(
              initialValue: _month,
              decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12)),
              items: const ['May 2025', 'Apr 2025', 'Mar 2025', 'Feb 2025', 'Jan 2025', 'Dec 2024'].map((m) => DropdownMenuItem(value: m, child: Text(m, style: TextStyle(fontSize: 14)))).toList(),
              onChanged: (v) { if (v != null) setState(() => _month = v); },
            ),
            const SizedBox(height: 14),

            // Amount
            _FL('Amount (Rp)'),
            TextFormField(
              style: GoogleFonts.inter(fontSize: 14),
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(hintText: '150000', isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12), prefixText: 'Rp '),
            ),
            const SizedBox(height: 14),

            // Payment proof
            _FL('Payment Proof'),
            GestureDetector(
              onTap: () {},
              child: Container(
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.info.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.info.withValues(alpha: 0.25), style: BorderStyle.solid),
                ),
                child: Center(
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(Icons.upload_file_rounded, color: AppColors.info.withValues(alpha: 0.60), size: 28),
                    const SizedBox(height: 4),
                    Text('Tap to upload transfer receipt', style: GoogleFonts.inter(fontSize: 12, color: AppColors.info.withValues(alpha: 0.70))),
                  ]),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Notes
            _FL('Notes (optional)'),
            TextFormField(
              style: GoogleFonts.inter(fontSize: 14),
              maxLines: 2,
              decoration: const InputDecoration(hintText: 'Any additional notes…', isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12)),
            ),
            const SizedBox(height: 24),

            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Submit Payment'),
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
