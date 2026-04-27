import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_icons.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/mood_provider.dart';
import '../../widgets/chat_support_card.dart';
import '../../widgets/floating_insight_card.dart';
import '../../widgets/gradient_scaffold.dart';
import '../../widgets/mood_selector.dart';
import '../../widgets/wellness_icon_tile.dart';
import '../feed/mock_feed_posts.dart';

class UserDashboardScreen extends StatelessWidget {
  const UserDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final mood = context.watch<MoodProvider>();

    return GradientScaffold(
      appBar: AppBar(
        toolbarHeight: 76,
        title: Row(
          children: [
            Image.asset('assets/images/psycham_logo.png', width: 46, height: 46, fit: BoxFit.contain),
            const SizedBox(width: 10),
            const Text('PSYCHAM'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Mood check-in',
            onPressed: () => context.go('/home/mood'),
            icon: const Icon(AppIcons.care),
          ),
        ],
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(22, 4, 22, 112),
        children: [
          const Text(
            'How are you feeling today?',
            style: TextStyle(fontSize: 38, height: 1.06, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 10),
          const Text(
            'You do not need to have the right words. Start where you are.',
            style: TextStyle(color: AppColors.textMuted, fontSize: 16, height: 1.5, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 24),
          ChatSupportCard(
            onStartChat: () => context.go('/chat'),
            onMoodCheck: () => context.go('/home/mood'),
          ),
          const SizedBox(height: 22),
          const _IconSanctuaryStrip(),
          const SizedBox(height: 22),
          FloatingInsightCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('A quick emotional check', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
                const SizedBox(height: 12),
                MoodSelector(selectedMood: mood.selectedMood, onSelected: mood.selectMood),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
	                child: _TinyActionCard(
	                  label: 'Breathe',
	                  icon: AppIcons.breathe,
	                  onTap: () => context.go('/chat'),
	                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _TinyActionCard(
                  label: 'Reflect',
                  icon: AppIcons.reflect,
                  onTap: () => context.go('/feed'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          FloatingInsightCard(
            onTap: () => context.go('/feed'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Today’s gentle reflection', style: TextStyle(color: AppColors.textMuted, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Text(
                  mockFeedPosts.first.title,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, height: 1.15),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Open when you want a quiet thought to sit with.',
                  style: TextStyle(color: AppColors.textMuted, height: 1.4, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          FloatingInsightCard(
            onTap: () => context.go('/professionals'),
            color: AppColors.panel,
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.76), borderRadius: BorderRadius.circular(20)),
                  child: const Icon(AppIcons.support, color: AppColors.deepGreen),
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
}

class _IconSanctuaryStrip extends StatelessWidget {
  const _IconSanctuaryStrip();

  @override
  Widget build(BuildContext context) {
    return const FloatingInsightCard(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _MiniWellnessAction(icon: AppIcons.growth, label: 'Grow'),
          _MiniWellnessAction(icon: AppIcons.care, label: 'Care'),
          _MiniWellnessAction(icon: AppIcons.profile, label: 'Pause'),
          _MiniWellnessAction(icon: AppIcons.safety, label: 'Safe'),
        ],
      ),
    );
  }
}

class _MiniWellnessAction extends StatelessWidget {
  const _MiniWellnessAction({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        WellnessIconTile(icon: icon, size: 48, iconSize: 25, backgroundColor: AppColors.mintGreenExact),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(color: AppColors.deepGreenText, fontSize: 12, fontWeight: FontWeight.w900)),
      ],
    );
  }
}

class _TinyActionCard extends StatelessWidget {
  const _TinyActionCard({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FloatingInsightCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
      child: Column(
        children: [
          WellnessIconTile(icon: icon, size: 54, iconSize: 29, backgroundColor: AppColors.lightCream),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }
}
