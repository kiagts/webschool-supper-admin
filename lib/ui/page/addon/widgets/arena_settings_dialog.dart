// ============================================================================
// ARENA — dialog pengaturan (mode aktif, jumlah soal, waktu, lawan komputer,
// maksimal pemain, poin). Tanpa setState: semua lewat ValueNotifier.
// ============================================================================

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../model/marketplace/addon/addon_arena.dart';
import 'addon_ui.dart';

class ArenaSettingsDialog extends StatefulWidget {
  final Map<String, dynamic> initial;
  const ArenaSettingsDialog._(this.initial);

  /// Mengembalikan pengaturan baru, atau null bila batal.
  static Future<Map<String, dynamic>?> show(BuildContext context, Map<String, dynamic> initial) => showDialog<Map<String, dynamic>>(
        context: context,
        builder: (_) => ArenaSettingsDialog._(initial),
      );

  @override
  State<ArenaSettingsDialog> createState() => _ArenaSettingsDialogState();
}

class _ArenaSettingsDialogState extends State<ArenaSettingsDialog> {
  late final ValueNotifier<Set<String>> _modes = ValueNotifier<Set<String>>({
    for (final dynamic m in (widget.initial['modes'] is List ? widget.initial['modes'] as List : AddonArena.modeIds)) '$m',
  });
  late final ValueNotifier<int> _count = ValueNotifier<int>(_n(widget.initial['count'], 10));
  late final ValueNotifier<int> _seconds = ValueNotifier<int>(_n(widget.initial['seconds'], 15));
  late final ValueNotifier<int> _max = ValueNotifier<int>(_n(widget.initial['max_players'], 100));
  late final ValueNotifier<String> _bot = ValueNotifier<String>(AddonArena.botLevels.contains('${widget.initial['bot']}') ? '${widget.initial['bot']}' : 'sedang');
  late final ValueNotifier<bool> _points = ValueNotifier<bool>(widget.initial['points'] != false);

  static int _n(dynamic v, int d) => v is num ? v.toInt() : (int.tryParse('${v ?? ''}') ?? d);

  @override
  void dispose() {
    for (final ChangeNotifier n in [_modes, _count, _seconds, _max, _bot, _points]) {
      n.dispose();
    }
    super.dispose();
  }

  void _save() {
    if (_modes.value.isEmpty) return;
    Navigator.pop(context, {
      ...widget.initial,
      'type': 'arena_settings',
      'modes': [for (final String id in AddonArena.modeIds) if (_modes.value.contains(id)) id],
      'count': _count.value,
      'seconds': _seconds.value,
      'bot': _bot.value,
      'max_players': _max.value,
      'points': _points.value,
    });
  }

  Widget _label(String t, [String? sub]) => Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 8),
        child: Row(children: [
          Text(t, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
          if (sub != null) ...[const SizedBox(width: 8), Expanded(child: Text(sub, style: TextStyle(fontSize: 11, color: Colors.grey.shade500)))],
        ]),
      );

  Widget _chips<T>(ValueNotifier<T> v, List<T> items, String Function(T) label) => ValueListenableBuilder<T>(
        valueListenable: v,
        builder: (_, cur, __) => Wrap(spacing: 6, runSpacing: 6, children: [
          for (final T x in items)
            ChoiceChip(
              label: Text(label(x), style: const TextStyle(fontSize: 12)),
              selected: cur == x,
              onSelected: (_) => v.value = x,
              selectedColor: AddonUi.primary.withOpacity(0.12),
              backgroundColor: Colors.white,
              side: BorderSide(color: cur == x ? AddonUi.primary.withOpacity(0.5) : Colors.grey.shade200),
            ),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final Color ac = AddonUi.typeColor('arena');
    return Dialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620, maxHeight: 720),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 10, 8),
            child: Row(children: [
              Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: ac.withOpacity(0.1), borderRadius: BorderRadius.circular(10)), child: Icon(Icons.tune_rounded, color: ac, size: 18)),
              const SizedBox(width: 12),
              const Expanded(child: Text('Pengaturan Arena', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700))),
              IconButton(icon: Icon(Icons.close_rounded, color: Colors.grey.shade600), onPressed: () => Navigator.pop(context)),
            ]),
          ),
          const Divider(height: 1),
          Flexible(
            child: ListView(padding: const EdgeInsets.fromLTRB(20, 4, 20, 16), shrinkWrap: true, children: [
              _label('Mode yang aktif', 'siswa hanya melihat mode yang dinyalakan'),
              ValueListenableBuilder<Set<String>>(
                valueListenable: _modes,
                builder: (_, on, __) => Column(children: [
                  for (final AddonArenaMode m in AddonArena.modes)
                    Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.fromLTRB(12, 6, 4, 6),
                      decoration: BoxDecoration(color: on.contains(m.id) ? ac.withOpacity(0.05) : Colors.grey.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: on.contains(m.id) ? ac.withOpacity(0.3) : Colors.grey.shade200)),
                      child: Row(children: [
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Row(children: [
                              Text(m.label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                              const SizedBox(width: 6),
                              AddonUi.badge(text: m.online ? 'ONLINE' : 'OFFLINE', bgColor: (m.online ? Colors.blue : Colors.teal).withOpacity(0.08), textColor: m.online ? Colors.blue : Colors.teal),
                            ]),
                            const SizedBox(height: 2),
                            Text(m.blurb, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                          ]),
                        ),
                        Transform.scale(
                          scale: 0.8,
                          child: CupertinoSwitch(
                            activeColor: ac,
                            value: on.contains(m.id),
                            onChanged: (v) => _modes.value = v ? {...on, m.id} : ({...on}..remove(m.id)),
                          ),
                        ),
                      ]),
                    ),
                  if (on.isEmpty) Text('Nyalakan minimal satu mode.', style: TextStyle(fontSize: 11.5, color: Colors.red.shade400)),
                ]),
              ),
              _label('Jumlah soal per pertandingan', 'siswa masih bisa mengubahnya'),
              _chips<int>(_count, const [5, 10, 15, 20, 30], (x) => '$x soal'),
              _label('Waktu per soal'),
              _chips<int>(_seconds, const [10, 15, 20, 30, 45], (x) => '$x detik'),
              _label('Lawan komputer'),
              _chips<String>(_bot, AddonArena.botLevels, (x) => x[0].toUpperCase() + x.substring(1)),
              _label('Maksimal pemain per ruang', 'Kuis Langsung, Bertahan Hidup, Balapan, Cerdas Cermat'),
              _chips<int>(_max, const [10, 30, 50, 100], (x) => '$x'),
              _label('Papan peringkat'),
              ValueListenableBuilder<bool>(
                valueListenable: _points,
                builder: (_, v, __) => SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: v,
                  activeColor: ac,
                  onChanged: (x) => _points.value = x,
                  title: const Text('Beri poin papan peringkat', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  subtitle: Text('Mingguan & sepanjang waktu, per sekolah dan nasional. Duel Satu Layar tidak memberi poin.', style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                ),
              ),
            ]),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
            child: Row(children: [
              const Spacer(),
              TextButton(onPressed: () => Navigator.pop(context), style: TextButton.styleFrom(foregroundColor: Colors.black54), child: const Text('Batal')),
              const SizedBox(width: 8),
              ValueListenableBuilder<Set<String>>(
                valueListenable: _modes,
                builder: (_, on, __) => ElevatedButton(
                  onPressed: on.isEmpty ? null : _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AddonUi.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Simpan'),
                ),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}
