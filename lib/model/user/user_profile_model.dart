import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfileModel {
  final String userId;
  final int reputationPoints;
  final List<String> badges;
  final List<String> watchedTags;
  final List<String> bookmarkedPosts; // New: List of bookmarked post IDs
  final List<String> bookmarkedAnswers; // New: List of bookmarked answer IDs
  final Timestamp updatedAt;

  UserProfileModel({
    required this.userId,
    this.reputationPoints = 0,
    this.badges = const [],
    this.watchedTags = const [],
    this.bookmarkedPosts = const [], // Default to empty list
    this.bookmarkedAnswers = const [], // Default to empty list
    required this.updatedAt,
  });

  static UserProfileModel fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return UserProfileModel(
      userId: doc.id,
      reputationPoints: data['reputation_points'] ?? 0,
      badges: List<String>.from(data['badges'] ?? []),
      watchedTags: List<String>.from(data['watched_tags'] ?? []),
      bookmarkedPosts: List<String>.from(data['bookmarked_posts'] ?? []),
      bookmarkedAnswers: List<String>.from(data['bookmarked_answers'] ?? []),
      updatedAt: data['updated_at'] ?? Timestamp.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'reputation_points': reputationPoints,
      'badges': badges,
      'watched_tags': watchedTags,
      'bookmarked_posts': bookmarkedPosts,
      'bookmarked_answers': bookmarkedAnswers,
      'updated_at': updatedAt,
    };
  }
}
