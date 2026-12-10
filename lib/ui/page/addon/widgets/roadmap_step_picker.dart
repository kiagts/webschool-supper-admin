// ============================================================================
// MATERI BAB — pemilih materi baru (engine → jenis) & pratinjau jalur.
// Tanpa setState: halaman & pencarian lewat ValueNotifier.
// ============================================================================

import 'package:material_ui/material_ui.dart';

import '../../../../model/marketplace/addon/addon_engines.dart';
import '../../../../model/marketplace/addon/addon_play.dart';
import '../../../../model/marketplace/addon/addon_roadmap.dart';
import 'addon_ui.dart';

/// Gaya per jenis langkah (sama dengan layar siswa di Skulhub).
class RoadmapStepStyle {
  static const Color read = Color(0xFF0EA5E9), tutorial = Color(0xFFF97316), lab = Color(0xFF14B8A6);
  static const Color cards = Color(0xFF6366F1), game = Color(0xFF8B5CF6), quiz = Color(0xFFF59E0B), support = Color(0xFF64748B);

  static String kindOf(Map<String, dynamic> m) {
    final String e = '${m['engine'] ?? ''}', t = '${m['type'] ?? ''}';
    if (t == 'roadmap_info' || AddonRoadmap.shared.contains(t)) return 'support';
    if (AddonRoadmap.labEngines.contains(e)) return 'lab';
    return switch (e) {
      'ecourse' => 'read',
      'tutorial' => 'tutorial',
      'flashcard' => 'cards',
      'quiz_set' => 'quiz',
      _ => '${m['template']}' == 'quiz' ? 'quiz' : 'game',
    };
  }

  static IconData icon(String k) => switch (k) {
        'read' => Icons.menu_book_rounded,
        'tutorial' => Icons.handyman_rounded,
        'lab' => Icons.science_rounded,
        'cards' => Icons.style_rounded,
        'quiz' => Icons.quiz_rounded,
        'game' => Icons.sports_esports_rounded,
        _ => Icons.inventory_2_rounded,
      };

  static Color color(String k) => switch (k) {
        'read' => read,
        'tutorial' => tutorial,
        'lab' => lab,
        'cards' => cards,
        'quiz' => quiz,
        'game' => game,
        _ => support,
      };

  static String label(String k) => switch (k) {
        'read' => 'Baca',
        'tutorial' => 'Tutorial',
        'lab' => 'Lab',
        'cards' => 'Flashcard',
        'quiz' => 'Kuis',
        'game' => 'Game',
        _ => 'Pendukung',
      };
}

/// Satu pilihan di halaman pertama pemilih.
class _Option {
  final String group, title, subtitle, kind;
  final IconData? iconOverride;
  final Map<String, dynamic>? template; // langsung jadi (tanpa halaman kedua)
  final AddonEngineSpec? lab; // halaman kedua: daftar percobaan
  final bool games; // halaman kedua: daftar template game
  const _Option({required this.group, required this.title, required this.subtitle, required this.kind, this.template, this.lab, this.games = false, this.iconOverride});
}

class RoadmapStepPicker extends StatefulWidget {
  final Set<String> existingIds;
  final String section, chapter, chapterLabel;
  const RoadmapStepPicker._({required this.existingIds, required this.section, required this.chapter, required this.chapterLabel});

  /// Mengembalikan templat materi baru (sudah berisi "engine", "chapter", "section", id unik), atau null bila batal.
  static Future<Map<String, dynamic>?> show(BuildContext context, {required Set<String> existingIds, String section = '', String chapter = '', String chapterLabel = ''}) =>
      showDialog<Map<String, dynamic>>(
        context: context,
        builder: (_) => RoadmapStepPicker._(existingIds: existingIds, section: section, chapter: chapter, chapterLabel: chapterLabel),
      );

  @override
  State<RoadmapStepPicker> createState() => _RoadmapStepPickerState();
}

class _RoadmapStepPickerState extends State<RoadmapStepPicker> {
  final ValueNotifier<_Option?> _second = ValueNotifier<_Option?>(null);
  final ValueNotifier<String> _q = ValueNotifier<String>('');
  final TextEditingController _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _search.addListener(() => _q.value = _search.text.trim().toLowerCase());
  }

  @override
  void dispose() {
    _second.dispose();
    _q.dispose();
    _search.dispose();
    super.dispose();
  }

  String _uniqueId(String base) {
    final String b = base.toLowerCase().replaceAll(RegExp(r'[^a-z0-9_\-]+'), '_').replaceAll(RegExp(r'_+'), '_').replaceAll(RegExp(r'^_|_$'), '');
    String id = b.isEmpty ? 'materi' : b;
    int n = 2;
    while (widget.existingIds.contains(id)) {
      id = '${b}_${n++}';
    }
    return id;
  }

  Map<String, dynamic> _finish(Map<String, dynamic> tpl, {required String engine}) {
    final Map<String, dynamic> m = {...tpl, 'engine': engine};
    m['id'] = _uniqueId('${m['id'] ?? engine}');
    if (widget.chapter.isNotEmpty) m['chapter'] = widget.chapter;
    if (AddonRoadmap.isStep(m)) m['section'] = widget.section;
    return m;
  }

  Map<String, dynamic> _tplOf(String engine, String type) => Map<String, dynamic>.from(AddonEngines.of(engine)?.moduleType(type)?.template ?? {'type': type, 'id': type, 'title': ''});

  List<_Option> get _options => [
        _Option(group: 'Belajar', title: 'Bacaan (E-Course)', subtitle: 'Pelajaran berisi teks, gambar, video, kotak info, dan cek pemahaman', kind: 'read', template: _finish(_tplOf('ecourse', 'course_chapter'), engine: 'ecourse')),
        _Option(group: 'Belajar', title: 'Tutorial', subtitle: 'Langkah praktik bernomor dengan gambar/video dan checklist', kind: 'tutorial', template: _finish(_tplOf('tutorial', 'tutorial_guide'), engine: 'tutorial')),
        for (final AddonEngineSpec e in AddonEngines.creatableLabs)
          _Option(group: 'Praktik (lab)', title: e.name, subtitle: e.isBuiltin ? '${e.builtinContents.length} percobaan bawaan — atau percobaan dari resep' : 'Percobaan beranimasi dari resep JSON (rumus, gambar, grafik)', kind: 'lab', lab: e),
        _Option(group: 'Latihan', title: 'Flashcard', subtitle: 'Kartu hafalan istilah/rumus. Lulus bila cukup kartu dihafal', kind: 'cards', template: _finish({..._tplOf('flashcard', 'flashcard_deck'), 'pass': 60}, engine: 'flashcard')),
        _Option(group: 'Latihan', title: 'Kuis bab', subtitle: 'Pilihan ganda bernilai dengan pembahasan (mode ujian)', kind: 'quiz', template: _finish({..._tplOf('quiz_set', 'quiz_set'), 'pass': 70}, engine: 'quiz_set')),
        _Option(group: 'Game', title: 'Game edukasi', subtitle: '${AddonPlay.templates.where((t) => t.ready).length} jenis game — memakai bank soal di "Bank soal & isi game"', kind: 'game', games: true),
        _Option(group: 'Pendukung', title: 'Bank soal & isi game', subtitle: 'Kosakata, soal, pasangan, kelompok, urutan… dipakai bersama oleh game di bab ini', kind: 'support', iconOverride: Icons.inventory_2_rounded, template: _finish(Map<String, dynamic>.from(AddonPlay.content.template), engine: 'play')),
        _Option(group: 'Pendukung', title: 'Tampilan game', subtitle: 'Warna aksen, sampul, dan musik latar game', kind: 'support', iconOverride: Icons.palette_rounded, template: _finish(Map<String, dynamic>.from(AddonPlay.skin.template), engine: 'play')),
      ];

  @override
  Widget build(BuildContext context) {
    return Dialog(backgroundColor: Colors.white, surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 780, maxHeight: 620),
        child: ValueListenableBuilder<_Option?>(
          valueListenable: _second,
          builder: (_, sec, __) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 10, 8, 4),
              child: Row(children: [
                if (sec != null)
                  IconButton(icon: const Icon(Icons.arrow_back_rounded), tooltip: 'Kembali', onPressed: () {
                    _search.clear();
                    _second.value = null;
                  })
                else
                  const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(sec == null ? (widget.chapterLabel.isEmpty ? 'Tambah materi' : 'Tambah materi · ${widget.chapterLabel}') : (sec.games ? 'Pilih jenis game' : 'Pilih percobaan · ${sec.lab?.name ?? ''}'),
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                    Text(sec == null ? 'Pilih engine materi. Setiap materi = satu langkah di jalur bab.' : 'Satu langkah membuka satu ${sec.games ? 'permainan' : 'percobaan'}.',
                        style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600)),
                  ]),
                ),
                IconButton(icon: const Icon(Icons.close_rounded), tooltip: 'Tutup', onPressed: () => Navigator.pop(context)),
              ]),
            ),
            const Divider(height: 1),
            Flexible(child: sec == null ? _first() : _secondPage(sec)),
          ]),
        ),
      ),
    );
  }

  Widget _first() {
    final List<_Option> opts = _options;
    final List<String> groups = <String>[];
    for (final _Option o in opts) {
      if (!groups.contains(o.group)) groups.add(o.group);
    }
    return ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 18), shrinkWrap: true, children: [
      for (final String g in groups) ...[
        Padding(padding: const EdgeInsets.fromLTRB(2, 8, 2, 8), child: Text(g, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.grey.shade700))),
        Wrap(spacing: 10, runSpacing: 10, children: [
          for (final _Option o in opts.where((x) => x.group == g)) _optionCard(o),
        ]),
      ],
    ]);
  }

  Widget _optionCard(_Option o) {
    final Color c = RoadmapStepStyle.color(o.kind);
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () {
        if (o.template != null) {
          Navigator.pop(context, o.template);
        } else {
          _search.clear();
          _second.value = o;
        }
      },
      child: Container(
        width: 235,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade200)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: c.withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
            child: Icon(o.iconOverride ?? RoadmapStepStyle.icon(o.kind), size: 18, color: c),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(o.title, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
              const SizedBox(height: 3),
              Text(o.subtitle, maxLines: 3, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10.5, height: 1.35, color: Colors.grey.shade600)),
            ]),
          ),
          if (o.template == null) Icon(Icons.chevron_right_rounded, size: 18, color: Colors.grey.shade400),
        ]),
      ),
    );
  }

  Widget _secondPage(_Option sec) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
          child: TextField(
            controller: _search,
            decoration: InputDecoration(
              isDense: true,
              prefixIcon: const Icon(Icons.search_rounded, size: 18),
              hintText: sec.games ? 'Cari game, mis. "kuis", "pasangkan"' : 'Cari percobaan, mis. "asam"',
              filled: true,
              fillColor: Colors.grey.shade50,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
            ),
          ),
        ),
        Flexible(
          child: ValueListenableBuilder<String>(
            valueListenable: _q,
            builder: (_, q, __) => sec.games ? _gameList(q) : _labList(sec.lab!, q),
          ),
        ),
      ]);

  Widget _labList(AddonEngineSpec lab, String q) {
    final List<AddonBuiltinItem> items = lab.builtinContents.where((i) => q.isEmpty || i.title.toLowerCase().contains(q) || i.category.toLowerCase().contains(q) || i.id.contains(q)).toList();
    // materi tambahan lab (preset percobaan, model 3D, kuis lab)
    final List<AddonModuleType> extras = lab.moduleTypes.where((t) => q.isEmpty || t.label.toLowerCase().contains(q)).toList();
    return ListView(padding: const EdgeInsets.fromLTRB(12, 4, 12, 16), shrinkWrap: true, children: [
      for (int n = 0; n < items.length; n++) ...[
        if (n == 0 || items[n].category != items[n - 1].category) _groupLabel(items[n].category),
        _labTile(lab, items[n]),
      ],
      if (extras.isNotEmpty) ...[
        Padding(padding: const EdgeInsets.fromLTRB(6, 14, 6, 4), child: Text(lab.isBuiltin ? 'Materi tambahan lab (isi sendiri)' : 'Pilih template', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: Colors.grey.shade600))),
        for (final AddonModuleType t in extras)
          ListTile(
            dense: true,
            leading: Icon(t.id == 'lab_scene' ? Icons.animation_rounded : Icons.tune_rounded, color: RoadmapStepStyle.lab, size: 20),
            title: Text(t.label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            subtitle: Text(t.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11)),
            onTap: () => Navigator.pop(context, _finish({...t.template, 'mark': 'button'}, engine: lab.id)),
          ),
      ],
      if (items.isEmpty && extras.isEmpty) Padding(padding: const EdgeInsets.all(24), child: Text('Tidak ada yang cocok.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade500))),
    ]);
  }

  Widget _gameList(String q) {
    final List<AddonPlayTemplate> ts = AddonPlay.templates.where((t) => t.ready && (q.isEmpty || t.label.toLowerCase().contains(q) || t.blurb.toLowerCase().contains(q) || t.id.contains(q))).toList();
    return ListView(padding: const EdgeInsets.fromLTRB(12, 4, 12, 16), shrinkWrap: true, children: [
      for (int n = 0; n < ts.length; n++) ...[
        if (n == 0 || ts[n].group != ts[n - 1].group) _groupLabel(ts[n].group),
        _gameTile(ts[n]),
      ],
      if (ts.isEmpty) Padding(padding: const EdgeInsets.all(24), child: Text('Tidak ada yang cocok.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade500))),
    ]);
  }

  Widget _groupLabel(String t) => Padding(
        padding: const EdgeInsets.fromLTRB(6, 10, 6, 4),
        child: Text(t, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: Colors.grey.shade600)),
      );

  Widget _labTile(AddonEngineSpec lab, AddonBuiltinItem i) => ListTile(
        dense: true,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        leading: const Icon(Icons.science_outlined, color: RoadmapStepStyle.lab, size: 20),
        title: Text(i.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        subtitle: Text('id: ${i.id}', style: const TextStyle(fontSize: 11)),
        trailing: const Icon(Icons.add_circle_outline_rounded, size: 20),
        onTap: () => Navigator.pop(context, _finish({'type': 'lab_item', 'id': 'lab_${i.id}', 'title': 'Lab: ${i.title}', 'item': i.id, 'description': ''}, engine: lab.id)),
      );

  Widget _gameTile(AddonPlayTemplate t) => ListTile(
        dense: true,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        leading: const Icon(Icons.sports_esports_outlined, color: RoadmapStepStyle.game, size: 20),
        title: Text(t.label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        subtitle: Text('${t.blurb} · bank: ${t.bank.isEmpty ? '-' : t.bank}', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11)),
        trailing: const Icon(Icons.add_circle_outline_rounded, size: 20),
        onTap: () => Navigator.pop(context, _finish({'type': 'play_game', 'id': 'game_${t.id}', 'title': 'Game: ${t.label}', 'template': t.id, if (t.bank.isNotEmpty) 'source': t.bank, 'pass': 60}, engine: 'play')),
      );
}

// ============================================================================
// PRATINJAU JALUR — seperti yang dilihat siswa (urutan, bagian, kunci, bonus)
// ============================================================================
class RoadmapPreview {
  static Future<void> show(BuildContext context, {required String title, required String subtitle, required List<Map<String, dynamic>> modules, List<String> objectives = const []}) {
    final List<Map<String, dynamic>> steps = modules.where(AddonRoadmap.isStep).toList();
    final List<Map<String, dynamic>> support = modules.where((m) => !AddonRoadmap.isStep(m)).toList();
    final Map<String, String> titles = {for (final Map<String, dynamic> m in steps) '${m['id']}': '${m['title'] ?? m['id']}'};
    return showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(backgroundColor: Colors.white, surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460, maxHeight: 720),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 8, 4),
              child: Row(children: [
                const Icon(Icons.phone_android_rounded, size: 18, color: Colors.black54),
                const SizedBox(width: 8),
                const Expanded(child: Text('Pratinjau jalur (tampilan siswa)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700))),
                IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => Navigator.pop(ctx)),
              ]),
            ),
            const Divider(height: 1),
            Flexible(
              child: ListView(padding: const EdgeInsets.fromLTRB(16, 14, 16, 18), shrinkWrap: true, children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.grey.shade200)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                    if (subtitle.isNotEmpty) Text(subtitle, style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600)),
                    const SizedBox(height: 8),
                    Text('0 dari ${steps.where((s) => s['optional'] != true).length} langkah wajib', style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600)),
                    if (objectives.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text('Tujuan pembelajaran: ${objectives.length}', style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600)),
                    ],
                  ]),
                ),
                if (steps.isEmpty) Padding(padding: const EdgeInsets.all(24), child: Text('Belum ada langkah. Tekan "Tambah Materi".', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade500))),
                ..._stepTiles(steps, titles),
                if (support.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text('Materi pendukung (tidak tampil sebagai langkah)', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: Colors.grey.shade600)),
                  const SizedBox(height: 4),
                  for (final Map<String, dynamic> m in support) Text('• ${m['title'] ?? m['id']} (${m['type']})', style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600)),
                ],
                const SizedBox(height: 12),
                Text('Langkah terbuka berurutan. Bonus tidak mengunci langkah lain. Lab selesai lewat tombol "Tandai selesai".', style: TextStyle(fontSize: 10.5, color: Colors.grey.shade500)),
              ]),
            ),
          ]),
        ),
      ),
    );
  }

  static List<Widget> _stepTiles(List<Map<String, dynamic>> steps, Map<String, String> titles) {
    final List<Widget> out = <Widget>[];
    String? sec;
    for (int i = 0; i < steps.length; i++) {
      final Map<String, dynamic> m = steps[i];
      final String s = '${m['section'] ?? ''}'.trim();
      if (s.isNotEmpty && s != sec) {
        out.add(Padding(padding: const EdgeInsets.fromLTRB(2, 16, 2, 6), child: Text(s, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700))));
      } else if (i == 0) {
        out.add(const SizedBox(height: 12));
      }
      if (s.isNotEmpty) sec = s;
      final String k = RoadmapStepStyle.kindOf(m);
      final Color c = RoadmapStepStyle.color(k);
      final bool bonus = m['optional'] == true;
      final List<String> req = m['requires'] is List ? [for (final dynamic r in m['requires']) '$r'] : (m['requires'] is String ? ['${m['requires']}'] : const []);
      final String detail = [
        RoadmapStepStyle.label(k),
        AddonRoadmap.summary(m),
        if (m['pass'] is num) 'lulus ${m['pass']}%',
        if (req.isNotEmpty) 'syarat: ${req.map((r) => titles[r] ?? r).join(', ')}',
      ].where((x) => x.isNotEmpty).join(' · ');
      out.add(Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(shape: BoxShape.circle, color: i == 0 ? c : c.withOpacity(0.14), border: bonus ? Border.all(color: AddonUi.gold, width: 1.5) : null),
            child: Icon(i == 0 ? RoadmapStepStyle.icon(k) : (bonus ? Icons.star_rounded : Icons.lock_rounded), size: 16, color: i == 0 ? Colors.white : c),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: i == 0 ? c.withOpacity(0.5) : Colors.grey.shade200)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Text('${i + 1}. ', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: Colors.grey.shade500)),
                  Expanded(child: Text('${m['title'] ?? m['id']}', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700))),
                  if (bonus) AddonUi.badge(text: 'BONUS', bgColor: const Color(0xFFFFF7E6), textColor: AddonUi.gold),
                ]),
                const SizedBox(height: 2),
                Text(detail, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
              ]),
            ),
          ),
        ]),
      ));
    }
    return out;
  }
}

// ============================================================================
// DIALOG BAB — judul & tujuan pembelajaran. Nomor bab = urutan (tidak diketik).
// ============================================================================
class RoadmapChapterDialog extends StatefulWidget {
  final int number;
  final String title;
  final List<String> objectives;
  final bool isNew;
  const RoadmapChapterDialog._({required this.number, required this.title, required this.objectives, required this.isNew});

  static Future<({String title, List<String> objectives})?> show(BuildContext context, {required int number, String title = '', List<String> objectives = const [], bool isNew = true}) =>
      showDialog<({String title, List<String> objectives})>(
        context: context,
        builder: (_) => RoadmapChapterDialog._(number: number, title: title, objectives: objectives, isNew: isNew),
      );

  @override
  State<RoadmapChapterDialog> createState() => _RoadmapChapterDialogState();
}

class _RoadmapChapterDialogState extends State<RoadmapChapterDialog> {
  late final TextEditingController _title = TextEditingController(text: widget.title);
  late final TextEditingController _obj = TextEditingController(text: widget.objectives.join('\n'));
  final ValueNotifier<bool> _empty = ValueNotifier<bool>(false);

  @override
  void dispose() {
    _title.dispose();
    _obj.dispose();
    _empty.dispose();
    super.dispose();
  }

  void _save() {
    final String t = _title.text.trim();
    if (t.isEmpty) {
      _empty.value = true;
      return;
    }
    final List<String> o = _obj.text.split('\n').map((e) => e.trim().replaceFirst(RegExp(r'^[-•*]\s*'), '')).where((e) => e.isNotEmpty).toList();
    Navigator.pop(context, (title: t, objectives: o));
  }

  InputDecoration _dec(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
        filled: true,
        fillColor: Colors.grey.shade50,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      );

  @override
  Widget build(BuildContext context) {
    final Color c = AddonUi.typeColor('chapter');
    return Dialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: c.withOpacity(0.1), shape: BoxShape.circle),
                child: Text('${widget.number}', style: TextStyle(fontWeight: FontWeight.w800, color: c)),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(widget.isNew ? 'Tambah Bab ${widget.number}' : 'Ubah Bab ${widget.number}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700))),
              IconButton(icon: Icon(Icons.close_rounded, color: Colors.grey.shade600), onPressed: () => Navigator.pop(context)),
            ]),
            const SizedBox(height: 4),
            Text('Nomor bab mengikuti urutan — seret bab di daftar untuk mengubahnya.', style: TextStyle(fontSize: 11.5, color: Colors.grey.shade500)),
            const SizedBox(height: 16),
            const Text('Judul bab', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            ValueListenableBuilder<bool>(
              valueListenable: _empty,
              builder: (_, e, __) => TextField(
                controller: _title,
                autofocus: true,
                onChanged: (_) => _empty.value = false,
                onSubmitted: (_) => _save(),
                style: const TextStyle(fontSize: 13.5),
                decoration: _dec('mis. Hello, How Are You?').copyWith(errorText: e ? 'Judul bab wajib diisi' : null),
              ),
            ),
            const SizedBox(height: 14),
            const Text('Tujuan pembelajaran (opsional)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            TextField(controller: _obj, maxLines: 4, style: const TextStyle(fontSize: 13), decoration: _dec('Satu tujuan per baris')),
            const SizedBox(height: 18),
            Row(children: [
              const Spacer(),
              TextButton(onPressed: () => Navigator.pop(context), style: TextButton.styleFrom(foregroundColor: Colors.black54), child: const Text('Batal')),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AddonUi.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(widget.isNew ? 'Tambah Bab' : 'Simpan'),
              ),
            ]),
          ]),
        ),
      ),
    );
  }
}
