import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_icons.dart';
import '../../core/theme/app_colors.dart';
import '../../models/article.dart';
import '../../services/article_service.dart';
import '../../widgets/article_card.dart';
import '../../widgets/floating_insight_card.dart';
import '../../widgets/gradient_scaffold.dart';
import '../../widgets/wellness_icon_tile.dart';

class FeedScreen extends StatelessWidget {
  const FeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = dark ? AppColors.darkCreamText : AppColors.deepGreenText;
    final bodyColor = dark ? AppColors.darkMutedText : AppColors.deepGreenText;
    final accentColor = dark ? AppColors.darkSoftLime : AppColors.primaryGreen;

    return GradientScaffold(
      appBar: AppBar(title: const Text('Articles')),
      child: FutureBuilder<List<Article>>(
        future: const ArticleService().listArticlesRemoteFirst(),
        builder: (context, snapshot) {
          final articles =
              snapshot.data ?? const ArticleService().listArticles();
          return ListView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 118),
            children: [
              Row(
                children: [
                  Icon(AppIcons.reflect, color: accentColor, size: 24),
                  const SizedBox(width: 12),
                  Text(
                    'African mental health',
                    style: TextStyle(
                        color: accentColor,
                        fontSize: 22,
                        fontWeight: FontWeight.w900),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              Text(
                'Read, learn,\nand reflect safely.',
                style: TextStyle(
                  color: titleColor,
                  fontFamily: 'Georgia',
                  fontSize: 42,
                  height: 1.05,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Curated previews on African mental healthcare, culture, stigma, advocacy, and care access.',
                style: TextStyle(
                    color: bodyColor,
                    fontSize: 20,
                    height: 1.35,
                    fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 28),
              FloatingInsightCard(
                color: AppColors.deepGreenText,
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
                child: Row(
                  children: [
                    WellnessIconTile(
                      icon: AppIcons.safety,
                      size: 72,
                      iconSize: 34,
                      borderRadius: 36,
                      tooltip: 'Article safety note',
                      onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text(
                                'These article cards show previews only. Open the source for the full article.')),
                      ),
                    ),
                    const SizedBox(width: 18),
                    const Expanded(
                      child: Text(
                        'These previews are for awareness and education only. Open the source for the full article.',
                        style: TextStyle(
                            color: AppColors.lightCream,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            height: 1.3),
                      ),
                    ),
                  ],
                ),
              ),
              if (snapshot.connectionState == ConnectionState.waiting) ...[
                const SizedBox(height: 18),
                const Center(child: CircularProgressIndicator()),
              ],
              if (snapshot.hasError) ...[
                const SizedBox(height: 14),
                const Text(
                  'We couldn’t load this right now. Please try again.',
                  style: TextStyle(
                      color: AppColors.crisisRed, fontWeight: FontWeight.w800),
                ),
              ],
              const SizedBox(height: 18),
              ...articles.map(
                (article) => Padding(
                  padding: const EdgeInsets.only(bottom: 18),
                  child: ArticleCard(
                    article: article,
                    onReadInApp: () =>
                        context.go('/feed/articles/${article.id}'),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
