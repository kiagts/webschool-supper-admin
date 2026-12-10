import 'package:get/get.dart';
import 'package:teraschool/model/model.dart';
import 'package:teraschool/reference/reference.dart';
import 'package:teraschool/service/firebase_service.dart';

class UserService {
  static final FirestoreReferences dbRefs = Get.find<FirestoreReferences>();

  /// Fetch a single user by ID using FirebaseService
  static Future<UserModel?> getUserById(String id) async {
    return FirebaseService.getItemById<UserModel>(
      collectionRef: dbRefs.userRef,
      id: id,
      fromFirestore: UserModel.fromFirestore,
    );
  }

  /// Fetch multiple users by list of IDs using FirebaseService
  static Future<List<UserModel>> getUserByListId(List listId) async {
    return FirebaseService.getItemsByListId<UserModel>(
      collectionRef: dbRefs.userRef,
      listIds: listId,
      fromFirestore: UserModel.fromFirestore,
    );
  }
}
