import 'package:material_ui/material_ui.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart' as loading;

import '../utility/color_scheme.dart';

class LoadingAnimationWidget extends StatelessWidget {
  final double? height;
  const LoadingAnimationWidget({super.key, this.height});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: loading.LoadingAnimationWidget.bouncingBall(color: primary, size: height ?? 40),
    );
  }
}
