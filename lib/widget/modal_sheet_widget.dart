import 'package:material_ui/material_ui.dart';

Future<void> showModalBottom({required BuildContext context, required Widget child, bool isDismissible = true}) {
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
    useRootNavigator: true,
    backgroundColor: Colors.transparent,
    isDismissible: isDismissible,
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.only(topLeft: Radius.circular(30.0), topRight: Radius.circular(30.0)),
    ),
    builder: (context) => makeDismissible(
      child: Padding(
        padding: MediaQuery.of(context).viewInsets,
        child: child,
      ),
    ),
  );
}
