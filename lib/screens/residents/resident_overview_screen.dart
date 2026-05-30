import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app/theme/app_colors.dart';

// ── Shared models (passed from residents_screen) ──────────────

class ResidentOverviewArgs {
  final String name;
  final String block;
  final String unit;
  final String houseStatus;
  final String fee;
  final int familyCount;
  final bool isActive;
  final Color avatarColor;

  const ResidentOverviewArgs({
    required this.name,
    required this.block,
    required this.unit,
    required this.houseStatus,
    required this.fee,
    required this.familyCount,
    required this.isActive,
    required this.avatarColor,
  });

  String get initials {
    final p = name.trim().split(' ');
    return p.length >= 2 ? '${p[0][0]}${p[1][0]}' : p[0][0].toUpperCase();
  }
}

// ── Static payment history data ───────────────────────────────

class _MonthPayment {
  final String month;
  final String amount;
  final String status; // Approved / Pending / Unpaid
  final String date;

  const _MonthPayment({required this.month, required this.amount, required this.status, required this.date});
}

const _payHistory = <_MonthPayment>[
  _MonthPayment(month: 'May 2025', amount: 'Rp 150.000', status: 'Approved', date: '01 May 2025'),
  _MonthPayment(month: 'Apr 2025', amount: 'Rp 150.000', status: 'Approved', date: '02 Apr 2025'),
  _MonthPayment(month: 'Mar 2025', amount: 'Rp 150.000', status: 'Approved', date: '01 Mar 2025'),
  _MonthPayment(month: 'Feb 2025', amount: 'Rp 150.000', status: 'Approved', date: '03 Feb 2025'),
  _MonthPayment(month: 'Jan 2025', amount: 'Rp 150.000', status: 'Approved', date: '02 Jan 2025'),
  _MonthPayment(month: 'Dec 2024', amount: 'Rp 150.000', status: 'Approved', date: '01 Dec 2024'),
  _MonthPayment(month: 'Nov 2024', amount: 'Rp 150.000', status: 'Approved', date: '04 Nov 2024'),
  _MonthPayment(month: 'Oct 2024', amount: 'Rp 150.000', status: 'Unpaid', date: '—'),
];

// ── Static family members ─────────────────────────────────────

class _FamilyMember {
  final String name;
  final String relation;
  final String dob;
  final String gender;
  final String idNumber;

  const _FamilyMember({required this.name, required this.relation, required this.dob, required this.gender, required this.idNumber});

  String get initials {
    final p = name.trim().split(' ');
    return p.length >= 2 ? '${p[0][0]}${p[1][0]}' : p[0][0].toUpperCase();
  }
}

const _familyMembers = <_FamilyMember>[
  _FamilyMember(name: 'Fatimah Fauzi', relation: 'Spouse', dob: '15 Mar 1985', gender: 'Female', idNumber: '3201xxxxxxxxxxxx'),
  _FamilyMember(name: 'Rizal Fauzi', relation: 'Child', dob: '20 Jun 2010', gender: 'Male', idNumber: '3201xxxxxxxxxxxx'),
  _FamilyMember(name: 'Salma Fauzi', relation: 'Child', dob: '05 Nov 2013', gender: 'Female', idNumber: '3201xxxxxxxxxxxx'),
];

// ── Screen ────────────────────────────────────────────────────

class ResidentOverviewScreen extends StatefulWidget {
  final ResidentOverviewArgs args;

  const ResidentOverviewScreen({super.key, required this.args});

  @override
  State<ResidentOverviewScreen> createState() => _ResidentOverviewScreenState();
}

class _ResidentOverviewScreenState extends State<ResidentOverviewScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;

  ResidentOverviewArgs get a => widget.args;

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

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final paidCount = _payHistory.where((p) => p.status == 'Approved').length;
    final compliance = (paidCount / _payHistory.length * 100).round();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: NestedScrollView(
        headerSliverBuilder: (_, _) => [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: AppColors.primary,
            iconTheme: const IconThemeData(color: Colors.white),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_rounded, color: Colors.white),
                onPressed: () => _showEditSheet(context),
                tooltip: 'Edit',
              ),
              const SizedBox(width: 4),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.primary, AppColors.primary.withValues(alpha: 0.75)],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 48, 20, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          CircleAvatar(
                            radius: 36,
                            backgroundColor: a.avatarColor.withValues(alpha: 0.20),
                            child: Text(a.initials, style: GoogleFonts.plusJakartaSans(fontSize: 22, fontWeight: FontWeight.w700, color: a.avatarColor)),
                          ),
                          const SizedBox(width: 16),
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(a.name, style: GoogleFonts.plusJakartaSans(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white)),
                            const SizedBox(height: 2),
                            Text('${a.block} · ${a.unit}', style: GoogleFonts.inter(fontSize: 13, color: Colors.white70)),
                            const SizedBox(height: 6),
                            Row(children: [
                              _HeaderBadge(label: a.isActive ? 'Active' : 'Inactive', color: a.isActive ? AppColors.success : AppColors.textMuted),
                              const SizedBox(width: 6),
                              _HeaderBadge(label: a.houseStatus, color: AppColors.accent),
                            ]),
                          ])),
                        ]),
                        const SizedBox(height: 16),
                        Row(children: [
                          _StatPill(label: 'Compliance', value: '$compliance%', color: compliance >= 80 ? AppColors.success : AppColors.warning),
                          const SizedBox(width: 12),
                          _StatPill(label: 'Paid', value: '$paidCount/${_payHistory.length} mo.', color: AppColors.info),
                          const SizedBox(width: 12),
                          _StatPill(label: 'Family', value: '${a.familyCount} members', color: AppColors.violet),
                        ]),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(46),
              child: TabBar(
                controller: _tabs,
                labelColor: AppColors.accent,
                unselectedLabelColor: Colors.white60,
                indicatorColor: AppColors.accent,
                labelStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13),
                tabs: const [Tab(text: 'Overview'), Tab(text: 'Payments'), Tab(text: 'Members')],
              ),
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabs,
          children: [
            _OverviewTab(args: a, isDark: isDark),
            _PaymentsTab(),
            _MembersTab(familyCount: a.familyCount),
          ],
        ),
      ),
    );
  }

  void _showEditSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _EditResidentSheet(args: a),
    );
  }
}

// ── Header helpers ────────────────────────────────────────────

class _HeaderBadge extends StatelessWidget {
  final String label; final Color color;
  const _HeaderBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(color: color.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(20)),
    child: Text(label, style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
  );
}

class _StatPill extends StatelessWidget {
  final String label, value; final Color color;
  const _StatPill({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(8)),
    child: Column(children: [
      Text(value, style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w700, color: color)),
      Text(label, style: GoogleFonts.inter(fontSize: 10, color: Colors.white60)),
    ]),
  );
}

// ── Overview tab ──────────────────────────────────────────────

class _OverviewTab extends StatelessWidget {
  final ResidentOverviewArgs args;
  final bool isDark;

  const _OverviewTab({required this.args, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _SectionCard(title: 'Residence Info', children: [
          _InfoRow(icon: Icons.home_rounded, label: 'Block', value: args.block),
          _InfoRow(icon: Icons.meeting_room_rounded, label: 'Unit', value: args.unit),
          _InfoRow(icon: Icons.key_rounded, label: 'House Status', value: args.houseStatus),
          _InfoRow(icon: Icons.payments_rounded, label: 'Monthly Fee', value: args.fee),
          _InfoRow(icon: Icons.people_rounded, label: 'Family Members', value: '${args.familyCount} people'),
        ]),
        const SizedBox(height: 12),
        _SectionCard(title: 'Contact', children: [
          _InfoRow(icon: Icons.phone_rounded, label: 'Phone', value: '0812-xxxx-xxxx'),
          _InfoRow(icon: Icons.email_rounded, label: 'Email', value: 'resident@example.com'),
          _InfoRow(icon: Icons.badge_rounded, label: 'KTP / ID', value: '3201xxxxxxxx0001'),
        ]),
        const SizedBox(height: 12),
        _SectionCard(title: 'Recent Payments', children: [
          ..._payHistory.take(4).map((p) {
            final color = p.status == 'Approved' ? AppColors.success : p.status == 'Pending' ? AppColors.warning : AppColors.error;
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Row(children: [
                Icon(p.status == 'Approved' ? Icons.check_circle_rounded : Icons.cancel_rounded, size: 16, color: color),
                const SizedBox(width: 10),
                Expanded(child: Text(p.month, style: GoogleFonts.inter(fontSize: 13))),
                Text(p.amount, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500)),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(color: color.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(12)),
                  child: Text(p.status, style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w600, color: color)),
                ),
              ]),
            );
          }),
        ]),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _SectionCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primary)),
            const SizedBox(height: 10),
            const Divider(height: 1),
            const SizedBox(height: 6),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon; final String label, value;
  const _InfoRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(children: [
      Icon(icon, size: 16, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.40)),
      const SizedBox(width: 10),
      Expanded(child: Text(label, style: GoogleFonts.inter(fontSize: 13, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.55)))),
      Text(value, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500)),
    ]),
  );
}

// ── Payments tab ──────────────────────────────────────────────

class _PaymentsTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final paid = _payHistory.where((p) => p.status == 'Approved').length;
    final total = _payHistory.length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Mini summary
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(children: [
              Expanded(child: _MiniStat(label: 'Total Paid', value: paid.toString(), color: AppColors.success)),
              Expanded(child: _MiniStat(label: 'Unpaid', value: (total - paid).toString(), color: AppColors.error)),
              Expanded(child: _MiniStat(label: 'Compliance', value: '${(paid / total * 100).round()}%', color: AppColors.info)),
            ]),
          ),
        ),
        const SizedBox(height: 12),
        ..._payHistory.map((p) {
          final color = p.status == 'Approved' ? AppColors.success : p.status == 'Pending' ? AppColors.warning : AppColors.error;
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(children: [
                Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(color: color.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(8)),
                  child: Icon(p.status == 'Approved' ? Icons.check_rounded : p.status == 'Pending' ? Icons.hourglass_top_rounded : Icons.close_rounded, size: 16, color: color),
                ),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(p.month, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500)),
                  Text(p.status == 'Approved' ? 'Paid on ${p.date}' : p.status == 'Pending' ? 'Awaiting approval' : 'Not yet paid', style: GoogleFonts.inter(fontSize: 11, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.45))),
                ])),
                Text(p.amount, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: color)),
              ]),
            ),
          );
        }),
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label, value; final Color color;
  const _MiniStat({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) => Column(children: [
    Text(value, style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w700, color: color)),
    Text(label, style: GoogleFonts.inter(fontSize: 10, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.45))),
  ]);
}

// ── Members tab ───────────────────────────────────────────────

class _MembersTab extends StatefulWidget {
  final int familyCount;
  const _MembersTab({required this.familyCount});

  @override
  State<_MembersTab> createState() => _MembersTabState();
}

class _MembersTabState extends State<_MembersTab> {
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(children: [
          Expanded(child: Text('Family Members (${_familyMembers.length})', style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w600))),
          TextButton.icon(
            onPressed: () => _showAddMemberSheet(context),
            icon: const Icon(Icons.person_add_rounded, size: 16),
            label: const Text('Add'),
          ),
        ]),
        const SizedBox(height: 8),
        ..._familyMembers.asMap().entries.map((e) {
          final m = e.value;
          final colors = [AppColors.info, AppColors.success, AppColors.violet, AppColors.warning];
          final color = colors[e.key % colors.length];
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => _showMemberDetail(context, m),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: color.withValues(alpha: 0.12),
                    child: Text(m.initials, style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w700, color: color)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(m.name, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500)),
                    Text('${m.relation} · ${m.gender}', style: GoogleFonts.inter(fontSize: 11, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.50))),
                    Text('DOB: ${m.dob}', style: GoogleFonts.inter(fontSize: 11, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.40))),
                  ])),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: color.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(20)),
                    child: Text(m.relation, style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w600, color: color)),
                  ),
                ]),
              ),
            ),
          );
        }),
      ],
    );
  }

  void _showAddMemberSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => const _AddMemberSheet(),
    );
  }

  void _showMemberDetail(BuildContext context, _FamilyMember m) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _MemberDetailSheet(member: m),
    );
  }
}

// ── Member detail sheet ───────────────────────────────────────

class _MemberDetailSheet extends StatelessWidget {
  final _FamilyMember member;
  const _MemberDetailSheet({required this.member});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.50,
      maxChildSize: 0.75,
      builder: (_, ctrl) => ListView(
        controller: ctrl,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)))),
          const SizedBox(height: 16),
          Text(member.name, style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          _DRow(icon: Icons.people_rounded, label: 'Relation', value: member.relation),
          _DRow(icon: Icons.wc_rounded, label: 'Gender', value: member.gender),
          _DRow(icon: Icons.cake_rounded, label: 'Date of Birth', value: member.dob),
          _DRow(icon: Icons.badge_rounded, label: 'ID Number', value: member.idNumber),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: OutlinedButton.icon(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.edit_rounded, size: 16), label: const Text('Edit'))),
            const SizedBox(width: 12),
            Expanded(child: OutlinedButton.icon(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.delete_outline_rounded, size: 16), label: const Text('Delete'), style: OutlinedButton.styleFrom(foregroundColor: AppColors.error, side: const BorderSide(color: AppColors.error)))),
          ]),
        ],
      ),
    );
  }
}

class _DRow extends StatelessWidget {
  final IconData icon; final String label, value;
  const _DRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 9),
    child: Row(children: [
      Icon(icon, size: 18, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.40)),
      const SizedBox(width: 12),
      Expanded(child: Text(label, style: GoogleFonts.inter(fontSize: 13, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.55)))),
      Text(value, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500)),
    ]),
  );
}

// ── Add Member sheet ──────────────────────────────────────────

class _AddMemberSheet extends StatefulWidget {
  const _AddMemberSheet();

  @override
  State<_AddMemberSheet> createState() => _AddMemberSheetState();
}

class _AddMemberSheetState extends State<_AddMemberSheet> {
  String _relation = 'Spouse';
  String _gender = 'Male';

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.70,
        maxChildSize: 0.92,
        builder: (_, ctrl) => ListView(
          controller: ctrl,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 16),
            Text('Add Family Member', style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 20),
            _FL('Full Name'),
            TextFormField(style: GoogleFonts.inter(fontSize: 14), decoration: const InputDecoration(hintText: 'Enter full name', isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12))),
            const SizedBox(height: 14),
            _FL('Relation'),
            _FormDropdown<String>(
              value: _relation,
              items: const ['Spouse', 'Child', 'Parent', 'Sibling', 'Other'],
              onChanged: (v) { if (v != null) setState(() => _relation = v); },
            ),
            const SizedBox(height: 14),
            _FL('Gender'),
            _FormDropdown<String>(
              value: _gender,
              items: const ['Male', 'Female'],
              onChanged: (v) { if (v != null) setState(() => _gender = v); },
            ),
            const SizedBox(height: 14),
            _FL('Date of Birth'),
            TextFormField(style: GoogleFonts.inter(fontSize: 14), decoration: const InputDecoration(hintText: 'DD MMM YYYY', isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12), suffixIcon: Icon(Icons.calendar_today_rounded, size: 16))),
            const SizedBox(height: 14),
            _FL('KTP / ID Number'),
            TextFormField(style: GoogleFonts.inter(fontSize: 14), decoration: const InputDecoration(hintText: '16-digit ID number', isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12)), keyboardType: TextInputType.number),
            const SizedBox(height: 24),
            ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Add Member')),
          ],
        ),
      ),
    );
  }
}

// ── Edit Resident sheet ───────────────────────────────────────

class _EditResidentSheet extends StatefulWidget {
  final ResidentOverviewArgs args;
  const _EditResidentSheet({required this.args});

  @override
  State<_EditResidentSheet> createState() => _EditResidentSheetState();
}

class _EditResidentSheetState extends State<_EditResidentSheet> {
  late String _block;
  late String _houseStatus;

  @override
  void initState() {
    super.initState();
    _block = widget.args.block;
    _houseStatus = widget.args.houseStatus;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.75,
        maxChildSize: 0.92,
        builder: (_, ctrl) => ListView(
          controller: ctrl,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 16),
            Text('Edit Resident', style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 20),
            _FL('Full Name'),
            TextFormField(initialValue: widget.args.name, style: GoogleFonts.inter(fontSize: 14), decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12))),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _FL('Block'),
                _FormDropdown<String>(value: _block, items: const ['Block A', 'Block B', 'Block C'], onChanged: (v) { if (v != null) setState(() => _block = v); }),
              ])),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _FL('Unit'),
                TextFormField(initialValue: widget.args.unit, style: GoogleFonts.inter(fontSize: 14), decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12))),
              ])),
            ]),
            const SizedBox(height: 14),
            _FL('House Status'),
            _FormDropdown<String>(value: _houseStatus, items: const ['Owner', 'Rented', 'Vacant'], onChanged: (v) { if (v != null) setState(() => _houseStatus = v); }),
            const SizedBox(height: 14),
            _FL('Phone'),
            TextFormField(style: GoogleFonts.inter(fontSize: 14), decoration: const InputDecoration(hintText: '08xx-xxxx-xxxx', isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12)), keyboardType: TextInputType.phone),
            const SizedBox(height: 14),
            _FL('Email'),
            TextFormField(style: GoogleFonts.inter(fontSize: 14), decoration: const InputDecoration(hintText: 'email@example.com', isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12)), keyboardType: TextInputType.emailAddress),
            const SizedBox(height: 24),
            ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Save Changes')),
          ],
        ),
      ),
    );
  }
}

// ── Shared form helpers ───────────────────────────────────────

class _FL extends StatelessWidget {
  final String text;
  const _FL(this.text);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(text, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.60))),
  );
}

class _FormDropdown<T> extends StatelessWidget {
  final T value;
  final List<T> items;
  final ValueChanged<T?> onChanged;

  const _FormDropdown({required this.value, required this.items, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12)),
      items: items.map((e) => DropdownMenuItem<T>(value: e, child: Text(e.toString(), style: GoogleFonts.inter(fontSize: 14)))).toList(),
      onChanged: onChanged,
    );
  }
}
