import 'package:cloud_firestore/cloud_firestore.dart';

class CompetitionVoucherModel {
  final String? code; // Document ID = Voucher Code
  final String? competitionId;
  final bool? isUsed;
  final String? usedByUserId;
  final Timestamp? createdAt;
  final Timestamp? usedAt;

  CompetitionVoucherModel({
    this.code,
    this.competitionId,
    this.isUsed = false,
    this.usedByUserId,
    this.createdAt,
    this.usedAt,
  });

  factory CompetitionVoucherModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.exists ? doc.data() as Map<String, dynamic> : {};
    return CompetitionVoucherModel(
      code: doc.id, // Kode otomatis diambil dari ID Dokumen
      competitionId: data['competition_id'] as String?,
      isUsed: data['is_used'] as bool? ?? false,
      usedByUserId: data['used_by_user_id'] as String?,
      createdAt: data['created_at'] as Timestamp?,
      usedAt: data['used_at'] as Timestamp?,
    );
  }

  Map<String, dynamic> toFirestore() {
    final Map<String, dynamic> jsonMap = {
      'competition_id': competitionId,
      'is_used': isUsed,
      'used_by_user_id': usedByUserId,
      'created_at': createdAt ?? FieldValue.serverTimestamp(),
      'used_at': usedAt,
    };
    jsonMap.removeWhere((key, value) => value == null);
    return jsonMap;
  }
}
