// import 'package:cloud_firestore/cloud_firestore.dart';
// // Pastikan path import ProductType sesuai dengan lokasi file MarketProductModel Anda
// import 'market_product_model.dart' show ProductType;
//
// enum EnrollmentStatus { active, completed, suspended, refunded }
//
// class MarketEnrollmentModel {
//   final String? id; // ID Dokumen Enrollment
//
//   // --- RELASI UTAMA ---
//   final String userId;
//   final String productId;
//
//   // --- DENORMALISASI USER (Agar tidak perlu fetch ulang tabel User) ---
//   final String userName;
//   final String? userImage;
//
//   // --- DENORMALISASI PRODUCT (Agar tidak perlu fetch ulang tabel Product) ---
//   final String productTitle;
//   final String? productThumbnailUrl;
//   final ProductType productType;
//
//   // --- STATUS & TRACKING PROGRESS ---
//   final EnrollmentStatus status;
//   final double progressPercentage; // Berapa persen course/book/quiz diselesaikan (0.0 - 100.0)
//
//   // --- METADATA TRANSAKSI ---
//   final String? transactionId; // ID transaksi/pembayaran jika ini produk berbayar
//   final double amountPaid;
//
//   final Timestamp? enrolledAt;
//   final Timestamp? lastAccessedAt; // Kapan terakhir kali user membuka produk ini
//   final Timestamp? completedAt; // Kapan progress mencapai 100%
//
//   MarketEnrollmentModel({
//     this.id,
//     required this.userId,
//     required this.productId,
//
//     required this.userName,
//     this.userImage,
//
//     required this.productTitle,
//     this.productThumbnailUrl,
//     required this.productType,
//
//     this.status = EnrollmentStatus.active,
//     this.progressPercentage = 0.0,
//
//     this.transactionId,
//     this.amountPaid = 0.0,
//
//     this.enrolledAt,
//     this.lastAccessedAt,
//     this.completedAt,
//   });
//
//   factory MarketEnrollmentModel.fromFirestore(DocumentSnapshot doc) {
//     final data = doc.data() as Map<String, dynamic>? ?? {};
//
//     return MarketEnrollmentModel(
//       id: doc.id,
//       userId: data['user_id'] ?? '',
//       productId: data['product_id'] ?? '',
//
//       userName: data['user_name'] ?? 'Unknown User',
//       userImage: data['user_image'],
//
//       productTitle: data['product_title'] ?? 'Unknown Product',
//       productThumbnailUrl: data['product_thumbnail_url'],
//       productType: _parseProductType(data['product_type'] as String?),
//
//       status: _parseEnrollmentStatus(data['status'] as String?),
//       progressPercentage: (data['progress_percentage'] ?? 0).toDouble(),
//
//       transactionId: data['transaction_id'],
//       amountPaid: (data['amount_paid'] ?? 0).toDouble(),
//
//       enrolledAt: data['enrolled_at'] as Timestamp?,
//       lastAccessedAt: data['last_accessed_at'] as Timestamp?,
//       completedAt: data['completed_at'] as Timestamp?,
//     );
//   }
//
//   Map<String, dynamic> toFirestore() {
//     return {
//       'user_id': userId,
//       'product_id': productId,
//
//       'user_name': userName,
//       'user_image': userImage,
//
//       'product_title': productTitle,
//       'product_thumbnail_url': productThumbnailUrl,
//       'product_type': productType.name,
//
//       'status': status.name,
//       'progress_percentage': progressPercentage,
//
//       'transaction_id': transactionId,
//       'amount_paid': amountPaid,
//
//       'enrolled_at': enrolledAt ?? FieldValue.serverTimestamp(),
//       'last_accessed_at': lastAccessedAt,
//       'completed_at': completedAt,
//     }..removeWhere((_, v) => v == null);
//   }
//
//   MarketEnrollmentModel copyWith({
//     String? id,
//     String? userId,
//     String? productId,
//     String? userName,
//     String? userImage,
//     String? productTitle,
//     String? productThumbnailUrl,
//     ProductType? productType,
//     EnrollmentStatus? status,
//     double? progressPercentage,
//     String? transactionId,
//     double? amountPaid,
//     Timestamp? enrolledAt,
//     Timestamp? lastAccessedAt,
//     Timestamp? completedAt,
//   }) {
//     return MarketEnrollmentModel(
//       id: id ?? this.id,
//       userId: userId ?? this.userId,
//       productId: productId ?? this.productId,
//       userName: userName ?? this.userName,
//       userImage: userImage ?? this.userImage,
//       productTitle: productTitle ?? this.productTitle,
//       productThumbnailUrl: productThumbnailUrl ?? this.productThumbnailUrl,
//       productType: productType ?? this.productType,
//       status: status ?? this.status,
//       progressPercentage: progressPercentage ?? this.progressPercentage,
//       transactionId: transactionId ?? this.transactionId,
//       amountPaid: amountPaid ?? this.amountPaid,
//       enrolledAt: enrolledAt ?? this.enrolledAt,
//       lastAccessedAt: lastAccessedAt ?? this.lastAccessedAt,
//       completedAt: completedAt ?? this.completedAt,
//     );
//   }
//
//   // --- HELPER PARSER ---
//
//   static ProductType _parseProductType(String? value) {
//     if (value == null) return ProductType.course; // Fallback default
//     return ProductType.values.firstWhere(
//       (e) => e.name == value,
//       orElse: () => ProductType.course,
//     );
//   }
//
//   static EnrollmentStatus _parseEnrollmentStatus(String? value) {
//     if (value == null) return EnrollmentStatus.active; // Fallback default
//     return EnrollmentStatus.values.firstWhere(
//       (e) => e.name == value,
//       orElse: () => EnrollmentStatus.active,
//     );
//   }
// }
