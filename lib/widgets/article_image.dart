import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../core/constants/app_icons.dart';
import '../core/theme/app_colors.dart';

class ArticleImage extends StatelessWidget {
  const ArticleImage({
    super.key,
    required this.imageUrl,
    this.height = 150,
    this.borderRadius = const BorderRadius.vertical(top: Radius.circular(30)),
    this.isPdf = false,
  });

  final String imageUrl;
  final double height;
  final BorderRadius borderRadius;
  final bool isPdf;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: SizedBox(
        width: double.infinity,
        height: height,
        child: imageUrl.isEmpty
            ? _Placeholder(isPdf: isPdf)
            : CachedNetworkImage(
                imageUrl: imageUrl,
                fit: BoxFit.cover,
                fadeInDuration: const Duration(milliseconds: 250),
                placeholder: (context, url) =>
                    _Placeholder(isPdf: isPdf, loading: true),
                errorWidget: (context, url, error) =>
                    _Placeholder(isPdf: isPdf),
              ),
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.isPdf, this.loading = false});

  final bool isPdf;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? const [
                  AppColors.darkElevated,
                  AppColors.darkSurface,
                  AppColors.darkPrimaryGreen
                ]
              : const [
                  AppColors.mintGreenExact,
                  AppColors.lightCream,
                  AppColors.softGreen
                ],
        ),
      ),
      child: Center(
        child: loading
            ? const CircularProgressIndicator(strokeWidth: 2)
            : Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  color: (dark ? AppColors.darkSurface : AppColors.lightCream)
                      .withValues(alpha: 0.9),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isPdf ? Icons.picture_as_pdf_rounded : AppIcons.reflect,
                  color: dark ? AppColors.darkSoftLime : AppColors.primaryGreen,
                  size: 36,
                ),
              ),
      ),
    );
  }
}
