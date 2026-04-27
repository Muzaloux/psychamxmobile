import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_icons.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/app_primary_button.dart';
import '../../widgets/floating_insight_card.dart';
import '../../widgets/soft_gradient_background.dart';
import '../../widgets/wellness_icon_tile.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SoftGradientBackground(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Image.asset('assets/images/psycham_logo.png', width: 58, height: 58, fit: BoxFit.contain),
                const SizedBox(width: 10),
                const Text('PSYCHAM', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                const Spacer(),
                TextButton(onPressed: () => context.go('/login'), child: const Text('Log in')),
              ],
            ),
            const Spacer(),
            Center(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 230,
                    height: 230,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.55),
                    ),
                  ),
                  Transform.rotate(
                    angle: -0.14,
                    child: Container(
                      width: 164,
                      height: 186,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [AppColors.softYellow, AppColors.paleMint, AppColors.mistGreen],
                        ),
                        borderRadius: BorderRadius.circular(56),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.deepGreen.withValues(alpha: 0.14),
                            blurRadius: 36,
                            offset: const Offset(0, 20),
                          ),
                        ],
                      ),
                      child: const Icon(AppIcons.profile, size: 74, color: AppColors.deepGreen),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'Take a breath.\nYou are in a safe space.',
              style: TextStyle(fontSize: 43, height: 1.04, fontWeight: FontWeight.w900, letterSpacing: 0),
            ),
            const SizedBox(height: 16),
            const Text(
              'A calm companion for the moments that feel too loud. PSYCHAM helps you pause, reflect, and find support gently.',
              style: TextStyle(color: AppColors.textMuted, fontSize: 17, height: 1.55, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 28),
            FloatingInsightCard(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(color: AppColors.panel, borderRadius: BorderRadius.circular(18)),
                    child: const Icon(AppIcons.safety, color: AppColors.deepGreen),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Text(
                      'Private reflections. Gentle guidance. Deeper help when you are ready.',
                      style: TextStyle(fontWeight: FontWeight.w800, height: 1.35),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                WellnessIconTile(icon: AppIcons.growth, size: 52, iconSize: 27),
                WellnessIconTile(icon: AppIcons.care, size: 52, iconSize: 27),
                WellnessIconTile(icon: AppIcons.chat, size: 52, iconSize: 27),
                WellnessIconTile(icon: AppIcons.support, size: 52, iconSize: 27),
              ],
            ),
            const Spacer(),
            AppPrimaryButton(label: 'Enter my safe space', dark: true, onPressed: () => context.go('/home')),
            const SizedBox(height: 12),
            Center(
              child: TextButton(
                onPressed: () => context.go('/role'),
                child: const Text('Choose how I continue'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
