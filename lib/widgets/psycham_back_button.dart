import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/app_colors.dart';

class PsychamBackButton extends StatelessWidget {
  const PsychamBackButton({super.key, this.fallbackLocation = '/home'});

  final String fallbackLocation;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: Material(
        color: dark
            ? AppColors.darkElevated
            : AppColors.lightCream.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(18),
        shadowColor: (dark ? Colors.black : AppColors.deepGreenText)
            .withValues(alpha: dark ? 0.24 : 0.1),
        elevation: 4,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () {
            final navigator = Navigator.of(context);
            if (navigator.canPop()) {
              navigator.pop();
            } else {
              context.go(fallbackLocation);
            }
          },
          child: SizedBox(
            width: 42,
            height: 42,
            child: Icon(
              Icons.arrow_back_rounded,
              color: dark ? AppColors.darkCreamText : AppColors.deepGreenText,
            ),
          ),
        ),
      ),
    );
  }
}
