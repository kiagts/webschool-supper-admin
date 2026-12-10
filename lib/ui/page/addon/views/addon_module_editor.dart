// Editor JSON satu materi: template per jenis materi, format otomatis, validasi langsung.

import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:remixicon_updated/remixicon_updated.dart';

import '../../../../model/marketplace/addon/addon_engines.dart';
import '../../../../model/marketplace/addon/addon_pack.dart';
import '../../../../model/marketplace/addon/addon_roadmap.dart';
import '../controllers/addon_module_controller.dart';
import '../widgets/addon_ui.dart';

class AddonModuleEditorPage extends StatefulWidget {
  final AddonModuleController controller;
  final Map<String, dynamic>? initial; // null = materi baru
  final String? originalId;
  const AddonModuleEditorPage({super.key, required this.controller, this.initial, this.originalId});

  @override
  State<AddonModuleEditorPage> createState() => _AddonModuleEditorPageState();
}

class _AddonModuleEditorPageState extends State<AddonModuleEditorPage> {
  late final TextEditingController _text;
  final ValueNotifier<List<AddonIssue>> _issues = ValueNotifier<List<AddonIssue>>(const []);
  final ValueNotifier<String?> _parseError = ValueNotifier<String?>(null);
  Timer? _debounce;
  bool _saving = false;

  AddonEngineSpec? get _engine => widget.controller.engine;

  @override
  void initState() {
    super.initState();
    final List<AddonModuleType> all = AddonRoadmap.typesFor(_engine);
    final Map<String, dynamic>? init = widget.initial ?? (all.isNotEmpty ? all.first.template : null);
    _text = TextEditingController(text: init == null ? '{\n  \n}' : AddonBundle.pretty(init));
    _text.addListener(_schedule);
    _validate();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _text.dispose();
    _issues.dispose();
    _parseError.dispose();
    super.dispose();
  }

  void _schedule() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _validate);
  }

  Map<String, dynamic>? _parse() {
    try {
      final dynamic j = jsonDecode(_text.text);
      if (j is! Map) {
        _parseError.value = 'Materi harus berupa objek { … }. Untuk banyak materi sekaligus gunakan "Import".';
        return null;
      }
      _parseError.value = null;
      return j.cast<String, dynamic>();
    } on FormatException catch (e) {
      _parseError.value = 'JSON tidak valid: ${e.message}${e.offset != null ? ' (posisi ${e.offset})' : ''}';
      return null;
    }
  }

  void _validate() {
    final Map<String, dynamic>? m = _parse();
    _issues.value = m == null ? const [] : AddonValidator.validateModule(widget.controller.addon.value.engine, m, knownAssets: widget.controller.assetPaths);
  }

  void _format() {
    final Map<String, dynamic>? m = _parse();
    if (m != null) _text.text = AddonBundle.pretty(m);
  }

  void _useTemplate(AddonModuleType t) {
    _text.text = AddonBundle.pretty(t.template);
  }

  Future<void> _save() async {
    final Map<String, dynamic>? m = _parse();
    if (m == null) return;
    setState(() => _saving = true);
    final List<AddonIssue> res = await widget.controller.saveModule(m, originalId: widget.originalId);
    if (!mounted) return;
    setState(() => _saving = false);
    if (AddonValidator.hasErrors(res)) {
      _issues.value = res;
      return;
    }
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = MediaQuery.of(context).size.width >= 1024;
    final List<AddonModuleType> types = AddonRoadmap.typesFor(_engine);
    return Scaffold(
      backgroundColor: AddonUi.bg,
      appBar: AppBar(
        backgroundColor: AddonUi.bg,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(icon: const Icon(Remix.arrow_left_line, color: Colors.black87), onPressed: () => Navigator.pop(context)),
        title: Text(widget.originalId == null ? 'Materi Baru' : 'Edit Materi · ${widget.originalId}', style: const TextStyle(color: Colors.black87, fontSize: 16, fontWeight: FontWeight.w600)),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: isDesktop ? 32 : 16, vertical: 12),
        child: Flex(
          direction: isDesktop ? Axis.horizontal : Axis.vertical,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ---------------- editor
            Expanded(
              flex: 3,
              child: Container(
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade200)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
                    child: Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
                      Text('Template:', style: TextStyle(fontSize: 12, color: Colors.grey.shade600, fontWeight: FontWeight.w600)),
                      if (types.length <= 6)
                        for (final AddonModuleType t in types)
                          ActionChip(
                            avatar: const Icon(Remix.file_copy_2_line, size: 14),
                            label: Text(t.label, style: const TextStyle(fontSize: 11.5)),
                            tooltip: t.description,
                            onPressed: () => _useTemplate(t),
                          )
                      else
                        PopupMenuButton<AddonModuleType>(
                          tooltip: 'Pilih template jenis materi',
                          onSelected: _useTemplate,
                          constraints: const BoxConstraints(maxWidth: 420, maxHeight: 520),
                          itemBuilder: (_) => [
                            for (final AddonModuleType t in types)
                              PopupMenuItem<AddonModuleType>(
                                value: t,
                                child: ListTile(
                                  dense: true,
                                  contentPadding: EdgeInsets.zero,
                                  leading: const Icon(Icons.sports_esports_outlined, size: 18),
                                  title: Text(t.label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                                  subtitle: Text(t.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11)),
                                ),
                              ),
                          ],
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.grey.shade300)),
                            child: Row(mainAxisSize: MainAxisSize.min, children: [
                              const Icon(Remix.file_copy_2_line, size: 14),
                              const SizedBox(width: 6),
                              Text('${types.length} jenis game — pilih template', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                              const Icon(Icons.arrow_drop_down_rounded),
                            ]),
                          ),
                        ),
                      const SizedBox(width: 8),
                      TextButton.icon(onPressed: _format, icon: const Icon(Remix.code_s_slash_line, size: 16), label: const Text('Rapikan JSON', style: TextStyle(fontSize: 12))),
                      TextButton.icon(
                        onPressed: () async {
                          final ClipboardData? d = await Clipboard.getData('text/plain');
                          if (d?.text != null) _text.text = d!.text!;
                        },
                        icon: const Icon(Remix.clipboard_line, size: 16),
                        label: const Text('Tempel', style: TextStyle(fontSize: 12)),
                      ),
                    ]),
                  ),
                  Divider(height: 1, color: Colors.grey.shade200),
                  Expanded(
                    child: TextField(
                      controller: _text,
                      maxLines: null,
                      expands: true,
                      keyboardType: TextInputType.multiline,
                      style: const TextStyle(fontFamily: 'monospace', fontSize: 12.5, height: 1.45),
                      decoration: const InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.all(14)),
                    ),
                  ),
                ]),
              ),
            ),
            SizedBox(width: isDesktop ? 16 : 0, height: isDesktop ? 0 : 12),
            // ---------------- hasil validasi
            Expanded(
              flex: isDesktop ? 2 : 1,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade200)),
                child: AnimatedBuilder(
                  animation: Listenable.merge([_issues, _parseError]),
                  builder: (ctx, _) {
                    final String? pe = _parseError.value;
                    final List<AddonIssue> iss = _issues.value;
                    final int errs = iss.where((e) => e.error).length;
                    final bool ok = pe == null && errs == 0;
                    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      Row(children: [
                        Icon(ok ? Remix.checkbox_circle_line : Remix.error_warning_line, color: ok ? AddonUi.green : Colors.redAccent, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            pe != null ? 'Format JSON salah' : (ok ? 'Valid${iss.isNotEmpty ? ' · ${iss.length} peringatan' : ''}' : '$errs kesalahan${iss.length > errs ? ' · ${iss.length - errs} peringatan' : ''}'),
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: ok ? AddonUi.green : Colors.redAccent),
                          ),
                        ),
                      ]),
                      const SizedBox(height: 10),
                      Expanded(
                        child: ListView(children: [
                          if (pe != null) Text(pe, style: const TextStyle(fontSize: 12, color: Colors.redAccent, fontFamily: 'monospace')),
                          for (final AddonIssue i in iss)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Text('${i.error ? '✗' : '⚠'} ${i.path}\n   ${i.message}', style: TextStyle(fontSize: 11.5, color: i.error ? Colors.redAccent : const Color(0xFFB45309), fontFamily: 'monospace', height: 1.35)),
                            ),
                          if (ok && pe == null) ...[
                            const SizedBox(height: 6),
                            Text('Jenis materi yang diterima engine ${_engine?.name ?? '-'}:', style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600)),
                            for (final AddonModuleType t in types) Text('• "${t.id}" — ${t.description}', style: TextStyle(fontSize: 11, color: Colors.grey.shade600, height: 1.4)),
                            if (widget.controller.assets.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text('Aset tersedia (salin ke JSON):', style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600)),
                              for (final String p in widget.controller.assetPaths) SelectableText(p, style: const TextStyle(fontSize: 11, fontFamily: 'monospace')),
                            ],
                          ],
                        ]),
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: (_saving || !ok) ? null : _save,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AddonUi.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: _saving ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Text('Simpan Materi', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                      ),
                      const SizedBox(height: 4),
                      Text('Materi tersimpan sebagai perubahan. User Skulhub menerimanya setelah Anda menekan "Terbitkan versi".', textAlign: TextAlign.center, style: TextStyle(fontSize: 10.5, color: Colors.grey.shade500)),
                    ]);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
