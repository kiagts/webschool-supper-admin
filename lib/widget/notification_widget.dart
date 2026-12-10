import 'package:easy_localization/easy_localization.dart';
import 'package:elegant_notification/elegant_notification.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teraschool/helper/helper.dart';
import 'package:teraschool/utility/utility.dart';

class NotificationWidget {
  final String title;
  final String description;
  NotificationWidget({required this.title, required this.description});

  void error(BuildContext context) {
    return ElegantNotification(
      title: Text(title.toSentenceCase()),
      description: Text(description.toSentenceCase()),
      icon: const Icon(Icons.error, color: Colors.red),
      progressIndicatorColor: Colors.red,
      width: Responsive.isDesktop(context) ? 500 : null,
    ).show(context);
  }

  void success(BuildContext context) {
    return ElegantNotification(
      title: Text(title.toSentenceCase()),
      description: Text(description.toSentenceCase()),
      icon: const Icon(Icons.check_circle, color: Colors.green),
      progressIndicatorColor: Colors.green,
      width: Responsive.isDesktop(context) ? 500 : null,
    ).show(context);
  }

  void deleteAlert({required BuildContext context, required Function() onConfirm}) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title.toTitleCase()),
          content: Text(tr(description).toSentenceCase()),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(tr('cancel').toTitleCase(), style: body()),
            ),
            TextButton(
              onPressed: () {
                onConfirm();
                Navigator.of(context).pop();
              },
              child: Text(tr('yes').toTitleCase(), style: body()),
            ),
          ],
        );
      },
    );
  }
}
