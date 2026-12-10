// institution_filter_bottom_sheet.dart
import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remixicon_updated/remixicon_updated.dart';
import 'package:teraschool/model/agency/agency_model.dart';
import 'package:teraschool/model/school/school_model.dart';
import 'package:teraschool/reference/firebase_reference.dart';

class InstitutionFilterResult {
  final String? agencyId;
  final String? agencyName;
  final String? schoolId;
  final String? schoolName;

  const InstitutionFilterResult({
    this.agencyId,
    this.agencyName,
    this.schoolId,
    this.schoolName,
  });
}

/// Custom BottomSheet dengan pencarian server-side ke Firestore untuk memilih Agency / Sekolah
class InstitutionFilterBottomSheet extends StatefulWidget {
  final String? initialAgencyId;
  final String? initialAgencyName;
  final String? initialSchoolId;
  final String? initialSchoolName;

  const InstitutionFilterBottomSheet({
    super.key,
    this.initialAgencyId,
    this.initialAgencyName,
    this.initialSchoolId,
    this.initialSchoolName,
  });

  static Future<InstitutionFilterResult?> show(
    BuildContext context, {
    String? initialAgencyId,
    String? initialAgencyName,
    String? initialSchoolId,
    String? initialSchoolName,
  }) {
    return showModalBottomSheet<InstitutionFilterResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => InstitutionFilterBottomSheet(
        initialAgencyId: initialAgencyId,
        initialAgencyName: initialAgencyName,
        initialSchoolId: initialSchoolId,
        initialSchoolName: initialSchoolName,
      ),
    );
  }

  @override
  State<InstitutionFilterBottomSheet> createState() => _InstitutionFilterBottomSheetState();
}

class _InstitutionFilterBottomSheetState extends State<InstitutionFilterBottomSheet> {
  final FirestoreReferences _dbRefs = Get.find<FirestoreReferences>();
  final TextEditingController _searchCtrl = TextEditingController();
  Timer? _debounce;

  int _activeTab = 0; // 0 = Sekolah, 1 = Agency
  bool _isLoading = false;

  String? _selectedAgencyId;
  String? _selectedAgencyName;
  String? _selectedSchoolId;
  String? _selectedSchoolName;

  List<SchoolModel> _schools = [];
  List<AgencyModel> _agencies = [];

  static const Color _inkPrimary = Color(0xFF1E293B);
  static const Color _inkMuted = Color(0xFF64748B);
  static const Color _surfaceSoft = Color(0xFFF4F6FA);
  static const Color _indigo = Color(0xFF4F46E5);

  @override
  void initState() {
    super.initState();
    _selectedAgencyId = widget.initialAgencyId;
    _selectedAgencyName = widget.initialAgencyName;
    _selectedSchoolId = widget.initialSchoolId;
    _selectedSchoolName = widget.initialSchoolName;
    _fetchCurrentTab('');
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 380), () {
      _fetchCurrentTab(value.trim());
    });
  }

  Future<void> _fetchCurrentTab(String keyword) async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    try {
      if (_activeTab == 0) {
        final results = await _searchSchoolsServerSide(keyword, agencyId: _selectedAgencyId);
        if (mounted) setState(() => _schools = results);
      } else {
        final results = await _searchAgenciesServerSide(keyword);
        if (mounted) setState(() => _agencies = results);
      }
    } catch (e) {
      debugPrint('Error server-side institution search: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// Pencarian server-side Sekolah (mendukung filter agencyId opsional + prefix / search_index)
  Future<List<SchoolModel>> _searchSchoolsServerSide(String keyword, {String? agencyId}) async {
    Query base = _dbRefs.schoolRef;
    if (agencyId != null && agencyId.isNotEmpty) {
      base = base.where('agency_id', isEqualTo: agencyId);
    }

    if (keyword.isEmpty) {
      final snap = await base.orderBy('name').limit(30).get();
      return snap.docs.map((d) => SchoolModel.fromFirestore(d)).toList();
    }

    final lower = keyword.toLowerCase();
    final capitalized = keyword[0].toUpperCase() + keyword.substring(1);

    // 1. Coba query server-side via search_index (arrayContains) jika tersedia
    try {
      final idxSnap = await base.where('search_index', arrayContains: lower).limit(30).get();
      if (idxSnap.docs.isNotEmpty) {
        return idxSnap.docs.map((d) => SchoolModel.fromFirestore(d)).toList();
      }
    } catch (_) {}

    // 2. Query server-side prefix range pada field `name` (case-original & capitalized)
    try {
      final queries = await Future.wait([
        base.where('name', isGreaterThanOrEqualTo: keyword).where('name', isLessThanOrEqualTo: '$keyword\uf8ff').limit(25).get(),
        if (capitalized != keyword)
          base.where('name', isGreaterThanOrEqualTo: capitalized).where('name', isLessThanOrEqualTo: '$capitalized\uf8ff').limit(25).get(),
      ]);

      final Map<String, SchoolModel> dedup = {};
      for (final snap in queries) {
        for (final doc in snap.docs) {
          dedup[doc.id] = SchoolModel.fromFirestore(doc);
        }
      }
      if (dedup.isNotEmpty) {
        final list = dedup.values.toList();
        list.sort((a, b) => (a.name ?? '').toLowerCase().compareTo((b.name ?? '').toLowerCase()));
        return list;
      }
    } catch (_) {}

    // 3. Fallback terbatas jika pencarian substring tengah / beda huruf besar-kecil
    final fallbackSnap = await base.limit(120).get();
    return fallbackSnap.docs
        .map((d) => SchoolModel.fromFirestore(d))
        .where((s) =>
            (s.name?.toLowerCase().contains(lower) ?? false) ||
            (s.domain?.toLowerCase().contains(lower) ?? false))
        .take(30)
        .toList();
  }

  /// Pencarian server-side Agency
  Future<List<AgencyModel>> _searchAgenciesServerSide(String keyword) async {
    final base = _dbRefs.agencyRef;

    if (keyword.isEmpty) {
      final snap = await base.orderBy('name').limit(30).get();
      return snap.docs.map((d) => AgencyModel.fromFirestore(d)).toList();
    }

    final lower = keyword.toLowerCase();
    final capitalized = keyword[0].toUpperCase() + keyword.substring(1);

    try {
      final idxSnap = await base.where('search_index', arrayContains: lower).limit(30).get();
      if (idxSnap.docs.isNotEmpty) {
        return idxSnap.docs.map((d) => AgencyModel.fromFirestore(d)).toList();
      }
    } catch (_) {}

    try {
      final queries = await Future.wait([
        base.where('name', isGreaterThanOrEqualTo: keyword).where('name', isLessThanOrEqualTo: '$keyword\uf8ff').limit(25).get(),
        if (capitalized != keyword)
          base.where('name', isGreaterThanOrEqualTo: capitalized).where('name', isLessThanOrEqualTo: '$capitalized\uf8ff').limit(25).get(),
      ]);

      final Map<String, AgencyModel> dedup = {};
      for (final snap in queries) {
        for (final doc in snap.docs) {
          dedup[doc.id] = AgencyModel.fromFirestore(doc);
        }
      }
      if (dedup.isNotEmpty) {
        final list = dedup.values.toList();
        list.sort((a, b) => (a.name ?? '').toLowerCase().compareTo((b.name ?? '').toLowerCase()));
        return list;
      }
    } catch (_) {}

    final fallbackSnap = await base.limit(100).get();
    return fallbackSnap.docs
        .map((d) => AgencyModel.fromFirestore(d))
        .where((a) => (a.name?.toLowerCase().contains(lower) ?? false))
        .take(30)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final double maxHeight = MediaQuery.of(context).size.height * 0.8;

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 540, maxHeight: maxHeight),
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(color: const Color(0xFFE2E8F0), borderRadius: BorderRadius.circular(10)),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 14, 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Filter Sekolah & Agency', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: _inkPrimary)),
                        SizedBox(height: 2),
                        Text('Pencarian langsung ke server (server-side)', style: TextStyle(fontSize: 11, color: _inkMuted)),
                      ],
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Remix.close_line, size: 19, color: _inkMuted),
                    ),
                  ],
                ),
              ),

              // Active Selection Pills
              if (_selectedAgencyId != null || _selectedSchoolId != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                  child: Row(
                    children: [
                      if (_selectedAgencyId != null)
                        _selectedChip(
                          label: 'Agency: ${_selectedAgencyName ?? _selectedAgencyId}',
                          onRemove: () {
                            setState(() {
                              _selectedAgencyId = null;
                              _selectedAgencyName = null;
                            });
                            if (_activeTab == 0) _fetchCurrentTab(_searchCtrl.text.trim());
                          },
                        ),
                      if (_selectedAgencyId != null && _selectedSchoolId != null) const SizedBox(width: 8),
                      if (_selectedSchoolId != null)
                        _selectedChip(
                          label: 'Sekolah: ${_selectedSchoolName ?? _selectedSchoolId}',
                          onRemove: () => setState(() {
                            _selectedSchoolId = null;
                            _selectedSchoolName = null;
                          }),
                        ),
                    ],
                  ),
                ),

              // Tab Switcher (Sekolah | Agency)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(color: _surfaceSoft, borderRadius: BorderRadius.circular(11)),
                  child: Row(
                    children: [
                      Expanded(child: _tabButton('Sekolah', Remix.building_2_line, 0)),
                      Expanded(child: _tabButton('Agency', Remix.global_line, 1)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Server-Side Search Field (borderless soft fill)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: _onSearchChanged,
                  style: const TextStyle(fontSize: 13, color: _inkPrimary),
                  decoration: InputDecoration(
                    hintText: _activeTab == 0 ? 'Ketik nama sekolah untuk cari di server...' : 'Ketik nama agency untuk cari di server...',
                    hintStyle: const TextStyle(fontSize: 12.5, color: _inkMuted),
                    prefixIcon: const Icon(Remix.search_line, size: 17, color: _inkMuted),
                    suffixIcon: _searchCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Remix.close_circle_fill, size: 16, color: _inkMuted),
                            onPressed: () {
                              _searchCtrl.clear();
                              _fetchCurrentTab('');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: _surfaceSoft,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(11), borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // Results List
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
                    : _activeTab == 0
                    ? _buildSchoolList()
                    : _buildAgencyList(),
              ),

              // Footer Buttons
              Container(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  boxShadow: [BoxShadow(color: Color(0x0A000000), blurRadius: 10, offset: Offset(0, -2))],
                ),
                child: Row(
                  children: [
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context, const InstitutionFilterResult());
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: _inkMuted,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                      child: const Text('Reset Semua', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500)),
                    ),
                    const Spacer(),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(
                          context,
                          InstitutionFilterResult(
                            agencyId: _selectedAgencyId,
                            agencyName: _selectedAgencyName,
                            schoolId: _selectedSchoolId,
                            schoolName: _selectedSchoolName,
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _indigo,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Text('Terapkan Filter', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tabButton(String label, IconData icon, int index) {
    final active = _activeTab == index;
    return InkWell(
      onTap: () {
        if (_activeTab == index) return;
        setState(() => _activeTab = index);
        _searchCtrl.clear();
        _fetchCurrentTab('');
      },
      borderRadius: BorderRadius.circular(8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: active ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow: active
              ? [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6, offset: const Offset(0, 2))]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 15, color: active ? _indigo : _inkMuted),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(fontSize: 12.5, fontWeight: active ? FontWeight.w600 : FontWeight.w400, color: active ? _indigo : _inkMuted)),
          ],
        ),
      ),
    );
  }

  Widget _selectedChip({required String label, required VoidCallback onRemove}) {
    return Flexible(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(color: _indigo.withOpacity(0.09), borderRadius: BorderRadius.circular(20)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: _indigo)),
            ),
            const SizedBox(width: 5),
            InkWell(onTap: onRemove, child: const Icon(Remix.close_line, size: 13, color: _indigo)),
          ],
        ),
      ),
    );
  }

  Widget _buildSchoolList() {
    if (_schools.isEmpty) {
      return const Center(child: Text('Sekolah tidak ditemukan', style: TextStyle(fontSize: 12.5, color: _inkMuted)));
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      itemCount: _schools.length,
      itemBuilder: (_, i) {
        final s = _schools[i];
        final isSelected = _selectedSchoolId == s.id;
        return ListTile(
          dense: true,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          tileColor: isSelected ? _indigo.withOpacity(0.07) : null,
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: (s.logo != null && s.logo!.isNotEmpty)
                ? CachedNetworkImage(imageUrl: s.logo!, width: 34, height: 34, fit: BoxFit.cover, errorWidget: (_, _, _) => _iconBox(Remix.building_2_line))
                : _iconBox(Remix.building_2_line),
          ),
          title: Text(s.name ?? 'Unknown School', style: TextStyle(fontSize: 13, fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500, color: _inkPrimary)),
          subtitle: Text(s.domain ?? s.email ?? '-', style: const TextStyle(fontSize: 11, color: _inkMuted)),
          trailing: isSelected ? const Icon(Remix.checkbox_circle_fill, color: _indigo, size: 19) : null,
          onTap: () {
            setState(() {
              if (isSelected) {
                _selectedSchoolId = null;
                _selectedSchoolName = null;
              } else {
                _selectedSchoolId = s.id;
                _selectedSchoolName = s.name;
              }
            });
          },
        );
      },
    );
  }

  Widget _buildAgencyList() {
    if (_agencies.isEmpty) {
      return const Center(child: Text('Agency tidak ditemukan', style: TextStyle(fontSize: 12.5, color: _inkMuted)));
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      itemCount: _agencies.length,
      itemBuilder: (_, i) {
        final a = _agencies[i];
        final isSelected = _selectedAgencyId == a.id;
        return ListTile(
          dense: true,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          tileColor: isSelected ? _indigo.withOpacity(0.07) : null,
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: (a.image != null && a.image!.isNotEmpty)
                ? CachedNetworkImage(imageUrl: a.image!, width: 34, height: 34, fit: BoxFit.cover, errorWidget: (_, _, _) => _iconBox(Remix.global_line))
                : _iconBox(Remix.global_line),
          ),
          title: Text(a.name ?? 'Unknown Agency', style: TextStyle(fontSize: 13, fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500, color: _inkPrimary)),
          trailing: isSelected ? const Icon(Remix.checkbox_circle_fill, color: _indigo, size: 19) : null,
          onTap: () {
            setState(() {
              if (isSelected) {
                _selectedAgencyId = null;
                _selectedAgencyName = null;
              } else {
                _selectedAgencyId = a.id;
                _selectedAgencyName = a.name;
                _selectedSchoolId = null;
                _selectedSchoolName = null;
              }
            });
          },
        );
      },
    );
  }

  Widget _iconBox(IconData icon) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(color: _surfaceSoft, borderRadius: BorderRadius.circular(8)),
      child: Icon(icon, size: 16, color: _indigo),
    );
  }
}
