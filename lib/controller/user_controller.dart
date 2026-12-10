import 'dart:async';
import 'package:easy_localization/easy_localization.dart';
import 'package:elegant_notification/elegant_notification.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:teraschool/helper/helper.dart';
import 'package:teraschool/model/model.dart';
import 'package:teraschool/routes/url.dart';
import 'package:teraschool/utility/utility.dart';

import '../reference/firebase_reference.dart';
import '../routes/go_routes_config.dart';
import '../service/service.dart';

class UserController extends GetxController {
  final isLoading = false.obs;
  final userData = Rxn<UserModel>();
  final selectedStudent = Rxn<UserModel>();
  final auth = FirebaseAuth.instance;
  final navigationService = NavigationService(AppNavigation.router);
  final dbRefs = Get.find<FirestoreReferences>();
  StreamSubscription? _userSubscription; // To manage the real-time listener

  @override
  void onClose() {
    _userSubscription?.cancel(); // Clean up the listener when controller is disposed
    super.onClose();
  }

  Future<void> initData() async {
    isLoading.value = true;
    final currentUser = auth.currentUser;

    if (currentUser == null) {
      _clearUserData();
      return;
    }

    try {
      // Initial fetch of user data
      final doc = await dbRefs.userRef.doc(currentUser.uid).get();
      if (!doc.exists) {
        await logOut();
        return;
      }

      userData.value = UserModel.fromFirestore(doc);

      // Set up real-time listener
      _userSubscription = dbRefs.userRef.doc(currentUser.uid).snapshots().listen(
        (snapshot) {
          if (snapshot.exists) {
            userData.value = UserModel.fromFirestore(snapshot);
          } else {
            logOut(); // Log out if document no longer exists
          }
        },
        onError: (error) {
          debugPrint("Error listening to user data: $error");
          logOut(); // Handle error by logging out
        },
      );
    } catch (_) {
      await logOut();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> login({
    required BuildContext context,
    required String email,
    required String password,
  }) async {
    if (!adminEmail.contains(email.trim().toLowerCase())) {
      _showErrorNotification(context, 'Email not exist');
      return;
    }

    isLoading.value = true;
    try {
      final userCredential = await auth.signInWithEmailAndPassword(
        email: email.trim().toLowerCase(),
        password: password,
      );

      final userDoc = await dbRefs.userRef.doc(userCredential.user!.uid).get();
      if (!userDoc.exists) {
        await logOut();
        throw "User not found in Firestore";
      }

      userData.value = UserModel.fromFirestore(userDoc);

      // Set up real-time listener after login
      _userSubscription?.cancel(); // Cancel any existing subscription
      _userSubscription = dbRefs.userRef.doc(userCredential.user!.uid).snapshots().listen(
        (snapshot) {
          if (snapshot.exists) {
            userData.value = UserModel.fromFirestore(snapshot);
          } else {
            logOut();
          }
        },
        onError: (error) {
          debugPrint("Error listening to user data: $error");
          logOut();
        },
      );

      if (context.mounted) navigationService.replaceTo(Url.admin);
    } catch (error) {
      if (context.mounted) _showErrorNotification(context, error.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logOut() async {
    isLoading.value = true;
    try {
      await auth.signOut();
      _userSubscription?.cancel(); // Cancel the listener on logout
      _clearUserData();
      navigationService.replaceTo(Url.loginUrl);
    } catch (e) {
      debugPrint("Logout error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  void _clearUserData() {
    userData.value = null;
    selectedStudent.value = null;
    isLoading.value = false;
  }

  void _showErrorNotification(BuildContext context, String message) {
    if (context.mounted) {
      ElegantNotification(
        title: Text(tr('login_failed').toSentenceCase()),
        description: Text(message),
        icon: const Icon(Icons.error, color: Colors.red),
        progressIndicatorColor: Colors.red,
        width: Responsive.isDesktop(context) ? 500 : null,
      ).show(context);
    }
  }
}
