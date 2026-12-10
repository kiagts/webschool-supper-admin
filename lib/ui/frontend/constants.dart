import 'package:material_ui/material_ui.dart';

const kPrimaryColor = Color(0XFF3088c8);
const kSecondaryColor = Color(0XFFf69421);
const footerColor = Color(0XFFc2e3fb);
const kGrey = Color(0XFFf2f4f7);
const kGreyDark = Color(0XFFe8eaed);
const kTextColor = Color(0XFF282828);
const textColor = Color(0XFF282828);
double maxContentSize = 1300;

class MenuUrlModel {
  final String title;
  final String? url;
  final bool isActive;
  final List<MenuUrlModel> subMenu;

  MenuUrlModel({required this.title, required this.url, required this.isActive, this.subMenu = const []});
}
