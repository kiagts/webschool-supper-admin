import 'package:cloud_firestore/cloud_firestore.dart';

class SchoolRegistrationModel {
  final String? id;

  // === Data Sekolah ===
  final String? schoolName;
  final String? institutionCode;
  final String? domain;
  final String? type;
  final String? address;
  final String? logo;
  final String? supportingDocument; // <-- BARU: Dokumen Pendukung

  // === Data Kontak Sekolah / Pendaftar ===
  final String? contactPersonName;
  final String? contactEmail;
  final String? contactPhone;
  final String? whatsappNumber;
  final String? applicantMessage; // <-- BARU: Pesan Pendaftar

  // === Akun Admin Sekolah Utama ===
  final String? adminEmail;
  final String? adminPassword;

  // === Lokasi & Sistem ===
  final int? gmtOffset;
  final String? timezoneName;
  final String? runningYear;

  // === SaaS Management Status ===
  final String? status; // 'pending', 'approved', 'rejected'
  final String? rejectionReason;
  final String? agencyId;
  final Timestamp? createdAt;
  final Timestamp? updatedAt;

  SchoolRegistrationModel({
    this.id,
    this.schoolName,
    this.institutionCode,
    this.domain,
    this.type = 'school',
    this.address,
    this.logo,
    this.supportingDocument,
    this.contactPersonName,
    this.contactEmail,
    this.contactPhone,
    this.whatsappNumber,
    this.applicantMessage,
    this.adminEmail,
    this.adminPassword,
    this.gmtOffset = 7,
    this.timezoneName = 'WIB (Asia/Jakarta) - GMT+7',
    this.runningYear,
    this.status = 'pending',
    this.rejectionReason,
    this.agencyId,
    this.createdAt,
    this.updatedAt,
  });

  factory SchoolRegistrationModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.exists ? doc.data() as Map<String, dynamic> : {};

    Timestamp? safeTimestamp(dynamic value) {
      if (value is Timestamp) return value;
      if (value is int) return Timestamp.fromMillisecondsSinceEpoch(value);
      return null;
    }

    return SchoolRegistrationModel(
      id: doc.id,
      schoolName: data['school_name'] as String? ?? '',
      institutionCode: data['institution_code'] as String? ?? '',
      domain: data['domain'] as String? ?? '',
      type: data['type'] as String? ?? 'school',
      address: data['address'] as String?,
      logo: data['logo'] as String?,
      supportingDocument: data['supporting_document'] as String?,
      contactPersonName: data['contact_person_name'] as String? ?? '',
      contactEmail: data['contact_email'] as String? ?? '',
      contactPhone: data['contact_phone'] as String? ?? '',
      whatsappNumber: data['whatsapp_number'] as String?,
      applicantMessage: data['applicant_message'] as String?,
      adminEmail: data['admin_email'] as String? ?? '',
      adminPassword: data['admin_password'] as String?,
      gmtOffset: data['gmt_offset'] as int? ?? 7,
      timezoneName: data['timezone_name'] as String? ?? 'WIB (Asia/Jakarta) - GMT+7',
      runningYear: data['running_year'] as String?,
      status: data['status'] as String? ?? 'pending',
      rejectionReason: data['rejection_reason'] as String?,
      agencyId: data['agency_id'] as String?,
      createdAt: safeTimestamp(data['created_at']),
      updatedAt: safeTimestamp(data['updated_at']),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'school_name': schoolName,
      'institution_code': institutionCode,
      'domain': domain,
      'type': type,
      'address': address,
      'logo': logo,
      'supporting_document': supportingDocument,
      'contact_person_name': contactPersonName,
      'contact_email': contactEmail,
      'contact_phone': contactPhone,
      'whatsapp_number': whatsappNumber,
      'applicant_message': applicantMessage,
      'admin_email': adminEmail,
      if (adminPassword != null) 'admin_password': adminPassword,
      'gmt_offset': gmtOffset,
      'timezone_name': timezoneName,
      'running_year': runningYear,
      'status': status,
      'rejection_reason': rejectionReason,
      'agency_id': agencyId,
      'created_at': createdAt ?? FieldValue.serverTimestamp(),
      'updated_at': FieldValue.serverTimestamp(),
    };
  }
}
