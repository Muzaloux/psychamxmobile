import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_icons.dart';
import '../../core/theme/app_colors.dart';
import '../../models/profile.dart';
import '../../providers/auth_provider.dart';
import '../../providers/mood_provider.dart';
import '../../services/article_service.dart';
import '../../widgets/article_image.dart';
import '../../widgets/brand_mark.dart';
import '../../widgets/floating_insight_card.dart';
import '../../widgets/gradient_scaffold.dart';
import '../../widgets/mood_selector.dart';
import '../feed/mock_feed_posts.dart';

class UserDashboardScreen extends StatefulWidget {
  const UserDashboardScreen({super.key});

  @override
  State<UserDashboardScreen> createState() => _UserDashboardScreenState();
}

class _UserDashboardScreenState extends State<UserDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AuthProvider>().refreshProfile();
      context.read<MoodProvider>().loadHistory();
    });
  }

  @override
  Widget build(BuildContext context) {
    final mood = context.watch<MoodProvider>();
    final profile = context.watch<AuthProvider>().profile;
    final article = const ArticleService().listArticles().first;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final mutedColor = dark ? AppColors.darkMutedText : AppColors.textMuted;

    return GradientScaffold(
      appBar: AppBar(
        toolbarHeight: 76,
        title: const Row(
          children: [
            BrandMark(width: 62, height: 62),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Profile',
            onPressed: () => context.go('/profile'),
            icon: const Icon(Icons.person_rounded),
          ),
        ],
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(22, 4, 22, 172),
        children: [
          Text(
            _dashboardGreeting(profile),
            style: const TextStyle(
                fontSize: 38, height: 1.06, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 10),
          Text(
            'You do not need to have the right words. Start where you are.',
            style: TextStyle(
                color: mutedColor,
                fontSize: 16,
                height: 1.5,
                fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 24),
          const _HomeSupportCard(),
          const SizedBox(height: 22),
          FloatingInsightCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('A quick emotional check',
                    style:
                        TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
                const SizedBox(height: 12),
                MoodSelector(
                    selectedMood: mood.selectedMood,
                    onSelected: mood.selectMood),
              ],
            ),
          ),
          const SizedBox(height: 18),
          FloatingInsightCard(
            onTap: () => context.go('/feed'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Today’s gentle reflection',
                    style: TextStyle(
                        color: mutedColor, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Text(
                  mockFeedPosts.first.title,
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.w900, height: 1.15),
                ),
                const SizedBox(height: 8),
                Text(
                  'Open when you want a quiet thought to sit with.',
                  style: TextStyle(
                      color: mutedColor,
                      height: 1.4,
                      fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Something gentle to read',
            style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 12),
          FloatingInsightCard(
            onTap: () => context.go('/feed/articles/${article.id}'),
            padding: EdgeInsets.zero,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(34),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ArticleImage(
                    imageUrl: article.imageUrl,
                    height: 150,
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(34)),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            _HomeArticleTag(label: article.category),
                            const SizedBox(width: 8),
                            Text('Today',
                                style: TextStyle(
                                    color: mutedColor,
                                    fontWeight: FontWeight.w800)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          article.title,
                          style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                              height: 1.1),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          article.description,
                          style: TextStyle(
                              color: mutedColor,
                              height: 1.4,
                              fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 12),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            onPressed: () =>
                                context.go('/feed/articles/${article.id}'),
                            icon: const Icon(Icons.arrow_forward_rounded),
                            label: const Text('Read more'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          FloatingInsightCard(
            onTap: () => context.go('/professionals'),
            color: dark ? AppColors.darkElevated : AppColors.panel,
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                      color: dark
                          ? AppColors.darkSurface
                          : Colors.white.withValues(alpha: 0.76),
                      borderRadius: BorderRadius.circular(20)),
                  child: Icon(AppIcons.support,
                      color: dark
                          ? AppColors.darkPrimaryGreen
                          : AppColors.deepGreen),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Text(
                    'When you are ready, we can help you talk to someone trained to support you more deeply.',
                    style: TextStyle(fontWeight: FontWeight.w800, height: 1.35),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _dashboardGreeting(Profile? profile) {
    final name = profile?.nickname?.trim().isNotEmpty == true
        ? profile!.nickname!.trim()
        : profile?.fullName?.trim().isNotEmpty == true
            ? profile!.fullName!.trim()
            : null;
    if (name == null) return 'How are you feeling today?';
    return 'How are you feeling today, $name?';
  }
}

class _HomeSupportCard extends StatelessWidget {
  const _HomeSupportCard();

  @override
  Widget build(BuildContext context) {
    return FloatingInsightCard(
      color: AppColors.deepGreenText,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [AppColors.softYellow, AppColors.mistGreen]),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(AppIcons.lotus, color: AppColors.deepGreen),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'I’m here with you.',
                  style: TextStyle(
                      color: AppColors.lightCream,
                      fontSize: 22,
                      fontWeight: FontWeight.w900),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Hey… how has today felt for you?',
            style: TextStyle(
              color: Color(0xFFD7DDCF),
              fontSize: 16,
              height: 1.45,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  readOnly: true,
                  style: const TextStyle(color: AppColors.lightCream),
                  decoration: InputDecoration(
                    hintText: 'Start where you are…',
                    hintStyle: TextStyle(
                        color: AppColors.lightCream.withValues(alpha: 0.62)),
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.08),
                  ),
                  onTap: () => context.go('/chat'),
                ),
              ),
              const SizedBox(width: 10),
              IconButton.filled(
                tooltip: 'Continue',
                style: IconButton.styleFrom(
                    backgroundColor: AppColors.warmYellowExact,
                    foregroundColor: AppColors.deepGreen),
                onPressed: () => context.go('/chat'),
                icon: const Icon(AppIcons.send),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HomeArticleTag extends StatelessWidget {
  const _HomeArticleTag({required this.label});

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
