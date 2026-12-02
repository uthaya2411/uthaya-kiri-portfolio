import 'dart:math' as math;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// Intercepts desktop mouse-wheel / trackpad discrete scroll ticks and drives
/// a 60fps+ frame-rate-independent exponentially damped scroll animation,
/// while leaving touch dragging native.
class SmoothWebScroll extends StatefulWidget {
  const SmoothWebScroll({
    super.key,
    required this.controller,
    required this.child,
    this.reducedMotion = false,
  });

  final ScrollController controller;
  final Widget child;
  final bool reducedMotion;

  @override
  State<SmoothWebScroll> createState() => _SmoothWebScrollState();
}

class _SmoothWebScrollState extends State<SmoothWebScroll>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  double _targetOffset = 0.0;
  Duration _lastElapsed = Duration.zero;
  bool _animating = false;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _onPointerSignal(PointerSignalEvent event) {
    if (widget.reducedMotion) return;
    if (event is! PointerScrollEvent) return;
    if (!widget.controller.hasClients) return;

    final pos = widget.controller.position;
    final dy = event.scrollDelta.dy;
    if (dy.abs() < 0.01) return;

    final base = _animating ? _targetOffset : pos.pixels;
    _targetOffset = (base + dy * 1.15).clamp(
      pos.minScrollExtent,
      pos.maxScrollExtent,
    );

    if (!_animating) {
      _animating = true;
      _lastElapsed = Duration.zero;
      _ticker.start();
    }
  }

  void _onTick(Duration elapsed) {
    if (!mounted || !widget.controller.hasClients) {
      _stopTicker();
      return;
    }

    final dtSec = _lastElapsed == Duration.zero
        ? (1.0 / 60.0)
        : ((elapsed - _lastElapsed).inMicroseconds / 1000000.0)
            .clamp(0.001, 0.05);
    _lastElapsed = elapsed;

    final pos = widget.controller.position;
    final current = pos.pixels;
    final diff = _targetOffset - current;

    if (diff.abs() < 0.35) {
      widget.controller.jumpTo(
        _targetOffset.clamp(pos.minScrollExtent, pos.maxScrollExtent),
      );
      _stopTicker();
      return;
    }

    final factor = 1.0 - math.exp(-11.5 * dtSec);
    final next = (current + diff * factor).clamp(
      pos.minScrollExtent,
      pos.maxScrollExtent,
    );
    widget.controller.jumpTo(next);
  }

  void _stopTicker() {
    _animating = false;
    if (_ticker.isActive) {
      _ticker.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.reducedMotion) return widget.child;

    return Listener(
      onPointerDown: (_) {
        if (_animating) _stopTicker();
      },
      onPointerSignal: _onPointerSignal,
      child: widget.child,
    );
  }
}
