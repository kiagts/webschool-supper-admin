import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:teraschool/helper/app_helper.dart';
import 'package:teraschool/model/fronted/feature_block_model.dart';
import 'package:teraschool/reference/firebase_reference.dart';
import 'package:teraschool/service/storage_service.dart';
import 'package:teraschool/widget/app_snackbar.dart';

import 'setting_controller.dart';

class AboutPageSettingController extends GetxController {
  final BuildContext context;
  AboutPageSettingController({required this.context});

  final formKey = GlobalKey<FormBuilderState>();
  final isLoading = true.obs;
  final isSaving = false.obs;

  // Banner
  final headerImageController = RxString('');
  final headerImage = Rxn<XFile>();

  final dbRefs = Get.find<FirestoreReferences>();
  final sections = <FeatureBlockModel>[].obs;

  // Section controllers
  final List<TextEditingController> sectionTitleControllers = [];
  final List<TextEditingController> sectionSubtitleControllers = [];
  final List<TextEditingController> sectionDescriptionControllers = [];
  final List<TextEditingController> sectionBackgroundColorControllers = [];
  final List<TextEditingController> sectionStrokeColorControllers = [];
  final List<TextEditingController> sectionStrokeWidthControllers = [];
  final List<TextEditingController> sectionTypeControllers = [];

  // Block controllers
  final List<List<TextEditingController>> blockTitleControllers = [];
  final List<List<TextEditingController>> blockDescriptionControllers = [];
  final List<List<TextEditingController>> blockImageControllers = [];
  final List<List<TextEditingController>> blockImageShapeControllers = [];
  final List<List<TextEditingController>> blockImageStrokeWidthControllers = [];
  final List<List<TextEditingController>> blockImageStrokeColorControllers = [];
  final List<List<Rx<XFile?>>> blockImages = [];
  final List<List<Rx<Uint8List?>>> blockImageBytes = [];
  final List<List<Rx<String?>>> blockImageFileNames = [];
  final List<List<Rx<MediaType?>>> blockImageTypes = [];

  // Icon & Label (feature_tab / flyer)
  final List<List<TextEditingController>> blockIconControllers = [];
  final List<List<TextEditingController>> blockLabelControllers = [];
  final List<List<Rx<XFile?>>> blockIconImages = [];
  final List<List<Rx<Uint8List?>>> blockIconBytes = [];
  final List<List<Rx<String?>>> blockIconFileNames = [];
  final List<List<Rx<MediaType?>>> blockIconTypes = [];

  // ── NEW: Image position controllers ─────────────────────────────────────
  final List<List<TextEditingController>> blockImagePositionControllers = [];

  final SettingController settingController = Get.find<SettingController>();
  StreamSubscription? _settingSubscription;

  @override
  void onReady() {
    super.onReady();
    _loadDataFromSchoolSetting();
  }

  void _loadDataFromSchoolSetting() {
    final settings = settingController.aboutPageSettings.value;
    if (settings != null) {
      _populateFromMap(settings);
    } else {
      _settingSubscription?.cancel();
      _settingSubscription = settingController.aboutPageSettings.listen((newSetting) {
        if (newSetting == null) return;
        _populateFromMap(newSetting);
        isLoading.value = false;
      });
    }
    isLoading.value = false;
  }

  void _populateFromMap(Map<String, dynamic> settings) {
    headerImageController.value = settings['header_image'] ?? '';

    if (settings['sections'] != null) {
      sections.value = (settings['sections'] as List<dynamic>)
          .map(
            (data) => FeatureBlockModel(
              id: data['id'] as String? ?? '',
              sectionTitle: data['section_title'] as String? ?? '',
              sectionSubtitle: data['section_subtitle'] as String? ?? '',
              sectionDescription: data['section_description'] as String?,
              sectionBackgroundColor: data['section_background_color'] as String?,
              sectionStrokeColor: data['section_stroke_color'] as String?,
              sectionStrokeWidth: (data['section_stroke_width'] as num?)?.toDouble(),
              sectionType: data['section_type'] as String? ?? SectionType.flyer,
              blocks: data['blocks'] != null ? (data['blocks'] as List<dynamic>).map((b) => BlockItem.fromMap(b as Map<String, dynamic>)).toList() : [],
            ),
          )
          .toList();

      sections.asMap().forEach((i, section) {
        _ensureSectionControllers(i);
        sectionTitleControllers[i].text = section.sectionTitle ?? '';
        sectionSubtitleControllers[i].text = section.sectionSubtitle ?? '';
        sectionDescriptionControllers[i].text = section.sectionDescription ?? '';
        sectionBackgroundColorControllers[i].text = section.sectionBackgroundColor ?? '';
        sectionStrokeColorControllers[i].text = section.sectionStrokeColor ?? '';
        sectionStrokeWidthControllers[i].text = section.sectionStrokeWidth?.toString() ?? '';
        sectionTypeControllers[i].text = section.sectionType ?? SectionType.flyer;

        section.blocks?.asMap().forEach((j, block) {
          _ensureBlockControllers(i, j);
          blockTitleControllers[i][j].text = block.title ?? '';
          blockDescriptionControllers[i][j].text = block.description ?? '';
          blockImageControllers[i][j].text = block.image ?? '';
          blockIconControllers[i][j].text = block.icon ?? '';
          blockLabelControllers[i][j].text = block.label ?? '';
          blockImageShapeControllers[i][j].text = block.imageShape ?? BlockItem.imageShapeString(ImageShape.none)!;
          blockImageStrokeWidthControllers[i][j].text = block.imageStrokeWidth?.toString() ?? '';
          blockImageStrokeColorControllers[i][j].text = block.imageStrokeColor ?? '';
          blockImageTypes[i][j].value = block.imageType;
          blockIconTypes[i][j].value = block.iconType;

          // ── NEW ─────────────────────────────────────
          blockImagePositionControllers[i][j].text = BlockItem.imagePositionString(block.imagePosition);
        });
      });
    }
  }

  void _ensureSectionControllers(int i) {
    while (sectionTitleControllers.length <= i) {
      sectionTitleControllers.add(TextEditingController());
      sectionSubtitleControllers.add(TextEditingController());
      sectionDescriptionControllers.add(TextEditingController());
      sectionBackgroundColorControllers.add(TextEditingController());
      sectionStrokeColorControllers.add(TextEditingController());
      sectionStrokeWidthControllers.add(TextEditingController());
      sectionTypeControllers.add(TextEditingController());

      blockTitleControllers.add([]);
      blockDescriptionControllers.add([]);
      blockImageControllers.add([]);
      blockImageShapeControllers.add([]);
      blockImageStrokeWidthControllers.add([]);
      blockImageStrokeColorControllers.add([]);
      blockImages.add([]);
      blockImageBytes.add([]);
      blockImageFileNames.add([]);
      blockImageTypes.add([]);

      blockIconControllers.add([]);
      blockLabelControllers.add([]);
      blockIconImages.add([]);
      blockIconBytes.add([]);
      blockIconFileNames.add([]);
      blockIconTypes.add([]);

      // ── NEW ─────────────────────────────────────
      blockImagePositionControllers.add([]);
    }
  }

  void _ensureBlockControllers(int i, int j) {
    while (blockTitleControllers[i].length <= j) {
      blockTitleControllers[i].add(TextEditingController());
      blockDescriptionControllers[i].add(TextEditingController());
      blockImageControllers[i].add(TextEditingController());
      blockImageShapeControllers[i].add(TextEditingController());
      blockImageStrokeWidthControllers[i].add(TextEditingController());
      blockImageStrokeColorControllers[i].add(TextEditingController());
      blockImages[i].add(Rxn<XFile>());
      blockImageBytes[i].add(Rxn<Uint8List>());
      blockImageFileNames[i].add(Rxn<String>());
      blockImageTypes[i].add(Rxn<MediaType>());

      blockIconControllers[i].add(TextEditingController());
      blockLabelControllers[i].add(TextEditingController());
      blockIconImages[i].add(Rxn<XFile>());
      blockIconBytes[i].add(Rxn<Uint8List>());
      blockIconFileNames[i].add(Rxn<String>());
      blockIconTypes[i].add(Rxn<MediaType>());

      // ── NEW ─────────────────────────────────────
      blockImagePositionControllers[i].add(TextEditingController());
    }
  }

  void addSection() {
    final idx = sections.length;
    sections.add(
      FeatureBlockModel(
        id: '${idx + 1}',
        sectionTitle: 'Section ${idx + 1}',
        sectionSubtitle: 'Subtitle ${idx + 1}',
        sectionType: SectionType.flyer,
        blocks: [],
      ),
    );
    _ensureSectionControllers(idx);
    sectionTitleControllers[idx].text = 'Section ${idx + 1}';
    sectionSubtitleControllers[idx].text = 'Subtitle ${idx + 1}';
    sectionTypeControllers[idx].text = SectionType.flyer;
  }

  void deleteSection(int idx) {
    if (idx < 0 || idx >= sections.length) return;

    for (var c in [
      sectionTitleControllers[idx],
      sectionSubtitleControllers[idx],
      sectionDescriptionControllers[idx],
      sectionBackgroundColorControllers[idx],
      sectionStrokeColorControllers[idx],
      sectionStrokeWidthControllers[idx],
      sectionTypeControllers[idx],
    ]) {
      c.dispose();
    }

    for (var list in [
      blockTitleControllers[idx],
      blockDescriptionControllers[idx],
      blockImageControllers[idx],
      blockImageShapeControllers[idx],
      blockImageStrokeWidthControllers[idx],
      blockImageStrokeColorControllers[idx],
      blockIconControllers[idx],
      blockLabelControllers[idx],
      blockImagePositionControllers[idx], // ← NEW
    ])
      for (var c in list) {
        c.dispose();
      }

    sections.removeAt(idx);
    sectionTitleControllers.removeAt(idx);
    sectionSubtitleControllers.removeAt(idx);
    sectionDescriptionControllers.removeAt(idx);
    sectionBackgroundColorControllers.removeAt(idx);
    sectionStrokeColorControllers.removeAt(idx);
    sectionStrokeWidthControllers.removeAt(idx);
    sectionTypeControllers.removeAt(idx);
    blockTitleControllers.removeAt(idx);
    blockDescriptionControllers.removeAt(idx);
    blockImageControllers.removeAt(idx);
    blockImageShapeControllers.removeAt(idx);
    blockImageStrokeWidthControllers.removeAt(idx);
    blockImageStrokeColorControllers.removeAt(idx);
    blockImages.removeAt(idx);
    blockImageBytes.removeAt(idx);
    blockImageFileNames.removeAt(idx);
    blockImageTypes.removeAt(idx);
    blockIconControllers.removeAt(idx);
    blockLabelControllers.removeAt(idx);
    blockIconImages.removeAt(idx);
    blockIconBytes.removeAt(idx);
    blockIconFileNames.removeAt(idx);
    blockIconTypes.removeAt(idx);
    blockImagePositionControllers.removeAt(idx); // ← NEW

    sections.refresh();
  }

  void addBlock(int sectionIdx) {
    final section = sections[sectionIdx];
    final blocks = section.blocks ??= [];

    // ── NEW: limit to ONE block for singleBlock ───────────────────────────────
    if (section.sectionType == SectionType.singleBlock && blocks.isNotEmpty) {
      // optional: show a snackbar so the admin knows why the button is disabled
      AppSnackbar.info(
        context,
        AppHelper.translate('single_block_limit_one'), // add this key to your translations
      );
      return;
    }

    final blockIdx = blocks.length;
    final isFeatureTab = section.sectionType == SectionType.featureTab;
    final isFlyer = section.sectionType == SectionType.flyer;

    blocks.add(
      BlockItem(
        id: '${blockIdx + 1}',
        title: (isFeatureTab || isFlyer) ? 'Title ${blockIdx + 1}' : 'Item ${blockIdx + 1}',
        description: (isFeatureTab || isFlyer) ? 'Description ${blockIdx + 1}' : null,
        image: null,
        imageType: null,
        icon: null,
        iconType: null,
        label: (isFeatureTab || isFlyer) ? 'Label ${blockIdx + 1}' : null,
        imageShape: BlockItem.imageShapeString(ImageShape.none),
        imagePosition: ImagePosition.left, // default
      ),
    );

    sections[sectionIdx].blocks = blocks;
    sections.refresh();

    _ensureBlockControllers(sectionIdx, blockIdx);
    blockTitleControllers[sectionIdx][blockIdx].text = (isFeatureTab || isFlyer) ? 'Title ${blockIdx + 1}' : 'Item ${blockIdx + 1}';

    if (isFeatureTab || isFlyer) {
      blockLabelControllers[sectionIdx][blockIdx].text = 'Label ${blockIdx + 1}';
      blockDescriptionControllers[sectionIdx][blockIdx].text = 'Description ${blockIdx + 1}';
    }
    blockImageShapeControllers[sectionIdx][blockIdx].text = BlockItem.imageShapeString(ImageShape.none)!;
    blockImagePositionControllers[sectionIdx][blockIdx].text = BlockItem.imagePositionString(ImagePosition.left);
  }

  void deleteBlock(int sectionIdx, int blockIdx) {
    final blocks = sections[sectionIdx].blocks ?? [];
    if (blockIdx < 0 || blockIdx >= blocks.length) return;

    for (var c in [
      blockTitleControllers[sectionIdx][blockIdx],
      blockDescriptionControllers[sectionIdx][blockIdx],
      blockImageControllers[sectionIdx][blockIdx],
      blockImageShapeControllers[sectionIdx][blockIdx],
      blockImageStrokeWidthControllers[sectionIdx][blockIdx],
      blockImageStrokeColorControllers[sectionIdx][blockIdx],
      blockIconControllers[sectionIdx][blockIdx],
      blockLabelControllers[sectionIdx][blockIdx],
      blockImagePositionControllers[sectionIdx][blockIdx], // ← NEW
    ]) {
      c.dispose();
    }

    blocks.removeAt(blockIdx);
    sections[sectionIdx].blocks = blocks;

    for (var list in [
      blockTitleControllers[sectionIdx],
      blockDescriptionControllers[sectionIdx],
      blockImageControllers[sectionIdx],
      blockImageShapeControllers[sectionIdx],
      blockImageStrokeWidthControllers[sectionIdx],
      blockImageStrokeColorControllers[sectionIdx],
      blockImages[sectionIdx],
      blockImageBytes[sectionIdx],
      blockImageFileNames[sectionIdx],
      blockImageTypes[sectionIdx],
      blockIconControllers[sectionIdx],
      blockLabelControllers[sectionIdx],
      blockIconImages[sectionIdx],
      blockIconBytes[sectionIdx],
      blockIconFileNames[sectionIdx],
      blockIconTypes[sectionIdx],
      blockImagePositionControllers[sectionIdx], // ← NEW
    ]) {
      list.removeAt(blockIdx);
    }

    sections.refresh();
  }

  Future<void> save({required BuildContext context}) async {
    if (!formKey.currentState!.validate()) return;
    if (isSaving.value) return;

    isSaving.value = true;
    try {
      // BANNER (PNG/JPG only)
      String headerUrl = headerImageController.value;
      if (headerImage.value != null) {
        headerUrl = await _uploadImage(headerImage.value!, 'header');
      }

      // SECTIONS & BLOCKS
      for (int i = 0; i < sections.length; i++) {
        sections[i].sectionTitle = sectionTitleControllers[i].text;
        sections[i].sectionSubtitle = sectionSubtitleControllers[i].text;
        sections[i].sectionDescription = sectionDescriptionControllers[i].text;
        sections[i].sectionBackgroundColor = sectionBackgroundColorControllers[i].text;
        sections[i].sectionStrokeColor = sectionStrokeColorControllers[i].text;
        sections[i].sectionStrokeWidth = double.tryParse(sectionStrokeWidthControllers[i].text);
        sections[i].sectionType = sectionTypeControllers[i].text;

        final blocks = sections[i].blocks ?? [];
        for (int j = 0; j < blocks.length; j++) {
          blocks[j].title = blockTitleControllers[i][j].text;
          blocks[j].description = blockDescriptionControllers[i][j].text;
          blocks[j].label = blockLabelControllers[i][j].text;
          blocks[j].imageShape = blockImageShapeControllers[i][j].text;
          blocks[j].imageStrokeWidth = double.tryParse(blockImageStrokeWidthControllers[i][j].text);
          blocks[j].imageStrokeColor = blockImageStrokeColorControllers[i][j].text;

          // ── NEW: image position ─────────────────────────────────────
          blocks[j].imagePosition = BlockItem.imagePositionFromString(blockImagePositionControllers[i][j].text);

          // MAIN IMAGE
          if (blockImages[i][j].value != null && !kIsWeb) {
            blocks[j].image = await _uploadImage(blockImages[i][j].value!, 'section_${i}_block_${j}_img');
            blocks[j].imageType = MediaType.image;
          } else if (blockImageBytes[i][j].value != null) {
            final bytes = blockImageBytes[i][j].value!;
            final name = blockImageFileNames[i][j].value!;
            blocks[j].image = await _uploadBytes(bytes, name, 'section_${i}_block_${j}_img');
            blocks[j].imageType = name.toLowerCase().endsWith('.svg') ? MediaType.svg : MediaType.image;
          } else {
            blocks[j].image = blockImageControllers[i][j].text;
            blocks[j].imageType = blockImageTypes[i][j].value;
          }

          // ICON
          if (sectionTypeControllers[i].text == SectionType.flyer || sectionTypeControllers[i].text == SectionType.featureTab) {
            if (blockIconImages[i][j].value != null && !kIsWeb) {
              blocks[j].icon = await _uploadImage(blockIconImages[i][j].value!, 'section_${i}_block_${j}_icon');
              blocks[j].iconType = MediaType.image;
            } else if (blockIconBytes[i][j].value != null) {
              final bytes = blockIconBytes[i][j].value!;
              final name = blockIconFileNames[i][j].value!;
              blocks[j].icon = await _uploadBytes(bytes, name, 'section_${i}_block_${j}_icon');
              blocks[j].iconType = name.toLowerCase().endsWith('.svg') ? MediaType.svg : MediaType.image;
            } else {
              blocks[j].icon = blockIconControllers[i][j].text;
              blocks[j].iconType = blockIconTypes[i][j].value;
            }
          }
        }
        sections[i].blocks = blocks;
      }

      final payload = {
        'header_image': headerUrl,
        'sections': sections.map((s) => s.toFirestore()).toList(),
      };

      await dbRefs.frontendSettingsRef.doc('about_page').set(payload, SetOptions(merge: true));
      AppSnackbar.success(context, AppHelper.translate('settings_saved'));
    } catch (e) {
      debugPrint('Save error: $e');
      AppSnackbar.error(context, AppHelper.translate('error_saving_settings'));
    } finally {
      isSaving.value = false;
    }
  }

  Future<String> _uploadImage(XFile file, String type) async {
    final name = '${DateTime.now().millisecondsSinceEpoch}_$type.jpg';
    final path = 'frontend_settings/$name';
    final task = await StorageService.uploadFile(file: file, path: path, contentType: 'image/jpeg');
    return task != null ? await task.ref.getDownloadURL() : '';
  }

  Future<String> _uploadBytes(Uint8List bytes, String fileName, String type) async {
    final ext = fileName.split('.').last.toLowerCase();
    final path = 'frontend_settings/${DateTime.now().millisecondsSinceEpoch}_$type.$ext';
    final ref = FirebaseStorage.instance.ref(path);
    final metadata = SettableMetadata(contentType: AppHelper.getContentTypeFromExtension(ext));
    final task = await ref.putData(bytes, metadata);
    return await task.ref.getDownloadURL();
  }

  @override
  void onClose() {
    _settingSubscription?.cancel();
    super.onClose();
  }
}
