import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/portfolio_tokens.dart';
import '../../viewmodels/pointer_mark_viewmodel.dart';
import '../../viewmodels/portfolio_content_viewmodel.dart';

/// Marks a dark surface region inside an otherwise light section (such as dark
/// cards in the Hero) so [PointerMarkOverlay] switches to light-ink contrast.
class PointerDarkSurfaceZone extends ConsumerStatefulWidget {
  const PointerDarkSurfaceZone({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<PointerDarkSurfaceZone> createState() =>
      _PointerDarkSurfaceZoneState();
}

class _PointerDarkSurfaceZoneState
    extends ConsumerState<PointerDarkSurfaceZone> {
  bool _inside = false;

  void _setInside(bool next) {
    if (_inside == next) return;
    _inside = next;
    if (next) {
      ref.read(pointerMarkProvider.notifier).enterDarkSubZone();
    } else {
      ref.read(pointerMarkProvider.notifier).exitDarkSubZone();
    }
  }

  @override
  void dispose() {
    if (_inside) {
      Future.microtask(() {
        try {
          ref.read(pointerMarkProvider.notifier).exitDarkSubZone();
        } catch (_) {}
      });
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      opaque: false,
      onEnter: (_) => _setInside(true),
      onExit: (_) => _setInside(false),
      child: widget.child,
    );
  }
}

/// 60fps damped mouse pointer & drag overlay + global floating action toast host.
class PointerMarkOverlay extends ConsumerStatefulWidget {
  const PointerMarkOverlay({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  ConsumerState<PointerMarkOverlay> createState() => _PointerMarkOverlayState();
}

class _PointerMarkOverlayState extends ConsumerState<PointerMarkOverlay>
    with TickerProviderStateMixin {
  late final Ticker _ticker;
  late final AnimationController _toastController;
  final ValueNotifier<int> _paintTick = ValueNotifier<int>(0);

  Offset _targetPos = Offset.zero;
  Offset _ringPos = Offset.zero;
  double _dragAnim = 0.0;
  double _visibilityAnim = 0.0;
  bool _hasPos = false;
  double _lastReportedDy = -9999.0;
  Duration _lastElapsed = Duration.zero;
  String? _toastMessage;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
    _toastController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );
  }

  @override
  void dispose() {
    _ticker.dispose();
    _toastController.dispose();
    _paintTick.dispose();
    super.dispose();
  }

  bool _isMouseLike(PointerDeviceKind kind) =>
      kind == PointerDeviceKind.mouse || kind == PointerDeviceKind.trackpad;

  void _ensureTicker() {
    if (!_ticker.isActive) {
      _lastElapsed = Duration.zero;
      _ticker.start();
    }
  }

  void _onTick(Duration elapsed) {
    if (!mounted) {
      _ticker.stop();
      return;
    }

    final dtSec = _lastElapsed == Duration.zero
        ? (1.0 / 60.0)
        : ((elapsed - _lastElapsed).inMicroseconds / 1000000.0)
            .clamp(0.001, 0.05);
    _lastElapsed = elapsed;

    final state = ref.read(pointerMarkProvider);
    final targetDrag = state.isDragging ? 1.0 : 0.0;
    final targetVis = state.visible ? 1.0 : 0.0;

    final posFactor = 1.0 - math.exp(-22.0 * dtSec);
    final animFactor = 1.0 - math.exp(-16.0 * dtSec);

    _ringPos = Offset.lerp(_ringPos, _targetPos, posFactor)!;
    _dragAnim += (targetDrag - _dragAnim) * animFactor;
    _visibilityAnim += (targetVis - _visibilityAnim) * animFactor;

    _paintTick.value++;

    final posSettled = (_ringPos - _targetPos).distance < 0.25;
    final dragSettled = (targetDrag - _dragAnim).abs() < 0.01;
    final visSettled = (targetVis - _visibilityAnim).abs() < 0.01;

    if (posSettled && dragSettled && visSettled) {
      _ringPos = _targetPos;
      _dragAnim = targetDrag;
      _visibilityAnim = targetVis;
      _paintTick.value++;
      _ticker.stop();
    }
  }

  void _onPointerHover(PointerEvent event) {
    if (!_isMouseLike(event.kind)) return;
    _targetPos = event.position;
    final firstSample = !_hasPos;
    if (!_hasPos) {
      _ringPos = _targetPos;
      _hasPos = true;
    }
    if (firstSample || (event.position.dy - _lastReportedDy).abs() >= 4.0) {
      _lastReportedDy = event.position.dy;
      ref.read(pointerMarkProvider.notifier).updateHover(event.position.dy);
    }
    _ensureTicker();
  }

  void _onPointerDown(PointerDownEvent event) {
    if (!_isMouseLike(event.kind)) return;
    _targetPos = event.position;
    if (!_hasPos) {
      _ringPos = _targetPos;
      _hasPos = true;
    }
    _lastReportedDy = event.position.dy;
    ref.read(pointerMarkProvider.notifier).startDrag(event.position.dy);
    _ensureTicker();
  }

  void _onPointerMove(PointerMoveEvent event) {
    if (!_isMouseLike(event.kind)) return;
    _targetPos = event.position;
    if (event.buttons != 0) {
      _lastReportedDy = event.position.dy;
      ref.read(pointerMarkProvider.notifier).startDrag(event.position.dy);
    } else if ((event.position.dy - _lastReportedDy).abs() >= 4.0) {
      _lastReportedDy = event.position.dy;
      ref.read(pointerMarkProvider.notifier).updateHover(event.position.dy);
    }
    _ensureTicker();
  }

  void _onPointerUpOrCancel(PointerEvent event) {
    if (!_isMouseLike(event.kind)) return;
    ref.read(pointerMarkProvider.notifier).endDrag();
    _ensureTicker();
  }

  @override
  Widget build(BuildContext context) {
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final surfaceTone = ref.watch(
      pointerMarkProvider.select((s) => s.surfaceTone),
    );

    ref.listen<int>(
      portfolioActionsProvider.select((s) => s.actionSequence),
      (_, seq) {
        if (seq <= 0) return;
        final label = ref.read(portfolioActionsProvider).lastActionLabel;
        if (label == null || label.isEmpty) return;
        _toastMessage = label;
        _toastController.forward(from: 0.0);
      },
    );

    final isCompact = PortfolioScale.isCompactNav(MediaQuery.sizeOf(context).width);
    final toastOverlay = Positioned(
      bottom: isCompact ? 84 : 24,
      right: 24,
      left: 24,
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _toastController,
          builder: (context, _) {
            final msg = _toastMessage;
            if (msg == null ||
                _toastController.status == AnimationStatus.dismissed ||
                _toastController.value >= 1.0) {
              return const SizedBox.shrink();
            }
            final v = _toastController.value;
            final opacity = v < 0.1
                ? (v / 0.1).clamp(0.0, 1.0)
                : (v > 0.85 ? ((1.0 - v) / 0.15).clamp(0.0, 1.0) : 1.0);
            final slideY = v < 0.1 ? (1.0 - v / 0.1) * 14.0 : 0.0;

            return Align(
              alignment: Alignment.bottomRight,
              child: Transform.translate(
                offset: Offset(0, slideY),
                child: Opacity(
                  opacity: opacity,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xF2080808),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: PortfolioColors.burgundyAccent.withValues(
                          alpha: 0.85,
                        ),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.5),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: PortfolioColors.burgundyAccent,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Flexible(
                          child: Text(
                            msg,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: PortfolioType.interTight(
                              size: 13,
                              weight: 600,
                              color: PortfolioColors.textLight,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );

    if (reducedMotion) {
      return Stack(
        fit: StackFit.expand,
        children: [widget.child, toastOverlay],
      );
    }

    return MouseRegion(
      opaque: false,
      onHover: _onPointerHover,
      onExit: (_) {
        ref.read(pointerMarkProvider.notifier).hide();
        _ensureTicker();
      },
      child: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: _onPointerDown,
        onPointerMove: _onPointerMove,
        onPointerUp: _onPointerUpOrCancel,
        onPointerCancel: _onPointerUpOrCancel,
        child: Stack(
          fit: StackFit.expand,
          children: [
            widget.child,
            Positioned.fill(
              child: IgnorePointer(
                child: RepaintBoundary(
                  child: AnimatedBuilder(
                    animation: _paintTick,
                    builder: (context, _) {
                      if (_visibilityAnim <= 0.01) {
                        return const SizedBox.shrink();
                      }
                      return CustomPaint(
                        painter: _PointerMarkPainter(
                          corePos: _targetPos,
                          ringPos: _ringPos,
                          dragT: _dragAnim,
                          visibility: _visibilityAnim,
                          surfaceTone: surfaceTone,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            toastOverlay,
          ],
        ),
      ),
    );
  }
}

class _PointerMarkPainter extends CustomPainter {
  const _PointerMarkPainter({
    required this.corePos,
    required this.ringPos,
    required this.dragT,
    required this.visibility,
    required this.surfaceTone,
  });

  final Offset corePos;
  final Offset ringPos;
  final double dragT;
  final double visibility;
  final PointerSurfaceTone surfaceTone;

  @override
  void paint(Canvas canvas, Size size) {
    final isLightHome = surfaceTone == PointerSurfaceTone.onLightHome;

    final ringColor =
        isLightHome ? PortfolioColors.ink : PortfolioColors.textLight;
    final coreColor =
        isLightHome ? PortfolioColors.burgundy : PortfolioColors.burgundyAccent;
    final haloColor = isLightHome
        ? Colors.white.withValues(alpha: 0.72 * visibility)
        : Colors.black.withValues(alpha: 0.55 * visibility);
    final dragFillColor = isLightHome
        ? PortfolioColors.burgundy.withValues(alpha: 0.14 * dragT * visibility)
        : PortfolioColors.burgundy.withValues(alpha: 0.34 * dragT * visibility);

    final radius = lerpDouble(13.0, 21.0, dragT)!;
    final strokeWidth = lerpDouble(1.4, 2.0, dragT)!;

    final haloPaint = Paint()
      ..color = haloColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth + 2.0
      ..isAntiAlias = true;
    canvas.drawCircle(ringPos, radius, haloPaint);

    if (dragT > 0.02) {
      final fillPaint = Paint()
        ..color = dragFillColor
        ..style = PaintingStyle.fill
        ..isAntiAlias = true;
      canvas.drawCircle(ringPos, radius, fillPaint);
    }

    final ringPaint = Paint()
      ..color = ringColor.withValues(alpha: (0.78 + 0.22 * dragT) * visibility)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..isAntiAlias = true;
    canvas.drawCircle(ringPos, radius, ringPaint);

    if (dragT > 0.04) {
      final tickAlpha = dragT.clamp(0.0, 1.0) * visibility;
      final tickPaint = Paint()
        ..color =
            (isLightHome ? PortfolioColors.burgundy : PortfolioColors.textLight)
                .withValues(alpha: tickAlpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round
        ..isAntiAlias = true;

      final innerR = radius + 3.0;
      final outerR = radius + 3.0 + 4.5 * dragT;
      for (int i = 0; i < 4; i++) {
        final angle = i * (math.pi / 2);
        final cosA = math.cos(angle);
        final sinA = math.sin(angle);
        canvas.drawLine(
          Offset(ringPos.dx + cosA * innerR, ringPos.dy + sinA * innerR),
          Offset(ringPos.dx + cosA * outerR, ringPos.dy + sinA * outerR),
          tickPaint,
        );
      }
    }

    final dotRadius = lerpDouble(3.2, 4.4, dragT)!;
    final dotHaloPaint = Paint()
      ..color = haloColor
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    canvas.drawCircle(corePos, dotRadius + 1.4, dotHaloPaint);

    final dotPaint = Paint()
      ..color = coreColor.withValues(alpha: visibility)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    canvas.drawCircle(corePos, dotRadius, dotPaint);
  }

  @override
  bool shouldRepaint(covariant _PointerMarkPainter oldDelegate) {
    return oldDelegate.corePos != corePos ||
        oldDelegate.ringPos != ringPos ||
        oldDelegate.dragT != dragT ||
        oldDelegate.visibility != visibility ||
        oldDelegate.surfaceTone != surfaceTone;
  }
}
