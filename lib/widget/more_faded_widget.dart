import 'dart:async';

import 'package:material_ui/material_ui.dart';

class MoreFadedWidget extends StatefulWidget {
  final Widget child;
  final bool expandable;
  final double? maxHeight;
  const MoreFadedWidget({super.key, required this.child, this.maxHeight, this.expandable = true});

  @override
  State<MoreFadedWidget> createState() => _MoreFadedCardState();
}

class _MoreFadedCardState extends State<MoreFadedWidget> {
  final StreamController<Size> _sizeController = StreamController<Size>();
  double? constraintHeight;

  @override
  void initState() {
    constraintHeight = widget.maxHeight;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _calculateWidgetSize();
    });
    super.initState();
  }

  void _calculateWidgetSize() {
    final RenderBox renderBox = context.findRenderObject() as RenderBox;
    _sizeController.add(renderBox.size);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.expandable ? () => setState(() => constraintHeight = constraintHeight == null ? widget.maxHeight : null) : null,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: constraintHeight ?? double.infinity),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SizedBox(
              child: StreamBuilder<Size>(
                stream: _sizeController.stream,
                builder: (_, AsyncSnapshot<Size> snapshot) {
                  bool hasShader = false;
                  if (constraintHeight != null) {
                    hasShader = snapshot.hasData && snapshot.data != null && snapshot.data!.height >= constraintHeight!;
                  }
                  return ShaderMask(
                    shaderCallback: (rect) {
                      return LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.black, Colors.black, hasShader ? Colors.transparent : Colors.black],
                      ).createShader(rect);
                    },
                    blendMode: BlendMode.dstIn,
                    child: widget.child,
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
