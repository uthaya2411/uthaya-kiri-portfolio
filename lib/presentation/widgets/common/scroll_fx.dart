import 'dart:ui';
import 'package:flutter/material.dart';

/// 60fps GPU-composited scroll animation wrapper (Transform + Opacity inside
/// RepaintBoundary, avoiding expensive per-frame blur shader re-allocations).
class ScrollMotionFX extends StatefulWidget {
  const ScrollMotionFX({
    super.key,
    required this.scrollListenable,
    required this.child,
    this.reducedMotion = false,
    this.recorderProgress,
    this.startViewportFraction = 0.95,
    this.endViewportFraction = 0.35,
    this.beginOffset = const Offset(0, 36),
    this.beginScale = 0.94,
    this.beginRotateZ = 0.0,
    this.beginRotateX = 0.0,
    this.beginOpacity = 0.15,
    this.curve = Curves.easeOutCubic,
  });

  final Listenable scrollListenable;
  final Widget child;
  final bool reducedMotion;
  final double? recorderProgress;
  final double startViewportFraction;
  final double endViewportFraction;
  final Offset beginOffset;
  final double beginScale;
  final double beginRotateZ;
  final double beginRotateX;
  final double beginOpacity;
  final Curve curve;

  @override
  State<ScrollMotionFX> createState() => _ScrollMotionFXState();
}

class _ScrollMotionFXState extends State<ScrollMotionFX> {
  final GlobalKey _targetKey = GlobalKey();
  final ValueNotifier<int> _layoutTick = ValueNotifier<int>(0);
  double _lastProgress = 0.0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _layoutTick.value++;
    });
  }

  @override
  void dispose() {
    _layoutTick.dispose();
    super.dispose();
  }

  double _computeProgress(BuildContext context) {
    if (widget.reducedMotion) return 1.0;
    if (widget.recorderProgress != null) {
      return widget.curve.transform(widget.recorderProgress!.clamp(0.0, 1.0));
    }

    final renderObj = _targetKey.currentContext?.findRenderObject();
    if (renderObj is! RenderBox || !renderObj.hasSize) {
      return _lastProgress;
    }

    final viewportHeight = MediaQuery.sizeOf(context).height;
    if (viewportHeight <= 0) return 1.0;

    final topY = renderObj.localToGlobal(Offset.zero).dy;
    final startY = viewportHeight * widget.startViewportFraction;
    final endY = viewportHeight * widget.endViewportFraction;
    final span = (startY - endY).abs().clamp(1.0, double.infinity);

    final raw = ((startY - topY) / span).clamp(0.0, 1.0);
    _lastProgress = widget.curve.transform(raw);
    return _lastProgress;
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      key: _targetKey,
      child: AnimatedBuilder(
        animation: Listenable.merge([widget.scrollListenable, _layoutTick]),
        builder: (context, child) {
          final t = _computeProgress(context);
          if (t >= 0.999) {
            return child!;
          }

          final dx = lerpDouble(widget.beginOffset.dx, 0.0, t)!;
          final dy = lerpDouble(widget.beginOffset.dy, 0.0, t)!;
          final scale = lerpDouble(widget.beginScale, 1.0, t)!;
          final rotZ = lerpDouble(widget.beginRotateZ, 0.0, t)!;
          final rotX = lerpDouble(widget.beginRotateX, 0.0, t)!;
          final opacity =
              lerpDouble(widget.beginOpacity, 1.0, t)!.clamp(0.0, 1.0);

          final matrix = Matrix4.identity()
            ..setEntry(3, 2, 0.0012)
            ..translateByDouble(dx, dy, 0.0, 1.0)
            ..rotateX(rotX)
            ..rotateZ(rotZ)
            ..scaleByDouble(scale, scale, 1.0, 1.0);

          return Transform(
            alignment: Alignment.center,
            transform: matrix,
            child: opacity >= 0.999
                ? child
                : FadeTransition(
                    opacity: AlwaysStoppedAnimation<double>(opacity),
                    child: child,
                  ),
          );
        },
        child: widget.child,
      ),
    );
  }
}
