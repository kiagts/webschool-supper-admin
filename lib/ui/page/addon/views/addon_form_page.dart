import 'dart:io' show File;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart' show XFile;
import 'package:remixicon_updated/remixicon_updated.dart';

import '../../../../model/marketplace/addon/addon_engines.dart';
import '../../../../model/marketplace/addon/addon_model.dart';
import '../controllers/addon_form_controller.dart';
import '../widgets/addon_ui.dart';

/// Form addon dalam dialog putih yang bersih (layar sempit: layar penuh).
/// Mengembalikan true bila tersimpan.
class AddonFormPage extends StatefulWidget {
  final AddonModel? addon;
  const AddonFormPage({super.key, this.addon});

  /// Mengembalikan pesan sukses bila tersimpan, null bila dibatalkan.
  static Future<String?> show(BuildContext context, {AddonModel? addon}) async {
    final Size size = MediaQuery.of(context).size;
    final bool compact = size.width < 640;
    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.35),
      builder: (_) => compact
          ? Dialog.fullscreen(backgroundColor: Colors.white, child: AddonFormPage(addon: addon))
          : Dialog(
              backgroundColor: Colors.white,
              surfaceTintColor: Colors.transparent,
              elevation: 0,
              insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              clipBehavior: Clip.antiAlias,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 760, maxHeight: size.height * 0.92),
                child: AddonFormPage(addon: addon),
              ),
            ),
    );
  }

  @override
  State<AddonFormPage> createState() => _AddonFormPageState();
}

class _AddonFormPageState extends State<AddonFormPage> {
  late final AddonFormController formCtrl;
  static const Color _primarySoft = AddonUi.primary;

  @override
  void initState() {
    super.initState();
    formCtrl = Get.put(AddonFormController(editingAddon: widget.addon));
  }

  @override
  void dispose() {
    Get.delete<AddonFormController>();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isEditing = widget.addon != null;
    final bool isDesktop = MediaQuery.of(context).size.width >= 1024;
    final double pad = isDesktop ? 28 : 20;
    return Material(
      color: Colors.white,
      child: Column(children: [
        // header
        Padding(
          padding: EdgeInsets.fromLTRB(pad, 18, 12, 14),
          child: Row(children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(color: AddonUi.primary.withOpacity(0.08), borderRadius: BorderRadius.circular(12)),
              child: Icon(isEditing ? Remix.edit_2_line : Remix.add_line, size: 18, color: AddonUi.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(isEditing ? 'Edit Addon' : 'Addon Baru', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.black87)),
                Text(isEditing ? (widget.addon?.title ?? '') : 'Buat paket materi atau aktifkan lab bawaan',
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
              ]),
            ),
            IconButton(
              tooltip: 'Tutup',
              icon: Icon(Remix.close_line, color: Colors.grey.shade600),
              onPressed: () => Navigator.pop(context),
            ),
          ]),
        ),
        Divider(height: 1, color: Colors.grey.shade200),
        Expanded(
          child: Form(
            key: formCtrl.formKey,
            child: ListView(
              padding: EdgeInsets.fromLTRB(pad, 22, pad, 24),
              children: [
                        AddonUi.sectionTitle('Cover'),
                        const SizedBox(height: 16),
                        _imagePicker(),
                        const SizedBox(height: 32),

                        AddonUi.sectionTitle('Jenis Addon', subtitle: 'Paket berisi banyak bab — bab & materinya ditambahkan di "Kelola materi"'),
                        const SizedBox(height: 16),
                        _kindSelector(),
                        const SizedBox(height: 32),

                        Obx(() => switch (formCtrl.kind.value) {
                              AddonFormKind.chapter || AddonFormKind.arena => const SizedBox.shrink(),
                              AddonFormKind.lab => _labSection(),
                              _ => _legacyNote(),
                            }),

                        AddonUi.sectionTitle('Informasi Dasar'),
                        const SizedBox(height: 16),
                        Obx(() => _field(
                              controller: formCtrl.titleCtrl,
                              label: formCtrl.isChapter ? 'Judul Paket' : (formCtrl.isArena ? 'Judul Arena' : 'Judul Addon'),
                              hint: formCtrl.isChapter ? 'mis. Bahasa Inggris Dasar' : (formCtrl.isArena ? 'mis. Arena Bahasa Inggris' : 'mis. Lab Kimia'),
                              icon: Remix.text_spacing,
                              validator: (v) => (v ?? '').trim().isEmpty ? 'Required' : null,
                            )),
                        const SizedBox(height: 16),
                        Obx(() => formCtrl.usesFreeSubject ? _subjectField() : const SizedBox.shrink()),
                        _field(
                          controller: formCtrl.idCtrl,
                          label: isEditing ? 'ID Addon' : 'ID Addon (opsional)',
                          hint: isEditing ? '' : 'Kosongkan — dibuat otomatis saat disimpan',
                          icon: Remix.hashtag,
                          enabled: !isEditing,
                          helper: isEditing ? 'ID tidak bisa diubah setelah dibuat.' : 'Opsional. Otomatis dari judul, mis. bahasa_inggris_dasar (dibuat unik).',
                        ),
                        const SizedBox(height: 16),
                        _field(controller: formCtrl.subtitleCtrl, label: 'Subjudul', hint: 'mis. 8 bab · bacaan, game, lab & kuis', icon: Remix.text),
                        const SizedBox(height: 16),
                        _field(controller: formCtrl.descCtrl, label: 'Deskripsi', hint: 'Apa yang dipelajari siswa di paket ini?', icon: Remix.file_text_line, maxLines: 4, validator: (v) => (v ?? '').trim().isEmpty ? 'Required' : null),
                        const SizedBox(height: 16),
                        Obx(() => formCtrl.usesFreeSubject
                            ? _field(controller: formCtrl.tagsCtrl, label: 'Tag', hint: 'pisahkan koma: english, sd, kosakata', icon: Remix.price_tag_3_line)
                            : Row(children: [
                                Expanded(child: _field(controller: formCtrl.gradesCtrl, label: 'Jenjang', hint: 'pisahkan koma: SMA 10, SMA 11', icon: Remix.graduation_cap_line)),
                                const SizedBox(width: 16),
                                Expanded(child: _field(controller: formCtrl.tagsCtrl, label: 'Tag', hint: 'pisahkan koma: mekanika, gerak', icon: Remix.price_tag_3_line)),
                              ])),
                        const SizedBox(height: 32),

                        AddonUi.sectionTitle('Akses', subtitle: 'Bisa diganti kapan saja — juga langsung dari tabel daftar addon'),
                        const SizedBox(height: 16),
                        _accessSelector(),
                        const SizedBox(height: 32),

                        AddonUi.sectionTitle('Konfigurasi'),
                        const SizedBox(height: 16),
                        _publishToggle(),
                        const SizedBox(height: 8),
              ],
            ),
          ),
        ),
        _errorBanner(pad),
        _bottomNav(isEditing, pad),
      ]),
    );
  }

  Widget _errorBanner(double pad) => Obx(() {
        final String msg = formCtrl.errorMessage.value;
        if (msg.isEmpty) return const SizedBox.shrink();
        return Container(
          width: double.infinity,
          margin: EdgeInsets.fromLTRB(pad, 0, pad, 10),
          padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
          decoration: BoxDecoration(color: const Color(0xFFFEF2F2), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFFECACA))),
          child: Row(children: [
            const Icon(Remix.error_warning_line, size: 18, color: Color(0xFFDC2626)),
            const SizedBox(width: 8),
            Expanded(child: Text(msg, style: const TextStyle(fontSize: 12, color: Color(0xFF991B1B)))),
            IconButton(
              visualDensity: VisualDensity.compact,
              icon: const Icon(Remix.close_line, size: 16, color: Color(0xFF991B1B)),
              onPressed: () => formCtrl.errorMessage.value = '',
            ),
          ]),
        );
      });

  // --------------------------------------------------------------- jenis addon
  Widget _kindSelector() => Obx(() {
        final String k = formCtrl.kind.value;
        final bool editing = widget.addon != null;
        Widget card(String v, IconData icon, String title, String sub, Color c, {String? badge}) {
          final bool sel = k == v;
          return InkWell(
            onTap: editing ? null : () => formCtrl.setKind(v),
            borderRadius: BorderRadius.circular(12),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 330,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: sel ? c.withOpacity(0.07) : Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: sel ? c : Colors.grey.shade200, width: sel ? 1.5 : 1),
              ),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(padding: const EdgeInsets.all(9), decoration: BoxDecoration(color: c.withOpacity(0.12), borderRadius: BorderRadius.circular(10)), child: Icon(icon, size: 20, color: c)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Flexible(child: Text(title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: sel ? c : Colors.black87))),
                      if (badge != null) ...[const SizedBox(width: 6), AddonUi.badge(text: badge, bgColor: c.withOpacity(0.12), textColor: c)],
                    ]),
                    const SizedBox(height: 4),
                    Text(sub, style: TextStyle(fontSize: 11, height: 1.4, color: Colors.grey.shade600)),
                  ]),
                ),
                if (sel) Icon(Icons.check_circle_rounded, color: c, size: 18),
              ]),
            ),
          );
        }

        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Wrap(spacing: 12, runSpacing: 12, children: [
            card(AddonFormKind.chapter, Icons.route_rounded, 'Paket Materi', 'Berisi banyak bab. Setiap bab berisi bacaan, lab, flashcard, game, dan kuis — engine dipilih per materi.', AddonUi.typeColor(AddonType.chapter), badge: 'UTAMA'),
            card(AddonFormKind.arena, Icons.emoji_events_rounded, 'Arena', 'Ajang bertanding: duel satu layar, lawan komputer, duel online, kuis langsung, balapan, cerdas cermat + papan peringkat.', AddonUi.typeColor(AddonType.arena)),
            card(AddonFormKind.lab, Icons.science_rounded, 'Lab bawaan (alat mandiri)', 'Lab simulasi yang dibuka bebas di Explore. Tetap bisa dipakai sebagai materi di dalam bab paket.', AddonUi.typeColor(AddonType.lab)),
          ]),
          if (editing) Padding(padding: const EdgeInsets.only(top: 8), child: Text('Jenis addon tidak bisa diganti setelah dibuat.', style: TextStyle(fontSize: 11, color: Colors.grey.shade500))),
        ]);
      });

  // --------------------------------------------------------------- mapel (bebas)
  Widget _subjectField() => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _field(
            controller: formCtrl.subjectCtrl,
            label: 'Mata Pelajaran',
            hint: 'ketik bebas, mis. Bahasa Inggris',
            icon: Remix.book_2_line,
            validator: (v) => formCtrl.usesFreeSubject && (v ?? '').trim().isEmpty ? 'Required' : null,
          ),
          const SizedBox(height: 8),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: formCtrl.subjectCtrl,
            builder: (_, v, __) => Wrap(spacing: 6, runSpacing: 6, children: [
              for (final String s in formCtrl.subjectSuggestions)
                InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => formCtrl.subjectCtrl.text = s,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: v.text.trim().toLowerCase() == s.toLowerCase() ? AddonUi.primary.withOpacity(0.08) : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: v.text.trim().toLowerCase() == s.toLowerCase() ? AddonUi.primary.withOpacity(0.5) : Colors.grey.shade200),
                    ),
                    child: Text(s, style: TextStyle(fontSize: 11.5, color: Colors.grey.shade700)),
                  ),
                ),
            ]),
          ),
        ]),
      );

  // --------------------------------------------------------------- lab bawaan
  Widget _labSection() => Obx(() {
        final String sel = formCtrl.selectedEngine.value;
        final bool editing = widget.addon != null;
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          AddonUi.sectionTitle('Pilih Lab', subtitle: 'Lab bawaan sudah ada di aplikasi, cukup diaktifkan. Lab Interaktif berisi percobaan dari resep yang kamu unggah.'),
          const SizedBox(height: 16),
          Wrap(spacing: 10, runSpacing: 10, children: [
            for (final AddonEngineSpec e in AddonEngines.creatableLabs)
              InkWell(
                onTap: editing ? null : () => formCtrl.onLabChanged(e.id),
                borderRadius: BorderRadius.circular(12),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 290,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: sel == e.id ? _primarySoft.withOpacity(0.06) : Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: sel == e.id ? _primarySoft : Colors.grey.shade200, width: sel == e.id ? 1.5 : 1),
                  ),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: AddonUi.subjectColor(e.subject).withOpacity(0.12), borderRadius: BorderRadius.circular(8)),
                      child: Icon(AddonUi.subjectIcon(e.subject), size: 18, color: AddonUi.subjectColor(e.subject)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(e.name, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: Colors.black87)),
                        const SizedBox(height: 4),
                        Text(e.description, maxLines: 3, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10.5, color: Colors.grey.shade600, height: 1.35)),
                        const SizedBox(height: 4),
                        Text(e.isBuiltin ? '${e.builtinContents.length} materi bawaan' : 'Percobaan dari resep JSON', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: AddonUi.subjectColor(e.subject))),
                      ]),
                    ),
                  ]),
                ),
              ),
          ]),
          const SizedBox(height: 16),
          _dropdown(label: 'Mata Pelajaran', rx: formCtrl.selectedSubject, items: {for (final String s in AddonSubject.all) s: AddonSubject.label(s)}),
          const SizedBox(height: 32),
        ]);
      });

  Widget _legacyNote() => Container(
        margin: const EdgeInsets.only(bottom: 32),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: const Color(0xFFFFF4E5), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFFCD34D))),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Remix.error_warning_line, color: Color(0xFFD97706), size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Addon format lama (engine "${widget.addon?.engine ?? '-'}"). Format satu-engine-per-paket tidak dipakai lagi — '
              'hapus addon ini dari daftar, lalu buat ulang sebagai Paket Materi.',
              style: const TextStyle(fontSize: 12, height: 1.45, color: Colors.black87),
            ),
          ),
        ]),
      );

  // --------------------------------------------------------------- akses
  Widget _accessSelector() => Obx(() {
        final String a = formCtrl.access.value;
        Widget opt(String v, IconData icon, String title, String sub, Color c) {
          final bool sel = a == v;
          return InkWell(
            onTap: () async {
              if (v == AddonAccess.freeUntil) {
                final t = await AddonAccessBadge.pickFreeUntil(context, formCtrl.freeUntil.value);
                if (t == null) return;
                formCtrl.freeUntil.value = t;
              }
              formCtrl.access.value = v;
            },
            borderRadius: BorderRadius.circular(12),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 280,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: sel ? c.withOpacity(0.08) : Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: sel ? c : Colors.grey.shade200, width: sel ? 1.5 : 1),
              ),
              child: Row(children: [
                Icon(icon, color: sel ? c : Colors.grey.shade400, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: sel ? c : Colors.black87)),
                    const SizedBox(height: 2),
                    Text(sub, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                  ]),
                ),
                if (sel) Icon(Icons.check_circle_rounded, color: c, size: 18),
              ]),
            ),
          );
        }

        return Wrap(spacing: 12, runSpacing: 12, children: [
          opt(AddonAccess.free, Remix.gift_line, 'Gratis', 'Semua user yang login bisa memakai', AddonUi.green),
          opt(AddonAccess.premium, Remix.vip_crown_2_line, 'Premium', 'Hanya user yang berlangganan', AddonUi.gold),
          opt(
            AddonAccess.freeUntil,
            Remix.timer_line,
            a == AddonAccess.freeUntil && formCtrl.freeUntil.value != null ? 'Gratis s.d. ${AddonUi.date(formCtrl.freeUntil.value)}' : 'Gratis s.d. tanggal…',
            'Setelah tanggal itu otomatis Premium',
            const Color(0xFF0EA5E9),
          ),
        ]);
      });

  // --------------------------------------------------------------- bantu
  Widget _imagePicker() => Center(
        child: GestureDetector(
          onTap: formCtrl.pickCoverImage,
          child: Obx(() {
            final XFile? file = formCtrl.selectedCoverFile.value;
            final String? url = formCtrl.existingCoverUrl;
            Widget content;
            if (file != null) {
              content = kIsWeb ? Image.network(file.path, fit: BoxFit.cover, width: double.infinity) : Image.file(File(file.path), fit: BoxFit.cover, width: double.infinity);
            } else if (url != null && url.isNotEmpty) {
              content = Image.network(url, fit: BoxFit.cover, width: double.infinity);
            } else {
              content = Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade200)),
                  child: const Icon(Remix.image_add_line, color: _primarySoft, size: 32),
                ),
                const SizedBox(height: 12),
                Text('Tap untuk upload cover (16:10)', style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                Text('Kosongkan = cover otomatis berwarna', style: TextStyle(color: Colors.grey.shade400, fontSize: 10.5)),
              ]);
            }
            return SizedBox(
              width: 320,
              child: AspectRatio(
                aspectRatio: 16 / 10,
                child: Container(
                  clipBehavior: Clip.hardEdge,
                  decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade200)),
                  child: content,
                ),
              ),
            );
          }),
        ),
      );

  Widget _dropdown({required String label, required RxString rx, required Map<String, String> items}) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black87)),
        const SizedBox(height: 8),
        Obx(() => Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade200)),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: items.containsKey(rx.value) ? rx.value : items.keys.first,
                  isExpanded: true,
                  icon: Icon(Remix.arrow_down_s_line, color: Colors.grey.shade500),
                  items: [for (final MapEntry<String, String> e in items.entries) DropdownMenuItem(value: e.key, child: Text(e.value, style: const TextStyle(fontSize: 13)))],
                  onChanged: (v) {
                    if (v != null) rx.value = v;
                  },
                ),
              ),
            )),
      ]);

  Widget _publishToggle() => Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade200)),
        child: Row(children: [
          Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)), child: const Icon(Remix.eye_line, color: _primarySoft, size: 18)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Publish Addon', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black87)),
              Text('Tampilkan di Explore aplikasi Skulhub', style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
            ]),
          ),
          Obx(() => Switch(value: formCtrl.isPublished.value, activeColor: _primarySoft, onChanged: (v) => formCtrl.isPublished.value = v)),
        ]),
      );

  Widget _field({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    int maxLines = 1,
    bool enabled = true,
    String? helper,
    ValueChanged<String>? onChanged,
    String? Function(String?)? validator,
  }) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black87)),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          enabled: enabled,
          validator: validator,
          onChanged: onChanged,
          style: const TextStyle(fontSize: 13),
          decoration: InputDecoration(
            hintText: hint,
            helperText: helper,
            helperStyle: TextStyle(fontSize: 10.5, color: Colors.grey.shade500),
            hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
            prefixIcon: maxLines == 1 ? Icon(icon, color: Colors.grey.shade400, size: 18) : null,
            filled: true,
            fillColor: enabled ? Colors.grey.shade50 : Colors.grey.shade100,
            isDense: true,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
        ),
      ]);

  Widget _bottomNav(bool isEditing, double pad) => Container(
        padding: EdgeInsets.fromLTRB(pad, 12, pad, 14),
        decoration: BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: Colors.grey.shade200))),
        child: SafeArea(
          top: false,
          child: Row(children: [
            const Spacer(),
            TextButton(
              onPressed: () => Navigator.pop(context),
              style: TextButton.styleFrom(foregroundColor: Colors.black54, padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14)),
              child: const Text('Batal', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
            ),
            const SizedBox(width: 8),
            Obx(() => ElevatedButton(
                  onPressed: formCtrl.isLoading.value
                      ? null
                      : () {
                          FocusScope.of(context).unfocus();
                          formCtrl.saveAddon().then((ok) {
                            if (ok && mounted) Navigator.pop(context, formCtrl.successMessage.value.isEmpty ? 'Tersimpan.' : formCtrl.successMessage.value);
                          });
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primarySoft,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 26),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: formCtrl.isLoading.value
                      ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : Text(isEditing ? 'Simpan Perubahan' : 'Buat Addon', style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                )),
          ]),
        ),
      );
}
