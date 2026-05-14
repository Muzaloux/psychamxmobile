import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_icons.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/app_primary_button.dart';
import '../../widgets/brand_mark.dart';
import '../../widgets/floating_insight_card.dart';
import '../../widgets/soft_gradient_background.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height;
    final compact = height < 720;

    return Scaffold(
      body: SoftGradientBackground(
        padding: EdgeInsets.zero,
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
                child: ConstrainedBox(
                  constraints:
                      BoxConstraints(minHeight: constraints.maxHeight - 42),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const BrandMark(
                              width: 72, height: 72, fit: BoxFit.contain),
                          const Spacer(),
                          TextButton(
                              onPressed: () => context.go('/auth/user/login'),
                              child: const Text('Log in')),
                        ],
                      ),
                      SizedBox(height: compact ? 18 : 34),
                      Center(
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              width: compact ? 178 : 220,
                              height: compact ? 178 : 220,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withValues(alpha: 0.55),
                              ),
                            ),
                            Transform.rotate(
                              angle: -0.14,
                              child: Container(
                                width: compact ? 132 : 164,
                                height: compact ? 148 : 184,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      AppColors.softYellow,
                                      AppColors.paleMint,
                                      AppColors.mistGreen
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(50),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.deepGreen
                                          .withValues(alpha: 0.14),
                                      blurRadius: 36,
                                      offset: const Offset(0, 20),
                                    ),
                                  ],
                                ),
                                child: Icon(AppIcons.lotus,
                                    size: compact ? 56 : 70,
                                    color: AppColors.deepGreen),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: compact ? 22 : 32),
                      Text(
                        'Take a breath.\nYou are in a safe space.',
                        style: TextStyle(
                          fontSize: compact ? 36 : 43,
                          height: 1.04,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'A calm companion for the moments that feel too loud. PSYCHAM helps you pause, reflect, and find support gently.',
                        style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 17,
                            height: 1.55,
                            fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 24),
                      FloatingInsightCard(
                        padding: const EdgeInsets.all(18),
                        child: Row(
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                  color: AppColors.panel,
                                  borderRadius: BorderRadius.circular(18)),
                              child: const Icon(AppIcons.safety,
                                  color: AppColors.deepGreen),
                            ),
                            const SizedBox(width: 14),
                            const Expanded(
                              child: Text(
                                'Private reflections. Gentle guidance. Deeper help when you are ready.',
                                style: TextStyle(
                                    fontWeight: FontWeight.w800, height: 1.35),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      AppPrimaryButton(
                          label: 'Enter my safe space',
                          dark: true,
                          onPressed: () => context.go('/role')),
                      const SizedBox(height: 10),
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
            },
          ),
        ),
      ),
    );
  }
}
