import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

class FirestoreReferences extends GetxController {
  static FirestoreReferences get instance => Get.find<FirestoreReferences>();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Collection references
  CollectionReference get userRef => _firestore.collection('users');
  CollectionReference get userFcmTokenRef => _firestore.collection('user_fcm_token');
  CollectionReference get settingRef => _firestore.collection('setting');
  CollectionReference get frontendSettingsRef => _firestore.collection('frontend_setting');
  CollectionReference get featureModuleRef => _firestore.collection('feature_module');
  CollectionReference get userTokenRef => _firestore.collection('user_token');
  CollectionReference get packageRef => _firestore.collection('package');
  CollectionReference get agencyRef => _firestore.collection('agency');
  CollectionReference get schoolRef => _firestore.collection('school');
  CollectionReference get schoolRegistrationRef => _firestore.collection('school_registrations');
  CollectionReference get notificationRef => _firestore.collection('notification');
  CollectionReference get articlesRef => _firestore.collection('article');

  CollectionReference get forumTopicRef => _firestore.collection('forum_topics');
  CollectionReference get forumPostsRef => _firestore.collection('forum_posts');
  CollectionReference get forumAnswersRef => _firestore.collection('forum_answers');
  CollectionReference get forumCommentsRef => _firestore.collection('forum_comments');
  CollectionReference get tagsRef => _firestore.collection('tags');
  CollectionReference get tagMetricsRef => _firestore.collection('tag_metrics');

  CollectionReference get questionRef => _firestore.collection('question');
  CollectionReference get questionGroupRef => _firestore.collection('question_group');

  // Public Content References
  CollectionReference get competitionRef => _firestore.collection('competitions');
  CollectionReference competitionStageRef(String competitionId) {
    return _firestore.collection('competitions').doc(competitionId).collection('stages');
  }

  CollectionReference stageRoomRef(String competitionId, String stageId) {
    return _firestore.collection('competitions').doc(competitionId).collection('stages').doc(stageId).collection('rooms');
  }

  CollectionReference competitionVoucherRef(String competitionId) {
    return _firestore.collection('competitions').doc(competitionId).collection('vouchers');
  }

  CollectionReference get courseRef => _firestore.collection('courses');
  CollectionReference courseSectionRef(String courseId) => courseRef.doc(courseId).collection('sections');

  CollectionReference courseLessonRef(String courseId) => courseRef.doc(courseId).collection('lessons');

  CollectionReference get ebookRef => _firestore.collection('ebooks');
  CollectionReference get ebookCategoryRef => _firestore.collection('ebook_categories');

  // Addon Lab & Game (dibaca aplikasi Skulhub)
  CollectionReference get addonRef => _firestore.collection('addons');
  CollectionReference addonModuleRef(String addonId) => addonRef.doc(addonId).collection('modules');
  CollectionReference addonAssetRef(String addonId) => addonRef.doc(addonId).collection('assets');
  CollectionReference addonReleaseRef(String addonId) => addonRef.doc(addonId).collection('releases');
  CollectionReference get userAddonRef => _firestore.collection('user_addons');
  DocumentReference get addonSettingRef => settingRef.doc('addon_settings');

  CollectionReference get examRef => _firestore.collection('exams');

  // Global Finance & Subscriptions (dibaca bersama aplikasi Skulhub)
  CollectionReference get globalTransactionsRef => _firestore.collection('global_transactions');
  CollectionReference get globalUserSubscriptionsRef => _firestore.collection('user_subscriptions');
}
