// import 'package:cloud_firestore/cloud_firestore.dart';
//
// // Menentukan aksi yang terjadi ketika banner diklik
// enum BannerActionType {
//   openLink, // Buka web eksternal
//   openProduct, // Buka detail produk tertentu
//   openCategory, // Buka tab kategori tertentu (misal: Quizzes)
//   none, // Tidak ada aksi
// }
//
// class PromoBannerModel {
//   final String? id;
//
//   // --- KONTEN VISUAL ---
//   final String title; // "Get 50% Off on Exam Preparation Quiz Packs!"
//   final String? subtitle; // Opsional
//   final String badgeText; // "LIMITED PROMO"
//   final String buttonText; // "Explore Quizzes"
//
//   // --- DESAIN & GAMBAR ---
//   final String backgroundImageUrl; // URL gambar latar atau pattern
//   final String backgroundColorHex; // Warna fallback (contoh: "#2D3142")
//
//   // --- AKSI & ROUTING ---
//   final BannerActionType actionType;
//   final String? actionTarget; // ID produk, URL, atau nama kategori
//
//   // --- PENGATURAN TAMPILAN ---
//   final bool isActive;
//   final int order; // Untuk mengurutkan jika ada banyak banner
//   final Timestamp? validUntil; // Tanggal kadaluarsa promo
//   final Timestamp? createdAt;
//
//   PromoBannerModel({
//     this.id,
//     required this.title,
//     this.subtitle,
//     required this.badgeText,
//     required this.buttonText,
//     required this.backgroundImageUrl,
//     this.backgroundColorHex = "#2D3142", // Warna default dari desain Anda
//     this.actionType = BannerActionType.none,
//     this.actionTarget,
//     this.isActive = true,
//     this.order = 0,
//     this.validUntil,
//     this.createdAt,
//   });
//
//   factory PromoBannerModel.fromFirestore(DocumentSnapshot doc) {
//     final data = doc.data() as Map<String, dynamic>? ?? {};
//     return PromoBannerModel(
//       id: doc.id,
//       title: data['title'] ?? '',
//       subtitle: data['subtitle'],
//       badgeText: data['badge_text'] ?? 'PROMO',
//       buttonText: data['button_text'] ?? 'Explore',
//       backgroundImageUrl: data['background_image_url'] ?? '',
//       backgroundColorHex: data['background_color_hex'] ?? '#2D3142',
//       actionType: _parseActionType(data['action_type'] as String?),
//       actionTarget: data['action_target'],
//       isActive: data['is_active'] ?? true,
//       order: data['order'] ?? 0,
//       validUntil: data['valid_until'] as Timestamp?,
//       createdAt: data['created_at'] as Timestamp?,
//     );
//   }
//
//   Map<String, dynamic> toFirestore() {
//     return {
//       'title': title,
//       'subtitle': subtitle,
//       'badge_text': badgeText,
//       'button_text': buttonText,
//       'background_image_url': backgroundImageUrl,
//       'background_color_hex': backgroundColorHex,
//       'action_type': actionType.name,
//       'action_target': actionTarget,
//       'is_active': isActive,
//       'order': order,
//       'valid_until': validUntil,
//       'created_at': createdAt ?? FieldValue.serverTimestamp(),
//     }..removeWhere((_, v) => v == null);
//   }
//
//   static BannerActionType _parseActionType(String? value) {
//     if (value == null) return BannerActionType.none;
//     return BannerActionType.values.firstWhere(
//       (e) => e.name == value,
//       orElse: () => BannerActionType.none,
//     );
//   }
//
//   // --- HELPER CEK KADALUARSA ---
//   bool get isExpired {
//     if (validUntil == null) return false;
//     return validUntil!.toDate().isBefore(DateTime.now());
//   }
// }
