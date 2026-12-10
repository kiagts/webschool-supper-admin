import 'package:easy_localization/easy_localization.dart';
import 'package:elegant_notification/elegant_notification.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teraschool/helper/helper.dart';
import 'package:teraschool/utility/utility.dart';

class SnackBarWidget {
  SnackBarWidget._();

  static void successSnackbar({required BuildContext context, required String message, int? millisecond}) {
    final snackBar = SnackBar(
      content: Center(child: Text(message)),
      backgroundColor: Colors.green,
      duration: Duration(milliseconds: millisecond ?? 1500),
    );
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  static void errorSnackbar({required BuildContext context, required String message, int? millisecond}) {
    return ElegantNotification(
      title: Text(tr('error').toSentenceCase()),
      description: Text(message.toSentenceCase()),
      icon: const Icon(Icons.error, color: Colors.red),
      progressIndicatorColor: Colors.red,
      width: Responsive.isDesktop(context) ? 500 : null,
    ).show(context);
  }

  static void defaultSnackbar({required BuildContext context, required String message, int? millisecond}) {
    final snackBar = SnackBar(
      content: Center(child: Text(message)),
      duration: Duration(milliseconds: millisecond ?? 1500),
    );
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }
}
