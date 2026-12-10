import 'package:cloud_firestore/cloud_firestore.dart';

class PublicExamModel {
  final String? id;
  final String? userId; // Creator/Admin ID
  final String? title;
  final String? description;
  final String? questionGroupId; // Relasi ke collection 'question_group'
  final int? durationMinutes;
  final double? passingScore;
  final int? maxAttempts;
  final bool? isPublic;
  final String? category;
  final String? status;
  final Timestamp? createdAt;
  final Timestamp? updatedAt;
  final List? searchIndex;

  PublicExamModel({
    this.id,
    this.userId,
    this.title,
    this.description,
    this.questionGroupId,
    this.durationMinutes,
    this.passingScore,
    this.maxAttempts = 1,
    this.isPublic = true,
    this.category,
    this.status = 'published',
    this.createdAt,
    this.updatedAt,
    this.searchIndex,
  });

  factory PublicExamModel.fromFirestore(DocumentSnapshot document) {
    Map<String, dynamic> data = document.exists ? document.data() as Map<String, dynamic> : {};

    Timestamp? safeTimestamp(dynamic value) {
      if (value is Timestamp) return value;
      if (value is int) return Timestamp.fromMillisecondsSinceEpoch(value);
      if (value is String) {
        final parsed = int.tryParse(value);
        if (parsed != null) return Timestamp.fromMillisecondsSinceEpoch(parsed);
      }
      return null;
    }

    return PublicExamModel(
      id: data['id'] as String? ?? document.id,
      userId: data['user_id'] as String?,
      title: data['title'] as String?,
      description: data['description'] as String?,
      questionGroupId: data['question_group_id'] as String?,
      durationMinutes: data['duration_minutes'] as int?,
      passingScore: (data['passing_score'] as num?)?.toDouble(),
      maxAttempts: data['max_attempts'] as int? ?? 1,
      isPublic: data['is_public'] as bool? ?? true,
      category: data['category'] as String?,
      status: data['status'] as String? ?? 'published',
      createdAt: safeTimestamp(data['created_at']),
      updatedAt: safeTimestamp(data['updated_at']),
      searchIndex: data['search_index'] as List?,
    );
  }

  Map<String, dynamic> toFirestore({bool exceptNull = false}) {
    final Map<String, dynamic> jsonMap = {
      'id': id,
      'user_id': userId,
      'title': title,
      'description': description,
      'question_group_id': questionGroupId,
      'duration_minutes': durationMinutes,
      'passing_score': passingScore,
      'max_attempts': maxAttempts,
      'is_public': isPublic,
      'category': category,
      'status': status,
      'created_at': createdAt ?? FieldValue.serverTimestamp(),
      'updated_at': updatedAt ?? FieldValue.serverTimestamp(),
      'search_index': searchIndex,
    };
    if (exceptNull) jsonMap.removeWhere((key, value) => value == null);
    return jsonMap;
  }

  PublicExamModel copyWith({
    String? id,
    String? userId,
    String? title,
    String? description,
    String? questionGroupId,
    int? durationMinutes,
    double? passingScore,
    int? maxAttempts,
    bool? isPublic,
    String? category,
    String? status,
    Timestamp? createdAt,
    Timestamp? updatedAt,
    List? searchIndex,
  }) {
    return PublicExamModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      description: description ?? this.description,
      questionGroupId: questionGroupId ?? this.questionGroupId,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      passingScore: passingScore ?? this.passingScore,
      maxAttempts: maxAttempts ?? this.maxAttempts,
      isPublic: isPublic ?? this.isPublic,
      category: category ?? this.category,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      searchIndex: searchIndex ?? this.searchIndex,
    );
  }
}
