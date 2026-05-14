import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

class AppPrimaryButton extends StatelessWidget {
  const AppPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.dark = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    final background = dark
        ? (isDarkTheme ? AppColors.darkElevated : AppColors.ink)
        : (isDarkTheme ? AppColors.darkPrimaryGreen : AppColors.primary);
    final foreground = dark
        ? AppColors.softCream
        : (isDarkTheme ? AppColors.darkDeepBackground : AppColors.ink);
    const labelStyle = TextStyle(
      inherit: false,
      fontSize: 16,
      fontWeight: FontWeight.w900,
    );
    return SizedBox(
      width: double.infinity,
      height: 58,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          textStyle: labelStyle,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 19),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: labelStyle.copyWith(color: foreground),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
