import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Supported social and direct-contact brand icon kinds.
enum SocialBrandKind {
  linkedIn,
  gitHub,
  whatsApp,
  gmail,
  phone,
}

/// Crisp vector brand & contact icon scaled consistently with portfolio typography.
class BrandIcon extends StatelessWidget {
  const BrandIcon({
    super.key,
    required this.kind,
    this.size = 15,
    this.color = Colors.white,
  });

  final SocialBrandKind kind;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _BrandIconPainter(kind: kind, color: color),
    );
  }
}

class _BrandIconPainter extends CustomPainter {
  const _BrandIconPainter({
    required this.kind,
    required this.color,
  });

  final SocialBrandKind kind;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final strokeW = math.max(1.25, w * 0.105);

    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    switch (kind) {
      case SocialBrandKind.linkedIn:
        _paintLinkedIn(canvas, w, h, strokePaint, fillPaint);
      case SocialBrandKind.gitHub:
        _paintGitHub(canvas, w, h, fillPaint);
      case SocialBrandKind.whatsApp:
        _paintWhatsApp(canvas, w, h, strokePaint, fillPaint);
      case SocialBrandKind.gmail:
        _paintGmail(canvas, w, h, strokePaint);
      case SocialBrandKind.phone:
        _paintPhone(canvas, w, h, fillPaint);
    }
  }

  void _paintLinkedIn(
    Canvas canvas,
    double w,
    double h,
    Paint strokePaint,
    Paint fillPaint,
  ) {
    final box = RRect.fromLTRBR(
      w * 0.08,
      h * 0.08,
      w * 0.92,
      h * 0.92,
      Radius.circular(w * 0.18),
    );
    canvas.drawRRect(box, strokePaint);

    // Letter "i"
    canvas.drawCircle(Offset(w * 0.30, h * 0.31), w * 0.068, fillPaint);
    canvas.drawLine(
      Offset(w * 0.30, h * 0.45),
      Offset(w * 0.30, h * 0.72),
      strokePaint,
    );

    // Letter "n"
    final nPath = Path()
      ..moveTo(w * 0.48, h * 0.72)
      ..lineTo(w * 0.48, h * 0.45)
      ..moveTo(w * 0.48, h * 0.54)
      ..cubicTo(
        w * 0.50,
        h * 0.41,
        w * 0.71,
        h * 0.41,
        w * 0.71,
        h * 0.54,
      )
      ..lineTo(w * 0.71, h * 0.72);
    canvas.drawPath(nPath, strokePaint);
  }

  void _paintGitHub(Canvas canvas, double w, double h, Paint fillPaint) {
    final sx = w / 24.0;
    final sy = h / 24.0;
    Offset p(double x, double y) => Offset(x * sx, y * sy);

    final path = Path()
      ..moveTo(12 * sx, 2.0 * sy)
      ..cubicTo(6.48 * sx, 2.0 * sy, 2.0 * sx, 6.58 * sy, 2.0 * sx, 12.24 * sy)
      ..cubicTo(2.0 * sx, 16.77 * sy, 4.86 * sx, 20.61 * sy, 8.84 * sx, 21.97 * sy)
      ..cubicTo(9.34 * sx, 22.06 * sy, 9.52 * sx, 21.75 * sy, 9.52 * sx, 21.48 * sy)
      ..lineTo(9.52 * sx, 19.75 * sy)
      ..cubicTo(6.74 * sx, 20.37 * sy, 6.15 * sx, 18.54 * sy, 6.15 * sx, 18.54 * sy)
      ..cubicTo(5.70 * sx, 17.36 * sy, 5.04 * sx, 17.05 * sy, 5.04 * sx, 17.05 * sy)
      ..cubicTo(4.14 * sx, 16.42 * sy, 5.11 * sx, 16.43 * sy, 5.11 * sx, 16.43 * sy)
      ..cubicTo(6.11 * sx, 16.50 * sy, 6.64 * sx, 17.48 * sy, 6.64 * sx, 17.48 * sy)
      ..cubicTo(7.53 * sx, 19.04 * sy, 8.98 * sx, 18.59 * sy, 9.55 * sx, 18.33 * sy)
      ..cubicTo(9.64 * sx, 17.67 * sy, 9.90 * sx, 17.22 * sy, 10.18 * sx, 16.96 * sy)
      ..cubicTo(7.96 * sx, 16.70 * sy, 5.63 * sx, 15.82 * sy, 5.63 * sx, 11.91 * sy)
      ..cubicTo(5.63 * sx, 10.80 * sy, 6.02 * sx, 9.89 * sy, 6.66 * sx, 9.18 * sy)
      ..cubicTo(6.56 * sx, 8.92 * sy, 6.21 * sx, 7.88 * sy, 6.76 * sx, 6.47 * sy)
      ..cubicTo(6.76 * sx, 6.47 * sy, 7.60 * sx, 6.20 * sy, 9.51 * sx, 7.52 * sy)
      ..cubicTo(10.31 * sx, 7.29 * sy, 11.16 * sx, 7.18 * sy, 12.0 * sx, 7.18 * sy)
      ..cubicTo(12.84 * sx, 7.18 * sy, 13.69 * sx, 7.29 * sy, 14.49 * sx, 7.52 * sy)
      ..cubicTo(16.40 * sx, 6.20 * sy, 17.24 * sx, 6.47 * sy, 17.24 * sx, 6.47 * sy)
      ..cubicTo(17.79 * sx, 7.88 * sy, 17.44 * sx, 8.92 * sy, 17.34 * sx, 9.18 * sy)
      ..cubicTo(17.98 * sx, 9.89 * sy, 18.37 * sx, 10.80 * sy, 18.37 * sx, 11.91 * sy)
      ..cubicTo(18.37 * sx, 15.83 * sy, 16.03 * sx, 16.70 * sy, 13.80 * sx, 16.95 * sy)
      ..cubicTo(14.16 * sx, 17.27 * sy, 14.48 * sx, 17.89 * sy, 14.48 * sx, 18.85 * sy)
      ..lineTo(14.48 * sx, 21.48 * sy)
      ..cubicTo(14.48 * sx, 21.75 * sy, 14.66 * sx, 22.07 * sy, 15.17 * sx, 21.97 * sy)
      ..cubicTo(19.14 * sx, 20.61 * sy, 22.0 * sx, 16.77 * sy, 22.0 * sx, 12.24 * sy)
      ..cubicTo(22.0 * sx, 6.58 * sy, 17.52 * sx, 2.0 * sy, p(12, 2.0).dx, p(12, 2.0).dy)
      ..close();
    canvas.drawPath(path, fillPaint);
  }

  void _paintWhatsApp(
    Canvas canvas,
    double w,
    double h,
    Paint strokePaint,
    Paint fillPaint,
  ) {
    final center = Offset(w * 0.51, h * 0.49);
    final r = w * 0.40;
    const startAngle = 2.42; // bottom-left gap
    const sweepAngle = math.pi * 1.78;
    final rect = Rect.fromCircle(center: center, radius: r);

    final startPt = Offset(
      center.dx + math.cos(startAngle) * r,
      center.dy + math.sin(startAngle) * r,
    );

    final bubble = Path()
      ..moveTo(startPt.dx, startPt.dy)
      ..arcTo(rect, startAngle, sweepAngle, false)
      ..lineTo(w * 0.10, h * 0.90)
      ..close();
    canvas.drawPath(bubble, strokePaint);

    // Classic inner handset arc
    final handset = Path()
      ..moveTo(w * 0.38, h * 0.34)
      ..quadraticBezierTo(w * 0.35, h * 0.48, w * 0.48, h * 0.60)
      ..quadraticBezierTo(w * 0.60, h * 0.67, w * 0.68, h * 0.62);
    canvas.drawPath(
      handset,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.3, w * 0.115)
        ..strokeCap = StrokeCap.round
        ..isAntiAlias = true,
    );
  }

  void _paintGmail(Canvas canvas, double w, double h, Paint strokePaint) {
    final envelope = RRect.fromLTRBR(
      w * 0.08,
      h * 0.19,
      w * 0.92,
      h * 0.81,
      Radius.circular(w * 0.12),
    );
    canvas.drawRRect(envelope, strokePaint);

    // Classic M envelope crease
    final mCrease = Path()
      ..moveTo(w * 0.12, h * 0.28)
      ..lineTo(w * 0.50, h * 0.56)
      ..lineTo(w * 0.88, h * 0.28);
    canvas.drawPath(mCrease, strokePaint);
  }

  void _paintPhone(Canvas canvas, double w, double h, Paint fillPaint) {
    final sx = w / 24.0;
    final sy = h / 24.0;
    final path = Path()
      ..moveTo(6.62 * sx, 10.79 * sy)
      ..cubicTo(
        8.06 * sx,
        13.62 * sy,
        10.38 * sx,
        15.93 * sy,
        13.21 * sx,
        17.38 * sy,
      )
      ..lineTo(15.41 * sx, 15.18 * sy)
      ..cubicTo(
        15.68 * sx,
        14.91 * sy,
        16.08 * sx,
        14.82 * sy,
        16.43 * sx,
        14.94 * sy,
      )
      ..cubicTo(
        17.55 * sx,
        15.31 * sy,
        18.76 * sx,
        15.51 * sy,
        20.0 * sx,
        15.51 * sy,
      )
      ..cubicTo(
        20.55 * sx,
        15.51 * sy,
        21.0 * sx,
        15.96 * sy,
        21.0 * sx,
        16.51 * sy,
      )
      ..lineTo(21.0 * sx, 20.0 * sy)
      ..cubicTo(
        21.0 * sx,
        20.55 * sy,
        20.55 * sx,
        21.0 * sy,
        20.0 * sx,
        21.0 * sy,
      )
      ..cubicTo(
        10.61 * sx,
        21.0 * sy,
        3.0 * sx,
        13.39 * sy,
        3.0 * sx,
        4.0 * sy,
      )
      ..cubicTo(
        3.0 * sx,
        3.45 * sy,
        3.45 * sx,
        3.0 * sy,
        4.0 * sx,
        3.0 * sy,
      )
      ..lineTo(7.5 * sx, 3.0 * sy)
      ..cubicTo(
        8.05 * sx,
        3.0 * sy,
        8.5 * sx,
        3.45 * sy,
        8.5 * sx,
        4.0 * sy,
      )
      ..cubicTo(
        8.5 * sx,
        5.25 * sy,
        8.7 * sx,
        6.45 * sy,
        9.07 * sx,
        7.57 * sy,
      )
      ..cubicTo(
        9.18 * sx,
        7.92 * sy,
        9.10 * sx,
        8.31 * sy,
        8.82 * sx,
        8.59 * sy,
      )
      ..close();
    canvas.drawPath(path, fillPaint);
  }

  @override
  bool shouldRepaint(covariant _BrandIconPainter oldDelegate) =>
      oldDelegate.kind != kind || oldDelegate.color != color;
}
