import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app/theme/app_colors.dart';
import '../../core/widgets/app_scaffold.dart';

// ── Data ──────────────────────────────────────────────────────

class _MediaFile {
  final String name;
  final String size;
  final String date;
  final String folder;
  final String type; // image / pdf / doc / other
  final bool isPrivate;

  const _MediaFile({
    required this.name,
    required this.size,
    required this.date,
    required this.folder,
    required this.type,
    this.isPrivate = false,
  });
}

class _Folder {
  final String name;
  final IconData icon;
  final int count;
  final bool locked;

  const _Folder({required this.name, required this.icon, required this.count, this.locked = false});
}

const _folders = <_Folder>[
  _Folder(name: 'All Files', icon: Icons.folder_rounded, count: 24),
  _Folder(name: 'My Photos', icon: Icons.image_rounded, count: 10, locked: false),
  _Folder(name: 'Documents', icon: Icons.description_rounded, count: 8),
  _Folder(name: 'Other', icon: Icons.attach_file_rounded, count: 6),
  _Folder(name: 'Block Photos', icon: Icons.home_work_rounded, count: 15, locked: true),
  _Folder(name: 'Announcements', icon: Icons.campaign_rounded, count: 5, locked: true),
  _Folder(name: 'Events', icon: Icons.event_rounded, count: 4, locked: true),
];

const _files = <_MediaFile>[
  _MediaFile(name: 'block_a_overview.jpg', size: '1.2 MB', date: '28 May 2025', folder: 'Block Photos', type: 'image'),
  _MediaFile(name: 'block_b_park.jpg', size: '0.9 MB', date: '25 May 2025', folder: 'Block Photos', type: 'image'),
  _MediaFile(name: 'announcement_may.pdf', size: '0.4 MB', date: '01 May 2025', folder: 'Announcements', type: 'pdf'),
  _MediaFile(name: 'resident_list_2025.xlsx', size: '0.8 MB', date: '20 Apr 2025', folder: 'Documents', type: 'doc'),
  _MediaFile(name: 'payment_receipt_a101.jpg', size: '0.3 MB', date: '02 May 2025', folder: 'My Photos', type: 'image', isPrivate: true),
  _MediaFile(name: 'meeting_minutes_q1.pdf', size: '0.5 MB', date: '10 Mar 2025', folder: 'Documents', type: 'pdf'),
  _MediaFile(name: 'profile_photo.jpg', size: '0.2 MB', date: '15 Jan 2025', folder: 'My Photos', type: 'image', isPrivate: true),
  _MediaFile(name: 'event_hut_2025.jpg', size: '2.1 MB', date: '17 Aug 2024', folder: 'Events', type: 'image'),
  _MediaFile(name: 'financial_report_q1.pdf', size: '1.4 MB', date: '05 Apr 2025', folder: 'Documents', type: 'pdf'),
  _MediaFile(name: 'posyandu_records.xlsx', size: '0.6 MB', date: '28 Apr 2025', folder: 'Documents', type: 'doc'),
  _MediaFile(name: 'block_c_gate.jpg', size: '1.1 MB', date: '12 May 2025', folder: 'Block Photos', type: 'image'),
  _MediaFile(name: 'misc_notes.txt', size: '0.01 MB', date: '01 May 2025', folder: 'Other', type: 'other'),
];

// ── Screen ────────────────────────────────────────────────────

class MediaScreen extends StatefulWidget {
  const MediaScreen({super.key});

  @override
  State<MediaScreen> createState() => _MediaScreenState();
}

class _MediaScreenState extends State<MediaScreen> {
  int _selectedFolder = 0;
  String _searchQuery = '';
  String _typeFilter = 'All';

  List<_MediaFile> get _filtered {
    final folderName = _folders[_selectedFolder].name;
    return _files.where((f) {
      final matchFolder = folderName == 'All Files' || f.folder == folderName;
      final matchSearch = _searchQuery.isEmpty || f.name.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchType = _typeFilter == 'All' || f.type == _typeFilter.toLowerCase();
      return matchFolder && matchSearch && matchType;
    }).toList();
  }

  void _showFolderDrawer(BuildContext context) {
    showModalBottomSheet(
      context: context,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _FolderSheet(
        selectedIndex: _selectedFolder,
        onFolderSelected: (i) {
          setState(() => _selectedFolder = i);
          Navigator.pop(context);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;
    final currentFolder = _folders[_selectedFolder];

    return AppScaffold(
      title: 'Media Manager',
      actions: [
        IconButton(icon: const Icon(Icons.folder_open_rounded), onPressed: () => _showFolderDrawer(context), tooltip: 'Folders'),
      ],
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        icon: const Icon(Icons.upload_rounded),
        label: const Text('Upload'),
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.primary,
      ),
      body: Column(
        children: [
          // Current folder label
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(children: [
              Icon(currentFolder.icon, size: 18, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(currentFolder.name, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600)),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(12)),
                child: Text('${filtered.length}', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.primary)),
              ),
            ]),
          ),

          // Search + type filter
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Column(children: [
              TextField(
                onChanged: (v) => setState(() => _searchQuery = v),
                style: GoogleFonts.inter(fontSize: 14),
                decoration: const InputDecoration(hintText: 'Search files…', prefixIcon: Icon(Icons.search_rounded, size: 20), isDense: true, contentPadding: EdgeInsets.symmetric(vertical: 10)),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 34,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: ['All', 'Image', 'PDF', 'Doc', 'Other'].map((t) {
                    final isSelected = _typeFilter == t;
                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: GestureDetector(
                        onTap: () => setState(() => _typeFilter = t),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.primary : AppColors.primary.withValues(alpha: 0.06),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: isSelected ? AppColors.primary : AppColors.primary.withValues(alpha: 0.20)),
                          ),
                          child: Text(t, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500, color: isSelected ? Colors.white : AppColors.primary)),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ]),
          ),

          Expanded(
            child: filtered.isEmpty
                ? Center(child: Text('No files found', style: GoogleFonts.inter(fontSize: 14, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.45))))
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 0.82),
                    itemCount: filtered.length,
                    itemBuilder: (_, i) => _FileCard(file: filtered[i]),
                  ),
          ),
        ],
      ),
    );
  }
}

// ── Folder sheet ──────────────────────────────────────────────

class _FolderSheet extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onFolderSelected;

  const _FolderSheet({required this.selectedIndex, required this.onFolderSelected});

  @override
  Widget build(BuildContext context) {
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)))),
        const SizedBox(height: 12),
        Text('Folders', style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w700)),
        const SizedBox(height: 16),
        ..._folders.asMap().entries.map((e) {
          final i = e.key; final f = e.value;
          return ListTile(
            dense: true,
            selected: i == selectedIndex,
            selectedColor: AppColors.primary,
            selectedTileColor: AppColors.primary.withValues(alpha: 0.06),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            leading: Icon(f.icon, size: 20, color: i == selectedIndex ? AppColors.primary : null),
            title: Text(f.name, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500)),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              if (f.locked) const Icon(Icons.lock_rounded, size: 14, color: Colors.grey),
              const SizedBox(width: 4),
              Text('${f.count}', style: GoogleFonts.inter(fontSize: 11, color: Colors.grey)),
            ]),
            onTap: () => onFolderSelected(i),
          );
        }),
      ],
    );
  }
}

// ── File card ─────────────────────────────────────────────────

class _FileCard extends StatelessWidget {
  final _MediaFile file;
  const _FileCard({required this.file});

  IconData get _icon => switch (file.type) {
    'image' => Icons.image_rounded,
    'pdf' => Icons.picture_as_pdf_rounded,
    'doc' => Icons.description_rounded,
    _ => Icons.attach_file_rounded,
  };

  Color get _color => switch (file.type) {
    'image' => AppColors.info,
    'pdf' => AppColors.error,
    'doc' => AppColors.success,
    _ => AppColors.textMuted,
  };

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {},
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Thumbnail area
              Expanded(
                child: Stack(
                  children: [
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(color: _color.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(8)),
                      child: Center(child: Icon(_icon, size: 40, color: _color.withValues(alpha: 0.60))),
                    ),
                    if (file.isPrivate)
                      Positioned(
                        top: 6,
                        right: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                          decoration: BoxDecoration(color: AppColors.warning.withValues(alpha: 0.90), borderRadius: BorderRadius.circular(6)),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            const Icon(Icons.lock_rounded, size: 9, color: Colors.white),
                            const SizedBox(width: 2),
                            Text('Private', style: GoogleFonts.inter(fontSize: 8, fontWeight: FontWeight.w700, color: Colors.white)),
                          ]),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              // File name
              Text(file.name, style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w500), maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 2),
              Text('${file.size}  ·  ${file.date}', style: GoogleFonts.inter(fontSize: 10, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.40))),
            ],
          ),
        ),
      ),
    );
  }
}
