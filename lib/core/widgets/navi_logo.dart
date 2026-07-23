import 'dart:math';
import 'package:flutter/material.dart';


class NaviLogo extends StatelessWidget {
  final double size;
  final bool circular;

  const NaviLogo({super.key, this.size = 48, this.circular = true});

  @override
  Widget build(BuildContext context) {
    final widget = CustomPaint(
      size: Size(size, size),
      painter: _StarburstPainter(),
    );

    if (circular) {
      return ClipOval(child: widget);
    }
    return widget;
  }
}

class _StarburstPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width / 2;

    final bgPaint = Paint()
      ..shader = RadialGradient(
        center: Alignment.center,
        radius: 1.0,
        colors: const [
          Color(0xFF1A3A8F),
          Color(0xFF0A1F6E),
          Color(0xFF061450),
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r));

    canvas.drawCircle(Offset(cx, cy), r, bgPaint);

    for (int i = 0; i < 18; i++) {
      final angle = (i * 20.0) * pi / 180;
      final rayLen = r * 0.88;
      final startR = r * 0.05;

      final opacity = (i % 3 == 0) ? 0.9 : 0.55;
      final strokeW = (i % 3 == 0) ? 1.8 : 0.9;

      final paint = Paint()
        ..color = Colors.white.withOpacity(opacity)
        ..strokeWidth = strokeW
        ..strokeCap = StrokeCap.round;

      canvas.drawLine(
        Offset(cx + startR * cos(angle), cy + startR * sin(angle)),
        Offset(cx + rayLen * cos(angle), cy + rayLen * sin(angle)),
        paint,
      );
    }

    for (int i = 0; i < 18; i++) {
      final angle = ((i * 20.0) + 10.0) * pi / 180;
      final rayLen = r * 0.60;
      final startR = r * 0.05;

      final paint = Paint()
        ..color = const Color(0xFF90CAF9).withOpacity(0.6)
        ..strokeWidth = 0.8
        ..strokeCap = StrokeCap.round;

      canvas.drawLine(
        Offset(cx + startR * cos(angle), cy + startR * sin(angle)),
        Offset(cx + rayLen * cos(angle), cy + rayLen * sin(angle)),
        paint,
      );
    }

    final glowPaint = Paint()
      ..shader = RadialGradient(
        center: Alignment.center,
        radius: 1.0,
        colors: [
          Colors.white,
          const Color(0xFFB3E5FC).withOpacity(0.8),
          Colors.transparent,
        ],
        stops: const [0.0, 0.35, 1.0],
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r * 0.28));

    canvas.drawCircle(Offset(cx, cy), r * 0.28, glowPaint);
  }

  @override
  bool shouldRepaint(_StarburstPainter oldDelegate) => false;
}
