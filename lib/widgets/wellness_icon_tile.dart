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
    this.onTap,
    this.tooltip,
  });

  final IconData icon;
  final double size;
  final double? iconSize;
  final Color? backgroundColor;
  final Color? iconColor;
  final double? borderRadius;
  final VoidCallback? onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius ?? size * 0.28);
    final tile = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor ?? AppColors.lightCream,
        borderRadius: radius,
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

    if (onTap == null) return tile;

    final button = Semantics(
      button: true,
      label: tooltip,
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: tile,
        ),
      ),
    );

    if (tooltip == null) return button;
    return Tooltip(message: tooltip!, child: button);
  }
}
