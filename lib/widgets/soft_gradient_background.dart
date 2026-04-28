import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import 'nature_background.dart';

class SoftGradientBackground extends StatefulWidget {
  const SoftGradientBackground({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.safeArea = true,
    this.natureType = NatureBackgroundType.mixed,
    this.natureOpacity = 0.1,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool safeArea;
  final NatureBackgroundType natureType;
  final double natureOpacity;

  @override
  State<SoftGradientBackground> createState() => _SoftGradientBackgroundState();
}

class _SoftGradientBackgroundState extends State<SoftGradientBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final content = Padding(padding: widget.padding, child: widget.child);
    final dark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final breath = Curves.easeInOut.transform(_controller.value);
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: dark
                ? const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.darkDeepBackground,
                      AppColors.darkSurface,
                      AppColors.darkElevated
                    ],
                  )
                : AppColors.appGradient,
          ),
          child: Stack(
            children: [
              Positioned(
                top: -86 + (breath * 18),
                right: -94 + (breath * 22),
                child: Transform.scale(
                  scale: 0.96 + (breath * 0.08),
                  child: _Glow(
                      size: 270,
                      color: (dark ? AppColors.darkElevated : Colors.white)
                          .withValues(alpha: dark ? 0.36 : 0.9)),
                ),
              ),
              Positioned(
                top: 130 + (breath * 26),
                left: -112 + (breath * 18),
                child: _Glow(
                    size: 230,
                    color: (dark
                            ? AppColors.darkPrimaryGreen
                            : AppColors.mintGreenExact)
                        .withValues(alpha: dark ? 0.1 : 0.62)),
              ),
              Positioned(
                bottom: -140 + (breath * 24),
                right: -58 - (breath * 18),
                child: _Glow(
                    size: 290,
                    color: (dark
                            ? AppColors.darkSoftLime
                            : AppColors.warmYellowExact)
                        .withValues(alpha: dark ? 0.07 : 0.42)),
              ),
              Positioned.fill(
                child: NatureBackground(
                  type: widget.natureType,
                  opacity: widget.natureOpacity,
                ),
              ),
              Positioned.fill(
                  child: widget.safeArea ? SafeArea(child: content) : content),
            ],
          ),
        );
      },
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
