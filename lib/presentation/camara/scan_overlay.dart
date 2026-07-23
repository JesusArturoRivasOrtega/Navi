import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../providers/otros_providers.dart';

class ScanFramePainter extends CustomPainter {
  final Color color;
  final double cornerLength;
  final double strokeWidth;

  const ScanFramePainter({
    required this.color,
    this.cornerLength = 28,
    this.strokeWidth = 3.5,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final radius = Radius.circular(strokeWidth * 2);

    canvas.drawPath(
      Path()
        ..moveTo(0, cornerLength)
        ..arcToPoint(
          Offset(strokeWidth * 2, strokeWidth * 2),
          radius: radius,
          clockwise: false,
        )
        ..lineTo(cornerLength, 0),
      paint,
    );

    canvas.drawPath(
      Path()
        ..moveTo(size.width - cornerLength, 0)
        ..arcToPoint(
          Offset(size.width - strokeWidth * 2, strokeWidth * 2),
          radius: radius,
        )
        ..lineTo(size.width, cornerLength),
      paint,
    );

    canvas.drawPath(
      Path()
        ..moveTo(0, size.height - cornerLength)
        ..arcToPoint(
          Offset(strokeWidth * 2, size.height - strokeWidth * 2),
          radius: radius,
        )
        ..lineTo(cornerLength, size.height),
      paint,
    );

    canvas.drawPath(
      Path()
        ..moveTo(size.width - cornerLength, size.height)
        ..arcToPoint(
          Offset(
            size.width - strokeWidth * 2,
            size.height - strokeWidth * 2,
          ),
          radius: radius,
          clockwise: false,
        )
        ..lineTo(size.width, size.height - cornerLength),
      paint,
    );
  }

  @override
  bool shouldRepaint(ScanFramePainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.cornerLength != cornerLength ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}

class ScanLine extends StatefulWidget {
  final bool visible;
  final Color color;
  final double travelDistance;

  const ScanLine({
    super.key,
    required this.visible,
    required this.color,
    required this.travelDistance,
  });

  @override
  State<ScanLine> createState() => _ScanLineState();
}

class _ScanLineState extends State<ScanLine>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.visible) return const SizedBox.shrink();

    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) {
        return Positioned(
          top: _anim.value * (widget.travelDistance - 4),
          left: 10,
          right: 10,
          child: Container(
            height: 2.5,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  widget.color.withOpacity(0.75),
                  widget.color,
                  widget.color.withOpacity(0.75),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class ScanOverlay extends StatelessWidget {
  final EstadoCamara status;
  final double frameSize;

  const ScanOverlay({
    super.key,
    required this.status,
    this.frameSize = 260,
  });

  Color get _frameColor {
    switch (status) {
      case EstadoCamara.detectado:
        return AppColors.primary;
      case EstadoCamara.escaneando:
        return Colors.white70;
      case EstadoCamara.sinResultado:
        return AppColors.error;
      case EstadoCamara.lista:
        return Colors.white;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: frameSize,
      height: frameSize,
      child: Stack(
        children: [
          Container(
            width: frameSize,
            height: frameSize,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              color: Colors.black.withOpacity(0.12),
              border: Border.all(
                color: Colors.white.withOpacity(0.08),
              ),
            ),
          ),
          CustomPaint(
            size: Size(frameSize, frameSize),
            painter: ScanFramePainter(color: _frameColor),
          ),
          ScanLine(
            visible: status == EstadoCamara.escaneando,
            color: AppColors.primary,
            travelDistance: frameSize,
          ),
          if (status == EstadoCamara.detectado)
            const Positioned(
              top: -18,
              left: 0,
              right: 0,
              child: Center(child: _DetectedBadge()),
            ),
        ],
      ),
    );
  }
}

class _DetectedBadge extends StatefulWidget {
  const _DetectedBadge();

  @override
  State<_DetectedBadge> createState() => _DetectedBadgeState();
}

class _DetectedBadgeState extends State<_DetectedBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _scale = CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut);
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.4),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Text(
          'DETECTADO',
          style: TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.4,
          ),
        ),
      ),
    );
  }
}

class ScanningIndicator extends StatefulWidget {
  const ScanningIndicator({super.key});

  @override
  State<ScanningIndicator> createState() => _ScanningIndicatorState();
}

class _ScanningIndicatorState extends State<ScanningIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RotationTransition(
      turns: _ctrl,
      child: Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: AppColors.primary.withOpacity(0.3),
            width: 3,
          ),
        ),
        child: CustomPaint(
          painter: _ArcPainter(),
        ),
      ),
    );
  }
}

class _ArcPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromLTWH(0, 0, size.width, size.height),
      -math.pi / 2,
      math.pi * 1.2,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}