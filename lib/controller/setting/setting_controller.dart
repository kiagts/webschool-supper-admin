import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:teraschool/model/fronted/feature_module_model.dart';
import 'package:teraschool/model/setting/setting_model.dart';
import '../../reference/firebase_reference.dart';

class SettingController extends GetxController {
  // ────────────────────── Existing fields ──────────────────────
  final generalSettings = Rxn<SettingModel>();
  final homePageSettings = Rxn<Map<String, dynamic>>();
  final featurePageSettings = Rxn<Map<String, dynamic>>();
  final aboutPageSettings = Rxn<Map<String, dynamic>>();
  final contactPageSettings = Rxn<Map<String, dynamic>>();

  final FirestoreReferences _dbRefs = Get.find<FirestoreReferences>();

  StreamSubscription<DocumentSnapshot>? _settingsSubscription;
  StreamSubscription<DocumentSnapshot>? _homePageSettingsSubscription;
  StreamSubscription<DocumentSnapshot>? _featurePageSettingsSubscription;
  StreamSubscription<DocumentSnapshot>? _aboutPageSettingsSubscription;
  StreamSubscription<DocumentSnapshot>? _contactPageSettingsSubscription;

  // ────────────────────── NEW: Feature Modules ──────────────────────
  final RxList<FeatureModuleModel> featureModules = <FeatureModuleModel>[].obs;
  final RxBool featureModulesLoading = true.obs;

  // ────────────────────── Subscriptions ──────────────────────
  StreamSubscription<QuerySnapshot>? _featureModulesSubscription;

  // ────────────────────── Lifecycle ──────────────────────
  Future<void> initData() async {
    getDataAndListen();
  }

  @override
  void onClose() {
    _settingsSubscription?.cancel();
    _homePageSettingsSubscription?.cancel();
    _featurePageSettingsSubscription?.cancel();
    _aboutPageSettingsSubscription?.cancel();
    _contactPageSettingsSubscription?.cancel();
    _featureModulesSubscription?.cancel(); // ← NEW
    super.onClose();
  }

  // ────────────────────── Main loader ──────────────────────
  Future<void> getDataAndListen() async {
    try {
      // ── 1. General settings ───────────────────────
      final settingSnap = await _dbRefs.settingRef.doc('general_setting').get();
      generalSettings.value = settingSnap.exists ? SettingModel.fromFirestore(settingSnap) : null;

      _settingsSubscription?.cancel();
      _settingsSubscription = _dbRefs.settingRef
          .doc('general_setting')
          .snapshots()
          .listen(
            (s) => generalSettings.value = s.exists ? SettingModel.fromFirestore(s) : null,
            onError: (e) => debugPrint('Error listening to general settings: $e'),
          );

      // ── 2. Home page ───────────────────────
      final homeSnap = await _dbRefs.frontendSettingsRef.doc('home_page').get();
      homePageSettings.value = homeSnap.exists ? homeSnap.data() as Map<String, dynamic> : null;

      _homePageSettingsSubscription?.cancel();
      _homePageSettingsSubscription = _dbRefs.frontendSettingsRef
          .doc('home_page')
          .snapshots()
          .listen(
            (s) => homePageSettings.value = s.exists ? s.data() as Map<String, dynamic> : null,
            onError: (e) => debugPrint('Error listening to home page: $e'),
          );

      // ── 3. Feature page ───────────────────────
      final featureSnap = await _dbRefs.frontendSettingsRef.doc('feature_page').get();
      featurePageSettings.value = featureSnap.exists ? featureSnap.data() as Map<String, dynamic> : null;

      _featurePageSettingsSubscription?.cancel();
      _featurePageSettingsSubscription = _dbRefs.frontendSettingsRef
          .doc('feature_page')
          .snapshots()
          .listen(
            (s) => featurePageSettings.value = s.exists ? s.data() as Map<String, dynamic> : null,
            onError: (e) => debugPrint('Error listening to feature page: $e'),
          );

      // ── 4. About page ───────────────────────
      final aboutSnap = await _dbRefs.frontendSettingsRef.doc('about_page').get();
      aboutPageSettings.value = aboutSnap.exists ? aboutSnap.data() as Map<String, dynamic> : null;

      _aboutPageSettingsSubscription?.cancel();
      _aboutPageSettingsSubscription = _dbRefs.frontendSettingsRef
          .doc('about_page')
          .snapshots()
          .listen(
            (s) => aboutPageSettings.value = s.exists ? s.data() as Map<String, dynamic> : null,
            onError: (e) => debugPrint('Error listening to about page: $e'),
          );

      // ── 5. Contact page ───────────────────────
      final contactSnap = await _dbRefs.frontendSettingsRef.doc('contact_page').get();
      contactPageSettings.value = contactSnap.exists ? contactSnap.data() as Map<String, dynamic> : null;

      _contactPageSettingsSubscription?.cancel();
      _contactPageSettingsSubscription = _dbRefs.frontendSettingsRef
          .doc('contact_page')
          .snapshots()
          .listen(
            (s) => contactPageSettings.value = s.exists ? s.data() as Map<String, dynamic> : null,
            onError: (e) => debugPrint('Error listening to contact page: $e'),
          );

      // ── 6. Feature Modules ───────────────────────
      await _loadFeatureModules();
      _listenToFeatureModules(); // ← Now with sorting!
    } catch (e) {
      debugPrint('Error in getDataAndListen: $e');
    }
  }

  // ────────────────────── Feature Modules Loader ──────────────────────
  Future<void> _loadFeatureModules() async {
    try {
      featureModulesLoading.value = true;
      final snap = await _dbRefs.featureModuleRef.get();
      final List<FeatureModuleModel> modules = snap.docs.map((d) => FeatureModuleModel.fromFirestore(d)).toList();

      _sortFeatureModules(modules); // ← Sort here
      featureModules.assignAll(modules);
    } catch (e) {
      debugPrint('Error loading feature modules: $e');
    } finally {
      featureModulesLoading.value = false;
    }
  }

  // ────────────────────── Real-time listener (with sort!) ──────────────────────
  void _listenToFeatureModules() {
    _featureModulesSubscription?.cancel();
    _featureModulesSubscription = _dbRefs.featureModuleRef.snapshots().listen(
      (snapshot) {
        final List<FeatureModuleModel> modules = snapshot.docs.map((d) => FeatureModuleModel.fromFirestore(d)).toList();

        _sortFeatureModules(modules); // ← Sort on every update
        featureModules.assignAll(modules);
      },
      onError: (e) => debugPrint('Error listening to feature modules: $e'),
    );
  }

  // ────────────────────── Helper: Sort by order ──────────────────────
  void _sortFeatureModules(List<FeatureModuleModel> modules) {
    modules.sort((a, b) {
      final orderA = a.order ?? 999999;
      final orderB = b.order ?? 999999;
      if (orderA != orderB) return orderA.compareTo(orderB);
      return (a.title ?? '').compareTo(b.title ?? '');
    });
  }

  // ────────────────────── Public refresh ──────────────────────
  Future<void> refreshFeatureModules() => _loadFeatureModules();

  // ────────────────────── Update methods (unchanged) ──────────────────────
  Future<void> updateHomePageSettings(Map<String, dynamic> updatedSettings) async {
    await _dbRefs.frontendSettingsRef.doc('home_page').set(updatedSettings, SetOptions(merge: true));
  }

  Future<void> updateFeaturePageSettings(Map<String, dynamic> updatedSettings) async {
    await _dbRefs.frontendSettingsRef.doc('feature_page').set(updatedSettings, SetOptions(merge: true));
  }

  Future<void> updateAboutPageSettings(Map<String, dynamic> updatedSettings) async {
    await _dbRefs.frontendSettingsRef.doc('about_page').set(updatedSettings, SetOptions(merge: true));
  }

  Future<void> updateContactPageSettings(Map<String, dynamic> updatedSettings) async {
    await _dbRefs.frontendSettingsRef.doc('contact_page').set(updatedSettings, SetOptions(merge: true));
  }

  void clearSettings() {
    homePageSettings.value = null;
    featurePageSettings.value = null;
    aboutPageSettings.value = null;
    contactPageSettings.value = null;
  }
}
