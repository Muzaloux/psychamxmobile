import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

class FloatingInsightCard extends StatelessWidget {
  const FloatingInsightCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(22),
    this.color,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final card = Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color ??
            (dark
                ? AppColors.darkSurface.withValues(alpha: 0.92)
                : AppColors.lightCream.withValues(alpha: 0.86)),
        borderRadius: BorderRadius.circular(34),
        border: Border.all(
            color: dark
                ? AppColors.darkDivider
                : Colors.white.withValues(alpha: 0.92),
            width: 1.3),
        boxShadow: [
          BoxShadow(
            color: (dark ? Colors.black : AppColors.deepGreen)
                .withValues(alpha: dark ? 0.22 : 0.08),
            blurRadius: 34,
            offset: const Offset(0, 20),
          ),
          if (!dark)
            BoxShadow(
              color: Colors.white.withValues(alpha: 0.58),
              blurRadius: 12,
              offset: const Offset(-4, -6),
            ),
        ],
      ),
      child: child,
    );

    final animatedCard = TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
              offset: Offset(0, (1 - value) * 10), child: child),
        );
      },
      child: card,
    );

    if (onTap == null) return animatedCard;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(30),
        child: animatedCard,
      ),
    );
  }
}
