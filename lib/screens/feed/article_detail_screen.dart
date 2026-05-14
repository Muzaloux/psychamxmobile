import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/app_icons.dart';
import '../../core/theme/app_colors.dart';
import '../../models/article.dart';
import '../../services/article_service.dart';
import '../../widgets/app_primary_button.dart';
import '../../widgets/article_image.dart';
import '../../widgets/floating_insight_card.dart';
import '../../widgets/gradient_scaffold.dart';
import '../../widgets/psycham_back_button.dart';
import '../../widgets/wellness_icon_tile.dart';

class ArticleDetailScreen extends StatelessWidget {
  const ArticleDetailScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = dark ? AppColors.darkCreamText : AppColors.deepGreenText;
    final mutedColor = dark ? AppColors.darkMutedText : AppColors.textMuted;
    final cardTint = dark ? AppColors.darkElevated : AppColors.mintGreenExact;

    return GradientScaffold(
      appBar: AppBar(
        title: const Text('Article'),
        leading: const PsychamBackButton(fallbackLocation: '/feed'),
      ),
      child: FutureBuilder<Article>(
        future: const ArticleService().findByIdRemoteFirst(id),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              snapshot.data == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError && snapshot.data == null) {
            return const Center(
              child: Text(
                'We couldn’t load this right now. Please try again.',
                textAlign: TextAlign.center,
              ),
            );
          }
          final article = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.fromLTRB(22, 10, 22, 140),
            children: [
              ArticleImage(
                imageUrl: article.imageUrl,
                height: 240,
                borderRadius: BorderRadius.circular(34),
                isPdf: article.isPdf,
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  WellnessIconTile(
                    icon: article.isPdf
                        ? Icons.picture_as_pdf_rounded
                        : AppIcons.reflect,
                    size: 48,
                    iconSize: 24,
                    tooltip: article.isPdf
                        ? 'Open PDF source'
                        : 'Open original article',
                    onTap: () => _openOriginal(article),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '${article.source} • ${article.readingTime}',
                      style: const TextStyle(
                          color: AppColors.primaryGreen,
                          fontSize: 16,
                          fontWeight: FontWeight.w900),
                    ),
                  ),
                  _Tag(label: article.category),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                article.title,
                style: const TextStyle(
                  fontFamily: 'Georgia',
                  fontSize: 38,
                  height: 1.05,
                  fontWeight: FontWeight.w900,
                ).copyWith(color: titleColor),
              ),
              const SizedBox(height: 18),
              if (article.subtitle != null) ...[
                Text(
                  article.subtitle!,
                  style: TextStyle(
                      color: mutedColor,
                      fontSize: 18,
                      height: 1.45,
                      fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 18),
              ],
              FloatingInsightCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Full PSYCHAM read',
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 10),
                    ...(article.body.isEmpty
                            ? [article.description]
                            : article.body)
                        .map(
                      (paragraph) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(
                          paragraph,
                          style: TextStyle(
                              color: titleColor,
                              fontSize: 17,
                              height: 1.55,
                              fontWeight: FontWeight.w500),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'This PSYCHAM-written article is for awareness and education only.',
                      style: TextStyle(
                          color: mutedColor, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              FloatingInsightCard(
                onTap: () => Navigator.of(context).maybePop(),
                child: const Row(
                  children: [
                    Icon(AppIcons.reflect, color: AppColors.primaryGreen),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                          'Related: explore more gentle reflections in the article feed.',
                          style: TextStyle(
                              fontWeight: FontWeight.w800, height: 1.35)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              FloatingInsightCard(
                color: cardTint,
                child: const Row(
                  children: [
                    Icon(AppIcons.safety, color: AppColors.primaryGreen),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'PSYCHAM does not store full copyrighted articles. Use the original source for the complete text.',
                        style: TextStyle(
                            fontWeight: FontWeight.w800, height: 1.35),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              AppPrimaryButton(
                label:
                    article.isPdf ? 'Open PDF Source' : 'Open Original Article',
                icon: Icons.open_in_new_rounded,
                onPressed: () => _openOriginal(article),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _openOriginal(Article article) async {
    await launchUrl(Uri.parse(article.url),
        mode: LaunchMode.externalApplication);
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
        color: dark ? AppColors.darkElevated : AppColors.lightCream,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
            color: dark ? AppColors.darkCreamText : AppColors.deepGreenText,
            fontSize: 12,
            fontWeight: FontWeight.w900),
      ),
    );
  }
}
