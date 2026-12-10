// feature_module_controller.dart
import 'dart:async';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:teraschool/helper/app_helper.dart';
import 'package:teraschool/model/fronted/feature_module_model.dart';
import 'package:teraschool/reference/firebase_reference.dart';
import 'package:teraschool/service/storage_service.dart';
import 'package:teraschool/widget/app_snackbar.dart';

class FeatureModuleController extends GetxController {
  final BuildContext context;
  final FeatureModuleModel? existingModule;

  FeatureModuleController({
    required this.context,
    this.existingModule,
  });

  // -----------------------------------------------------------------
  // Form & State
  // -----------------------------------------------------------------
  final formKey = GlobalKey<FormBuilderState>();
  final isLoading = true.obs;
  final isSaving = false.obs;

  // -----------------------------------------------------------------
  // Text Controllers
  // -----------------------------------------------------------------
  final titleController = TextEditingController();
  final labelController = TextEditingController();
  final descriptionController = TextEditingController();
  final videoTitleController = TextEditingController();
  final videoDescriptionController = TextEditingController();
  final videoUrlController = TextEditingController(); // Future video
  final mediaUrlController = TextEditingController(); // Background image/SVG URL
  final iconMediaUrlController = TextEditingController(); // Top-left icon URL

  // -----------------------------------------------------------------
  // Background Media (Image / SVG)
  // -----------------------------------------------------------------
  final mediaFile = Rxn<XFile>();
  final mediaFileBytes = Rxn<Uint8List>();
  final mediaFileName = Rxn<String>();
  final mediaFileType = Rxn<MediaType>();

  // -----------------------------------------------------------------
  // Top-left Icon Media
  // -----------------------------------------------------------------
  final iconMediaFile = Rxn<XFile>();
  final iconMediaBytes = Rxn<Uint8List>();
  final iconMediaFileName = Rxn<String>();
  final iconMediaType = Rxn<MediaType>();

  // -----------------------------------------------------------------
  // Features
  // -----------------------------------------------------------------
  final features = <MainFeature>[].obs;

  // Feature controllers
  final List<TextEditingController> featureIconControllers = [];
  final List<TextEditingController> featureTitleControllers = [];
  final List<TextEditingController> featureDescControllers = [];

  // Feature media
  final List<Rx<XFile?>> featureIconFiles = [];
  final List<Rx<Uint8List?>> featureIconBytes = [];
  final List<Rx<String?>> featureIconFileNames = [];
  final List<Rx<MediaType?>> featureIconTypes = [];

  final slugController = TextEditingController();
  final RxBool slugManuallyEdited = false.obs; // remember if user typed
  final orderController = TextEditingController();

  // -----------------------------------------------------------------
  // Firebase
  // -----------------------------------------------------------------
  final dbRefs = Get.find<FirestoreReferences>();
  StreamSubscription? _subscription;

  // -----------------------------------------------------------------
  // Lifecycle
  // -----------------------------------------------------------------
  @override
  void onReady() {
    super.onReady();
    // Listen to label changes → auto-fill slug (unless user edited it)
    labelController.addListener(_autoGenerateSlug);
    if (existingModule != null) {
      _populateFromModule(existingModule!);
    } else {
      _initDefaultData();
    }
  }

  void _autoGenerateSlug() {
    if (slugManuallyEdited.value) return; // user typed → stop

    final raw = labelController.text.trim();
    if (raw.isEmpty) {
      slugController.text = '';
      return;
    }

    slugController.text = _sanitizeSlug(raw);
  }

  /// Convert "My Cool Feature" → "my-cool-feature"
  String _sanitizeSlug(String input) {
    return input
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s-]'), '') // remove dangerous chars
        .replaceAll(RegExp(r'\s+'), '-') // spaces → hyphen
        .replaceAll(RegExp(r'-+'), '-') // collapse multiple hyphens
        .replaceAll(RegExp(r'^-+|-+$'), ''); // trim leading/trailing
  }

  @override
  void onClose() {
    // Dispose all controllers
    titleController.dispose();
    labelController.dispose();
    descriptionController.dispose();
    videoTitleController.dispose();
    videoDescriptionController.dispose();
    videoUrlController.dispose();
    mediaUrlController.dispose();
    iconMediaUrlController.dispose();
    labelController.removeListener(_autoGenerateSlug);
    slugController.dispose();

    for (var c in featureIconControllers) {
      c.dispose();
    }
    for (var c in featureTitleControllers) {
      c.dispose();
    }
    for (var c in featureDescControllers) {
      c.dispose();
    }

    _subscription?.cancel();
    super.onClose();
  }

  // -----------------------------------------------------------------
  // Populate from existing module
  // -----------------------------------------------------------------
  void _populateFromModule(FeatureModuleModel module) {
    titleController.text = module.title ?? '';
    labelController.text = module.label ?? '';
    descriptionController.text = module.description ?? '';
    videoTitleController.text = module.videoTitle ?? '';
    videoDescriptionController.text = module.videoDescription ?? '';
    videoUrlController.text = module.videoUrl ?? '';
    mediaUrlController.text = module.media ?? '';
    iconMediaUrlController.text = module.iconMedia ?? '';
    iconMediaType.value = module.iconMediaType;
    mediaFileType.value = module.mediaType;

    slugController.text = module.slug ?? ''; // ← NEW
    slugManuallyEdited.value = module.slug != null; // assume edited if saved
    orderController.text = module.order?.toString() ?? '';

    // DO NOT auto-detect from URL — only from file
    // mediaFileType.value = ... → leave null unless file is picked

    features.assignAll(module.features ?? []);
    _initFeatureControllers();
    isLoading.value = false;
  }

  // -----------------------------------------------------------------
  // Initialize default data
  // -----------------------------------------------------------------
  void _initDefaultData() {
    features.add(
      MainFeature(
        icon: '',
        iconMediaType: MediaType.image,
        title: 'New Feature',
        description: 'Description',
      ),
    );
    _initFeatureControllers();
    orderController.text = '';
    slugController.text = '';
    slugManuallyEdited.value = false;
    isLoading.value = false;
  }

  // -----------------------------------------------------------------
  // Initialize feature controllers
  // -----------------------------------------------------------------
  void _initFeatureControllers() {
    featureIconControllers.clear();
    featureTitleControllers.clear();
    featureDescControllers.clear();
    featureIconFiles.clear();
    featureIconBytes.clear();
    featureIconFileNames.clear();
    featureIconTypes.clear();

    for (var feature in features) {
      final iconUrl = feature.icon ?? '';
      final isSvg = feature.iconMediaType == MediaType.svg;

      featureIconControllers.add(TextEditingController(text: iconUrl));
      featureTitleControllers.add(TextEditingController(text: feature.title ?? ''));
      featureDescControllers.add(TextEditingController(text: feature.description ?? ''));
      featureIconFiles.add(Rxn<XFile>());
      featureIconBytes.add(Rxn<Uint8List>());
      featureIconFileNames.add(Rxn<String>());
      featureIconTypes.add(Rxn<MediaType>(isSvg ? MediaType.svg : MediaType.image));
    }
  }

  // -----------------------------------------------------------------
  // Add Feature
  // -----------------------------------------------------------------
  void addFeature() {
    features.add(
      MainFeature(
        icon: '',
        iconMediaType: MediaType.image,
        title: 'New Feature',
        description: 'Description',
      ),
    );
    featureIconControllers.add(TextEditingController());
    featureTitleControllers.add(TextEditingController(text: 'New Feature'));
    featureDescControllers.add(TextEditingController(text: 'Description'));
    featureIconFiles.add(Rxn<XFile>());
    featureIconBytes.add(Rxn<Uint8List>());
    featureIconFileNames.add(Rxn<String>());
    featureIconTypes.add(Rxn<MediaType>());
  }

  // -----------------------------------------------------------------
  // Remove Feature
  // -----------------------------------------------------------------
  void removeFeature(int index) {
    if (features.length <= 1) {
      AppSnackbar.error(context, AppHelper.translate('at_least_one_feature_required'));
      return;
    }
    featureIconControllers[index].dispose();
    featureTitleControllers[index].dispose();
    featureDescControllers[index].dispose();
    features.removeAt(index);
    featureIconControllers.removeAt(index);
    featureTitleControllers.removeAt(index);
    featureDescControllers.removeAt(index);
    featureIconFiles.removeAt(index);
    featureIconBytes.removeAt(index);
    featureIconFileNames.removeAt(index);
    featureIconTypes.removeAt(index);
  }

  // -----------------------------------------------------------------
  // Save
  // -----------------------------------------------------------------
  Future<void> save() async {
    if (!formKey.currentState!.validate()) return;
    if (isSaving.value) return;

    // ---- Validate slug (required & safe) ----
    final slug = slugController.text.trim();
    final orderText = orderController.text.trim();
    final order = int.tryParse(orderText);
    if (slug.isEmpty) {
      AppSnackbar.error(context, AppHelper.translate('slug_required'));
      return;
    }
    if (!RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$').hasMatch(slug)) {
      AppSnackbar.error(context, AppHelper.translate('slug_invalid_chars'));
      return;
    }

    isSaving.value = true;

    // ---------- 1. Check for duplicate slug ----------
    final duplicate = await _checkSlugDuplicate(slug);
    if (duplicate) {
      AppSnackbar.error(context, AppHelper.translate('slug_already_exists').replaceAll('{slug}', slug));
      isSaving.value = false;
      return;
    }

    try {
      // ---------- Upload Background Media ----------
      String? mediaUploadUrl;
      if (mediaFile.value != null) {
        mediaUploadUrl = await _uploadMedia(mediaFile.value!, prefix: 'media');
      } else if (mediaFileBytes.value != null) {
        final name = mediaFileName.value!;
        mediaUploadUrl = await _uploadBytes(mediaFileBytes.value!, name, 'media');
      }

      // ---------- Upload Icon Media ----------
      String? iconMediaUploadUrl;
      if (iconMediaFile.value != null) {
        iconMediaUploadUrl = await _uploadMedia(iconMediaFile.value!, prefix: 'icon_media');
      } else if (iconMediaBytes.value != null) {
        final name = iconMediaFileName.value!;
        iconMediaUploadUrl = await _uploadBytes(iconMediaBytes.value!, name, 'icon_media');
      }

      // ---------- Upload Feature Icons ----------
      final updatedFeatures = <MainFeature>[];
      for (int i = 0; i < features.length; i++) {
        String? iconUrl = featureIconControllers[i].text;

        if (featureIconFiles[i].value != null) {
          iconUrl = await _uploadMedia(featureIconFiles[i].value!, prefix: 'icon_$i');
        } else if (featureIconBytes[i].value != null) {
          final name = featureIconFileNames[i].value!;
          iconUrl = await _uploadBytes(featureIconBytes[i].value!, name, 'icon_$i');
        }

        updatedFeatures.add(
          MainFeature(
            icon: iconUrl,
            iconMediaType: featureIconTypes[i].value,
            title: featureTitleControllers[i].text,
            description: featureDescControllers[i].text,
          ),
        );
      }

      final docRef = existingModule?.id != null ? dbRefs.featureModuleRef.doc(existingModule!.id) : dbRefs.featureModuleRef.doc();

      // -----------------------------------------------------------------
      // FINAL MEDIA TYPE — ONLY FROM FILE PICKER (NEVER FROM URL)
      // -----------------------------------------------------------------
      final MediaType? finalMediaType = _detectMediaType(
        file: mediaFile.value,
        bytes: mediaFileBytes.value,
        fileName: mediaFileName.value,
        fileType: mediaFileType.value,
        existingType: existingModule?.mediaType,
        urlText: mediaUrlController.text,
      );

      final MediaType? finalIconMediaType = _detectMediaType(
        file: iconMediaFile.value,
        bytes: iconMediaBytes.value,
        fileName: iconMediaFileName.value,
        fileType: iconMediaType.value,
        existingType: existingModule?.iconMediaType,
        urlText: iconMediaUrlController.text,
      );

      // ---------- Build Model ----------
      final model = FeatureModuleModel(
        id: docRef.id,
        title: titleController.text,
        slug: slug,
        label: labelController.text,
        order: order,
        media: mediaUploadUrl ?? mediaUrlController.text,
        mediaType: finalMediaType,
        description: descriptionController.text,
        features: updatedFeatures,
        videoTitle: videoTitleController.text,
        videoDescription: videoDescriptionController.text,
        videoUrl: videoUrlController.text,
        iconMedia: iconMediaUploadUrl ?? iconMediaUrlController.text,
        iconMediaType: finalIconMediaType,
      );

      // ---------- Save to Firestore ----------
      await docRef.set(
        model.toMap()..['updated_at'] = FieldValue.serverTimestamp(),
        SetOptions(merge: true),
      );

      AppSnackbar.success(context, AppHelper.translate('settings_saved'));
    } catch (e) {
      debugPrint('Error saving feature module: $e');
      AppSnackbar.error(context, AppHelper.translate('error_saving_settings'));
    } finally {
      isSaving.value = false;
    }
  }

  // -----------------------------------------------------------------
  // Detect Media Type — ONLY from file, NEVER from URL
  // -----------------------------------------------------------------
  MediaType? _detectMediaType({
    XFile? file,
    Uint8List? bytes,
    String? fileName,
    MediaType? fileType,
    MediaType? existingType,
    String? urlText,
  }) {
    // 1. File was picked → trust file detection
    if (file != null || bytes != null) {
      if (fileType != null) return fileType;
      if (fileName != null && fileName.toLowerCase().endsWith('.svg')) {
        return MediaType.svg;
      }
      return MediaType.image;
    }

    // 2. No file, but URL exists → use existing type or default
    if (urlText != null && urlText.isNotEmpty) {
      return existingType ?? MediaType.image;
    }

    // 3. Nothing → default
    return MediaType.image;
  }

  // -----------------------------------------------------------------
  // Upload XFile (image)
  // -----------------------------------------------------------------
  Future<String> _uploadMedia(XFile file, {String prefix = 'media'}) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final fileExt = file.path.split('.').last;
    final fileName = '${timestamp}_$prefix.$fileExt';
    final path = 'frontend_settings/feature_modules/$fileName';

    final task = await StorageService.uploadFile(
      file: file,
      path: path,
      contentType: 'image/$fileExt',
    );

    if (task == null) throw Exception('Upload failed');
    return await task.ref.getDownloadURL();
  }

  // -----------------------------------------------------------------
  //  Duplicate-slug check (ignores current document)
  // -----------------------------------------------------------------
  Future<bool> _checkSlugDuplicate(String slug) async {
    try {
      final query = dbRefs.featureModuleRef.where('slug', isEqualTo: slug).limit(1);

      final snapshot = await query.get();

      // No document → slug is free
      if (snapshot.docs.isEmpty) return false;

      // If we are editing, ignore our own document
      if (existingModule?.id != null) {
        final doc = snapshot.docs.first;
        return doc.id != existingModule!.id;
      }

      // Creating new → any existing slug is a conflict
      return true;
    } catch (e) {
      debugPrint('Slug duplicate check error: $e');
      return false; // fail-open – let Firestore handle later
    }
  }

  // -----------------------------------------------------------------
  // Upload Uint8List (SVG or image)
  // -----------------------------------------------------------------
  Future<String> _uploadBytes(Uint8List bytes, String fileName, String prefix) async {
    final ext = fileName.split('.').last.toLowerCase();
    final path = 'frontend_settings/feature_modules/${DateTime.now().millisecondsSinceEpoch}_$prefix.$ext';
    final ref = FirebaseStorage.instance.ref(path);
    final metadata = SettableMetadata(contentType: AppHelper.getContentTypeFromExtension(ext));
    final task = await ref.putData(bytes, metadata);
    return await task.ref.getDownloadURL();
  }
}
