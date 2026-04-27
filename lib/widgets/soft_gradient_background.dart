import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

class SoftGradientBackground extends StatelessWidget {
  const SoftGradientBackground({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.safeArea = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool safeArea;

  @override
  Widget build(BuildContext context) {
    final content = Padding(padding: padding, child: child);

    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppColors.appGradient),
      child: Stack(
        children: [
          Positioned(
            top: -80,
            right: -90,
            child: _Glow(size: 260, color: Colors.white.withValues(alpha: 0.9)),
          ),
          Positioned(
            top: 140,
            left: -100,
            child: _Glow(size: 220, color: AppColors.mintGreenExact.withValues(alpha: 0.62)),
          ),
          Positioned(
            bottom: -130,
            right: -50,
            child: _Glow(size: 280, color: AppColors.warmYellowExact.withValues(alpha: 0.42)),
          ),
          Positioned.fill(child: safeArea ? SafeArea(child: content) : content),
        ],
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: [
          BoxShadow(
            color: color,
            blurRadius: 40,
            spreadRadius: 10,
          ),
        ],
      ),
    );
  }
}
