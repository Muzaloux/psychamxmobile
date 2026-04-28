import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_icons.dart';
import '../../core/theme/app_colors.dart';
import '../../models/community_post.dart';
import '../../models/user_moderation.dart';
import '../../providers/community_provider.dart';
import '../../widgets/floating_insight_card.dart';
import '../../widgets/gradient_scaffold.dart';
import '../../widgets/psycham_back_button.dart';
import '../../widgets/wellness_icon_tile.dart';

class AdminModerationScreen extends StatelessWidget {
  const AdminModerationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final community = context.watch<CommunityProvider>();

    return GradientScaffold(
      appBar: AppBar(
        title: const Text('Admin Moderation'),
        leading: const PsychamBackButton(fallbackLocation: '/community'),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(22, 12, 22, 34),
        children: [
          const Text(
            'Community safety review',
            style: TextStyle(
              color: AppColors.deepGreenText,
              fontFamily: 'Georgia',
              fontSize: 34,
              height: 1.08,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Admin-only view for reports, flagged posts, strike counts, bans, and content removal.',
            style: TextStyle(
                color: AppColors.textMuted,
                height: 1.45,
                fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 22),
          _MetricRow(
            flagged: community.flaggedPosts.length,
            reports: community.reports.length,
            users: community.moderationUsers.length,
          ),
          const SizedBox(height: 22),
          const Text('Flagged posts',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          const SizedBox(height: 12),
          if (community.flaggedPosts.isEmpty)
            const FloatingInsightCard(
                child: Text('No flagged posts waiting right now.'))
          else
            ...community.flaggedPosts.map(
              (post) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _FlaggedPostCard(post: post),
              ),
            ),
          const SizedBox(height: 18),
          const Text('User moderation',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          const SizedBox(height: 12),
          ...community.moderationUsers.map(
            (user) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _UserModerationCard(user: user),
            ),
          ),
          const SizedBox(height: 18),
          const Text('Reports',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          const SizedBox(height: 12),
          if (community.reports.isEmpty)
            const FloatingInsightCard(child: Text('No community reports yet.'))
          else
            ...community.reports.map(
              (report) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: FloatingInsightCard(
                  child: Text(
                    '${report.reason} • post ${report.postId} • ${DateFormat('MMM d, h:mm a').format(report.createdAt)}',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow(
      {required this.flagged, required this.reports, required this.users});

  final int flagged;
  final int reports;
  final int users;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
            child: _Metric(
                label: 'Flagged', value: flagged, icon: AppIcons.warning)),
        const SizedBox(width: 10),
        Expanded(
            child: _Metric(
                label: 'Reports', value: reports, icon: AppIcons.report)),
        const SizedBox(width: 10),
        Expanded(
            child: _Metric(label: 'Users', value: users, icon: AppIcons.users)),
      ],
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value, required this.icon});

  final String label;
  final int value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return FloatingInsightCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          WellnessIconTile(
            icon: icon,
            size: 42,
            iconSize: 22,
            tooltip: '$label moderation count',
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                  content: Text(
                      '$label currently has $value item${value == 1 ? '' : 's'}.')),
            ),
          ),
          const SizedBox(height: 8),
          Text('$value',
              style:
                  const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          Text(label,
              style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class _FlaggedPostCard extends StatelessWidget {
  const _FlaggedPostCard({required this.post});

  final CommunityPost post;

  @override
  Widget build(BuildContext context) {
    final community = context.read<CommunityProvider>();
    return FloatingInsightCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Account: ${post.userId}',
              style: const TextStyle(
                  color: AppColors.crisisRed, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          Text(post.content,
              style: const TextStyle(height: 1.4, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text('Flagged words: ${post.flaggedWords.join(', ')}',
              style: const TextStyle(color: AppColors.textMuted)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => community.deletePost(post.id),
                  icon: const Icon(AppIcons.delete),
                  label: const Text('Delete'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () =>
                      community.banUser(post.userId, 'Severe harmful content'),
                  icon: const Icon(AppIcons.blocked),
                  label: const Text('Ban'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _UserModerationCard extends StatelessWidget {
  const _UserModerationCard({required this.user});

  final UserModeration user;

  @override
  Widget build(BuildContext context) {
    final community = context.read<CommunityProvider>();
    return FloatingInsightCard(
      child: Row(
        children: [
          WellnessIconTile(
            icon: user.banned ? AppIcons.blocked : AppIcons.safety,
            size: 48,
            iconSize: 25,
            tooltip: user.banned ? 'Banned user status' : 'Active user status',
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                  content: Text(user.banned
                      ? 'This account is currently suspended.'
                      : 'This account can still participate.')),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user.email,
                    style: const TextStyle(fontWeight: FontWeight.w900)),
                Text(
                  '${user.violationCount}/3 strikes${user.banned ? ' • banned' : ''}',
                  style: TextStyle(
                      color: user.banned
                          ? AppColors.crisisRed
                          : AppColors.textMuted,
                      fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () {
              if (user.banned) {
                community.unbanUser(user.userId);
              } else {
                community.banUser(user.userId, 'Manual admin suspension');
              }
            },
            child: Text(user.banned ? 'Unban' : 'Ban'),
          ),
        ],
      ),
    );
  }
}
