import 'package:cloud_firestore/cloud_firestore.dart';

/// Enum for media types
enum MediaType {
  image,
  svg,
}

class MediaTypeHelper {
  static MediaType? toEnum(String? value) {
    if (value == null) return null;
    return MediaType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => MediaType.image,
    );
  }

  static String? fromEnum(MediaType? type) => type?.name;
}

/// ---------------------------------------------------------------------------
/// MainFeature – per-feature icon
/// ---------------------------------------------------------------------------
class MainFeature {
  final String? icon;
  final MediaType? iconMediaType;
  final String? title;
  final String? description;

  MainFeature({
    this.icon,
    this.iconMediaType,
    this.title,
    this.description,
  });

  factory MainFeature.fromMap(Map<String, dynamic> map) {
    return MainFeature(
      icon: map['icon'] as String?,
      iconMediaType: MediaTypeHelper.toEnum(map['icon_media_type'] as String?),
      title: map['title'] as String?,
      description: map['description'] as String?,
    );
  }

  Map<String, dynamic> toMap({bool excludeNull = false}) {
    final data = {
      'icon': icon,
      'icon_media_type': MediaTypeHelper.fromEnum(iconMediaType),
      'title': title,
      'description': description,
    };
    if (excludeNull) data.removeWhere((_, v) => v == null);
    return data;
  }

  @override
  bool operator ==(Object other) => identical(this, other) || (other is MainFeature && other.icon == icon && other.iconMediaType == iconMediaType && other.title == title && other.description == description);

  @override
  int get hashCode => Object.hash(icon, iconMediaType, title, description);
}

class FeatureModuleModel {
  final String? id;
  final String? title;
  final String? label;
  final String? slug;
  final int? order; // ← NEW: display order
  // ── BACKGROUND MEDIA ──
  final String? media;
  final MediaType? mediaType;
  final String? description;
  final List<MainFeature>? features;
  // ── VIDEO ──
  final String? videoTitle;
  final String? videoDescription;
  final String? videoUrl;
  // ── ICON ──
  final String? iconMedia;
  final MediaType? iconMediaType;

  FeatureModuleModel({
    this.id,
    this.title,
    this.label,
    this.slug,
    this.order, // ← NEW
    this.media,
    this.mediaType,
    this.description,
    this.features,
    this.videoTitle,
    this.videoDescription,
    this.videoUrl,
    this.iconMedia,
    this.iconMediaType,
  });

  factory FeatureModuleModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.exists ? doc.data() as Map<String, dynamic> : <String, dynamic>{};
    return FeatureModuleModel.fromMap(data, id: doc.id);
  }

  factory FeatureModuleModel.fromMap(Map<String, dynamic> map, {String? id}) {
    return FeatureModuleModel(
      id: id ?? map['id'] as String?,
      title: map['title'] as String?,
      label: map['label'] as String?,
      slug: map['slug'] as String?,
      order: map['order'] is int ? map['order'] as int : null, // ← NEW
      media: map['media'] as String?,
      mediaType: MediaTypeHelper.toEnum(map['media_type'] as String?),
      description: map['description'] as String?,
      features: map['features'] != null ? (map['features'] as List<dynamic>).map((e) => MainFeature.fromMap(e as Map<String, dynamic>)).toList() : null,
      videoTitle: map['video_title'] as String?,
      videoDescription: map['video_description'] as String?,
      videoUrl: map['video_url'] as String?,
      iconMedia: map['icon_media'] as String?,
      iconMediaType: MediaTypeHelper.toEnum(map['icon_media_type'] as String?),
    );
  }

  Map<String, dynamic> toMap({bool excludeNull = false}) {
    final data = {
      'id': id,
      'title': title,
      'label': label,
      'slug': slug,
      'order': order, // ← NEW
      'media': media,
      'media_type': MediaTypeHelper.fromEnum(mediaType),
      'description': description,
      'features': features?.map((f) => f.toMap()).toList(),
      'video_title': videoTitle,
      'video_description': videoDescription,
      'video_url': videoUrl,
      'icon_media': iconMedia,
      'icon_media_type': MediaTypeHelper.fromEnum(iconMediaType),
    };
    if (excludeNull) data.removeWhere((_, v) => v == null);
    return data;
  }

  @override
  bool operator ==(Object other) => identical(this, other) || (other is FeatureModuleModel && other.id == id);

  @override
  int get hashCode => id.hashCode;
}
