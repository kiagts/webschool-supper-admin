import 'package:material_ui/material_ui.dart';
import 'package:teraschool/utility/utility.dart';

class CustomBadgeWidget extends StatelessWidget {
  final Color? color;
  final double? borderRadius;
  final Widget child;
  final Function()? onTap;
  const CustomBadgeWidget({super.key, this.color, this.borderRadius, required this.child, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(color: color ?? primary, borderRadius: BorderRadius.circular(borderRadius ?? 2)),
        child: child,
      ),
    );
  }
}
