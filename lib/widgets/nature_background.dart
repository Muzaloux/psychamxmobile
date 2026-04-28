import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

enum NatureBackgroundType { dove, wheat, lily, mixed }

class NatureBackground extends StatelessWidget {
  const NatureBackground({
    super.key,
    this.type = NatureBackgroundType.mixed,
    this.opacity = 0.1,
  });

  final NatureBackgroundType type;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final color = dark ? AppColors.darkSoftLime : AppColors.sageGreen;
    final warmColor = dark ? AppColors.darkPrimaryGreen : AppColors.sageGreen;
    final safeOpacity = opacity.clamp(0.04, 0.18);

    return IgnorePointer(
      child: Stack(
        children: [
          if (type == NatureBackgroundType.dove ||
              type == NatureBackgroundType.mixed) ...[
            Positioned(
              top: 58,
              right: 18,
              child: _Silhouette(
                size: 118,
                opacity: safeOpacity,
                painter: _DovePainter(color),
              ),
            ),
            Positioned(
              top: 145,
              left: -20,
              child: Transform.rotate(
                angle: -0.25,
                child: _Silhouette(
                  size: 84,
                  opacity: safeOpacity * 0.72,
                  painter: _DovePainter(color),
                ),
              ),
            ),
          ],
          if (type == NatureBackgroundType.lily ||
              type == NatureBackgroundType.mixed) ...[
            Positioned(
              top: 88,
              right: -38,
              child: _Silhouette(
                size: 180,
                opacity: safeOpacity * 0.74,
                painter: _LilyPainter(warmColor),
              ),
            ),
            Positioned(
              bottom: 120,
              left: -52,
              child: Transform.rotate(
                angle: -0.35,
                child: _Silhouette(
                  size: 210,
                  opacity: safeOpacity * 0.62,
                  painter: _LilyPainter(warmColor),
                ),
              ),
            ),
          ],
          if (type == NatureBackgroundType.wheat ||
              type == NatureBackgroundType.mixed)
            Positioned(
              bottom: -22,
              right: -6,
              child: _Silhouette(
                size: 220,
                opacity: safeOpacity * 0.7,
                painter: _WheatPainter(
                  dark ? AppColors.warmYellowExact : AppColors.warmYellowExact,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Silhouette extends StatelessWidget {
  const _Silhouette({
    required this.size,
    required this.opacity,
    required this.painter,
  });

  final double size;
  final double opacity;
  final CustomPainter painter;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opacity,
      child: CustomPaint(
        size: Size.square(size),
        painter: painter,
      ),
    );
  }
}

class _DovePainter extends CustomPainter {
  const _DovePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final w = size.width;
    final h = size.height;

    final body = Path()
      ..moveTo(w * 0.22, h * 0.56)
      ..quadraticBezierTo(w * 0.48, h * 0.36, w * 0.72, h * 0.56)
      ..quadraticBezierTo(w * 0.48, h * 0.68, w * 0.22, h * 0.56);
    canvas.drawPath(body, paint);

    final leftWing = Path()
      ..moveTo(w * 0.42, h * 0.52)
      ..quadraticBezierTo(w * 0.16, h * 0.16, w * 0.02, h * 0.08)
      ..quadraticBezierTo(w * 0.14, h * 0.44, w * 0.38, h * 0.6);
    canvas.drawPath(leftWing, paint);

    final rightWing = Path()
      ..moveTo(w * 0.5, h * 0.5)
      ..quadraticBezierTo(w * 0.72, h * 0.13, w * 0.96, h * 0.08)
      ..quadraticBezierTo(w * 0.88, h * 0.44, w * 0.56, h * 0.62);
    canvas.drawPath(rightWing, paint);

    canvas.drawCircle(Offset(w * 0.75, h * 0.5), w * 0.055, paint);
    final tail = Path()
      ..moveTo(w * 0.22, h * 0.56)
      ..lineTo(w * 0.02, h * 0.48)
      ..lineTo(w * 0.12, h * 0.62)
      ..lineTo(w * 0.02, h * 0.7)
      ..close();
    canvas.drawPath(tail, paint);
  }

  @override
  bool shouldRepaint(covariant _DovePainter oldDelegate) =>
      oldDelegate.color != color;
}

class _LilyPainter extends CustomPainter {
  const _LilyPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = math.max(2, size.width * 0.018);
    final fill = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final w = size.width;
    final h = size.height;
    canvas.drawLine(
        Offset(w * 0.48, h * 0.96), Offset(w * 0.52, h * 0.16), stroke);
    for (final leaf in [
      (0.5, 0.75, -1.0),
      (0.52, 0.58, 1.0),
      (0.5, 0.42, -1.0),
      (0.54, 0.29, 1.0),
    ]) {
      final cx = w * leaf.$1;
      final cy = h * leaf.$2;
      final side = leaf.$3;
      final path = Path()
        ..moveTo(cx, cy)
        ..quadraticBezierTo(cx + side * w * 0.22, cy - h * 0.12,
            cx + side * w * 0.34, cy + h * 0.02)
        ..quadraticBezierTo(cx + side * w * 0.18, cy + h * 0.12, cx, cy)
        ..close();
      canvas.drawPath(path, fill);
    }
    final flower = Path()
      ..moveTo(w * 0.52, h * 0.15)
      ..quadraticBezierTo(w * 0.3, h * 0.0, w * 0.3, h * 0.22)
      ..quadraticBezierTo(w * 0.48, h * 0.42, w * 0.66, h * 0.22)
      ..quadraticBezierTo(w * 0.67, h * 0.02, w * 0.52, h * 0.15)
      ..close();
    canvas.drawPath(flower, fill);
  }

  @override
  bool shouldRepaint(covariant _LilyPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _WheatPainter extends CustomPainter {
  const _WheatPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = math.max(1.5, size.width * 0.01);
    final fill = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final w = size.width;
    final h = size.height;
    for (var i = 0; i < 8; i++) {
      final x = w * (0.08 + i * 0.12);
      final top = h * (0.18 + (i % 3) * 0.08);
      final bottom = h * 0.98;
      canvas.drawLine(Offset(x, bottom), Offset(x + w * 0.04, top), stroke);
      for (var j = 0; j < 5; j++) {
        final y = top + j * h * 0.055;
        final side = j.isEven ? -1.0 : 1.0;
        final grain = Path()
          ..moveTo(x + w * 0.04, y)
          ..quadraticBezierTo(x + side * w * 0.05, y + h * 0.02,
              x + side * w * 0.01, y + h * 0.06)
          ..quadraticBezierTo(x + w * 0.055, y + h * 0.04, x + w * 0.04, y)
          ..close();
        canvas.drawPath(grain, fill);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _WheatPainter oldDelegate) =>
      oldDelegate.color != color;
}
