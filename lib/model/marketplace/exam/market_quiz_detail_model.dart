import 'exam_segment_meta_model.dart';

class MarketQuizDetailModel {
  final int timeLimitInMinutes;
  final int passingScorePercentage;
  final List<String> topicsCovered;
  final List<ExamSegmentMetaModel> segments;

  MarketQuizDetailModel({
    this.timeLimitInMinutes = 0,
    this.passingScorePercentage = 0,
    this.topicsCovered = const [],
    this.segments = const [],
  });

  factory MarketQuizDetailModel.fromMap(Map<String, dynamic> map) {
    List<ExamSegmentMetaModel> parsedSegments = [];
    if (map['segments'] != null) {
      parsedSegments = (map['segments'] as List).map((item) => ExamSegmentMetaModel.fromMap(item as Map<String, dynamic>)).toList();
    }

    return MarketQuizDetailModel(
      timeLimitInMinutes: map['time_limit_in_minutes'] ?? 0,
      passingScorePercentage: map['passing_score_percentage'] ?? 0,
      topicsCovered: List<String>.from(map['topics_covered'] ?? []),
      segments: parsedSegments,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'time_limit_in_minutes': timeLimitInMinutes,
      'passing_score_percentage': passingScorePercentage,
      'topics_covered': topicsCovered,
      'segments': segments.map((e) => e.toMap()).toList(),
    };
  }

  int get totalQuestions {
    return segments.fold(0, (sum, segment) => sum + segment.questionIds.length);
  }
}
