// lib/model/faq/faq_model.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

class QAModel {
  final String? question;
  final String? answer;

  QAModel({this.question, this.answer});

  factory QAModel.fromMap(Map<String, dynamic> map, {int index = -1}) {
    final qaPrefix = index >= 0 ? 'qa_list[$index]' : 'qa_item';

    return QAModel(
      question: FAQModel._safeStringWithDebug(map['question'], '$qaPrefix.question'),
      answer: FAQModel._safeStringWithDebug(map['answer'], '$qaPrefix.answer'),
    );
  }

  Map<String, dynamic> toMap() => {
    'question': question,
    'answer': answer,
  };
}

class FAQModel {
  final Timestamp createdDate;
  final Timestamp? updatedDate;
  final String? title;
  final String? description;
  final List<QAModel>? qaList;

  FAQModel({
    required this.createdDate,
    this.updatedDate,
    this.title,
    this.description,
    this.qaList,
  });

  static Future<FAQModel?> fromFirestore() async {
    try {
      final doc = await faqDoc().get();
      if (!doc.exists || doc.data() == null) {
        debugPrint('FAQ document does not exist');
        return null;
      }

      debugPrint('FAQ document loaded successfully. Parsing...');
      return FAQModel._fromMap(doc.data()!);
    } catch (e, s) {
      debugPrint('ERROR loading FAQ: $e\n$s');
      return null;
    }
  }

  factory FAQModel._fromMap(Map<String, dynamic> map) {
    List<QAModel>? parsedQaList;

    // === Parse qa_list with full debug ===
    final rawQaList = map['qa_list'];
    if (rawQaList == null) {
      debugPrint('qa_list is null');
    } else if (rawQaList is! List) {
      debugPrint('qa_list is NOT a List! Type: ${rawQaList.runtimeType} | Value: $rawQaList');
    } else {
      debugPrint('qa_list has ${rawQaList.length} items');
      parsedQaList = [];

      for (int i = 0; i < rawQaList.length; i++) {
        final item = rawQaList[i];

        if (item is Map<String, dynamic>) {
          parsedQaList.add(QAModel.fromMap(item, index: i));
        } else {
          debugPrint('INVALID qa_list[$i]: Not a Map! Type: ${item.runtimeType} | Value: $item');
        }
      }
    }

    return FAQModel(
      createdDate: map['created_date'] is Timestamp ? map['created_date'] : Timestamp.now(),
      updatedDate: map['updated_date'] is Timestamp ? map['updated_date'] : null,
      title: _safeStringWithDebug(map['title'], 'title'),
      description: _safeStringWithDebug(map['description'], 'description'),
      qaList: parsedQaList?.isNotEmpty == true ? parsedQaList : null,
    );
  }

  // ──────────────────────────────────────────────────────────────
  // DEBUG-ENABLED SAFE STRING (this will tell you EXACTLY where the bad data is)
  // ──────────────────────────────────────────────────────────────
  static String? _safeStringWithDebug(dynamic value, String fieldPath) {
    if (value == null) {
      debugPrint('$fieldPath: null');
      return null;
    }
    if (value is String) {
      return value;
    }
    if (value is DocumentReference) {
      debugPrint('FOUND DocumentReference in $fieldPath → ${value.path}');
      return '[INVALID REFERENCE: ${value.path}]';
    }

    debugPrint('WRONG TYPE in $fieldPath → Type: ${value.runtimeType} | Value: $value');
    return '[Invalid data: ${value.runtimeType}]';
  }

  Map<String, dynamic> toMap({bool excludeNull = false}) {
    final data = {
      'created_date': createdDate,
      'updated_date': updatedDate ?? FieldValue.serverTimestamp(),
      'title': title,
      'description': description,
      'qa_list': qaList?.map((qa) => qa.toMap()).toList(),
    };
    if (excludeNull) data.removeWhere((_, v) => v == null);
    return data;
  }

  static DocumentReference<Map<String, dynamic>> faqDoc() => FirebaseFirestore.instance.collection('app_config').doc('faq');
}
