import 'package:material_ui/material_ui.dart';

import '../text_style.dart';

class MainButton extends StatelessWidget {
  const MainButton({
    super.key,
    required this.title,
    required this.tapEvent,
    required this.color,
  });

  final String title;
  final GestureTapCallback tapEvent;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: TextButton(
        onPressed: tapEvent,
        style: ButtonStyle(backgroundColor: WidgetStateProperty.all<Color>(color), padding: WidgetStateProperty.all(EdgeInsets.symmetric(horizontal: 20, vertical: 15))),
        child: Text(
          title,
          style: body(color: Colors.white),
        ),
      ),
    );
  }
}
