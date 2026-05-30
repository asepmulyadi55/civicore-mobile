import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app/theme/app_colors.dart';
import '../../core/widgets/app_scaffold.dart';

// ── Screen ────────────────────────────────────────────────────

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Settings',
      body: Column(
        children: [
          Container(
            color: Theme.of(context).appBarTheme.backgroundColor,
            child: TabBar(
              controller: _tabs,
              labelColor: AppColors.accent,
              unselectedLabelColor: Colors.white60,
              indicatorColor: AppColors.accent,
              isScrollable: true,
              labelStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 12),
              tabs: const [
                Tab(icon: Icon(Icons.person_rounded, size: 18), text: 'Profile'),
                Tab(icon: Icon(Icons.lock_rounded, size: 18), text: 'Password'),
                Tab(icon: Icon(Icons.security_rounded, size: 18), text: 'Security'),
                Tab(icon: Icon(Icons.sticky_note_2_rounded, size: 18), text: 'Admin Memo'),
                Tab(icon: Icon(Icons.health_and_safety_rounded, size: 18), text: 'Posyandu'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: const [
                _ProfileTab(),
                _PasswordTab(),
                _SecurityTab(),
                _AdminMemoTab(),
                _PosyanduTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Profile tab ───────────────────────────────────────────────

class _ProfileTab extends StatefulWidget {
  const _ProfileTab();

  @override
  State<_ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<_ProfileTab> {
  String _language = 'en';

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar
          Center(
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 45,
                  backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                  child: Text('SA', style: GoogleFonts.plusJakartaSans(fontSize: 26, fontWeight: FontWeight.w700, color: AppColors.primary)),
                ),
                Positioned(
                  bottom: 0, right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(color: AppColors.accent, shape: BoxShape.circle),
                    child: const Icon(Icons.camera_alt_rounded, size: 14, color: AppColors.primary),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _SettingField(label: 'Full Name', hint: 'Super Admin', readOnly: false),
          _SettingField(label: 'Email', hint: 'admin@dwipapuri.com', readOnly: true),
          _SettingField(label: 'Username', hint: '@superadmin', readOnly: true),

          const SizedBox(height: 8),
          Text('Language', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.60))),
          const SizedBox(height: 10),
          _LangCard(
            flag: '🇬🇧',
            name: 'English',
            code: 'en',
            isSelected: _language == 'en',
            onTap: () => setState(() => _language = 'en'),
          ),
          const SizedBox(height: 8),
          _LangCard(
            flag: '🇮🇩',
            name: 'Indonesian',
            code: 'id',
            isSelected: _language == 'id',
            onTap: () => setState(() => _language = 'id'),
          ),
          const SizedBox(height: 24),
          SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () {}, child: const Text('Save Changes'))),
        ],
      ),
    );
  }
}

class _LangCard extends StatelessWidget {
  final String flag, name, code; final bool isSelected; final VoidCallback onTap;
  const _LangCard({required this.flag, required this.name, required this.code, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.primary.withValues(alpha: 0.06) : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: isSelected ? AppColors.primary : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.15)),
      ),
      child: Row(children: [
        Text(flag, style: const TextStyle(fontSize: 20)),
        const SizedBox(width: 12),
        Expanded(child: Text(name, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500))),
        if (isSelected) const Icon(Icons.check_circle_rounded, size: 18, color: AppColors.primary),
      ]),
    ),
  );
}

// ── Password tab ──────────────────────────────────────────────

class _PasswordTab extends StatefulWidget {
  const _PasswordTab();

  @override
  State<_PasswordTab> createState() => _PasswordTabState();
}

class _PasswordTabState extends State<_PasswordTab> {
  bool _showCurrent = false, _showNew = false, _showConfirm = false;
  String _newPassword = '';

  List<(String label, bool passed)> get _checks => [
    ('8+ characters', _newPassword.length >= 8),
    ('Uppercase letter', _newPassword.contains(RegExp(r'[A-Z]'))),
    ('Lowercase letter', _newPassword.contains(RegExp(r'[a-z]'))),
    ('Number', _newPassword.contains(RegExp(r'[0-9]'))),
    ('Special symbol', _newPassword.contains(RegExp(r'[!@#\$%^&*(),.?":{}|<>]'))),
  ];

  @override
  Widget build(BuildContext context) {
    final checks = _checks;
    final strength = checks.where((c) => c.$2).length;
    final strengthColors = [AppColors.error, AppColors.error, AppColors.warning, AppColors.warning, AppColors.success];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _PwField(label: 'Current Password', show: _showCurrent, onToggle: () => setState(() => _showCurrent = !_showCurrent)),
          _PwField(label: 'New Password', show: _showNew, onToggle: () => setState(() => _showNew = !_showNew), onChanged: (v) => setState(() => _newPassword = v)),
          _PwField(label: 'Confirm Password', show: _showConfirm, onToggle: () => setState(() => _showConfirm = !_showConfirm)),

          if (_newPassword.isNotEmpty) ...[
            const SizedBox(height: 4),
            Row(children: [
              Text('Strength: ', style: GoogleFonts.inter(fontSize: 12)),
              Expanded(child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: strength / 5,
                  minHeight: 6,
                  backgroundColor: Colors.grey.withValues(alpha: 0.15),
                  valueColor: AlwaysStoppedAnimation(strength > 0 ? strengthColors[strength - 1] : Colors.grey),
                ),
              )),
            ]),
            const SizedBox(height: 12),
            ...checks.map((c) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(children: [
                Icon(c.$2 ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded, size: 14, color: c.$2 ? AppColors.success : Colors.grey),
                const SizedBox(width: 6),
                Text(c.$1, style: GoogleFonts.inter(fontSize: 12, color: c.$2 ? AppColors.success : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.50))),
              ]),
            )),
          ],

          const SizedBox(height: 24),
          SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () {}, child: const Text('Update Password'))),
        ],
      ),
    );
  }
}

class _PwField extends StatelessWidget {
  final String label; final bool show; final VoidCallback onToggle; final ValueChanged<String>? onChanged;
  const _PwField({required this.label, required this.show, required this.onToggle, this.onChanged});

  @override
  Widget build(BuildContext context) => _SettingField(
    label: label,
    hint: '••••••••',
    readOnly: false,
    obscure: !show,
    onChanged: onChanged,
    suffix: IconButton(icon: Icon(show ? Icons.visibility_off_rounded : Icons.visibility_rounded, size: 18), onPressed: onToggle),
  );
}

// ── Security tab ──────────────────────────────────────────────

class _SecurityTab extends StatefulWidget {
  const _SecurityTab();

  @override
  State<_SecurityTab> createState() => _SecurityTabState();
}

class _SecurityTabState extends State<_SecurityTab> {
  bool _twoFactor = false;
  bool _ipWhitelist = false;
  int _maxAttempts = 5;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionTitle('Authentication'),
          _SwitchRow(label: 'Two-Factor Authentication', sub: 'Require OTP on login', value: _twoFactor, onChanged: (v) => setState(() => _twoFactor = v)),
          const SizedBox(height: 16),
          _SectionTitle('Access Control'),
          _SwitchRow(label: 'IP Whitelist', sub: 'Only allow logins from approved IPs', value: _ipWhitelist, onChanged: (v) => setState(() => _ipWhitelist = v)),
          if (_ipWhitelist) ...[
            const SizedBox(height: 10),
            _SettingField(label: 'Allowed IPs (comma-separated)', hint: '192.168.1.1, 10.0.0.1', readOnly: false),
          ],
          const SizedBox(height: 16),
          _SectionTitle('Login Attempts'),
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Max Failed Attempts: $_maxAttempts', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500)),
                Slider(
                  value: _maxAttempts.toDouble(),
                  min: 3, max: 10, divisions: 7,
                  activeColor: AppColors.primary,
                  onChanged: (v) => setState(() => _maxAttempts = v.round()),
                ),
              ],
            ),
          ),
          SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () {}, child: const Text('Save Security Settings'))),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(text, style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.primary)),
  );
}

class _SwitchRow extends StatelessWidget {
  final String label, sub; final bool value; final ValueChanged<bool> onChanged;
  const _SwitchRow({required this.label, required this.sub, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) => SwitchListTile(
    dense: true,
    contentPadding: EdgeInsets.zero,
    value: value,
    onChanged: onChanged,
    activeThumbColor: AppColors.primary,
    title: Text(label, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500)),
    subtitle: Text(sub, style: GoogleFonts.inter(fontSize: 11, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.45))),
  );
}

// ── Admin Memo tab ────────────────────────────────────────────

class _AdminMemoTab extends StatelessWidget {
  const _AdminMemoTab();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Community Memo', style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text('This memo will be shown on the resident dashboard.', style: GoogleFonts.inter(fontSize: 12, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.50))),
          const SizedBox(height: 16),
          Expanded(
            child: TextFormField(
              maxLines: null,
              expands: true,
              textAlignVertical: TextAlignVertical.top,
              style: GoogleFonts.inter(fontSize: 14),
              initialValue: 'Warga Perumahan Dwipapuri yang terhormat,\n\nDiingatkan kembali bahwa iuran bulanan untuk bulan Mei 2025 sudah jatuh tempo pada tanggal 10 Mei 2025. Harap segera melakukan pembayaran melalui aplikasi atau transfer ke rekening resmi RT.\n\nTerima kasih atas kerjasamanya.\n\nPengurus RT',
              decoration: const InputDecoration(contentPadding: EdgeInsets.all(14), alignLabelWithHint: true),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () {}, child: const Text('Save Memo'))),
        ],
      ),
    );
  }
}

// ── Posyandu settings tab ─────────────────────────────────────

class _PosyanduTab extends StatelessWidget {
  const _PosyanduTab();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Posyandu Configuration', style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          _SettingField(label: 'Posyandu Name', hint: 'Posyandu Melati', readOnly: false),
          _SettingField(label: 'Location / Address', hint: 'Block A Community Hall', readOnly: false),
          _SettingField(label: 'Coordinator Name', hint: 'Dr. Sari Dewi', readOnly: false),
          _SettingField(label: 'Contact Number', hint: '0812-xxxx-xxxx', readOnly: false),
          _SettingField(label: 'Schedule (e.g. Every 2nd Saturday)', hint: 'Every 2nd Saturday, 08:00–11:00', readOnly: false),
          const SizedBox(height: 8),
          SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () {}, child: const Text('Save Configuration'))),
        ],
      ),
    );
  }
}

// ── Shared widgets ────────────────────────────────────────────

class _SettingField extends StatelessWidget {
  final String label, hint;
  final bool readOnly;
  final bool obscure;
  final ValueChanged<String>? onChanged;
  final Widget? suffix;

  const _SettingField({required this.label, required this.hint, required this.readOnly, this.obscure = false, this.onChanged, this.suffix});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.60))),
        const SizedBox(height: 6),
        TextFormField(
          readOnly: readOnly,
          obscureText: obscure,
          onChanged: onChanged,
          initialValue: readOnly ? hint : null,
          style: GoogleFonts.inter(fontSize: 14),
          decoration: InputDecoration(
            hintText: readOnly ? null : hint,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            suffixIcon: suffix,
            fillColor: readOnly ? Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.04) : null,
            filled: readOnly,
          ),
        ),
      ],
    ),
  );
}
