import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

class WellnessIconTile extends StatelessWidget {
  const WellnessIconTile({
    super.key,
    required this.icon,
    this.size = 58,
    this.iconSize,
    this.backgroundColor,
    this.iconColor,
    this.borderRadius,
  });

  final IconData icon;
  final double size;
  final double? iconSize;
  final Color? backgroundColor;
  final Color? iconColor;
  final double? borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor ?? AppColors.lightCream,
        borderRadius: BorderRadius.circular(borderRadius ?? size * 0.28),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepGreenText.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Icon(
        icon,
        color: iconColor ?? AppColors.primaryGreen,
        size: iconSize ?? size * 0.48,
      ),
    );
  }
}
