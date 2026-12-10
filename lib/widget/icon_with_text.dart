import 'package:material_ui/material_ui.dart';

class IconWithText extends StatelessWidget {
  const IconWithText({super.key, required this.icon, required this.text});

  final Widget icon;
  final Widget text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        icon,
        const SizedBox(width: 10),
        Flexible(child: text),
      ],
    );
  }
}
