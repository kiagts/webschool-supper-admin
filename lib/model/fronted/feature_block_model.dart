import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:teraschool/helper/enum_helper.dart';

enum ImageShape { circular, rounded, none }

enum ImagePosition { left, right }

class SectionType {
  static const String flyer = 'flyer';
  static const String carouselCard = 'carousel_card';
  static const String featureTab = 'feature_tab';
  static const String logoStrip = 'logo_strip';
  static const String cardGrid = 'card_grid';
  static const String reviewCard = 'review_card';
  static const String singleBlock = 'single_block'; // ← NEW

  static const List<String> values = [
    flyer,
    carouselCard,
    featureTab,
    logoStrip,
    cardGrid,
    reviewCard,
    singleBlock, // ← NEW
  ];

  static bool isValid(String? type) => type == null || values.contains(type);
}

class FeatureBlockModel {
  String? id;
  String? sectionTitle;
  String? sectionSubtitle;
  String? sectionDescription;
  String? sectionBackgroundColor;
  String? sectionStrokeColor;
  String? sectionType; //'flyer', 'carousel_card'
  double? sectionStrokeWidth;
  List<BlockItem>? blocks;

  FeatureBlockModel({
    this.id,
    this.sectionTitle,
    this.sectionSubtitle,
    this.sectionDescription,
    this.sectionBackgroundColor,
    this.sectionStrokeColor,
    this.sectionType,
    this.sectionStrokeWidth,
    this.blocks,
  });

  factory FeatureBlockModel.fromFirestore(DocumentSnapshot document) {
    Map<String, dynamic> data = document.exists ? document.data() as Map<String, dynamic> : {};
    return FeatureBlockModel.fromMap(data);
  }

  factory FeatureBlockModel.fromMap(Map<String, dynamic> data) {
    return FeatureBlockModel(
      id: data['id'] as String? ?? '',
      sectionTitle: data['section_title'] as String? ?? '',
      sectionSubtitle: data['section_subtitle'] as String? ?? '',
      sectionDescription: data['section_description'] as String?,
      sectionBackgroundColor: data['section_background_color'] as String?,
      sectionStrokeColor: data['section_stroke_color'] as String?,
      sectionType: data['section_type'] as String?,
      sectionStrokeWidth: (data['section_stroke_width'] as num?)?.toDouble(),
      blocks: data['blocks'] != null ? (data['blocks'] as List<dynamic>).map((item) => BlockItem.fromMap(item as Map<String, dynamic>)).toList() : [],
    );
  }

  Map<String, dynamic> toFirestore({bool exceptNull = false}) {
    final Map<String, dynamic> jsonMap = {
      'id': id,
      'section_title': sectionTitle,
      'section_subtitle': sectionSubtitle,
      'section_description': sectionDescription,
      'section_background_color': sectionBackgroundColor,
      'section_stroke_color': sectionStrokeColor,
      'section_type': sectionType,
      'section_stroke_width': sectionStrokeWidth,
      'blocks': blocks?.map((block) => block.toMap()).toList(),
    };
    if (exceptNull) {
      jsonMap.removeWhere((key, value) => value == null);
    }
    return jsonMap;
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) || (other is FeatureBlockModel && other.id == id);
  }

  @override
  int get hashCode => id.hashCode;
}

enum MediaType { image, svg }

class BlockItem {
  String? id;
  String? title;
  String? description;
  String? image; // URL
  MediaType? imageType; // svg or image
  String? icon; // URL
  MediaType? iconType; // svg or image
  String? label;
  String? imageShape;
  double? imageStrokeWidth;
  String? imageStrokeColor;
  ImagePosition? imagePosition;

  BlockItem({
    this.id,
    this.title,
    this.description,
    this.image,
    this.imageType,
    this.icon,
    this.iconType,
    this.label,
    this.imageShape,
    this.imageStrokeWidth,
    this.imageStrokeColor,
    this.imagePosition,
  });

  factory BlockItem.fromMap(Map<String, dynamic> data) {
    return BlockItem(
      id: data['id'] as String?,
      title: data['title'] as String?,
      description: data['description'] as String?,
      image: data['image'] as String?,
      imageType: MediaTypeHelper.toEnum(data['image_type'] as String?),
      icon: data['icon'] as String?,
      iconType: MediaTypeHelper.toEnum(data['icon_type'] as String?),
      label: data['label'] as String?,
      imageShape: data['image_shape'] as String? ?? imageShapeString(ImageShape.none),
      imageStrokeWidth: (data['image_stroke_width'] as num?)?.toDouble(),
      imageStrokeColor: data['image_stroke_color'] as String?,
      imagePosition: _imagePositionFromString(data['image_position'] as String?),
    );
  }

  Map<String, dynamic> toMap({bool exceptNull = false}) {
    final map = {
      'id': id,
      'title': title,
      'description': description,
      'image': image,
      'image_type': MediaTypeHelper.fromEnum(imageType), // <-- use fromEnum
      'icon': icon,
      'icon_type': MediaTypeHelper.fromEnum(iconType), // <-- use fromEnum
      'label': label,
      'image_shape': imageShape,
      'image_stroke_width': imageStrokeWidth,
      'image_stroke_color': imageStrokeColor,
      'image_position': _imagePositionToString(imagePosition),
    };
    if (exceptNull) map.removeWhere((k, v) => v == null);
    return map;
  }

  static ImagePosition? _imagePositionFromString(String? value) {
    if (value == null) return null;
    return ImagePosition.values.firstWhere(
      (e) => e.name == value,
      orElse: () => ImagePosition.left,
    );
  }

  static String? _imagePositionToString(ImagePosition? pos) => pos?.name;

  static ImageShape? imageShapeEnum(String? value) {
    Map data = EnumHelper.mapStringKey(ImageShape.values);
    return data[value];
  }

  static String? imageShapeString(ImageShape? value) {
    Map data = EnumHelper.mapEnumKey(ImageShape.values);
    return data[value];
  }

  // ── NEW PUBLIC helpers for UI ─────────────────────────────────────
  static String imagePositionString(ImagePosition? value) => value?.name ?? 'left';

  static ImagePosition? imagePositionFromString(String? value) {
    if (value == null) return null;
    return ImagePosition.values.firstWhere(
      (e) => e.name == value,
      orElse: () => ImagePosition.left,
    );
  }
}

class MediaTypeHelper {
  /// Convert string → MediaType
  static MediaType? toEnum(String? value) {
    if (value == null) return null;
    return MediaType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => MediaType.image, // fallback
    );
  }

  /// Convert MediaType → string
  static String? fromEnum(MediaType? type) => type?.name;

  /// Legacy helper (kept for backward compatibility)
  static MediaType? _mediaTypeFromString(String? value) {
    return value == 'svg' ? MediaType.svg : (value == 'image' ? MediaType.image : null);
  }
}
