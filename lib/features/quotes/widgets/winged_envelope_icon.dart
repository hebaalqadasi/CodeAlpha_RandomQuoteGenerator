import 'package:flutter/material.dart';

class WingedEnvelopeIcon extends StatelessWidget {
  final double size;
  final Color color;

  const WingedEnvelopeIcon({
    super.key,
    this.size = 38,
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size * 0.62),
      painter: _WingedEnvelopePainter(color),
    );
  }
}

class _WingedEnvelopePainter extends CustomPainter {
  final Color color;

  const _WingedEnvelopePainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final paint = Paint()
      ..color = color
      ..strokeWidth = w * 0.035
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    // Envelope body
    final envelope = RRect.fromRectAndRadius(
      Rect.fromLTRB(w * 0.27, h * 0.28, w * 0.73, h * 0.86),
      Radius.circular(w * 0.035),
    );

    canvas.drawRRect(envelope, paint);

    // Envelope flap
    final flap = Path()
      ..moveTo(w * 0.29, h * 0.32)
      ..lineTo(w * 0.50, h * 0.61)
      ..lineTo(w * 0.71, h * 0.32);

    canvas.drawPath(flap, paint);

    // Bottom folds
    canvas.drawLine(
      Offset(w * 0.29, h * 0.82),
      Offset(w * 0.43, h * 0.53),
      paint,
    );

    canvas.drawLine(
      Offset(w * 0.71, h * 0.82),
      Offset(w * 0.57, h * 0.53),
      paint,
    );

    // Left wing
    final wing = Path()
      ..moveTo(w * 0.27, h * 0.38)
      ..quadraticBezierTo(w * 0.14, h * 0.26, w * 0.025, h * 0.08)
      ..quadraticBezierTo(w * 0.035, h * 0.31, w * 0.15, h * 0.44)
      ..lineTo(w * 0.085, h * 0.42)
      ..quadraticBezierTo(w * 0.12, h * 0.59, w * 0.22, h * 0.63)
      ..lineTo(w * 0.17, h * 0.63)
      ..quadraticBezierTo(w * 0.20, h * 0.76, w * 0.27, h * 0.76);

    canvas.drawPath(wing, paint);

    // Mirror the left wing to create the right wing
    canvas.save();

    canvas.translate(w, 0);
    canvas.scale(-1, 1);

    canvas.drawPath(wing, paint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _WingedEnvelopePainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
