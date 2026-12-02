import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Bespoke geometric "UK" monogram mark for Uthaya Kiri's brand badge & nav rail.
class UthayaMarkPainter extends CustomPainter {
  const UthayaMarkPainter({
    this.color = Colors.white,
    this.accentColor = const Color(0xFFB8324F),
  });

  final Color color;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final strokeW = math.max(1.8, math.min(w, h) * 0.14);

    final primary = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    final accent = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    // Geometric "U" on the left half
    final uPath = Path()
      ..moveTo(w * 0.10, h * 0.16)
      ..lineTo(w * 0.10, h * 0.64)
      ..quadraticBezierTo(w * 0.10, h * 0.86, w * 0.28, h * 0.86)
      ..quadraticBezierTo(w * 0.45, h * 0.86, w * 0.45, h * 0.64)
      ..lineTo(w * 0.45, h * 0.16);
    canvas.drawPath(uPath, primary);

    // Architectural "K" vertical stem + lower diagonal on the right half
    canvas.drawLine(
      Offset(w * 0.60, h * 0.16),
      Offset(w * 0.60, h * 0.86),
      primary,
    );
    canvas.drawLine(
      Offset(w * 0.64, h * 0.52),
      Offset(w * 0.90, h * 0.86),
      primary,
    );

    // Burgundy diagonal upper arm on "K"
    canvas.drawLine(
      Offset(w * 0.88, h * 0.16),
      Offset(w * 0.61, h * 0.52),
      accent,
    );
  }

  @override
  bool shouldRepaint(covariant UthayaMarkPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.accentColor != accentColor;
}

/// Editorial asterisk glyph inside the frosted glass tile.
class AsteriskTilePainter extends CustomPainter {
  const AsteriskTilePainter({this.color = const Color(0xFFF4F4F4)});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.34;
    final paint = Paint()
      ..color = color
      ..strokeWidth = size.width * 0.075
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    for (int i = 0; i < 4; i++) {
      final angle = i * math.pi / 4;
      final dx = math.cos(angle) * radius;
      final dy = math.sin(angle) * radius;
      canvas.drawLine(
        Offset(center.dx - dx, center.dy - dy),
        Offset(center.dx + dx, center.dy + dy),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant AsteriskTilePainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Monochrome laurel wreath around the top-engineer badge.
class LaurelWreathPainter extends CustomPainter {
  const LaurelWreathPainter({this.color = const Color(0xFFDADADA)});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final rx = size.width * 0.40;
    final ry = size.height * 0.42;

    final leafPaint = Paint()
      ..color = color.withValues(alpha: 0.85)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final stemPaint = Paint()
      ..color = color.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.0, size.width * 0.011)
      ..isAntiAlias = true;

    for (final side in [-1.0, 1.0]) {
      final stem = Path();
      const steps = 16;
      for (int i = 0; i <= steps; i++) {
        final t = i / steps;
        final theta = (math.pi * 0.62) + t * (math.pi * 0.72);
        final x = cx + side * math.sin(theta) * rx;
        final y = cy - math.cos(theta) * ry;
        if (i == 0) {
          stem.moveTo(x, y);
        } else {
          stem.lineTo(x, y);
        }
      }
      canvas.drawPath(stem, stemPaint);

      const leafCount = 9;
      for (int i = 0; i < leafCount; i++) {
        final t = (i + 0.5) / leafCount;
        final theta = (math.pi * 0.62) + t * (math.pi * 0.72);
        final x = cx + side * math.sin(theta) * rx;
        final y = cy - math.cos(theta) * ry;
        final tangentAngle =
            side > 0 ? theta + math.pi * 0.18 : -theta - math.pi * 0.18;

        for (final pair in [-1.0, 1.0]) {
          canvas.save();
          canvas.translate(x, y);
          canvas.rotate(tangentAngle + pair * 0.52);
          final leafLen = size.width * (0.075 - (t * 0.012));
          final leafWid = leafLen * 0.42;
          final leaf = Path()
            ..moveTo(0, 0)
            ..quadraticBezierTo(leafLen * 0.5, -leafWid, leafLen, 0)
            ..quadraticBezierTo(leafLen * 0.5, leafWid, 0, 0)
            ..close();
          canvas.drawPath(leaf, leafPaint);
          canvas.restore();
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant LaurelWreathPainter oldDelegate) =>
      oldDelegate.color != color;
}
