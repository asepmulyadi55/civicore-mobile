import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app/theme/app_colors.dart';
import '../../core/widgets/app_scaffold.dart';

// ── Data ──────────────────────────────────────────────────────

enum UserRole { admin, treasurer, blockCoordinator, resident }
enum UserStatus { active, inactive, pending }

class _User {
  final String name;
  final String username;
  final String email;
  final UserRole role;
  final UserStatus status;
  final String lastLogin;

  const _User({
    required this.name,
    required this.username,
    required this.email,
    required this.role,
    required this.status,
    required this.lastLogin,
  });

  String get initials {
    final p = name.trim().split(' ');
    return p.length >= 2 ? '${p[0][0]}${p[1][0]}' : p[0][0].toUpperCase();
  }
}

extension _RoleExt on UserRole {
  String get label => switch (this) {
    UserRole.admin => 'Admin',
    UserRole.treasurer => 'Treasurer',
    UserRole.blockCoordinator => 'Block Coord.',
    UserRole.resident => 'Resident',
  };
  Color get color => switch (this) {
    UserRole.admin => AppColors.violet,
    UserRole.treasurer => AppColors.warning,
    UserRole.blockCoordinator => AppColors.info,
    UserRole.resident => const Color(0xFF0EA5E9),
  };
}

extension _StatusExt on UserStatus {
  String get label => switch (this) {
    UserStatus.active => 'Active',
    UserStatus.inactive => 'Inactive',
    UserStatus.pending => 'Pending',
  };
  Color get color => switch (this) {
    UserStatus.active => AppColors.success,
    UserStatus.inactive => AppColors.textMuted,
    UserStatus.pending => AppColors.warning,
  };
}

const _users = <_User>[
  _User(name: 'Super Admin', username: 'superadmin', email: 'admin@dwipapuri.com', role: UserRole.admin, status: UserStatus.active, lastLogin: '30 May 2025, 08:12'),
  _User(name: 'Ahmad Fauzi', username: 'ahmad.treasurer', email: 'ahmad.f@dwipapuri.com', role: UserRole.treasurer, status: UserStatus.active, lastLogin: '29 May 2025, 17:44'),
  _User(name: 'Budi Santoso', username: 'budi.bloka', email: 'budi.s@dwipapuri.com', role: UserRole.blockCoordinator, status: UserStatus.active, lastLogin: '30 May 2025, 07:55'),
  _User(name: 'Rina Marlina', username: 'rina.blokb', email: 'rina.m@dwipapuri.com', role: UserRole.blockCoordinator, status: UserStatus.active, lastLogin: '29 May 2025, 14:20'),
  _User(name: 'Siti Rahayu', username: 'siti.resident', email: 'siti.r@dwipapuri.com', role: UserRole.resident, status: UserStatus.active, lastLogin: '28 May 2025, 20:10'),
  _User(name: 'Dewi Kusuma', username: 'dewi.k', email: 'dewi.k@dwipapuri.com', role: UserRole.resident, status: UserStatus.pending, lastLogin: 'Never'),
  _User(name: 'Rizky Pratama', username: 'rizky.p', email: 'rizky.p@dwipapuri.com', role: UserRole.resident, status: UserStatus.inactive, lastLogin: '10 Apr 2025, 09:30'),
  _User(name: 'Hendra Wijaya', username: 'hendra.w', email: 'hendra.w@dwipapuri.com', role: UserRole.resident, status: UserStatus.active, lastLogin: '27 May 2025, 16:00'),
];

// ── Screen ────────────────────────────────────────────────────

class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  String _searchQuery = '';
  UserRole? _selectedRole;
  UserStatus? _selectedStatus;

  List<_User> get _filtered => _users.where((u) {
    final matchSearch = _searchQuery.isEmpty ||
        u.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        u.username.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        u.email.toLowerCase().contains(_searchQuery.toLowerCase());
    final matchRole = _selectedRole == null || u.role == _selectedRole;
    final matchStatus = _selectedStatus == null || u.status == _selectedStatus;
    return matchSearch && matchRole && matchStatus;
  }).toList();

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;

    return AppScaffold(
      title: 'User Management',
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddUserSheet(context),
        icon: const Icon(Icons.person_add_rounded),
        label: const Text('Add User'),
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.primary,
      ),
      body: Column(
        children: [
          _StatsRow(),
          _SearchAndFilters(
            searchQuery: _searchQuery,
            onSearch: (v) => setState(() => _searchQuery = v),
            selectedRole: _selectedRole,
            onRoleChanged: (v) => setState(() => _selectedRole = v),
            selectedStatus: _selectedStatus,
            onStatusChanged: (v) => setState(() => _selectedStatus = v),
          ),
          Expanded(
            child: filtered.isEmpty
                ? Center(child: Text('No users found', style: GoogleFonts.inter(fontSize: 14, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.45))))
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (_, i) => _UserCard(user: filtered[i], index: i),
                  ),
          ),
        ],
      ),
    );
  }

  void _showAddUserSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => const _AddUserSheet(),
    );
  }
}

// ── Stats row ─────────────────────────────────────────────────

class _StatsRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final items = [
      (label: 'Total', value: '${_users.length}', color: AppColors.info),
      (label: 'Active', value: '${_users.where((u) => u.status == UserStatus.active).length}', color: AppColors.success),
      (label: 'Pending', value: '${_users.where((u) => u.status == UserStatus.pending).length}', color: AppColors.warning),
      (label: 'Inactive', value: '${_users.where((u) => u.status == UserStatus.inactive).length}', color: AppColors.error),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(
        children: items.map((s) => Expanded(child: Column(children: [
          Text(s.value, style: GoogleFonts.plusJakartaSans(fontSize: 20, fontWeight: FontWeight.w700, color: s.color)),
          Text(s.label, style: GoogleFonts.inter(fontSize: 10, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.45))),
        ]))).toList(),
      ),
    );
  }
}

// ── Filters ───────────────────────────────────────────────────

class _SearchAndFilters extends StatelessWidget {
  final String searchQuery;
  final ValueChanged<String> onSearch;
  final UserRole? selectedRole;
  final ValueChanged<UserRole?> onRoleChanged;
  final UserStatus? selectedStatus;
  final ValueChanged<UserStatus?> onStatusChanged;

  const _SearchAndFilters({
    required this.searchQuery, required this.onSearch,
    required this.selectedRole, required this.onRoleChanged,
    required this.selectedStatus, required this.onStatusChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Column(children: [
        TextField(
          onChanged: onSearch,
          style: GoogleFonts.inter(fontSize: 14),
          decoration: const InputDecoration(hintText: 'Search name, username, or email…', prefixIcon: Icon(Icons.search_rounded, size: 20), isDense: true, contentPadding: EdgeInsets.symmetric(vertical: 10)),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 34,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _Chip(label: 'All Roles', isSelected: selectedRole == null, color: AppColors.primary, onTap: () => onRoleChanged(null)),
              ...UserRole.values.map((r) => Padding(
                padding: const EdgeInsets.only(left: 6),
                child: _Chip(label: r.label, isSelected: selectedRole == r, color: r.color, onTap: () => onRoleChanged(selectedRole == r ? null : r)),
              )),
            ],
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 34,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _Chip(label: 'All Status', isSelected: selectedStatus == null, color: AppColors.primary, onTap: () => onStatusChanged(null)),
              ...UserStatus.values.map((s) => Padding(
                padding: const EdgeInsets.only(left: 6),
                child: _Chip(label: s.label, isSelected: selectedStatus == s, color: s.color, onTap: () => onStatusChanged(selectedStatus == s ? null : s)),
              )),
            ],
          ),
        ),
      ]),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label; final bool isSelected; final Color color; final VoidCallback onTap;
  const _Chip({required this.label, required this.isSelected, required this.color, required this.onTap});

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

// ── User card ─────────────────────────────────────────────────

const _avatarColors = [AppColors.info, AppColors.success, AppColors.violet, AppColors.warning];

class _UserCard extends StatelessWidget {
  final _User user; final int index;
  const _UserCard({required this.user, required this.index});

  @override
  Widget build(BuildContext context) {
    final avatarColor = _avatarColors[index % _avatarColors.length];
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          backgroundColor: Theme.of(context).colorScheme.surface,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
          builder: (_) => _EditUserSheet(user: user),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: avatarColor.withValues(alpha: 0.12),
                child: Text(user.initials, style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w700, color: avatarColor)),
              ),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(user.name, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600)),
                Text('@${user.username}', style: GoogleFonts.inter(fontSize: 11, color: AppColors.info)),
                Text(user.email, style: GoogleFonts.inter(fontSize: 11, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.45)), overflow: TextOverflow.ellipsis),
              ])),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                _Badge(label: user.role.label, color: user.role.color),
                const SizedBox(height: 4),
                _Badge(label: user.status.label, color: user.status.color),
                const SizedBox(height: 4),
                Text(user.lastLogin, style: GoogleFonts.inter(fontSize: 9, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.35)), textAlign: TextAlign.right),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label; final Color color;
  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
    child: Text(label, style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w600, color: color)),
  );
}

// ── Add user sheet ────────────────────────────────────────────

class _AddUserSheet extends StatefulWidget {
  const _AddUserSheet();

  @override
  State<_AddUserSheet> createState() => _AddUserSheetState();
}

class _AddUserSheetState extends State<_AddUserSheet> {
  UserRole _role = UserRole.resident;
  bool _showPassword = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.75,
        maxChildSize: 0.95,
        builder: (_, ctrl) => ListView(
          controller: ctrl,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 16),
            Text('Add User', style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 20),
            _FormField(label: 'Full Name', hint: 'Enter full name'),
            _FormField(label: 'Username', hint: 'e.g. john.doe'),
            _FormField(label: 'Email', hint: 'user@example.com', keyboardType: TextInputType.emailAddress),
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Role', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.60))),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<UserRole>(
                    initialValue: _role,
                    decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
                    items: UserRole.values.map((r) => DropdownMenuItem(value: r, child: Text(r.label, style: GoogleFonts.inter(fontSize: 14)))).toList(),
                    onChanged: (v) { if (v != null) setState(() => _role = v); },
                  ),
                ],
              ),
            ),
            if (_role == UserRole.blockCoordinator)
              _FormField(label: 'Block', hint: 'e.g. Block A'),
            if (_role == UserRole.resident)
              _FormField(label: 'Unit', hint: 'e.g. A-101'),
            _FormField(label: 'Password', hint: 'Enter password', obscure: !_showPassword, suffix: IconButton(icon: Icon(_showPassword ? Icons.visibility_off_rounded : Icons.visibility_rounded, size: 18), onPressed: () => setState(() => _showPassword = !_showPassword))),
            _FormField(label: 'Confirm Password', hint: 'Repeat password', obscure: !_showPassword),
            const SizedBox(height: 8),
            ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Create User')),
          ],
        ),
      ),
    );
  }
}

class _FormField extends StatelessWidget {
  final String label, hint;
  final bool obscure;
  final TextInputType? keyboardType;
  final Widget? suffix;
  final String? initialValue;
  final bool readOnly;

  const _FormField({required this.label, required this.hint, this.obscure = false, this.keyboardType, this.suffix, this.initialValue, this.readOnly = false});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.60))),
        const SizedBox(height: 6),
        TextFormField(
          initialValue: initialValue,
          readOnly: readOnly,
          obscureText: obscure,
          keyboardType: keyboardType,
          style: GoogleFonts.inter(fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            suffixIcon: suffix,
            filled: readOnly,
            fillColor: readOnly ? Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.05) : null,
          ),
        ),
      ],
    ),
  );
}

// ── Edit User sheet ───────────────────────────────────────────

class _EditUserSheet extends StatefulWidget {
  final _User user;
  const _EditUserSheet({required this.user});

  @override
  State<_EditUserSheet> createState() => _EditUserSheetState();
}

class _EditUserSheetState extends State<_EditUserSheet> {
  late UserRole _role;
  late UserStatus _status;

  @override
  void initState() {
    super.initState();
    _role = widget.user.role;
    _status = widget.user.status;
  }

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
            Row(children: [
              Expanded(child: Text('Edit User', style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w700))),
              IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
            ]),
            const SizedBox(height: 20),

            _FormField(label: 'Full Name', hint: 'Full name', initialValue: widget.user.name),
            _FormField(label: 'Username', hint: 'Username', initialValue: widget.user.username, readOnly: true),
            _FormField(label: 'Email', hint: 'Email', initialValue: widget.user.email, keyboardType: TextInputType.emailAddress),

            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Role', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.60))),
                const SizedBox(height: 6),
                DropdownButtonFormField<UserRole>(
                  initialValue: _role,
                  decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
                  items: UserRole.values.map((r) => DropdownMenuItem(value: r, child: Text(r.label, style: GoogleFonts.inter(fontSize: 14)))).toList(),
                  onChanged: (v) { if (v != null) setState(() => _role = v); },
                ),
              ]),
            ),

            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Status', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.60))),
                const SizedBox(height: 6),
                DropdownButtonFormField<UserStatus>(
                  initialValue: _status,
                  decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
                  items: UserStatus.values.map((s) => DropdownMenuItem(value: s, child: Text(s.label, style: GoogleFonts.inter(fontSize: 14)))).toList(),
                  onChanged: (v) { if (v != null) setState(() => _status = v); },
                ),
              ]),
            ),

            if (_role == UserRole.blockCoordinator)
              _FormField(label: 'Block', hint: 'e.g. Block A'),
            if (_role == UserRole.resident)
              _FormField(label: 'Unit', hint: 'e.g. A-101'),

            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Save Changes'),
            ),
          ],
        ),
      ),
    );
  }
}
