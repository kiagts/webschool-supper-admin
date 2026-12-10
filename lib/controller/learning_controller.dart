import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

class LearningController extends GetxController {
  final parentController = ScrollController();

  @override
  void onClose() {
    parentController.dispose();
    super.onClose();
  }
}
