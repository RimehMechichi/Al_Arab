import 'package:flutter/material.dart';
import '../../core/core.dart';

/// Shared halo + dashed ring backdrop used behind every slide illustration.
class IllustrationStage extends StatelessWidget {
  const IllustrationStage({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final surface = Theme.of(context).colorScheme.surface;
    return SizedBox(
      width: 230,
      height: 230,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 210,
            height: 210,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  surface,
                  surface.withValues(alpha: 0),
                ],
              ),
            ),
          ),
          CustomPaint(
            size: const Size(210, 210),
            painter: _DashedRingPainter(),
          ),
          child,
        ],
      ),
    );
  }
}

class _DashedRingPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.red.withValues(alpha: .22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final radius = size.width / 2;
    final center = Offset(size.width / 2, size.height / 2);
    const dashCount = 60;
    for (int i = 0; i < dashCount; i++) {
      if (i.isOdd) continue;
      final angle1 = (i / dashCount) * 6.28319;
      final angle2 = ((i + 1) / dashCount) * 6.28319;
      canvas.drawLine(
        center + Offset.fromDirection(angle1, radius),
        center + Offset.fromDirection(angle2, radius),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Slide 1 — global coverage: concentric globe-like rings with a gold core.
class GlobeIcon extends StatelessWidget {
  const GlobeIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(118, 118),
      painter: _GlobePainter(),
    );
  }
}

class _GlobePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final stroke = Paint()
      ..color = AppColors.red
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4;
    final faint = Paint()
      ..color = AppColors.red.withValues(alpha: .55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.drawCircle(center, 40, stroke);
    canvas.drawLine(
      Offset(center.dx - 40, center.dy),
      Offset(center.dx + 40, center.dy),
      faint,
    );

    final path = Path()
      ..moveTo(center.dx, center.dy - 40)
      ..cubicTo(center.dx + 19, center.dy - 26, center.dx + 19, center.dy + 26,
          center.dx, center.dy + 40)
      ..cubicTo(center.dx - 19, center.dy + 26, center.dx - 19, center.dy - 26,
          center.dx, center.dy - 40);
    canvas.drawPath(path, faint);

    canvas.drawCircle(center, 5.5, Paint()..color = AppColors.gold);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Slide 2 — breaking alerts: a document card with a gold check-badge.
class AlertIcon extends StatelessWidget {
  const AlertIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 112,
      height: 112,
      child: Stack(
        children: [
          Positioned(
            left: 13,
            top: 10,
            child: Container(
              width: 60,
              height: 72,
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.red, width: 2.4),
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _line(0.9),
                  const SizedBox(height: 10),
                  _line(0.9),
                  const SizedBox(height: 10),
                  _line(0.55),
                ],
              ),
            ),
          ),
          Positioned(
            right: 8,
            top: 6,
            child: Container(
              width: 26,
              height: 26,
              decoration: const BoxDecoration(
                color: AppColors.gold,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check, size: 16, color: AppColors.cream),
            ),
          ),
        ],
      ),
    );
  }

  Widget _line(double widthFactor) {
    return FractionallySizedBox(
      widthFactor: widthFactor,
      child: Container(
        height: 2,
        color: AppColors.red.withValues(alpha: .6),
      ),
    );
  }
}

/// Slide 3 — personalized sections: a 2x2 grid, one filled, one accented.
class GridIcon extends StatelessWidget {
  const GridIcon({super.key});

  @override
  Widget build(BuildContext context) {
    Widget cell({required bool filled, Color? borderColor, Color? fill}) {
      return Container(
        width: 40,
        height: filled ? 34 : 28,
        decoration: BoxDecoration(
          color: fill,
          border: borderColor != null
              ? Border.all(color: borderColor, width: 2.2)
              : null,
          borderRadius: BorderRadius.circular(8),
        ),
      );
    }

    return SizedBox(
      width: 118,
      height: 100,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              cell(filled: true, fill: AppColors.red),
              cell(filled: true, borderColor: AppColors.red),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              cell(filled: false, borderColor: AppColors.red),
              cell(filled: false, fill: AppColors.gold),
            ],
          ),
        ],
      ),
    );
  }
}
