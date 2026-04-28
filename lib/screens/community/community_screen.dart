import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_icons.dart';
import '../../core/layout/bottom_nav_metrics.dart';
import '../../core/theme/app_colors.dart';
import '../../models/community_post.dart';
import '../../providers/community_provider.dart';
import '../../widgets/app_primary_button.dart';
import '../../widgets/floating_insight_card.dart';
import '../../widgets/gradient_scaffold.dart';
import '../../widgets/mood_chip.dart';
import '../../widgets/nature_background.dart';
import '../../widgets/wellness_icon_tile.dart';

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  final _controller = TextEditingController();
  String _moodTag = 'Stressed';
  String _category = 'Rant';
  String _filter = 'All';
  CommunitySubmitResult? _lastResult;

  static const _moods = [
    ('Stressed', AppIcons.heavy),
    ('Sad', AppIcons.waterDrop),
    ('Angry', AppIcons.warning),
    ('Confused', AppIcons.mindHeart),
    ('Hopeful', AppIcons.sunrise),
    ('Grateful', AppIcons.care),
    ('Need Advice', AppIcons.supportChat),
  ];
  static const _categories = ['Rant', 'Question', 'Support', 'Reflection'];
  static const _filters = ['All', 'Rants', 'Support', 'Questions', 'Healing'];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<CommunityProvider>().loadCommunity();
      if (mounted) _ensureGuidelinesAccepted();
    });
  }

  @override
  Widget build(BuildContext context) {
    final community = context.watch<CommunityProvider>();
    final posts = community.posts.where((post) {
      return switch (_filter) {
        'Rants' => post.category == 'Rant',
        'Support' => post.category == 'Support',
        'Questions' => post.category == 'Question',
        'Healing' => post.category == 'Reflection' || post.moodTag == 'Hopeful',
        _ => true,
      };
    }).toList();

    return GradientScaffold(
      natureType: NatureBackgroundType.mixed,
      natureOpacity: 0.12,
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
      child: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(22, 8, 22, 178),
            children: [
              const Text(
                'Anonymous Community',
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
                'Share freely. Support kindly.',
                style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 16,
                    height: 1.45,
                    fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 22),
              const _ModerationPromiseCard(),
              const SizedBox(height: 22),
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemBuilder: (context, index) {
                    final filter = _filters[index];
                    final selected = filter == _filter;
                    return ChoiceChip(
                      label: Text(filter),
                      selected: selected,
                      onSelected: (_) => setState(() => _filter = filter),
                    );
                  },
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemCount: _filters.length,
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  WellnessIconTile(
                    icon: AppIcons.community,
                    size: 46,
                    iconSize: 24,
                    tooltip: 'Community safety rules',
                    onTap: _showSafetyRules,
                  ),
                  const SizedBox(width: 10),
                  const Text('Community reflections',
                      style:
                          TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                ],
              ),
              const SizedBox(height: 14),
              ...posts.map(
                (post) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _CommunityPostCard(
                    post: post,
                    reportReasons: community.reportReasons,
                    onLike: () => community.toggleLike(post.id),
                    onComment: (content) => community.submitComment(
                        postId: post.id, content: content),
                    onReportComment: (commentId, reason) =>
                        community.reportComment(commentId, reason),
                    onReport: (reason) async {
                      await community.reportPost(post.id, reason);
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text(
                                'Thank you. This report was sent for review.')),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
          Positioned(
            right: 22,
            bottom: BottomNavMetrics.floatingActionBottom(context),
            child: FloatingActionButton.extended(
              heroTag: 'community-post',
              backgroundColor: AppColors.primaryGreen,
              foregroundColor: AppColors.lightCream,
              elevation: 8,
              onPressed: _showCreatePost,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Post'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    final community = context.read<CommunityProvider>();
    final result = await community.submitPost(
      content: _controller.text,
      moodTag: _moodTag,
      category: _category,
    );
    if (!mounted) return;
    setState(() {
      _lastResult = result;
      if (result.status == CommunitySubmitStatus.accepted) {
        _controller.clear();
      }
    });
  }

  void _showCreatePost() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) {
        final community = context.watch<CommunityProvider>();
        return Padding(
          padding: EdgeInsets.fromLTRB(
              18, 8, 18, 18 + MediaQuery.viewInsetsOf(context).bottom),
          child: _ComposerCard(
            controller: _controller,
            moodTag: _moodTag,
            category: _category,
            categories: _categories,
            moods: _moods,
            flaggedWords: community.scanSensitiveWords(_controller.text),
            result: _lastResult,
            banned: community.isCurrentUserBanned,
            violationCount: community.currentUserModeration.violationCount,
            onMoodSelected: (value) => setState(() => _moodTag = value),
            onCategorySelected: (value) => setState(() => _category = value),
            onChanged: () => setState(() {}),
            onSubmit: () async {
              await _submit();
              if (!context.mounted) return;
              if (_lastResult?.status == CommunitySubmitStatus.accepted) {
                Navigator.of(context).pop();
              }
            },
          ),
        );
      },
    );
  }

  Future<void> _ensureGuidelinesAccepted() async {
    final prefs = await SharedPreferences.getInstance();
    final accepted = prefs.getBool('community_guidelines_accepted_v1') ?? false;
    if (accepted || !mounted) return;
    final agreed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Community Guidelines'),
        content: const Text(
          'Welcome to PSYCHAM Community. This is a safe anonymous space to share how you feel and support others. Please be kind, respectful, and avoid bullying, harassment, hate speech, threats, or harmful content. Your identity is hidden from other users, but violations can still be reviewed by admins for safety.',
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('I Understand')),
        ],
      ),
    );
    if (agreed == true) {
      await prefs.setBool('community_guidelines_accepted_v1', true);
      if (mounted) context.read<CommunityProvider>().acceptGuidelines();
    } else if (mounted) {
      Navigator.of(context).maybePop();
    }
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
              Text('Community safety rules',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
              SizedBox(height: 12),
              Text(
                  'We reject harassment, bullying, hate speech, threats, exploitation, insults, and violent language.'),
              SizedBox(height: 8),
              Text(
                  'Self-harm language opens crisis support instead of treating the person as a rule-breaker.'),
              SizedBox(height: 8),
              Text(
                  'Three repeated safety violations can suspend an account until admin review.'),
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
    required this.category,
    required this.categories,
    required this.moods,
    required this.flaggedWords,
    required this.result,
    required this.banned,
    required this.violationCount,
    required this.onMoodSelected,
    required this.onCategorySelected,
    required this.onChanged,
    required this.onSubmit,
  });

  final TextEditingController controller;
  final String moodTag;
  final String category;
  final List<String> categories;
  final List<(String, IconData)> moods;
  final List<String> flaggedWords;
  final CommunitySubmitResult? result;
  final bool banned;
  final int violationCount;
  final ValueChanged<String> onMoodSelected;
  final ValueChanged<String> onCategorySelected;
  final VoidCallback onChanged;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final showCrisis = result?.status == CommunitySubmitStatus.crisisSupport;
    final showWarning =
        result != null && result!.status != CommunitySubmitStatus.accepted;

    return FloatingInsightCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              WellnessIconTile(
                icon: AppIcons.anonymous,
                size: 48,
                iconSize: 25,
                tooltip: 'Anonymous posting note',
                onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text(
                          'Posts show as Anonymous User. Moderators can review account links only for safety.')),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  banned ? 'Posting is paused' : 'What’s on your mind?',
                  style: const TextStyle(
                      fontSize: 21, fontWeight: FontWeight.w900),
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
              hintText: 'What’s on your mind?',
            ),
          ),
          if (controller.text.trim().isNotEmpty) ...[
            const SizedBox(height: 14),
            _SensitivePreview(
                text: controller.text, flaggedWords: flaggedWords),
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
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: categories.map((item) {
              return ChoiceChip(
                label: Text(item),
                selected: category == item,
                onSelected: banned ? null : (_) => onCategorySelected(item),
              );
            }).toList(),
          ),
          if (showWarning) ...[
            const SizedBox(height: 14),
            _WarningBox(result: result!, crisis: showCrisis),
          ],
          const SizedBox(height: 16),
          AppPrimaryButton(
            label: banned ? 'Account suspended' : 'Share Anonymously',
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
        style: TextStyle(
            color: AppColors.primaryGreen, fontWeight: FontWeight.w800),
      );
    }

    final pattern = RegExp(
      flaggedWords.map(RegExp.escape).join('|'),
      caseSensitive: false,
    );
    final spans = <TextSpan>[];
    var start = 0;
    for (final match in pattern.allMatches(text)) {
      if (match.start > start) {
        spans.add(TextSpan(text: text.substring(start, match.start)));
      }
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
        color: crisis
            ? AppColors.deepGreenText
            : AppColors.crisisRed.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
            color: crisis
                ? AppColors.deepGreenText
                : AppColors.crisisRed.withValues(alpha: 0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(crisis ? AppIcons.support : AppIcons.warning,
                  color: crisis ? AppColors.lightCream : AppColors.crisisRed),
              const SizedBox(width: 8),
              Text(
                crisis ? 'You Are Not Alone' : 'Community safety warning',
                style: TextStyle(
                    color:
                        crisis ? AppColors.lightCream : AppColors.deepGreenText,
                    fontWeight: FontWeight.w900),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            result.message,
            style: TextStyle(
                color: crisis ? AppColors.lightCream : AppColors.deepGreenText,
                height: 1.35,
                fontWeight: FontWeight.w700),
          ),
          if (result.flaggedWords.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Flagged: ${result.flaggedWords.join(', ')}',
              style: TextStyle(
                  color:
                      crisis ? AppColors.mintGreenExact : AppColors.crisisRed,
                  fontWeight: FontWeight.w800),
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
        color:
            count == 0 ? AppColors.mintGreenExact : AppColors.warmYellowExact,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '$count/3 strikes',
        style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w900,
            color: AppColors.deepGreenText),
      ),
    );
  }
}

class _CommunityPostCard extends StatelessWidget {
  const _CommunityPostCard({
    required this.post,
    required this.reportReasons,
    required this.onReport,
    required this.onLike,
    required this.onComment,
    required this.onReportComment,
  });

  final CommunityPost post;
  final List<String> reportReasons;
  final ValueChanged<String> onReport;
  final VoidCallback onLike;
  final Future<CommunitySubmitResult> Function(String content) onComment;
  final Future<void> Function(String commentId, String reason) onReportComment;

  @override
  Widget build(BuildContext context) {
    return FloatingInsightCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              WellnessIconTile(
                icon: AppIcons.anonymous,
                size: 46,
                iconSize: 24,
                tooltip: 'Anonymous identity note',
                onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text(
                          'This post hides the public identity while keeping moderation accountable.')),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(post.anonymousName,
                        style: const TextStyle(fontWeight: FontWeight.w900)),
                    Text(
                      DateFormat('MMM d, h:mm a').format(post.createdAt),
                      style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12,
                          fontWeight: FontWeight.w700),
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
          Wrap(
            spacing: 8,
            children: [
              Chip(
                  label: Text(post.moodTag),
                  avatar: const Icon(AppIcons.calm, size: 18)),
              Chip(
                  label: Text(post.category),
                  avatar: const Icon(AppIcons.reflect, size: 18)),
            ],
          ),
          const SizedBox(height: 10),
          Text(post.content,
              style: const TextStyle(
                  fontSize: 16, height: 1.45, fontWeight: FontWeight.w600)),
          if (post.fileUrl != null) ...[
            const SizedBox(height: 12),
            _PostAttachmentPreview(post: post),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              TextButton.icon(
                onPressed: onLike,
                icon: Icon(
                    post.likedByCurrentUser
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    size: 18),
                label: Text('${post.likeCount}'),
              ),
              TextButton.icon(
                onPressed: () => _showCommentSheet(context),
                icon: const Icon(Icons.mode_comment_outlined, size: 18),
                label: Text('${post.commentCount}'),
              ),
              const Spacer(),
              if (post.reportCount > 0)
                Text('${post.reportCount} reports',
                    style: const TextStyle(
                        color: AppColors.crisisRed,
                        fontWeight: FontWeight.w800)),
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
            const Text('Report this post',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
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

  void _showCommentSheet(BuildContext context) {
    final controller = TextEditingController();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
              18, 8, 18, 18 + MediaQuery.viewInsetsOf(context).bottom),
          child: StatefulBuilder(
            builder: (context, setSheetState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Anonymous comments',
                      style:
                          TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 10),
                  if (post.comments.isEmpty)
                    const Text(
                        'No comments yet. A kind word can go a long way.')
                  else
                    ...post.comments.map(
                      (comment) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading:
                            const CircleAvatar(child: Icon(AppIcons.anonymous)),
                        title: Text(comment.content),
                        subtitle: Text(
                            '${comment.anonymousName} • ${DateFormat('MMM d, h:mm a').format(comment.createdAt)}'),
                        trailing: IconButton(
                          tooltip: 'Report comment',
                          icon: const Icon(AppIcons.report),
                          onPressed: () async {
                            await onReportComment(
                                comment.id, 'inappropriate content');
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text(
                                        'Thank you. Our team will review this content.')),
                              );
                            }
                          },
                        ),
                      ),
                    ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: controller,
                    minLines: 1,
                    maxLines: 3,
                    decoration: const InputDecoration(
                        hintText: 'Write anonymous support...'),
                  ),
                  const SizedBox(height: 10),
                  AppPrimaryButton(
                    label: 'Comment anonymously',
                    icon: Icons.send_rounded,
                    onPressed: () async {
                      final result = await onComment(controller.text);
                      if (!context.mounted) return;
                      if (result.status == CommunitySubmitStatus.accepted) {
                        Navigator.of(context).pop();
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(result.message)));
                      }
                    },
                  ),
                ],
              );
            },
          ),
        );
      },
    ).whenComplete(controller.dispose);
  }
}

class _PostAttachmentPreview extends StatelessWidget {
  const _PostAttachmentPreview({required this.post});

  final CommunityPost post;

  @override
  Widget build(BuildContext context) {
    final fileUrl = post.fileUrl;
    final isImage = post.fileType == 'image' ||
        (fileUrl != null &&
            RegExp(r'\.(jpg|jpeg|png|webp)$', caseSensitive: false)
                .hasMatch(fileUrl));

    if (fileUrl != null && isImage) {
      final image = fileUrl.startsWith('assets/')
          ? Image.asset(fileUrl,
              width: double.infinity, height: 152, fit: BoxFit.cover)
          : Image.network(
              fileUrl,
              width: double.infinity,
              height: 152,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const _AttachmentFallback(),
            );

      return ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          children: [
            image,
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.34),
                    ],
                  ),
                ),
              ),
            ),
            const Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Text(
                'A gentle sign of peace and unity',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  shadows: [Shadow(color: Colors.black54, blurRadius: 8)],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.mintGreenExact,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Icon(post.fileType == 'pdf'
              ? Icons.picture_as_pdf_rounded
              : Icons.image_rounded),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              fileUrl ?? 'Attached reflection',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

class _AttachmentFallback extends StatelessWidget {
  const _AttachmentFallback();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 152,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.mintGreenExact,
        borderRadius: BorderRadius.circular(22),
      ),
      alignment: Alignment.center,
      child: const Text(
        'Peace reflection image',
        style: TextStyle(fontWeight: FontWeight.w900),
      ),
    );
  }
}

class _ModerationPromiseCard extends StatelessWidget {
  const _ModerationPromiseCard();

  @override
  Widget build(BuildContext context) {
    return FloatingInsightCard(
      color: AppColors.deepGreenText,
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          WellnessIconTile(
            icon: AppIcons.safety,
            size: 52,
            iconSize: 28,
            backgroundColor: AppColors.lightCream,
            tooltip: 'Community moderation',
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                  content: Text(
                      'Reports, warnings, and account restrictions protect the community space.')),
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Text(
              'Strictly moderated: harmful language is rejected, reports are reviewed, and repeated abuse can suspend an account.',
              style: TextStyle(
                  color: AppColors.lightCream,
                  height: 1.35,
                  fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}
