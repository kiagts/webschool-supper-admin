import 'package:cloud_firestore/cloud_firestore.dart';

class MarketQuizSegmentAttemptModel {
  final String? id;
  final String productId;
  // ---> PERUBAHAN: Menggunakan ID Segmen agar kebal terhadap reorder/delete
  final String segmentId;

  final String userId;
  final String userName;
  final String? userImage;
  final double score;
  final int timeSpentSeconds;
  final Timestamp? attemptAt;

  MarketQuizSegmentAttemptModel({
    this.id,
    required this.productId,
    required this.segmentId,
    required this.userId,
    required this.userName,
    this.userImage,
    required this.score,
    required this.timeSpentSeconds,
    this.attemptAt,
  });

  factory MarketQuizSegmentAttemptModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MarketQuizSegmentAttemptModel(
      id: doc.id,
      productId: data['product_id'] ?? '',
      segmentId: data['segment_id'] ?? '', // <-- Ambil String
      userId: data['user_id'] ?? '',
      userName: data['user_name'] ?? 'Unknown User',
      userImage: data['user_image'],
      score: (data['score'] ?? 0).toDouble(),
      timeSpentSeconds: data['time_spent_seconds'] ?? 0,
      attemptAt: data['attempt_at'] as Timestamp?,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'product_id': productId,
      'segment_id': segmentId, // <-- Simpan String
      'user_id': userId,
      'user_name': userName,
      'user_image': userImage,
      'score': score,
      'time_spent_seconds': timeSpentSeconds,
      'attempt_at': attemptAt ?? FieldValue.serverTimestamp(),
    }..removeWhere((_, v) => v == null);
  }
}
