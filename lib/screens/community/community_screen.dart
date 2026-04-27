import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_icons.dart';
import '../../core/theme/app_colors.dart';
import '../../models/community_post.dart';
import '../../providers/community_provider.dart';
import '../../widgets/app_primary_button.dart';
import '../../widgets/floating_insight_card.dart';
import '../../widgets/gradient_scaffold.dart';
import '../../widgets/mood_chip.dart';
import '../../widgets/wellness_icon_tile.dart';

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  final _controller = TextEditingController();
  String _moodTag = 'Reflective';
  CommunitySubmitResult? _lastResult;

  static const _moods = [
    ('Reflective', AppIcons.reflect),
    ('Heavy', AppIcons.heavy),
    ('Hopeful', AppIcons.growth),
    ('Need support', AppIcons.support),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final community = context.watch<CommunityProvider>();
    final flaggedWords = community.scanSensitiveWords(_controller.text);

    return GradientScaffold(
      appBar: AppBar(
        title: const Text('Anonymous Community'),
        actions: [
          IconButton(
            tooltip: 'Safety rules',
            onPressed: _showSafetyRules,
            icon: const Icon(AppIcons.safety),
          ),
        ],
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(22, 8, 22, 114),
        children: [
          const Text(
            'Share what feels heavy, safely.',
            style: TextStyle(
              color: AppColors.deepGreenText,
              fontFamily: 'Georgia',
              fontSize: 36,
              height: 1.06,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Your public identity stays hidden. PSYCHAM keeps account links privately for safety and moderation only.',
            style: TextStyle(color: AppColors.textMuted, fontSize: 16, height: 1.45, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 22),
          _ComposerCard(
            controller: _controller,
            moodTag: _moodTag,
            moods: _moods,
            flaggedWords: flaggedWords,
            result: _lastResult,
            banned: community.isCurrentUserBanned,
            violationCount: community.currentUserModeration.violationCount,
            onMoodSelected: (value) => setState(() => _moodTag = value),
            onChanged: () => setState(() {}),
            onSubmit: _submit,
          ),
          const SizedBox(height: 22),
          const _ModerationPromiseCard(),
          const SizedBox(height: 22),
          const Row(
            children: [
              WellnessIconTile(icon: AppIcons.community, size: 46, iconSize: 24),
              SizedBox(width: 10),
              Text('Community reflections', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
            ],
          ),
          const SizedBox(height: 14),
          ...community.posts.map(
            (post) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _CommunityPostCard(
                post: post,
                reportReasons: community.reportReasons,
                onReport: (reason) {
                  community.reportPost(post.id, reason);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Thank you. This report was sent for review.')),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _submit() {
    final community = context.read<CommunityProvider>();
    final result = community.submitPost(content: _controller.text, moodTag: _moodTag);
    setState(() {
      _lastResult = result;
      if (result.status == CommunitySubmitStatus.accepted) _controller.clear();
    });
  }

  void _showSafetyRules() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return const Padding(
          padding: EdgeInsets.fromLTRB(22, 8, 22, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Community safety rules', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
              SizedBox(height: 12),
              Text('We reject harassment, bullying, hate speech, threats, exploitation, insults, and violent language.'),
              SizedBox(height: 8),
              Text('Self-harm language opens crisis support instead of treating the person as a rule-breaker.'),
              SizedBox(height: 8),
              Text('Three repeated safety violations can suspend an account until admin review.'),
            ],
          ),
        );
      },
    );
  }
}

class _ComposerCard extends StatelessWidget {
  const _ComposerCard({
    required this.controller,
    required this.moodTag,
    required this.moods,
    required this.flaggedWords,
    required this.result,
    required this.banned,
    required this.violationCount,
    required this.onMoodSelected,
    required this.onChanged,
    required this.onSubmit,
  });

  final TextEditingController controller;
  final String moodTag;
  final List<(String, IconData)> moods;
  final List<String> flaggedWords;
  final CommunitySubmitResult? result;
  final bool banned;
  final int violationCount;
  final ValueChanged<String> onMoodSelected;
  final VoidCallback onChanged;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final showCrisis = result?.status == CommunitySubmitStatus.crisisSupport;
    final showWarning = result != null && result!.status != CommunitySubmitStatus.accepted;

    return FloatingInsightCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const WellnessIconTile(icon: AppIcons.anonymous, size: 48, iconSize: 25),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  banned ? 'Posting is paused' : 'Post anonymously',
                  style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900),
                ),
              ),
              _StrikePill(count: violationCount),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: controller,
            enabled: !banned,
            minLines: 4,
            maxLines: 7,
            onChanged: (_) => onChanged(),
            decoration: const InputDecoration(
              hintText: 'Rant, reflect, or share what you need support with...',
            ),
          ),
          if (controller.text.trim().isNotEmpty) ...[
            const SizedBox(height: 14),
            _SensitivePreview(text: controller.text, flaggedWords: flaggedWords),
          ],
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: moods.map((item) {
              return MoodChip(
                label: item.$1,
                icon: item.$2,
                selected: moodTag == item.$1,
                onTap: banned ? () {} : () => onMoodSelected(item.$1),
              );
            }).toList(),
          ),
          if (showWarning) ...[
            const SizedBox(height: 14),
            _WarningBox(result: result!, crisis: showCrisis),
          ],
          const SizedBox(height: 16),
          AppPrimaryButton(
            label: banned ? 'Account suspended' : 'Share anonymously',
            icon: banned ? AppIcons.blocked : AppIcons.care,
            onPressed: banned ? null : onSubmit,
          ),
        ],
      ),
    );
  }
}

class _SensitivePreview extends StatelessWidget {
  const _SensitivePreview({required this.text, required this.flaggedWords});

  final String text;
  final List<String> flaggedWords;

  @override
  Widget build(BuildContext context) {
    if (flaggedWords.isEmpty) {
      return const Text(
        'Preview looks safe so far.',
        style: TextStyle(color: AppColors.primaryGreen, fontWeight: FontWeight.w800),
      );
    }

    final pattern = RegExp(
      flaggedWords.map(RegExp.escape).join('|'),
      caseSensitive: false,
    );
    final spans = <TextSpan>[];
    var start = 0;
    for (final match in pattern.allMatches(text)) {
      if (match.start > start) spans.add(TextSpan(text: text.substring(start, match.start)));
      spans.add(
        TextSpan(
          text: text.substring(match.start, match.end),
          style: const TextStyle(
            color: AppColors.crisisRed,
            fontWeight: FontWeight.w900,
            backgroundColor: Color(0x22D66A5C),
          ),
        ),
      );
      start = match.end;
    }
    if (start < text.length) spans.add(TextSpan(text: text.substring(start)));

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.crisisRed.withValues(alpha: 0.24)),
      ),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(color: AppColors.deepGreenText, height: 1.45),
          children: spans,
        ),
      ),
    );
  }
}

class _WarningBox extends StatelessWidget {
  const _WarningBox({required this.result, required this.crisis});

  final CommunitySubmitResult result;
  final bool crisis;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: crisis ? AppColors.deepGreenText : AppColors.crisisRed.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: crisis ? AppColors.deepGreenText : AppColors.crisisRed.withValues(alpha: 0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(crisis ? AppIcons.support : AppIcons.warning, color: crisis ? AppColors.lightCream : AppColors.crisisRed),
              const SizedBox(width: 8),
              Text(
                crisis ? 'You Are Not Alone' : 'Community safety warning',
                style: TextStyle(color: crisis ? AppColors.lightCream : AppColors.deepGreenText, fontWeight: FontWeight.w900),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            result.message,
            style: TextStyle(color: crisis ? AppColors.lightCream : AppColors.deepGreenText, height: 1.35, fontWeight: FontWeight.w700),
          ),
          if (result.flaggedWords.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Flagged: ${result.flaggedWords.join(', ')}',
              style: TextStyle(color: crisis ? AppColors.mintGreenExact : AppColors.crisisRed, fontWeight: FontWeight.w800),
            ),
          ],
        ],
      ),
    );
  }
}

class _StrikePill extends StatelessWidget {
  const _StrikePill({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: count == 0 ? AppColors.mintGreenExact : AppColors.warmYellowExact,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '$count/3 strikes',
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: AppColors.deepGreenText),
      ),
    );
  }
}

class _CommunityPostCard extends StatelessWidget {
  const _CommunityPostCard({
    required this.post,
    required this.reportReasons,
    required this.onReport,
  });

  final CommunityPost post;
  final List<String> reportReasons;
  final ValueChanged<String> onReport;

  @override
  Widget build(BuildContext context) {
    return FloatingInsightCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const WellnessIconTile(icon: AppIcons.anonymous, size: 46, iconSize: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(post.anonymousName, style: const TextStyle(fontWeight: FontWeight.w900)),
                    Text(
                      DateFormat('MMM d, h:mm a').format(post.createdAt),
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 12, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Report post',
                onPressed: () => _showReportSheet(context),
                icon: const Icon(AppIcons.report, color: AppColors.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(post.content, style: const TextStyle(fontSize: 16, height: 1.45, fontWeight: FontWeight.w600)),
          const SizedBox(height: 14),
          Row(
            children: [
              Chip(
                avatar: const Icon(AppIcons.calm, size: 18),
                label: Text(post.moodTag),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () {},
                icon: const Icon(AppIcons.care, size: 18),
                label: const Text('Support'),
              ),
              if (post.reportCount > 0)
                Text('${post.reportCount} reports', style: const TextStyle(color: AppColors.crisisRed, fontWeight: FontWeight.w800)),
            ],
          ),
        ],
      ),
    );
  }

  void _showReportSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
          children: [
            const Text('Report this post', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            const Text('Reports are reviewed for community safety.'),
            const SizedBox(height: 12),
            ...reportReasons.map(
              (reason) => ListTile(
                leading: const Icon(AppIcons.safety),
                title: Text(reason),
                onTap: () {
                  Navigator.of(context).pop();
                  onReport(reason);
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ModerationPromiseCard extends StatelessWidget {
  const _ModerationPromiseCard();

  @override
  Widget build(BuildContext context) {
    return const FloatingInsightCard(
      color: AppColors.deepGreenText,
      padding: EdgeInsets.all(18),
      child: Row(
        children: [
          WellnessIconTile(icon: AppIcons.safety, size: 52, iconSize: 28, backgroundColor: AppColors.lightCream),
          SizedBox(width: 14),
          Expanded(
            child: Text(
              'Strictly moderated: harmful language is rejected, reports are reviewed, and repeated abuse can suspend an account.',
              style: TextStyle(color: AppColors.lightCream, height: 1.35, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}
