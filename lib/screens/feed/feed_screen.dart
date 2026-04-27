import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_icons.dart';
import '../../core/theme/app_colors.dart';
import '../../models/feed_post.dart';
import '../../widgets/floating_insight_card.dart';
import '../../widgets/gradient_scaffold.dart';
import '../../widgets/wellness_icon_tile.dart';
import 'mock_feed_posts.dart';

class FeedScreen extends StatelessWidget {
  const FeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      appBar: AppBar(title: const Text('Reflections')),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 118),
        children: [
          const Row(
            children: [
              Icon(AppIcons.growth, color: AppColors.primaryGreen, size: 24),
              SizedBox(width: 12),
              Text(
                'Reflections',
                style: TextStyle(color: AppColors.primaryGreen, fontSize: 23, fontWeight: FontWeight.w900),
              ),
            ],
          ),
          const SizedBox(height: 34),
          const Text(
            'A few gentle thoughts\nfor today.',
            style: TextStyle(
              color: AppColors.deepGreenText,
              fontFamily: 'Georgia',
              fontSize: 42,
              height: 1.05,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'Read slowly. Keep what helps, leave what does not.',
            style: TextStyle(color: AppColors.deepGreenText, fontSize: 22, height: 1.35, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 34),
          const FloatingInsightCard(
            color: AppColors.deepGreenText,
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 22),
            child: Row(
              children: [
                WellnessIconTile(
                  icon: AppIcons.breathe,
                  size: 76,
                  iconSize: 36,
                  borderRadius: 38,
                ),
                SizedBox(width: 20),
                Expanded(
                  child: Text(
                    'Pause for one full breath before your next scroll.',
                    style: TextStyle(color: AppColors.lightCream, fontSize: 22, fontWeight: FontWeight.w900, height: 1.25),
                  ),
                ),
                SizedBox(width: 8),
                Icon(Icons.chevron_right_rounded, color: AppColors.lightCream, size: 42),
              ],
            ),
          ),
          const SizedBox(height: 18),
          ...mockFeedPosts.map(
            (post) => Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: _ReflectionCard(post: post),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReflectionCard extends StatelessWidget {
  const _ReflectionCard({required this.post});

  final FeedPost post;

  @override
  Widget build(BuildContext context) {
    return FloatingInsightCard(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 134,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.mintGreenExact, AppColors.lightCream, AppColors.softGreen],
                ),
              ),
              child: Stack(
                children: [
                  const Positioned(
                    right: 24,
                    top: 22,
                    child: WellnessIconTile(
                      icon: AppIcons.reflect,
                      size: 92,
                      iconSize: 44,
                      borderRadius: 46,
                      backgroundColor: AppColors.lightCream,
                    ),
                  ),
                  Positioned(
                    left: 18,
                    bottom: 18,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.lightCream.withValues(alpha: 0.82),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        post.category,
                        style: const TextStyle(fontSize: 15, color: AppColors.deepGreenText, fontWeight: FontWeight.w900),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    post.title,
                    style: const TextStyle(
                      color: AppColors.deepGreenText,
                      fontFamily: 'Georgia',
                      fontSize: 31,
                      height: 1.05,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(post.description, style: const TextStyle(color: AppColors.deepGreenText, fontSize: 17, height: 1.45, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 16),
                  Text(
                    DateFormat('MMM d').format(post.createdAt),
                    style: const TextStyle(color: AppColors.primaryGreen, fontSize: 16, fontWeight: FontWeight.w900),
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
