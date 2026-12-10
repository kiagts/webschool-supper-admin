import 'package:cloud_firestore/cloud_firestore.dart';

class ExamSegmentMetaModel {
  final String? id; // ---> BARU: ID internal untuk keperluan ReorderableListView
  final String title;
  final int? timeLimitInMinutes;

  final Timestamp? startDate;
  final Timestamp? endDate;

  final List<String> questionIds;

  ExamSegmentMetaModel({
    this.id,
    required this.title,
    this.timeLimitInMinutes,
    this.startDate,
    this.endDate,
    this.questionIds = const [],
  });

  factory ExamSegmentMetaModel.fromMap(Map<String, dynamic> map) {
    return ExamSegmentMetaModel(
      id: map['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(), // Beri ID default jika lama tidak punya
      title: map['title'] ?? '',
      timeLimitInMinutes: map['time_limit_in_minutes'],
      startDate: map['start_date'] as Timestamp?,
      endDate: map['end_date'] as Timestamp?,
      questionIds: List<String>.from(map['question_ids'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'time_limit_in_minutes': timeLimitInMinutes,
      'start_date': startDate,
      'end_date': endDate,
      'question_ids': questionIds,
    }..removeWhere((_, v) => v == null);
  }

  int get questionCount => questionIds.length;
}
