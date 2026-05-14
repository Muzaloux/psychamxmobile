import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/app_primary_button.dart';
import '../../widgets/brand_mark.dart';
import '../../widgets/floating_insight_card.dart';
import '../../widgets/gradient_scaffold.dart';

class MobileAccessBlockedScreen extends StatelessWidget {
  const MobileAccessBlockedScreen({super.key, required this.role});

  final UserRole role;

  static const professionalDashboardUrl =
      'https://psychamx.vercel.app/professional/login';

  @override
  Widget build(BuildContext context) {
    final isProfessional = role == UserRole.professional;
    final message = isProfessional
        ? 'Professional accounts are managed on the web dashboard.'
        : 'Admin access is managed on the web dashboard.';

    return GradientScaffold(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const BrandMark(width: 74, height: 74),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Back',
                    onPressed: () => context.go('/role'),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const Spacer(),
              FloatingInsightCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      isProfessional
                          ? Icons.verified_user_rounded
                          : Icons.admin_panel_settings_rounded,
                      color: AppColors.primaryGreen,
                      size: 40,
                    ),
                    const SizedBox(height: 18),
                    Text(
                      message,
                      style: const TextStyle(
                        color: AppColors.deepGreenText,
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        height: 1.15,
                      ),
                    ),
                    if (isProfessional) ...[
                      const SizedBox(height: 18),
                      AppPrimaryButton(
                        label: 'Open Professional Dashboard',
                        icon: Icons.open_in_new_rounded,
                        onPressed: () => launchUrl(
                          Uri.parse(professionalDashboardUrl),
                          mode: LaunchMode.externalApplication,
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: () => context.go('/auth/user/login'),
                      child: const Text('Continue as User'),
                    ),
                  ],
                ),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
