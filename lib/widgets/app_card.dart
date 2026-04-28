import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.color,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 12),
            child: child,
          ),
        );
      },
      child: Container(
        width: double.infinity,
        padding: padding,
        decoration: BoxDecoration(
          color: color ??
              (dark
                  ? AppColors.darkSurface
                  : Colors.white.withValues(alpha: 0.82)),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
              color: dark
                  ? AppColors.darkDivider
                  : Colors.white.withValues(alpha: 0.86)),
          boxShadow: [
            BoxShadow(
              color: (dark ? Colors.black : AppColors.deepGreen)
                  .withValues(alpha: dark ? 0.18 : 0.08),
              blurRadius: 30,
              offset: const Offset(0, 18),
            ),
          ],
        ),
        child: child,
      ),
    );
  }
}
