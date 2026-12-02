import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Zero-rebuild 3D perspective card driven by a ValueNotifier so pointer
/// movement updates only the Transform matrix at 60fps without rebuilding child trees.
class PerspectiveTiltCard extends StatefulWidget {
  const PerspectiveTiltCard({
    super.key,
    required this.child,
    this.maxTiltRadians = 0.08,
    this.hoverScale = 1.02,
    this.hoverLift = 6.0,
    this.reducedMotion = false,
    this.forceTilt = false,
    this.borderRadius = BorderRadius.zero,
    this.showSheen = true,
  });

  final Widget child;
  final double maxTiltRadians;
  final double hoverScale;
  final double hoverLift;
  final bool reducedMotion;
  final bool forceTilt;
  final BorderRadius borderRadius;
  final bool showSheen;

  @override
  State<PerspectiveTiltCard> createState() => _PerspectiveTiltCardState();
}

class _PerspectiveTiltCardState extends State<PerspectiveTiltCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _hoverController;
  final ValueNotifier<Offset> _pointer = ValueNotifier<Offset>(Offset.zero);
  bool _hovered = false;

  @override
  void initState() {
    super.initState();
    _hoverController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
      value: widget.forceTilt && !widget.reducedMotion ? 1.0 : 0.0,
    );
  }

  @override
  void didUpdateWidget(covariant PerspectiveTiltCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.forceTilt != oldWidget.forceTilt && !_hovered) {
      if (widget.reducedMotion) {
        _hoverController.value = 0.0;
      } else if (widget.forceTilt) {
        _hoverController.forward();
      } else {
        _hoverController.reverse();
      }
    }
  }

  @override
  void dispose() {
    _hoverController.dispose();
    _pointer.dispose();
    super.dispose();
  }

  void _onHover(PointerEvent event) {
    if (widget.reducedMotion) return;
    final boxSize = context.size;
    if (boxSize == null || boxSize.isEmpty) return;
    final nx =
        ((event.localPosition.dx / boxSize.width.clamp(1.0, double.infinity)) *
                    2 -
                1)
            .clamp(-1.0, 1.0);
    final ny =
        ((event.localPosition.dy / boxSize.height.clamp(1.0, double.infinity)) *
                    2 -
                1)
            .clamp(-1.0, 1.0);
    _pointer.value = Offset(nx, ny);
  }

  void _setHovered(bool value) {
    if (_hovered == value) return;
    _hovered = value;
    if (widget.reducedMotion) return;
    if (value || widget.forceTilt) {
      _hoverController.forward();
    } else {
      _pointer.value = Offset.zero;
      _hoverController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => _setHovered(true),
      onExit: (_) => _setHovered(false),
      onHover: _onHover,
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: Listenable.merge([_hoverController, _pointer]),
          builder: (context, child) {
            if (widget.reducedMotion) return child!;

            final t = Curves.easeOutCubic.transform(_hoverController.value);
            final p = _hovered ? _pointer.value : const Offset(0.35, -0.35);
            final rx = -p.dy * widget.maxTiltRadians * t;
            final ry = p.dx * widget.maxTiltRadians * t;
            final sc = 1.0 + (widget.hoverScale - 1.0) * t;
            final dy = -widget.hoverLift * t;

            final matrix = Matrix4.identity()
              ..setEntry(3, 2, 0.0014)
              ..translateByDouble(0.0, dy, 0.0, 1.0)
              ..rotateX(rx)
              ..rotateY(ry)
              ..scaleByDouble(sc, sc, 1.0, 1.0);

            return Transform(
              alignment: Alignment.center,
              transform: matrix,
              child: child,
            );
          },
          child: widget.child,
        ),
      ),
    );
  }
}

/// 60fps continuous 3D levitation + optional pointer Listenable parallax layer
/// isolated inside its own RepaintBoundary.
class Floating3DLayer extends StatefulWidget {
  const Floating3DLayer({
    super.key,
    required this.child,
    this.pointerListenable,
    this.activeListenable,
    this.depthFactor = 1.0,
    this.tiltStrength = 0.05,
    this.floatAmplitude = 6.0,
    this.reducedMotion = false,
  });

  final Widget child;
  final ValueListenable<Offset>? pointerListenable;
  final ValueListenable<bool>? activeListenable;
  final double depthFactor;
  final double tiltStrength;
  final double floatAmplitude;
  final bool reducedMotion;

  @override
  State<Floating3DLayer> createState() => _Floating3DLayerState();
}

class _Floating3DLayerState extends State<Floating3DLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  bool get _shouldAnimate =>
      !widget.reducedMotion && (widget.activeListenable?.value ?? true);

  void _syncTicker() {
    if (!mounted) return;
    if (_shouldAnimate) {
      if (!_controller.isAnimating) _controller.repeat();
    } else if (_controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5200),
    );
    widget.activeListenable?.addListener(_syncTicker);
    if (_shouldAnimate) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant Floating3DLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.activeListenable != widget.activeListenable) {
      oldWidget.activeListenable?.removeListener(_syncTicker);
      widget.activeListenable?.addListener(_syncTicker);
    }
    _syncTicker();
  }

  @override
  void dispose() {
    widget.activeListenable?.removeListener(_syncTicker);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.reducedMotion) return widget.child;

    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: Listenable.merge([
          _controller,
          if (widget.pointerListenable != null) widget.pointerListenable!,
        ]),
        builder: (context, child) {
          final phase = _controller.value * 2 * math.pi;
          final floatY = math.sin(phase) * widget.floatAmplitude;
          final idleRotY = math.cos(phase) * 0.020 * widget.depthFactor;
          final idleRotX = math.sin(phase * 0.8) * 0.012 * widget.depthFactor;

          final ptr = widget.pointerListenable?.value ?? Offset.zero;
          final px = ptr.dx.clamp(-1.0, 1.0);
          final py = ptr.dy.clamp(-1.0, 1.0);

          final matrix = Matrix4.identity()
            ..setEntry(3, 2, 0.0011)
            ..translateByDouble(
              px * 10.0 * widget.depthFactor,
              floatY + py * 7.0 * widget.depthFactor,
              0.0,
              1.0,
            )
            ..rotateX(-py * widget.tiltStrength + idleRotX)
            ..rotateY(px * widget.tiltStrength + idleRotY);

          return Transform(
            alignment: Alignment.center,
            transform: matrix,
            child: child,
          );
        },
        child: widget.child,
      ),
    );
  }
}
