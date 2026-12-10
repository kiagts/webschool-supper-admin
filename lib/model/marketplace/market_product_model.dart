// import 'package:cloud_firestore/cloud_firestore.dart';
//
// // Pastikan Anda sudah membuat dan mengimpor ketiga file model ini di folder yang sama
// import 'ebook_chapter_model.dart';
// import 'public_course_section_model.dart';
// import 'market_quiz_detail_model.dart';
//
// enum ProductType { course, book, quiz, tutor }
//
// class MarketProductModel {
//   // --- IDENTITAS & RELASI ---
//   final String? id;
//   final String sellerId;
//   final String sellerName;
//   final ProductType type;
//
//   // --- INFORMASI UTAMA ---
//   final String title;
//   final String description;
//   final String format;
//   final String? thumbnailUrl;
//
//   // --- HARGA & STATISTIK ---
//   final double price;
//   final double? originalPrice;
//   final double rating;
//   final int reviewCount;
//   final int salesCount;
//
//   // --- META & PENCARIAN ---
//   final List<String> searchIndex;
//   final List<String> tags;
//   final bool isPublished;
//   final Timestamp? createdAt;
//   final Timestamp? updatedAt;
//
//   // ---> SPESIFIK E-BOOK <---
//   final int? ebookTotalPages;
//   final List<EbookChapterModel>? ebookChapters;
//
//   // ---> SPESIFIK COURSE <---
//   final int? courseTotalDurationInSeconds;
//   final List<CourseSectionModel>? courseSections;
//
//   // ---> SPESIFIK QUIZ <---
//   final MarketQuizDetailModel? quizDetail;
//
//   MarketProductModel({
//     this.id,
//     required this.sellerId,
//     required this.sellerName,
//     required this.type,
//     required this.title,
//     required this.description,
//     required this.format,
//     this.thumbnailUrl,
//     required this.price,
//     this.originalPrice,
//     this.rating = 0.0,
//     this.reviewCount = 0,
//     this.salesCount = 0,
//     this.searchIndex = const [],
//     this.tags = const [],
//     this.isPublished = true,
//     this.createdAt,
//     this.updatedAt,
//
//     // Inisialisasi Model Spesifik
//     this.ebookTotalPages,
//     this.ebookChapters,
//     this.courseTotalDurationInSeconds,
//     this.courseSections,
//     this.quizDetail,
//   });
//
//   factory MarketProductModel.fromFirestore(DocumentSnapshot doc) {
//     final data = doc.data() as Map<String, dynamic>? ?? {};
//
//     // 1. Parsing array of maps untuk E-Book Chapters
//     List<EbookChapterModel>? parsedEbookChapters;
//     if (data['ebook_chapters'] != null) {
//       parsedEbookChapters = (data['ebook_chapters'] as List).map((item) => EbookChapterModel.fromMap(item as Map<String, dynamic>)).toList();
//       parsedEbookChapters.sort((a, b) => a.chapterNumber.compareTo(b.chapterNumber));
//     }
//
//     // 2. Parsing array of maps untuk Course Sections
//     List<CourseSectionModel>? parsedCourseSections;
//     if (data['course_sections'] != null) {
//       parsedCourseSections = (data['course_sections'] as List).map((item) => CourseSectionModel.fromMap(item as Map<String, dynamic>)).toList();
//       parsedCourseSections.sort((a, b) => a.sectionNumber.compareTo(b.sectionNumber));
//     }
//
//     return MarketProductModel(
//       id: doc.id,
//       sellerId: data['seller_id'] ?? '',
//       sellerName: data['seller_name'] ?? 'Unknown Author',
//       type: _parseProductType(data['type'] as String?),
//       title: data['title'] ?? '',
//       description: data['description'] ?? '',
//       format: data['format'] ?? '',
//       thumbnailUrl: data['thumbnail_url'],
//       price: (data['price'] ?? 0).toDouble(),
//       originalPrice: data['original_price']?.toDouble(),
//       rating: (data['rating'] ?? 0).toDouble(),
//       reviewCount: data['review_count'] ?? 0,
//       salesCount: data['sales_count'] ?? 0,
//       searchIndex: List<String>.from(data['search_index'] ?? []),
//       tags: List<String>.from(data['tags'] ?? []),
//       isPublished: data['is_published'] ?? true,
//       createdAt: data['created_at'] as Timestamp?,
//       updatedAt: data['updated_at'] as Timestamp?,
//
//       // Mapping spesifik E-Book
//       ebookTotalPages: data['ebook_total_pages'],
//       ebookChapters: parsedEbookChapters,
//
//       // Mapping spesifik Course
//       courseTotalDurationInSeconds: data['course_total_duration_in_seconds'],
//       courseSections: parsedCourseSections,
//
//       // Mapping spesifik Quiz
//       quizDetail: data['quiz_detail'] != null ? MarketQuizDetailModel.fromMap(data['quiz_detail'] as Map<String, dynamic>) : null,
//     );
//   }
//
//   Map<String, dynamic> toFirestore() {
//     return {
//       'seller_id': sellerId,
//       'seller_name': sellerName,
//       'type': type.name,
//       'title': title,
//       'description': description,
//       'format': format,
//       'thumbnail_url': thumbnailUrl,
//       'price': price,
//       'original_price': originalPrice,
//       'rating': rating,
//       'review_count': reviewCount,
//       'sales_count': salesCount,
//       'search_index': searchIndex,
//       'tags': tags,
//       'is_published': isPublished,
//       'created_at': createdAt ?? FieldValue.serverTimestamp(),
//       'updated_at': FieldValue.serverTimestamp(),
//
//       // Mapping spesifik E-Book
//       'ebook_total_pages': ebookTotalPages,
//       'ebook_chapters': ebookChapters?.map((e) => e.toMap()).toList(),
//
//       // Mapping spesifik Course
//       'course_total_duration_in_seconds': courseTotalDurationInSeconds,
//       'course_sections': courseSections?.map((e) => e.toMap()).toList(),
//
//       // Mapping spesifik Quiz
//       'quiz_detail': quizDetail?.toMap(),
//     }..removeWhere((_, v) => v == null);
//   }
//
//   // Helper untuk konversi String ke Enum
//   static ProductType _parseProductType(String? value) {
//     if (value == null) return ProductType.course;
//     return ProductType.values.firstWhere(
//       (e) => e.name == value,
//       orElse: () => ProductType.course,
//     );
//   }
//
//   // Label kategori ramah pengguna
//   String get categoryLabel {
//     switch (type) {
//       case ProductType.course:
//         return "Video Course";
//       case ProductType.book:
//         return "E-Book";
//       case ProductType.quiz:
//         return "Practice Quiz";
//       case ProductType.tutor:
//         return "Live Tutor";
//     }
//   }
// }
