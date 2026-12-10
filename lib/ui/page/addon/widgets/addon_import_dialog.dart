// ============================================================================
// DIALOG IMPORT JSON / ZIP — ringkas, modern, tidak pernah overflow.
//
//   [ikon] Import english_adventure_paket.zip
//          78 materi · 566 aset
//   [ 13 bab ] [ 63 langkah ] [ 1 bank ] [ 566 aset ]
//   Isi paket ▾            (daftar per bab, bisa dibuka — tinggi dibatasi)
//   Masukkan ke [ … ]      (bila ada langkah tanpa bab)
//   ✓ valid / 2 kesalahan / 3 catatan   (peringatan sama dikelompokkan: "120× …")
//   ─────────────────────────────────────────────
//                                   Batal  [ Import 78 materi ]
//
// Isi digulir di tengah; kepala & tombol tetap di tempat. Tanpa setState.
// ============================================================================

import 'package:material_ui/material_ui.dart';
import 'package:remixicon_updated/remixicon_updated.dart';

import '../../../../model/marketplace/addon/addon_pack.dart';
import 'addon_ui.dart';

class AddonImportDialog extends StatefulWidget {
  const AddonImportDialog({
    super.key,
    required this.fileName,
    required this.modules,
    required this.assetCount,
    required this.issues,
    this.note,
    this.askChapter = false,
    this.chapterOptions = const [],
    this.target,
    this.newTitle,
    this.newChapterId = '__bab_baru__',
  });

  final String fileName;
  final List<Map<String, dynamic>> modules;
  final int assetCount;
  final List<AddonIssue> issues;

  /// Catatan tambahan (mis. "12 materi dimasukkan sebagai langkah bab").
  final String? note;

  /// Pilihan bab tujuan untuk materi tanpa "chapter": (id, label).
  final bool askChapter;
  final List<(String, String)> chapterOptions;
  final ValueNotifier<String>? target;
  final TextEditingController? newTitle;
  final String newChapterId;

  static Future<bool?> show(
    BuildContext context, {
    required String fileName,
    required List<Map<String, dynamic>> modules,
    required int assetCount,
    required List<AddonIssue> issues,
    String? note,
    bool askChapter = false,
    List<(String, String)> chapterOptions = const [],
    ValueNotifier<String>? target,
    TextEditingController? newTitle,
    String newChapterId = '__bab_baru__',
  }) =>
      showDialog<bool>(
        context: context,
        builder: (_) => AddonImportDialog(
          fileName: fileName,
          modules: modules,
          assetCount: assetCount,
          issues: issues,
          note: note,
          askChapter: askChapter,
          chapterOptions: chapterOptions,
          target: target,
          newTitle: newTitle,
          newChapterId: newChapterId,
        ),
      );

  @override
  State<AddonImportDialog> createState() => _AddonImportDialogState();
}

// ---------------------------------------------------------------------------
const Color _ink = Color(0xFF2B3150);
const Color _sub = Color(0xFF6B7290);
const Color _soft = Color(0xFFF4F5FB);
const Color _line = Color(0xFFE8EAF3);
const Color _peri = Color(0xFF5B6BD6);
const Color _amber = Color(0xFFB45309);
const Color _amberBg = Color(0xFFFFF7E8);
const Color _red = Color(0xFFC2455E);
const Color _redBg = Color(0xFFFFF0F2);

TextStyle _t(double s, {Color c = _ink, FontWeight w = FontWeight.w400, double? h}) => TextStyle(fontSize: s, color: c, fontWeight: w, height: h);

class _Group {
  _Group(this.message, this.error);
  final String message;
  final bool error;
  final List<String> paths = <String>[];
}

class _AddonImportDialogState extends State<AddonImportDialog> {
  final ValueNotifier<bool> _showList = ValueNotifier<bool>(false);
  final ValueNotifier<bool> _showWarn = ValueNotifier<bool>(false);

  late final List<_Group> _errors, _warns;
  late final int _chapters, _steps, _banks, _others;

  @override
  void initState() {
    super.initState();
    // kelompokkan peringatan yang sama ("isi emoji…" ×120 → satu baris)
    final Map<String, _Group> g = <String, _Group>{};
    for (final AddonIssue i in widget.issues) {
      (g['${i.error}|${i.message}'] ??= _Group(i.message, i.error)).paths.add(i.path);
    }
    _errors = g.values.where((x) => x.error).toList();
    _warns = g.values.where((x) => !x.error).toList()..sort((a, b) => b.paths.length.compareTo(a.paths.length));
    int ch = 0, st = 0, bk = 0;
    for (final Map<String, dynamic> m in widget.modules) {
      final String t = '${m['type'] ?? ''}';
      if (t == 'roadmap_chapter') {
        ch++;
      } else if (t == 'play_content' || t == 'play_skin' || t == 'roadmap_info') {
        bk++;
      } else {
        st++;
      }
    }
    _chapters = ch;
    _steps = st;
    _banks = bk;
    _others = widget.modules.length - ch - st - bk;
  }

  @override
  void dispose() {
    _showList.dispose();
    _showWarn.dispose();
    super.dispose();
  }

  int get _errCount => widget.issues.where((e) => e.error).length;

  @override
  Widget build(BuildContext context) {
    final Size screen = MediaQuery.sizeOf(context);
    final bool narrow = screen.width < 560;
    return Dialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: narrow ? 12 : 24, vertical: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 640, maxHeight: screen.height * 0.88),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _header(),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 4, 22, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _stats(narrow),
                    const SizedBox(height: 14),
                    _contents(),
                    if (widget.note != null) ...[const SizedBox(height: 10), _noteBox(widget.note!, Icons.info_outline_rounded, _peri, const Color(0xFFEEF0FC))],
                    if (widget.askChapter) ...[const SizedBox(height: 14), _chapterPicker()],
                    const SizedBox(height: 14),
                    _validation(),
                  ],
                ),
              ),
            ),
            _footer(narrow),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------------ kepala
  Widget _header() => Container(
    padding: const EdgeInsets.fromLTRB(22, 20, 14, 14),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFEEF0FF), Color(0xFFDCE1FF)]),
            boxShadow: [BoxShadow(color: _peri.withOpacity(0.18), blurRadius: 12, offset: const Offset(0, 5))],
          ),
          child: const Icon(Icons.archive_outlined, size: 20, color: _peri),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Import paket', style: _t(12, c: _sub)),
              const SizedBox(height: 2),
              Text(widget.fileName, maxLines: 1, overflow: TextOverflow.ellipsis, style: _t(15.5, w: FontWeight.w600)),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Tutup',
          onPressed: () => Navigator.pop(context, false),
          icon: const Icon(Remix.close_line, size: 20, color: _sub),
        ),
      ],
    ),
  );

  // ------------------------------------------------------------------ ringkasan
  Widget _stats(bool narrow) {
    final List<(String, int, IconData, Color)> items = [
      if (_chapters > 0) ('bab', _chapters, Remix.book_2_line, const Color(0xFF5B6BD6)),
      if (_steps > 0) ('langkah / materi', _steps, Icons.sports_esports_outlined, const Color(0xFFE56A63)),
      if (_banks > 0) ('bank & tampilan', _banks, Icons.storage_outlined, const Color(0xFF1F9D6B)),
      if (_others > 0) ('lainnya', _others, Icons.list_alt_outlined, _sub),
      if (widget.assetCount > 0) ('aset', widget.assetCount, Icons.image_outlined, const Color(0xFFB7791F)),
    ];
    if (items.isEmpty) items.add(('materi', widget.modules.length, Icons.list_alt_outlined, _sub));
    return LayoutBuilder(
      builder: (_, c) {
        final int per = narrow ? 2 : items.length.clamp(1, 4).toInt();
        final double w = (c.maxWidth - (per - 1) * 8) / per - 0.5;
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (String, int, IconData, Color) it in items)
              Container(
                width: w,
                padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
                decoration: BoxDecoration(
                  color: Color.alphaBlend(it.$4.withOpacity(0.07), Colors.white),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Icon(it.$3, size: 18, color: it.$4),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${it.$2}', style: _t(16, w: FontWeight.w600, c: it.$4)),
                          Text(it.$1, maxLines: 1, overflow: TextOverflow.ellipsis, style: _t(11, c: _sub)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  // ------------------------------------------------------------------ isi paket
  Widget _contents() {
    // kelompokkan langkah per bab (bila ada bab)
    final Map<String, String> chTitle = {
      for (final Map<String, dynamic> m in widget.modules)
        if ('${m['type']}' == 'roadmap_chapter') '${m['id']}': '${m['title'] ?? m['id']}',
    };
    final Map<String, List<String>> byCh = <String, List<String>>{};
    final List<String> loose = <String>[];
    for (final Map<String, dynamic> m in widget.modules) {
      final String t = '${m['type']}';
      if (t == 'roadmap_chapter') continue;
      final String title = '${m['title'] ?? m['id'] ?? t}';
      final String ch = '${m['chapter'] ?? ''}';
      if (chTitle.containsKey(ch)) {
        (byCh[ch] ??= <String>[]).add(title);
      } else {
        loose.add(title);
      }
    }
    return Container(
      decoration: BoxDecoration(color: _soft, borderRadius: BorderRadius.circular(14)),
      child: ValueListenableBuilder<bool>(
        valueListenable: _showList,
        builder: (_, open, __) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => _showList.value = !open,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 11, 10, 11),
                child: Row(
                  children: [
                    Text('Isi paket', style: _t(13, w: FontWeight.w600)),
                    const SizedBox(width: 6),
                    Flexible(child: Text('${widget.modules.length} materi', maxLines: 1, overflow: TextOverflow.ellipsis, style: _t(12, c: _sub))),
                    const Spacer(),
                    AnimatedRotation(turns: open ? 0.5 : 0, duration: const Duration(milliseconds: 180), child: const Icon(Remix.arrow_down_s_line, size: 20, color: _sub)),
                  ],
                ),
              ),
            ),
            if (open)
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 260),
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                  children: [
                    for (final MapEntry<String, String> c in chTitle.entries) _chapterRow(c.value, byCh[c.key] ?? const []),
                    if (loose.isNotEmpty) _chapterRow(chTitle.isEmpty ? 'Materi' : 'Lainnya (tanpa bab / bersama)', loose),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _chapterRow(String title, List<String> items) => Padding(
    padding: const EdgeInsets.only(top: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: _t(12.5, w: FontWeight.w600))),
            Text('${items.length}', style: _t(11.5, c: _sub)),
          ],
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final String s in items)
              Container(
                constraints: const BoxConstraints(maxWidth: 260),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(999)),
                child: Text(s, maxLines: 1, overflow: TextOverflow.ellipsis, style: _t(11.5, c: _ink)),
              ),
          ],
        ),
      ],
    ),
  );

  // ------------------------------------------------------------------ bab tujuan
  Widget _chapterPicker() {
    final ValueNotifier<String>? target = widget.target;
    if (target == null) return const SizedBox.shrink();
    InputDecoration deco(String? label) => InputDecoration(
      isDense: true,
      labelText: label,
      filled: true,
      fillColor: _soft,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Masukkan materi tanpa bab ke', style: _t(12.5, c: _sub)),
        const SizedBox(height: 6),
        ValueListenableBuilder<String>(
          valueListenable: target,
          builder: (_, v, __) => DropdownButtonFormField<String>(
            value: widget.chapterOptions.any((o) => o.$1 == v) ? v : null,
            isExpanded: true,
            borderRadius: BorderRadius.circular(12),
            decoration: deco(null),
            items: [for (final (String, String) o in widget.chapterOptions) DropdownMenuItem<String>(value: o.$1, child: Text(o.$2, maxLines: 1, overflow: TextOverflow.ellipsis, style: _t(13)))],
            onChanged: (x) => target.value = x ?? '',
          ),
        ),
        ValueListenableBuilder<String>(
          valueListenable: target,
          builder: (_, v, __) => v != widget.newChapterId || widget.newTitle == null
              ? const SizedBox.shrink()
              : Padding(padding: const EdgeInsets.only(top: 8), child: TextField(controller: widget.newTitle, style: _t(13), decoration: deco('Judul bab baru'))),
        ),
      ],
    );
  }

  // ------------------------------------------------------------------ validasi
  Widget _validation() {
    if (_errors.isEmpty && _warns.isEmpty) {
      return _noteBox('Semua materi valid dan siap diimpor.', Remix.checkbox_circle_line, const Color(0xFF1F9D6B), const Color(0xFFEAF8F1));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_errors.isNotEmpty) ...[
          _sectionHead('$_errCount kesalahan harus diperbaiki', Remix.error_warning_line, _red),
          const SizedBox(height: 6),
          for (final _Group g in _errors) _issueRow(g, _red, _redBg),
          const SizedBox(height: 10),
        ],
        if (_warns.isNotEmpty)
          ValueListenableBuilder<bool>(
            valueListenable: _showWarn,
            builder: (_, open, __) {
              final List<_Group> shown = open ? _warns : _warns.take(3).toList();
              final int n = _warns.fold(0, (s, g) => s + g.paths.length);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _sectionHead('$n catatan (boleh tetap diimpor)', Icons.lightbulb_outline_rounded, _amber),
                  const SizedBox(height: 6),
                  for (final _Group g in shown) _issueRow(g, _amber, _amberBg),
                  if (_warns.length > 3)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: () => _showWarn.value = !open,
                        style: TextButton.styleFrom(foregroundColor: _amber, padding: const EdgeInsets.symmetric(horizontal: 8), minimumSize: const Size(0, 32)),
                        child: Text(open ? 'Ringkas' : 'Lihat semua (${_warns.length} jenis)', style: _t(12, c: _amber)),
                      ),
                    ),
                ],
              );
            },
          ),
      ],
    );
  }

  Widget _sectionHead(String text, IconData icon, Color c) => Row(
    children: [
      Icon(icon, size: 16, color: c),
      const SizedBox(width: 6),
      Expanded(child: Text(text, style: _t(12.5, c: c, w: FontWeight.w600))),
    ],
  );

  Widget _issueRow(_Group g, Color c, Color bg) {
    final int n = g.paths.length;
    final String where = n == 1 ? g.paths.first : '${g.paths.take(2).join(', ')}${n > 2 ? ' +${n - 2} lagi' : ''}';
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (n > 1)
            Container(
              margin: const EdgeInsets.only(right: 8, top: 1),
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(999)),
              child: Text('$n×', style: _t(11, c: c, w: FontWeight.w600)),
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(g.message, style: _t(12.5, c: _ink, h: 1.35)),
                const SizedBox(height: 2),
                Text(where, maxLines: 2, overflow: TextOverflow.ellipsis, style: _t(11, c: c.withOpacity(0.85))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _noteBox(String text, IconData icon, Color c, Color bg) => Container(
    padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: c),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: _t(12.5, c: _ink, h: 1.35))),
      ],
    ),
  );

  // ------------------------------------------------------------------ tombol
  Widget _footer(bool narrow) {
    final int errs = _errCount;
    final String label = errs > 0 ? 'Perbaiki $errs kesalahan dulu' : 'Import ${widget.modules.length} materi';
    final Widget primary = FilledButton.icon(
      onPressed: errs > 0 ? null : () => Navigator.pop(context, true),
      icon: Icon(errs > 0 ? Remix.error_warning_line : Remix.upload_2_line, size: 18),
      label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      style: FilledButton.styleFrom(
        backgroundColor: AddonUi.primary,
        disabledBackgroundColor: const Color(0xFFF1F2F7),
        foregroundColor: Colors.white,
        disabledForegroundColor: _sub,
        elevation: 0,
        minimumSize: const Size(0, 46),
        padding: const EdgeInsets.symmetric(horizontal: 18),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: _t(13.5, w: FontWeight.w600),
      ),
    );
    final Widget cancel = TextButton(
      onPressed: () => Navigator.pop(context, false),
      style: TextButton.styleFrom(foregroundColor: _sub, minimumSize: const Size(0, 46), padding: const EdgeInsets.symmetric(horizontal: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
      child: Text('Batal', style: _t(13.5, c: _sub)),
    );
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 12, 22, 16),
      decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: _line))),
      child: narrow
          ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [primary, const SizedBox(height: 6), cancel])
          : Row(children: [const Spacer(), cancel, const SizedBox(width: 8), Flexible(child: primary)]),
    );
  }
}
