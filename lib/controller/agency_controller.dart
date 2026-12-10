import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

import '../model/agency/agency_model.dart';

class AgencyController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  var agencies = <AgencyModel>[].obs;
  var isLoading = false.obs;
  var error = false.obs;

  Future<void> fetchAgencies() async {
    try {
      isLoading(true);
      QuerySnapshot querySnapshot = await _firestore.collection('agency').orderBy('name').get();
      agencies.value = querySnapshot.docs.map((doc) => AgencyModel.fromFirestore(doc)).toList();
    } catch (e) {
      error(true);
    } finally {
      error(false);
      isLoading(false);

      print(agencies.length);
    }
  }

  @override
  void onReady() {
    super.onReady();
    fetchAgencies(); // Fetch data after UI is ready
  }
}
