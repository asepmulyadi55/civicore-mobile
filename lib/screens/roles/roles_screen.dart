import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app/theme/app_colors.dart';
import '../../core/widgets/app_scaffold.dart';

// ── Data ──────────────────────────────────────────────────────

const _modules = ['Residents', 'Blocks', 'Users', 'Finance', 'Payments', 'Reports', 'Roles', 'Media', 'Settings', 'Organization'];
const _actions = ['View', 'Create', 'Edit', 'Delete', 'Approve'];

class _Role {
  final String name;
  final String description;
  final Color color;
  final int userCount;
  final int permissionCount;
  final bool isSystem;
  final Map<String, List<bool>> permissions;

  const _Role({
    required this.name,
    required this.description,
    required this.color,
    required this.userCount,
    required this.permissionCount,
    this.isSystem = false,
    required this.permissions,
  });
}

final _roles = [
  _Role(
    name: 'Admin',
    description: 'Full system access. Cannot be edited or deleted.',
    color: AppColors.violet,
    userCount: 1,
    permissionCount: _modules.length * _actions.length,
    isSystem: true,
    permissions: {for (var m in _modules) m: [true, true, true, true, true]},
  ),
  _Role(
    name: 'Treasurer',
    description: 'Manages finance records and payment approvals.',
    color: AppColors.warning,
    userCount: 1,
    permissionCount: 18,
    permissions: {
      for (var m in _modules)
      m: [
        ['Finance', 'Payments', 'Reports'].contains(m),
        ['Finance'].contains(m),
        ['Finance', 'Payments'].contains(m),
        false,
        ['Payments'].contains(m),
      ],
    },
  ),
  _Role(
    name: 'Block Coordinator',
    description: 'Manages residents and payments for assigned block.',
    color: AppColors.info,
    userCount: 3,
    permissionCount: 10,
    permissions: {
      for (var m in _modules)
      m: [
        ['Residents', 'Payments', 'Organization'].contains(m),
        false,
        false,
        false,
        false,
      ],
    },
  ),
  _Role(
    name: 'Resident',
    description: 'View-only access to own profile and payment history.',
    color: const Color(0xFF0EA5E9),
    userCount: 45,
    permissionCount: 4,
    permissions: {
      for (var m in _modules)
      m: [
        ['Residents', 'Payments', 'Organization', 'Media'].contains(m),
        false, false, false, false,
      ],
    },
  ),
];

// ── Screen ────────────────────────────────────────────────────

class RolesScreen extends StatelessWidget {
  const RolesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Roles & Permissions',
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          backgroundColor: Theme.of(context).colorScheme.surface,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
          builder: (_) => const _NewRoleSheet(),
        ),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Role'),
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.primary,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        itemCount: _roles.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, i) => _RoleCard(role: _roles[i]),
      ),
    );
  }
}

// ── Role card ─────────────────────────────────────────────────

class _RoleCard extends StatelessWidget {
  final _Role role;
  const _RoleCard({required this.role});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showPermissionsModal(context),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(color: role.color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
                  child: Center(child: Icon(Icons.shield_rounded, color: role.color, size: 18)),
                ),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Text(role.name, style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w700)),
                    const SizedBox(width: 8),
                    if (role.isSystem)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(color: role.color.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(10)),
                        child: Text('System', style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w600, color: role.color)),
                      ),
                  ]),
                  Text(role.description, style: GoogleFonts.inter(fontSize: 12, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.50)), overflow: TextOverflow.ellipsis),
                ])),
                const Icon(Icons.chevron_right_rounded, size: 18, color: Colors.grey),
              ]),
              const SizedBox(height: 12),
              Row(children: [
                _InfoPill(icon: Icons.people_rounded, label: '${role.userCount} users', color: role.color),
                const SizedBox(width: 8),
                _InfoPill(icon: Icons.lock_open_rounded, label: '${role.permissionCount}/${_modules.length * _actions.length} permissions', color: role.color),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  void _showPermissionsModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _PermissionsSheet(role: role),
    );
  }
}

class _InfoPill extends StatelessWidget {
  final IconData icon; final String label; final Color color;
  const _InfoPill({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: color.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(20)),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 12, color: color),
      const SizedBox(width: 4),
      Text(label, style: GoogleFonts.inter(fontSize: 11, color: color, fontWeight: FontWeight.w500)),
    ]),
  );
}

// ── Permissions sheet ─────────────────────────────────────────

class _PermissionsSheet extends StatelessWidget {
  final _Role role;
  const _PermissionsSheet({required this.role});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      maxChildSize: 0.95,
      builder: (_, ctrl) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: Column(
              children: [
                Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)))),
                const SizedBox(height: 12),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text('${role.name} Permissions', style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w700)),
                  if (!role.isSystem)
                    TextButton(onPressed: () => Navigator.pop(context), child: const Text('Save')),
                ]),
              ],
            ),
          ),
          const Divider(height: 1),
          // Action header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Row(
              children: [
                const SizedBox(width: 110),
                ..._actions.map((a) => Expanded(child: Center(child: Text(a, style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.info))))),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: ctrl,
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              itemCount: _modules.length,
              itemBuilder: (_, i) {
                final module = _modules[i];
                final perms = role.permissions[module] ?? [false, false, false, false, false];
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      SizedBox(width: 110, child: Text(module, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500))),
                      ...List.generate(_actions.length, (j) => Expanded(
                        child: Center(
                          child: Icon(
                            perms[j] ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                            size: 18,
                            color: perms[j] ? AppColors.success : Colors.grey.shade300,
                          ),
                        ),
                      )),
                    ],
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

// ── New Role sheet ────────────────────────────────────────────

class _NewRoleSheet extends StatefulWidget {
  const _NewRoleSheet();

  @override
  State<_NewRoleSheet> createState() => _NewRoleSheetState();
}

class _NewRoleSheetState extends State<_NewRoleSheet> {
  // perms[module][actionIndex]
  late final Map<String, List<bool>> _perms;
  Color _selectedColor = AppColors.info;

  static const _colorOptions = [
    AppColors.info,
    AppColors.success,
    AppColors.warning,
    AppColors.error,
    AppColors.violet,
    AppColors.primary,
    AppColors.accent,
  ];

  @override
  void initState() {
    super.initState();
    _perms = {for (final m in _modules) m: List.filled(_actions.length, false)};
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      builder: (_, ctrl) => Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: Column(children: [
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: Text('New Role', style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w700))),
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Save')),
                IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
              ]),
            ]),
          ),
          const Divider(height: 1),

          Expanded(
            child: ListView(
              controller: ctrl,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              children: [
                // Role name
                Text('Role Name', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.60))),
                const SizedBox(height: 6),
                TextFormField(
                  style: GoogleFonts.inter(fontSize: 14),
                  decoration: const InputDecoration(hintText: 'e.g. Finance Manager', isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
                ),
                const SizedBox(height: 14),

                // Description
                Text('Description', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.60))),
                const SizedBox(height: 6),
                TextFormField(
                  style: GoogleFonts.inter(fontSize: 14),
                  maxLines: 2,
                  decoration: const InputDecoration(hintText: 'Describe this role…', isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
                ),
                const SizedBox(height: 16),

                // Color picker
                Text('Color Tag', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.60))),
                const SizedBox(height: 10),
                Row(
                  children: _colorOptions.map((c) => GestureDetector(
                    onTap: () => setState(() => _selectedColor = c),
                    child: Container(
                      width: 30, height: 30,
                      margin: const EdgeInsets.only(right: 10),
                      decoration: BoxDecoration(
                        color: c,
                        shape: BoxShape.circle,
                        border: _selectedColor == c ? Border.all(color: Theme.of(context).colorScheme.onSurface, width: 2) : null,
                      ),
                      child: _selectedColor == c ? const Icon(Icons.check_rounded, size: 16, color: Colors.white) : null,
                    ),
                  )).toList(),
                ),
                const SizedBox(height: 20),

                // Permissions grid header
                Text('Permissions', style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Row(children: [
                  const SizedBox(width: 110),
                  ..._actions.map((a) => Expanded(child: Center(child: Text(a, style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.info))))),
                ]),
                const Divider(height: 16),

                // Permissions rows
                ..._modules.map((module) {
                  final row = _perms[module]!;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(children: [
                      SizedBox(width: 110, child: Text(module, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500))),
                      ...List.generate(_actions.length, (j) => Expanded(
                        child: Center(
                          child: GestureDetector(
                            onTap: () => setState(() => row[j] = !row[j]),
                            child: Icon(
                              row[j] ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                              size: 20,
                              color: row[j] ? _selectedColor : Colors.grey.shade300,
                            ),
                          ),
                        ),
                      )),
                    ]),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
