// Komponen tampilan bersama halaman Addon (gaya sama dengan halaman Public Ebooks).

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remixicon_updated/remixicon_updated.dart';

import '../../../../model/marketplace/addon/addon_model.dart';

class AddonUi {
  static const Color primary = Color(0xFFE56A63);
  static const Color bg = Color(0xFFF8F9FA);
  static const Color tableHeader = Color(0xFFF1F4F8);
  static const Color gold = Color(0xFFD97706);
  static const Color green = Color(0xFF23C16B);

  static Color subjectColor(String? s) => const {
        AddonSubject.physics: Color(0xFF3B82F6),
        AddonSubject.chemistry: Color(0xFF8B5CF6),
        AddonSubject.math: Color(0xFFF59E0B),
        AddonSubject.history: Color(0xFFB45309),
        AddonSubject.english: Color(0xFF6366F1),
        AddonSubject.biology: Color(0xFF10B981),
        AddonSubject.geography: Color(0xFF0891B2),
        AddonSubject.indonesian: Color(0xFFDC2626),
        AddonSubject.informatics: Color(0xFF0F766E),
        AddonSubject.general: Color(0xFF64748B),
      }[s] ??
      const Color(0xFF64748B);

  static IconData subjectIcon(String? s) => const {
        AddonSubject.physics: Icons.bolt_rounded,
        AddonSubject.chemistry: Icons.science_rounded,
        AddonSubject.math: Icons.functions_rounded,
        AddonSubject.history: Icons.public_rounded,
        AddonSubject.english: Icons.translate_rounded,
        AddonSubject.biology: Icons.biotech_rounded,
        AddonSubject.geography: Icons.terrain_rounded,
        AddonSubject.indonesian: Icons.menu_book_rounded,
        AddonSubject.informatics: Icons.code_rounded,
        AddonSubject.general: Icons.school_rounded,
      }[s] ??
      Icons.extension_rounded;

  static IconData typeIcon(String? t) => const {
        AddonType.lab: Icons.science_rounded,
        AddonType.game: Icons.sports_esports_rounded,
        AddonType.ecourse: Icons.cast_for_education_rounded,
        AddonType.tutorial: Icons.format_list_numbered_rounded,
        AddonType.quiz: Icons.quiz_rounded,
        AddonType.flashcard: Icons.style_rounded,
        AddonType.chapter: Icons.route_rounded,
        AddonType.arena: Icons.emoji_events_rounded,
      }[t] ??
      Icons.extension_rounded;

  static Color typeColor(String? t) => const {
        AddonType.lab: Color(0xFF2563EB),
        AddonType.game: Color(0xFFDB2777),
        AddonType.ecourse: Color(0xFF7C3AED),
        AddonType.tutorial: Color(0xFF0D9488),
        AddonType.quiz: Color(0xFFEA580C),
        AddonType.flashcard: Color(0xFF65A30D),
        AddonType.chapter: Color(0xFF0F766E),
        AddonType.arena: Color(0xFFE11D48),
      }[t] ??
      const Color(0xFF64748B);

  static Widget typeBadge(String? t) => badge(text: AddonType.short(t), icon: typeIcon(t), bgColor: typeColor(t).withOpacity(0.1), textColor: typeColor(t));

  static String date(Timestamp? t) {
    if (t == null) return '-';
    final DateTime d = t.toDate();
    const List<String> m = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
    return '${d.day} ${m[d.month - 1]} ${d.year}';
  }

  static Widget badge({required String text, IconData? icon, required Color bgColor, required Color textColor}) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(4)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[Icon(icon, size: 10, color: textColor), const SizedBox(width: 4)],
          Text(text, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: textColor)),
        ]),
      );

  static Widget cover(AddonModel a, {double width = 64, double height = 40}) {
    final Color c = subjectColor(a.subject);
    final Widget fallback = Container(
      decoration: BoxDecoration(gradient: LinearGradient(colors: [c, c.withOpacity(0.6)], begin: Alignment.topLeft, end: Alignment.bottomRight)),
      child: Icon(a.type == AddonType.lab ? subjectIcon(a.subject) : typeIcon(a.type), size: height * 0.5, color: Colors.white),
    );
    return Container(
      width: width,
      height: height,
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(6), border: Border.all(color: Colors.grey.shade200)),
      child: (a.coverImage ?? '').isNotEmpty ? Image.network(a.coverImage!, fit: BoxFit.cover, errorBuilder: (_, __, ___) => fallback) : fallback,
    );
  }

  static Widget sourceBadge(AddonModel a) => a.isBuiltin
      ? badge(text: 'BAWAAN', icon: Icons.memory_rounded, bgColor: const Color(0xFFEFF6FF), textColor: const Color(0xFF2563EB))
      : badge(text: 'PAKET MATERI', icon: Remix.stack_line, bgColor: const Color(0xFFF0FDF4), textColor: const Color(0xFF16A34A));

  static Widget sectionTitle(String title, {String? subtitle}) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.black87)),
        if (subtitle != null) ...[const SizedBox(height: 2), Text(subtitle, style: TextStyle(fontSize: 11, color: Colors.grey.shade500))],
      ]);

  static Widget actionButton({required IconData icon, required Color bgColor, required Color iconColor, required VoidCallback onTap, String? tooltip}) => Tooltip(
        message: tooltip ?? '',
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(6),
          child: Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(6)), child: Icon(icon, size: 14, color: iconColor)),
        ),
      );
}

/// Badge akses yang bisa diklik untuk mengganti Gratis / Premium / Gratis s.d. tanggal.
class AddonAccessBadge extends StatelessWidget {
  final AddonModel addon;
  final bool forceFreeAll;
  final void Function(String access, Timestamp? freeUntil) onChanged;
  const AddonAccessBadge({super.key, required this.addon, required this.onChanged, this.forceFreeAll = false});

  static Widget view(AddonModel a, {bool forceFreeAll = false, bool showArrow = false}) {
    final String eff = a.effectiveAccess(forceFreeAll: forceFreeAll);
    late final String text;
    late final Color fg, bgc;
    late final IconData icon;
    if (a.access == AddonAccess.freeUntil) {
      final bool active = eff == AddonAccess.free;
      text = active ? 'GRATIS s.d. ${AddonUi.date(a.freeUntil)}' : 'PREMIUM (gratis berakhir)';
      fg = active ? const Color(0xFF0EA5E9) : AddonUi.gold;
      bgc = active ? const Color(0xFFE0F2FE) : const Color(0xFFFFF3D6);
      icon = Remix.timer_line;
    } else if (a.access == AddonAccess.free) {
      text = 'GRATIS';
      fg = AddonUi.green;
      bgc = const Color(0xFFE8F8EF);
      icon = Remix.gift_line;
    } else {
      text = 'PREMIUM';
      fg = AddonUi.gold;
      bgc = const Color(0xFFFFF3D6);
      icon = Remix.vip_crown_2_line;
    }
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Opacity(opacity: forceFreeAll ? 0.45 : 1, child: AddonUi.badge(text: text, icon: icon, bgColor: bgc, textColor: fg)),
      if (forceFreeAll) ...[const SizedBox(width: 4), AddonUi.badge(text: 'GRATIS (semua)', bgColor: const Color(0xFFE8F8EF), textColor: AddonUi.green)],
      if (showArrow) Icon(Icons.arrow_drop_down_rounded, size: 16, color: Colors.grey.shade500),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: 'Ubah akses',
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      onSelected: (v) async {
        if (v == AddonAccess.freeUntil) {
          final Timestamp? t = await pickFreeUntil(context, addon.freeUntil);
          if (t != null) onChanged(v, t);
        } else {
          onChanged(v, null);
        }
      },
      itemBuilder: (_) => [
        _item(AddonAccess.free, Remix.gift_line, 'Gratis', 'Semua user login'),
        _item(AddonAccess.premium, Remix.vip_crown_2_line, 'Premium', 'Hanya user berlangganan'),
        _item(AddonAccess.freeUntil, Remix.timer_line, 'Gratis s.d. tanggal…', 'Lalu otomatis Premium'),
      ],
      child: view(addon, forceFreeAll: forceFreeAll, showArrow: true),
    );
  }

  PopupMenuItem<String> _item(String v, IconData i, String t, String s) => PopupMenuItem<String>(
        value: v,
        child: Row(children: [
          Icon(i, size: 16, color: addon.access == v ? AddonUi.primary : Colors.grey.shade500),
          const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Text(t, style: TextStyle(fontSize: 13, fontWeight: addon.access == v ? FontWeight.w700 : FontWeight.w500)),
            Text(s, style: TextStyle(fontSize: 10, color: Colors.grey.shade500)),
          ]),
        ]),
      );

  static Future<Timestamp?> pickFreeUntil(BuildContext context, Timestamp? current) async {
    final DateTime now = DateTime.now();
    final DateTime? d = await showDatePicker(
      context: context,
      initialDate: current?.toDate().isAfter(now) == true ? current!.toDate() : now.add(const Duration(days: 30)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365 * 3)),
      helpText: 'Gratis sampai tanggal',
    );
    if (d == null) return null;
    return Timestamp.fromDate(DateTime(d.year, d.month, d.day, 23, 59, 59));
  }
}
