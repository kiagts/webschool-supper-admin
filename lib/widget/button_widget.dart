import 'package:material_ui/material_ui.dart';
import 'package:teraschool/utility/utility.dart';

class SolidButtonWidget extends StatelessWidget {
  final Color? bgColor;
  final Widget child;
  final double? width;
  final double height;
  final Function()? onTap;
  final bool isLoading;
  final double borderRadius;
  const SolidButtonWidget({super.key, this.bgColor, required this.child, this.width, this.height = 40, this.onTap, this.isLoading = false, this.borderRadius = 5});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: Material(
        color: bgColor ?? primary,
        borderRadius: BorderRadius.circular(borderRadius),
        child: InkWell(
          onTap: onTap,
          splashFactory: InkRipple.splashFactory,
          customBorder: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          //splashColor: Colors.white,
          child: Container(
            alignment: Alignment.center,
            padding: const EdgeInsets.all(10),
            child: isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : child,
          ),
        ),
      ),
    );
  }
}
