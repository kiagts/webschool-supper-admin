import 'dart:math';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'drawing_controller.dart';
import 'helper/ex_value_builder.dart';
import 'helper/get_size.dart';
import 'paint_contents/circle.dart';
import 'paint_contents/eraser.dart';
import 'paint_contents/rectangle.dart';
import 'paint_contents/simple_line.dart';
import 'paint_contents/smooth_line.dart';
import 'paint_contents/straight_line.dart';
import 'painter.dart';

/// Default tools builder
typedef DefaultToolsBuilder = List<DefToolItem> Function(
  Type currType,
  DrawingController controller,
);

class DrawingBoard extends StatefulWidget {
  const DrawingBoard({
    super.key,
    required this.background,
    this.controller,
    this.showDefaultActions = false,
    this.showDefaultTools = false,
    this.onPointerDown,
    this.onPointerMove,
    this.onPointerUp,
    this.clipBehavior = Clip.antiAlias,
    this.defaultToolsBuilder,
    this.boardClipBehavior = Clip.hardEdge,
    this.panAxis = PanAxis.free,
    this.boardBoundaryMargin,
    this.boardConstrained = false,
    this.maxScale = 20,
    this.minScale = 0.2,
    this.boardPanEnabled = true,
    this.boardScaleEnabled = true,
    this.boardScaleFactor = 200.0,
    this.onInteractionEnd,
    this.onInteractionStart,
    this.onInteractionUpdate,
    this.transformationController,
    this.alignment = Alignment.center,
  });

  final Widget background;
  final DrawingController? controller;
  final bool showDefaultActions;
  final bool showDefaultTools;
  final Function(PointerDownEvent)? onPointerDown;
  final Function(PointerMoveEvent)? onPointerMove;
  final Function(PointerUpEvent)? onPointerUp;
  final Clip clipBehavior;
  final DefaultToolsBuilder? defaultToolsBuilder;
  final Clip boardClipBehavior;
  final PanAxis panAxis;
  final EdgeInsets? boardBoundaryMargin;
  final bool boardConstrained;
  final double maxScale;
  final double minScale;
  final void Function(ScaleEndDetails)? onInteractionEnd;
  final void Function(ScaleStartDetails)? onInteractionStart;
  final void Function(ScaleUpdateDetails)? onInteractionUpdate;
  final bool boardPanEnabled;
  final bool boardScaleEnabled;
  final double boardScaleFactor;
  final TransformationController? transformationController;
  final AlignmentGeometry alignment;

  static List<DefToolItem> defaultTools(Type currType, DrawingController controller) {
    return <DefToolItem>[
      DefToolItem(isActive: currType == SimpleLine, icon: Icons.edit, onTap: controller.isBoardEnable ? () => controller.setPaintContent(SimpleLine()) : null),
      DefToolItem(isActive: currType == SmoothLine, icon: Icons.brush, onTap: controller.isBoardEnable ? () => controller.setPaintContent(SmoothLine()) : null),
      DefToolItem(isActive: currType == StraightLine, icon: Icons.show_chart, onTap: controller.isBoardEnable ? () => controller.setPaintContent(StraightLine()) : null),
      DefToolItem(isActive: currType == Rectangle, icon: CupertinoIcons.stop, onTap: controller.isBoardEnable ? () => controller.setPaintContent(Rectangle()) : null),
      DefToolItem(isActive: currType == Circle, icon: CupertinoIcons.circle, onTap: controller.isBoardEnable ? () => controller.setPaintContent(Circle()) : null),
      DefToolItem(isActive: currType == Eraser, icon: CupertinoIcons.bandage, onTap: controller.isBoardEnable ? () => controller.setPaintContent(Eraser()) : null),
    ];
  }

  static Widget buildDefaultActions(DrawingController controller, VoidCallback centerCallback) {
    return _DrawingBoardState.buildDefaultActions(controller, centerCallback);
  }

  static Widget buildDefaultTools(DrawingController controller, {DefaultToolsBuilder? defaultToolsBuilder, Axis axis = Axis.horizontal}) {
    return _DrawingBoardState.buildDefaultTools(controller, defaultToolsBuilder: defaultToolsBuilder, axis: axis);
  }

  @override
  State<DrawingBoard> createState() => _DrawingBoardState();
}

class _DrawingBoardState extends State<DrawingBoard> {
  late final DrawingController _controller;
  late final TransformationController _transformationController;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? DrawingController();
    _transformationController = widget.transformationController ?? TransformationController();

    // Listen to drawConfig changes to center and scale when size becomes available
    _controller.drawConfig.addListener(() {
      if (!_isInitialized && _controller.drawConfig.value.size != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _centerAndFitContent();
        });
      }
    });
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _controller.dispose();
    }
    if (widget.transformationController == null) {
      _transformationController.dispose();
    }
    super.dispose();
  }

  void _centerAndFitContent() {
    final Size viewportSize = MediaQuery.of(context).size;
    final Size? boardSize = _controller.drawConfig.value.size;

    if (boardSize == null) {
      if (kDebugMode) {
        print('Board size not available yet, waiting for size update');
      }
      return;
    }

    // Adjust viewport height for action buttons and toolbar
    double adjustedHeight = viewportSize.height;
    if (widget.showDefaultActions) adjustedHeight -= 90; // Height of action buttons
    if (widget.showDefaultTools) adjustedHeight -= 90; // Height of toolbar
    final Size adjustedViewport = Size(viewportSize.width, adjustedHeight);

    // Calculate scale to fit if board exceeds viewport
    double scale = 1.0;
    if (boardSize.width > adjustedViewport.width || boardSize.height > adjustedViewport.height) {
      final double scaleX = adjustedViewport.width / boardSize.width;
      final double scaleY = adjustedViewport.height / boardSize.height;
      scale = min(scaleX, scaleY); // Use the smaller scale to fit both dimensions
    }

    // Calculate offsets to center the scaled board
    final double scaledWidth = boardSize.width * scale;
    final double scaledHeight = boardSize.height * scale;
    final double offsetX = (adjustedViewport.width - scaledWidth) / 2;
    final double offsetY = (adjustedViewport.height - scaledHeight) / 2;

    // Apply scale and translation
    _transformationController.value = Matrix4.identity()
      ..scale(scale)
      ..translate(offsetX / scale, offsetY / scale); // Translate in pre-scaled coordinates

    _isInitialized = true;

    if (kDebugMode) {
      print('Centered and scaled content: viewport=$viewportSize, adjustedHeight=$adjustedHeight, board=$boardSize, scale=$scale, offset=($offsetX, $offsetY)');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        Widget content = Stack(
          children: [
            InteractiveViewer(
              maxScale: widget.maxScale,
              minScale: widget.minScale,
              boundaryMargin: widget.boardBoundaryMargin ?? EdgeInsets.all(MediaQuery.of(context).size.width),
              clipBehavior: widget.boardClipBehavior,
              panAxis: widget.panAxis,
              constrained: widget.boardConstrained,
              onInteractionStart: widget.onInteractionStart,
              onInteractionUpdate: widget.onInteractionUpdate,
              onInteractionEnd: widget.onInteractionEnd,
              scaleFactor: widget.boardScaleFactor,
              panEnabled: widget.boardPanEnabled,
              scaleEnabled: widget.boardScaleEnabled,
              transformationController: _transformationController,
              child: _buildBoard,
            ),
            Positioned(
              bottom: 0, // Adjust this value to position above toolbars if needed
              left: 0,
              right: 0,
              child: Center(
                child: FloatingActionButton(
                  onPressed: _centerAndFitContent,
                  mini: true,
                  child: const Icon(Icons.center_focus_strong_outlined),
                ),
              ),
            ),
          ],
        );

        if (widget.showDefaultActions || widget.showDefaultTools) {
          content = Column(
            children: <Widget>[
              Expanded(child: content),
              if (widget.showDefaultActions) buildDefaultActions(_controller, _centerAndFitContent),
              if (widget.showDefaultTools) buildDefaultTools(_controller, defaultToolsBuilder: widget.defaultToolsBuilder),
            ],
          );
        }

        return Listener(
          onPointerDown: (PointerDownEvent pde) => _controller.addFingerCount(pde.localPosition),
          onPointerUp: (PointerUpEvent pue) => _controller.reduceFingerCount(pue.localPosition),
          onPointerCancel: (PointerCancelEvent pce) => _controller.reduceFingerCount(pce.localPosition),
          child: content,
        );
      },
    );
  }

  Widget get _buildBoard {
    return RepaintBoundary(
      key: _controller.painterKey,
      child: ExValueBuilder<DrawConfig>(
        valueListenable: _controller.drawConfig,
        shouldRebuild: (DrawConfig p, DrawConfig n) => p.angle != n.angle || p.size != n.size,
        builder: (_, DrawConfig dc, Widget? child) {
          Widget c = child!;
          if (dc.size != null) {
            final bool isHorizontal = dc.angle.toDouble() % 2 == 0;
            final double max = dc.size!.longestSide;
            if (!isHorizontal) {
              c = SizedBox(width: max, height: max, child: c);
            }
          }
          return Transform.rotate(angle: dc.angle * pi / 2, child: c);
        },
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[_buildImage, _buildPainter],
        ),
      ),
    );
  }

  Widget get _buildImage => GetSize(
        onChange: (Size? size) => _controller.setBoardSize(size),
        child: widget.background,
      );

  Widget get _buildPainter {
    return ExValueBuilder<DrawConfig>(
      valueListenable: _controller.drawConfig,
      shouldRebuild: (DrawConfig p, DrawConfig n) => p.size != n.size,
      builder: (_, DrawConfig dc, Widget? child) {
        return SizedBox(
          width: dc.size?.width,
          height: dc.size?.height,
          child: child,
        );
      },
      child: Painter(
        drawingController: _controller,
        onPointerDown: _controller.isBoardEnable ? widget.onPointerDown : null,
        onPointerMove: _controller.isBoardEnable ? widget.onPointerMove : null,
        onPointerUp: _controller.isBoardEnable ? widget.onPointerUp : null,
      ),
    );
  }

  static Widget buildDefaultActions(DrawingController controller, VoidCallback centerCallback) {
    return Container(
      color: Colors.white,
      alignment: Alignment.center,
      width: double.infinity,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.zero,
        child: Row(
          children: <Widget>[
            ValueListenableBuilder<DrawConfig>(
              valueListenable: controller.drawConfig,
              builder: (context, config, _) {
                return SizedBox(
                  height: 24,
                  width: 160,
                  child: Slider(
                    value: config.strokeWidth,
                    max: 50,
                    min: 1,
                    onChanged: controller.isBoardEnable ? (double v) => controller.setStyle(strokeWidth: v) : null,
                  ),
                );
              },
            ),
            IconButton(
              icon: Icon(
                CupertinoIcons.arrow_turn_up_left,
                color: controller.canUndo() ? null : Colors.grey,
              ),
              onPressed: controller.isBoardEnable && controller.canUndo() ? () => controller.undo() : null,
            ),
            IconButton(
              icon: Icon(
                CupertinoIcons.arrow_turn_up_right,
                color: controller.canRedo() ? null : Colors.grey,
              ),
              onPressed: controller.isBoardEnable && controller.canRedo() ? () => controller.redo() : null,
            ),
            IconButton(
              icon: const Icon(CupertinoIcons.rotate_right),
              onPressed: () => controller.turn(),
            ),
            IconButton(
              icon: const Icon(CupertinoIcons.trash),
              onPressed: controller.isBoardEnable ? () => controller.clear() : null,
            ),
          ],
        ),
      ),
    );
  }

  static Widget buildDefaultTools(
    DrawingController controller, {
    DefaultToolsBuilder? defaultToolsBuilder,
    Axis axis = Axis.horizontal,
  }) {
    return Container(
      color: Colors.white,
      width: double.infinity,
      alignment: Alignment.center,
      child: SingleChildScrollView(
        scrollDirection: axis,
        padding: EdgeInsets.zero,
        child: ExValueBuilder<DrawConfig>(
          valueListenable: controller.drawConfig,
          shouldRebuild: (DrawConfig p, DrawConfig n) => p.contentType != n.contentType,
          builder: (_, DrawConfig dc, _) {
            final Type currType = dc.contentType;
            final List<Widget> children = (defaultToolsBuilder?.call(currType, controller) ?? DrawingBoard.defaultTools(currType, controller)).map((DefToolItem item) => _DefToolItemWidget(item: item, controller: controller)).toList();

            return axis == Axis.horizontal ? Row(children: children) : Column(children: children);
          },
        ),
      ),
    );
  }
}

class DefToolItem {
  DefToolItem({
    required this.icon,
    required this.isActive,
    this.onTap,
    this.color,
    this.activeColor = Colors.blue,
    this.iconSize,
  });

  final Function()? onTap;
  final bool isActive;
  final IconData icon;
  final double? iconSize;
  final Color? color;
  final Color activeColor;
}

class _DefToolItemWidget extends StatelessWidget {
  const _DefToolItemWidget({required this.item, required this.controller});

  final DefToolItem item;
  final DrawingController controller;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: item.onTap,
      icon: Icon(
        item.icon,
        color: !controller.isBoardEnable
            ? Colors.grey
            : item.isActive
                ? item.activeColor
                : item.color,
        size: item.iconSize,
      ),
    );
  }
}
