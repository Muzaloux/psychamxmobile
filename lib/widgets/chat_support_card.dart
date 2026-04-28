import 'package:flutter/material.dart';

import '../core/constants/app_icons.dart';
import '../core/theme/app_colors.dart';
import 'app_primary_button.dart';
import 'floating_insight_card.dart';
import 'wellness_icon_tile.dart';

class ChatSupportCard extends StatelessWidget {
  const ChatSupportCard({
    super.key,
    required this.onStartChat,
    required this.onMoodCheck,
  });

  final VoidCallback onStartChat;
  final VoidCallback onMoodCheck;

  @override
  Widget build(BuildContext context) {
    return FloatingInsightCard(
      color: AppColors.deepGreenText,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: WellnessIconTile(
              icon: AppIcons.lotus,
              size: 88,
              iconSize: 46,
              backgroundColor: AppColors.warmYellowExact,
              tooltip: 'Start AI support chat',
              onTap: onStartChat,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Take a breath. You are in a safe space.',
            style: TextStyle(
              color: AppColors.lightCream,
              fontSize: 30,
              fontWeight: FontWeight.w900,
              height: 1.08,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'PSYCHAM can listen with you first. You can speak slowly, privately, and only as much as you want.',
            style: TextStyle(
                color: Color(0xFFD7DDCF),
                height: 1.55,
                fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 22),
          AppPrimaryButton(
              label: "I'm here. Let's talk.",
              icon: AppIcons.care,
              onPressed: onStartChat),
          const SizedBox(height: 12),
          TextButton(
            onPressed: onMoodCheck,
            child: const Text(
              'Check in with my mood first',
              style: TextStyle(
                  color: AppColors.mistGreen, fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
  }
}
