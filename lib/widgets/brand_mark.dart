import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

class BrandMark extends StatelessWidget {
  const BrandMark({
    super.key,
    this.width = 220,
    this.height,
    this.fit = BoxFit.contain,
  });

  final double width;
  final double? height;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final logo = Image.asset(
      'assets/images/psycham_logo.png',
      width: width,
      height: height,
      fit: fit,
      filterQuality: FilterQuality.high,
      semanticLabel: 'PSYCHAM logo',
    );

    if (!dark) return logo;

    return Container(
      width: width,
      height: height,
      padding: EdgeInsets.all(width < 90 ? 4 : 10),
      decoration: BoxDecoration(
        color: AppColors.darkDeepBackground,
        borderRadius: BorderRadius.circular(width < 90 ? 14 : 28),
        border: Border.all(color: AppColors.darkDivider),
      ),
      child: ColorFiltered(
        colorFilter: const ColorFilter.mode(
          AppColors.darkCreamText,
          BlendMode.srcIn,
        ),
        child: logo,
      ),
    );
  }
}
