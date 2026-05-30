import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app/theme/app_colors.dart';
import '../../core/widgets/app_scaffold.dart';

// ── Static data ───────────────────────────────────────────────

enum AgeCategory { infant, toddler, preschool, schoolAge, adolescent, adult, elderly }

class _Member {
  final String name;
  final String birthDate;
  final String age;
  final AgeCategory category;
  final String gender;
  final String relationship;
  final String block;

  const _Member({
    required this.name,
    required this.birthDate,
    required this.age,
    required this.category,
    required this.gender,
    required this.relationship,
    required this.block,
  });

  String get initials {
    final p = name.trim().split(' ');
    return p.length >= 2 ? '${p[0][0]}${p[1][0]}' : p[0][0].toUpperCase();
  }
}

const _members = <_Member>[
  _Member(name: 'Aisyah Fauzi', birthDate: '12 Mar 2024', age: '1 yr', category: AgeCategory.infant, gender: 'Female', relationship: 'Child', block: 'Block A'),
  _Member(name: 'Rafi Santoso', birthDate: '05 Jun 2021', age: '3 yrs', category: AgeCategory.toddler, gender: 'Male', relationship: 'Child', block: 'Block C'),
  _Member(name: 'Nayla Rahayu', birthDate: '18 Sep 2019', age: '5 yrs', category: AgeCategory.preschool, gender: 'Female', relationship: 'Child', block: 'Block B'),
  _Member(name: 'Farhan Pratama', birthDate: '22 Jan 2013', age: '11 yrs', category: AgeCategory.schoolAge, gender: 'Male', relationship: 'Child', block: 'Block B'),
  _Member(name: 'Dinda Kusuma', birthDate: '08 Jul 2008', age: '16 yrs', category: AgeCategory.adolescent, gender: 'Female', relationship: 'Child', block: 'Block A'),
  _Member(name: 'Ahmad Fauzi', birthDate: '14 Apr 1985', age: '39 yrs', category: AgeCategory.adult, gender: 'Male', relationship: 'Head', block: 'Block A'),
  _Member(name: 'Siti Rahayu', birthDate: '20 Dec 1982', age: '42 yrs', category: AgeCategory.adult, gender: 'Female', relationship: 'Spouse', block: 'Block B'),
  _Member(name: 'Kakek Hendra', birthDate: '03 Feb 1950', age: '74 yrs', category: AgeCategory.elderly, gender: 'Male', relationship: 'Parent', block: 'Block A'),
  _Member(name: 'Nenek Dewi', birthDate: '15 Aug 1952', age: '71 yrs', category: AgeCategory.elderly, gender: 'Female', relationship: 'Parent', block: 'Block A'),
];

extension _AgeCategoryExt on AgeCategory {
  String get label => switch (this) {
    AgeCategory.infant => 'Infant',
    AgeCategory.toddler => 'Toddler',
    AgeCategory.preschool => 'Preschool',
    AgeCategory.schoolAge => 'School Age',
    AgeCategory.adolescent => 'Adolescent',
    AgeCategory.adult => 'Adult',
    AgeCategory.elderly => 'Elderly',
  };

  Color get color => switch (this) {
    AgeCategory.infant => const Color(0xFFEC4899),
    AgeCategory.toddler => const Color(0xFFA855F7),
    AgeCategory.preschool => const Color(0xFF3B82F6),
    AgeCategory.schoolAge => const Color(0xFF6366F1),
    AgeCategory.adolescent => AppColors.success,
    AgeCategory.adult => const Color(0xFF0EA5E9),
    AgeCategory.elderly => AppColors.warning,
  };
}

// ── Screen ────────────────────────────────────────────────────

class PosyanduScreen extends StatefulWidget {
  const PosyanduScreen({super.key});

  @override
  State<PosyanduScreen> createState() => _PosyanduScreenState();
}

class _PosyanduScreenState extends State<PosyanduScreen> {
  String _searchQuery = '';
  AgeCategory? _selectedCategory;

  List<_Member> get _filtered => _members.where((m) {
    final matchSearch = _searchQuery.isEmpty || m.name.toLowerCase().contains(_searchQuery.toLowerCase());
    final matchCat = _selectedCategory == null || m.category == _selectedCategory;
    return matchSearch && matchCat;
  }).toList();

  int get _maleCount => _members.where((m) => m.gender == 'Male').length;
  int get _femaleCount => _members.where((m) => m.gender == 'Female').length;

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;

    return AppScaffold(
      title: 'Posyandu',
      body: Column(
        children: [
          // Stats header
          _StatsHeader(total: _members.length, male: _maleCount, female: _femaleCount),

          // Search
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: TextField(
              onChanged: (v) => setState(() => _searchQuery = v),
              style: GoogleFonts.inter(fontSize: 14),
              decoration: const InputDecoration(
                hintText: 'Search member name…',
                prefixIcon: Icon(Icons.search_rounded, size: 20),
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),

          // Category filter chips
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: [
                _CategoryChip(
                  label: 'All',
                  isSelected: _selectedCategory == null,
                  color: AppColors.primary,
                  onTap: () => setState(() => _selectedCategory = null),
                ),
                const SizedBox(width: 6),
                ...AgeCategory.values.map((c) => Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: _CategoryChip(
                    label: c.label,
                    isSelected: _selectedCategory == c,
                    color: c.color,
                    onTap: () => setState(() => _selectedCategory = c),
                  ),
                )),
              ],
            ),
          ),

          // List
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              itemCount: filtered.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (_, i) => _MemberTile(member: filtered[i]),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Sub-widgets ───────────────────────────────────────────────

class _StatsHeader extends StatelessWidget {
  final int total, male, female;
  const _StatsHeader({required this.total, required this.male, required this.female});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark ? [const Color(0xFF1A2820), const Color(0xFF0D1612)] : [AppColors.primary, const Color(0xFF2D4A3E)],
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          _StatItem(label: 'Total Members', value: '$total', color: AppColors.accent),
          const VerticalDivider(color: Colors.white24),
          _StatItem(label: 'Male', value: '$male', color: AppColors.info),
          const VerticalDivider(color: Colors.white24),
          _StatItem(label: 'Female', value: '$female', color: const Color(0xFFEC4899)),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label, value;
  final Color color;
  const _StatItem({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(child: Column(
      children: [
        Text(value, style: GoogleFonts.plusJakartaSans(fontSize: 22, fontWeight: FontWeight.w700, color: color)),
        Text(label, style: GoogleFonts.inter(fontSize: 10, color: Colors.white60), textAlign: TextAlign.center),
      ],
    ));
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final Color color;
  final VoidCallback onTap;
  const _CategoryChip({required this.label, required this.isSelected, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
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
}

class _MemberTile extends StatelessWidget {
  final _Member member;
  const _MemberTile({required this.member});

  @override
  Widget build(BuildContext context) {
    final catColor = member.category.color;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        child: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: catColor.withValues(alpha: 0.12),
              child: Text(member.initials, style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w700, color: catColor)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(member.name, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500)),
                const SizedBox(height: 2),
                Text('${member.age}  ·  ${member.block}', style: GoogleFonts.inter(fontSize: 11, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.45))),
              ]),
            ),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(color: catColor.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(20)),
                child: Text(member.category.label, style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w600, color: catColor)),
              ),
              const SizedBox(height: 3),
              Text(member.gender, style: GoogleFonts.inter(fontSize: 10, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.40))),
            ]),
          ],
        ),
      ),
    );
  }
}
