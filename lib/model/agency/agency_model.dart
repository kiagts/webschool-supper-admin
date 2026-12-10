import 'package:cloud_firestore/cloud_firestore.dart';

class AgencyModel {
  final String? id;
  final String? name;
  final bool? registered;
  final String? image;
  final Timestamp? createdAt; // ← NEW
  final List<String>? searchIndex;

  AgencyModel({
    required this.id,
    required this.name,
    required this.registered,
    required this.image,
    this.createdAt, // ← NEW
    required this.searchIndex,
  });

  factory AgencyModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>? ?? {};

    return AgencyModel(
      id: doc.id,
      name: data['name'] is String ? data['name'] as String : null,
      registered: data['registered'] is bool ? data['registered'] as bool : null,
      image: data['image'] is String ? data['image'] as String : null,
      createdAt: data['created_at'] as Timestamp?, // ← NEW
      searchIndex: data['search_index'] is List ? List<String>.from((data['search_index'] as List).whereType<String>()) : null,
    );
  }

  Map<String, dynamic> toFirestore() {
    final Map<String, dynamic> data = {
      'id': id,
      'name': name,
      'registered': registered,
      'image': image,
      'created_at': createdAt ?? FieldValue.serverTimestamp(), // ← NEW
      'search_index': searchIndex,
    };
    data.removeWhere((key, value) => value == null);
    return data;
  }
}
