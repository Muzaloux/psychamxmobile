import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_icons.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/mood_provider.dart';
import '../../widgets/app_primary_button.dart';
import '../../widgets/floating_insight_card.dart';
import '../../widgets/gradient_scaffold.dart';
import '../../widgets/mood_selector.dart';
import '../../widgets/psycham_back_button.dart';

class MoodTrackerScreen extends StatefulWidget {
  const MoodTrackerScreen({super.key});

  @override
  State<MoodTrackerScreen> createState() => _MoodTrackerScreenState();
}

class _MoodTrackerScreenState extends State<MoodTrackerScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<MoodProvider>().loadHistory();
    });
  }

  @override
  Widget build(BuildContext context) {
    final mood = context.watch<MoodProvider>();
    final selected = mood.selectedMood;

    return GradientScaffold(
      appBar: AppBar(
        title: const Text('Mood check-in'),
        leading: const PsychamBackButton(fallbackLocation: '/home'),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(22, 10, 22, 108),
        children: [
          const Text(
            'How does your heart feel right now?',
            style: TextStyle(
                fontSize: 36, height: 1.08, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 12),
          const Text(
            'No judgment. Naming it is already a gentle step.',
            style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 16,
                height: 1.45,
                fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 24),
          FloatingInsightCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MoodSelector(
                    selectedMood: selected, onSelected: mood.selectMood),
                const SizedBox(height: 22),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.panel,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Text(
                    selected == null
                        ? 'Choose what feels closest. You do not have to explain it yet.'
                        : 'Thank you for checking in. Right now feels $selected, and we can move gently from here.',
                    style: const TextStyle(
                        fontSize: 16,
                        height: 1.45,
                        fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(height: 18),
                AppPrimaryButton(
                    label: 'Save this feeling',
                    onPressed: selected == null ? null : () {}),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text('Recent emotional weather',
              style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900)),
          const SizedBox(height: 12),
          if (mood.loading)
            const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Center(child: CircularProgressIndicator()),
            ),
          if (mood.error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: FloatingInsightCard(
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'We couldn’t load this right now. Please try again.',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                    TextButton(
                      onPressed: mood.loadHistory,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          if (mood.history.isEmpty && !mood.loading)
            const FloatingInsightCard(
              child: Text(
                'No mood check-ins yet. Your first one can be as simple as choosing what feels closest.',
              ),
            ),
          ...mood.history.map(
            (entry) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: FloatingInsightCard(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                          color: AppColors.paleMint,
                          borderRadius: BorderRadius.circular(16)),
                      child:
                          const Icon(AppIcons.care, color: AppColors.deepGreen),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(entry.mood,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w900)),
                          const SizedBox(height: 3),
                          Text(
                            DateFormat('MMM d, h:mm a').format(entry.createdAt),
                            style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 12,
                                fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
