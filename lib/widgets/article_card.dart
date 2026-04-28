import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/constants/app_icons.dart';
import '../core/theme/app_colors.dart';
import '../models/article.dart';
import 'app_primary_button.dart';
import 'article_image.dart';
import 'floating_insight_card.dart';

class ArticleCard extends StatelessWidget {
  const ArticleCard({
    super.key,
    required this.article,
    required this.onReadInApp,
  });

  final Article article;
  final VoidCallback onReadInApp;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = dark ? AppColors.darkCreamText : AppColors.deepGreenText;
    final bodyColor = dark ? AppColors.darkMutedText : AppColors.deepGreenText;
    final labelColor = dark ? AppColors.darkSoftLime : AppColors.primaryGreen;
    final actionBoxColor =
        dark ? AppColors.darkElevated : AppColors.mintGreenExact;

    return FloatingInsightCard(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(34),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ArticleImage(imageUrl: article.imageUrl, isPdf: article.isPdf),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _Tag(label: article.category),
                      const SizedBox(width: 8),
                      if (article.isPdf) const _Tag(label: 'PDF'),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    article.title,
                    style: TextStyle(
                      color: titleColor,
                      fontFamily: 'Georgia',
                      fontSize: 28,
                      height: 1.08,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    article.description,
                    style: TextStyle(
                        color: bodyColor,
                        height: 1.45,
                        fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Icon(AppIcons.reflect, color: labelColor, size: 18),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          article.source,
                          style: TextStyle(
                              color: labelColor, fontWeight: FontWeight.w900),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: actionBoxColor,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: dark
                            ? AppColors.darkDivider
                            : AppColors.softGreen.withValues(alpha: 0.42),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(AppIcons.reflect, color: labelColor),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Continue your reflection',
                            style: TextStyle(
                              color: dark
                                  ? AppColors.darkCreamText
                                  : AppColors.deepGreenText,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        Icon(Icons.arrow_forward_rounded, color: labelColor),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  AppPrimaryButton(
                      label: 'Read Article',
                      icon: AppIcons.reflect,
                      onPressed: onReadInApp),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => launchUrl(Uri.parse(article.url),
                          mode: LaunchMode.externalApplication),
                      icon: const Icon(Icons.open_in_new_rounded),
                      label: const Text('Open Original'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: dark ? const Color(0xFFEAF7E8) : AppColors.mintGreenExact,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
            color: dark ? AppColors.darkPrimaryGreen : AppColors.softGreen),
      ),
      child: Text(
        label,
        style: const TextStyle(
            color: Color(0xFF1E3A2F),
            fontSize: 12,
            fontWeight: FontWeight.w900),
      ),
    );
  }
}
