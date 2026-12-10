import 'package:material_ui/material_ui.dart';
import 'package:teraschool/utility/constant.dart';
import 'package:teraschool/utility/text_style.dart';

class AppDecoration {
  static InputDecoration customInputDecoration(BuildContext context, {String? hintText, Widget? prefixIcon, Widget? suffixIcon, String? labelText, double? borderRadius, Color? bgColor}) {
    return InputDecoration(
      hintText: hintText,
      label: labelText == null ? null : Text(labelText, style: bodyMedium(fontSize: 15)),
      hintStyle: body(fontSize: 13, color: Colors.black38),
      floatingLabelBehavior: FloatingLabelBehavior.always,
      floatingLabelStyle: bodyMedium(fontSize: 14),
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: bgColor ?? Colors.grey.shade50,
      contentPadding: const EdgeInsets.all(kSpacing),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius ?? 5),
        borderSide: BorderSide(color: Colors.grey.shade200, width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius ?? 5),
        borderSide: BorderSide(color: Colors.grey.shade200, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius ?? 5),
        borderSide: BorderSide(color: Theme.of(context).primaryColor, width: 1),
      ),
    );
  }

  static TextStyle? inputTextStyle(BuildContext context) => bodyMedium(fontSize: 13);
}
