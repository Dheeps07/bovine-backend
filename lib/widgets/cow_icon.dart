import 'package:flutter/material.dart';

class CowIcon extends StatelessWidget {
  final double size;
  const CowIcon({super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _CowPainter(),
    );
  }
}

class _CowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w     = size.width;
    final h     = size.height;
    final white = Paint()..color = Colors.white;
    final cyan  = Paint()..color = const Color(0xFF00E5FF);
    final dark  = Paint()..color = const Color(0xFF0D1B2A);
    final light = Paint()..color = const Color(0xFFB3E5FC);

    canvas.drawOval(Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.52),
        width: w * 0.7, height: h * 0.65), white);
    canvas.drawOval(Rect.fromCenter(
        center: Offset(w * 0.2, h * 0.35),
        width: w * 0.25, height: h * 0.18), white);
    canvas.drawOval(Rect.fromCenter(
        center: Offset(w * 0.8, h * 0.35),
        width: w * 0.25, height: h * 0.18), white);
    canvas.drawOval(Rect.fromCenter(
        center: Offset(w * 0.2, h * 0.35),
        width: w * 0.14, height: h * 0.10), cyan);
    canvas.drawOval(Rect.fromCenter(
        center: Offset(w * 0.8, h * 0.35),
        width: w * 0.14, height: h * 0.10), cyan);

    final hornPaint = Paint()
      ..color      = Colors.white
      ..strokeWidth = w * 0.07
      ..strokeCap  = StrokeCap.round
      ..style      = PaintingStyle.stroke;
    canvas.drawLine(Offset(w * 0.28, h * 0.26),
        Offset(w * 0.18, h * 0.10), hornPaint);
    canvas.drawLine(Offset(w * 0.72, h * 0.26),
        Offset(w * 0.82, h * 0.10), hornPaint);

    canvas.drawCircle(Offset(w * 0.37, h * 0.46), w * 0.07, dark);
    canvas.drawCircle(Offset(w * 0.63, h * 0.46), w * 0.07, dark);
    canvas.drawCircle(Offset(w * 0.375, h * 0.44), w * 0.03, white);
    canvas.drawCircle(Offset(w * 0.635, h * 0.44), w * 0.03, white);

    canvas.drawOval(Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.68),
        width: w * 0.36, height: h * 0.20), light);
    canvas.drawCircle(Offset(w * 0.42, h * 0.68), w * 0.055, dark);
    canvas.drawCircle(Offset(w * 0.58, h * 0.68), w * 0.055, dark);
  }

  @override
  bool shouldRepaint(_) => false;
}