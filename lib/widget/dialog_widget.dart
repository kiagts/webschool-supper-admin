import 'package:material_ui/material_ui.dart';
import 'package:teraschool/utility/utility.dart';

Future<dynamic> popUpDialog({required BuildContext context, required Widget widget}) {
  return showDialog(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.grey.withOpacity(0.1),
    builder: (BuildContext context) {
      return Dialog(
        elevation: 0,
        insetPadding: const EdgeInsets.all(10),
        backgroundColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: widget,
      );
    },
  );
}

Future<void> modalDialog({
  required BuildContext context,
  required Widget widget,
  bool isDismissible = true,
}) {
  return showDialog(
    context: context,
    barrierDismissible: isDismissible,
    barrierColor: textColor.withOpacity(0.4),
    builder: (BuildContext dialogContext) {
      // Use a distinct name for clarity
      return Dialog(
        elevation: 0,
        insetPadding: EdgeInsets.symmetric(
          vertical: 10,
          horizontal: Responsive.isDesktop(context) ? 200 : 10,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: widget, // Pass the dialogContext to the widget if needed
      );
    },
  );
}

Future<void> modalBottomSheet({required BuildContext context, required Widget widget, bool isDismissible = true}) {
  Widget makeDismissible({required Widget child}) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => Navigator.of(context).pop(),
        child: GestureDetector(
          onTap: () {},
          child: child,
        ),
      );

  return showModalBottomSheet<void>(
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    isDismissible: isDismissible,
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.only(topLeft: Radius.circular(30.0), topRight: Radius.circular(30.0)),
    ),
    builder: (context) => makeDismissible(
      child: Padding(
        padding: MediaQuery.of(context).viewInsets,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: Responsive.isDesktop(context) ? 200 : 0),
          child: widget,
        ),
      ),
    ),
  );
}
