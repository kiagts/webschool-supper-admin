import 'package:cloud_firestore/cloud_firestore.dart';

class SettingModel {
  final String? name;
  final String? logo;
  final String? textLogo;
  final String? backgroundImage;
  final String? email;
  final String? phone;
  final String? address;
  final String? description;
  final String? footer;
  final String? whatsappUrl; // New field for WhatsApp URL
  final String? facebookUrl; // New field for Facebook URL
  final String? instagramUrl; // New field for Instagram URL
  final String? youtubeUrl; // New field for YouTube URL

  SettingModel({
    this.name,
    this.logo,
    this.textLogo,
    this.backgroundImage,
    this.email,
    this.phone,
    this.address,
    this.description,
    this.footer,
    this.whatsappUrl,
    this.facebookUrl,
    this.instagramUrl,
    this.youtubeUrl,
  });

  static SettingModel fromFirestore(DocumentSnapshot document) {
    Map<String, dynamic> data = document.exists ? document.data() as Map<String, dynamic> : {};

    return SettingModel(
      name: data['name'] ?? '',
      logo: data['logo'] ?? '',
      textLogo: data['text_logo'] ?? '',
      backgroundImage: data['background_image'],
      email: data['email'],
      phone: data['phone'],
      address: data['address'],
      footer: data['footer'],
      description: data['description'],
      whatsappUrl: data['whatsapp_url'] as String?,
      facebookUrl: data['facebook_url'] as String?,
      instagramUrl: data['instagram_url'] as String?,
      youtubeUrl: data['youtube_url'] as String?,
    );
  }

  Map<String, dynamic> toFirestore({bool exceptNull = false}) {
    final Map<String, dynamic> jsonMap = {
      'name': name,
      'logo': logo,
      'text_logo': textLogo,
      'background_image': backgroundImage,
      'email': email,
      'phone': phone,
      'address': address,
      'description': description,
      'footer': footer,
      'whatsapp_url': whatsappUrl,
      'facebook_url': facebookUrl,
      'instagram_url': instagramUrl,
      'youtube_url': youtubeUrl,
    };
    if (exceptNull) jsonMap.removeWhere((key, value) => value == null);
    return jsonMap;
  }

  SettingModel copyWith({
    String? name,
    String? logo,
    String? textLogo,
    String? backgroundImage,
    String? email,
    String? phone,
    String? address,
    String? description,
    String? footer,
    String? whatsappUrl,
    String? facebookUrl,
    String? instagramUrl,
    String? youtubeUrl,
  }) {
    return SettingModel(
      name: name ?? this.name,
      logo: logo ?? this.logo,
      textLogo: textLogo ?? this.textLogo,
      backgroundImage: backgroundImage ?? this.backgroundImage,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      description: description ?? this.description,
      footer: footer ?? this.footer,
      whatsappUrl: whatsappUrl ?? this.whatsappUrl,
      facebookUrl: facebookUrl ?? this.facebookUrl,
      instagramUrl: instagramUrl ?? this.instagramUrl,
      youtubeUrl: youtubeUrl ?? this.youtubeUrl,
    );
  }
}
