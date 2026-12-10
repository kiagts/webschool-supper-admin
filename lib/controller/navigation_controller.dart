import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

class NavigationController extends GetxController {
  final switchingPage = RxBool(false);

  void navigateTo({required String url, required BuildContext context}) {
    switchingPage.value = true;
    context.go(url);
    Future.delayed(const Duration(milliseconds: 600)).then((value) => switchingPage.value = false);
  }
}
