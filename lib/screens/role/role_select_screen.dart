import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/gradient_scaffold.dart';

class RoleSelectScreen extends StatelessWidget {
  const RoleSelectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconButton(
                tooltip: 'Back',
                onPressed: () => context.go('/onboarding'),
                icon: const Icon(Icons.arrow_back_ios_new,
                    color: AppColors.textLight),
              ),
              const SizedBox(height: 28),
              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircleAvatar(
                      radius: 30,
                      backgroundColor: AppColors.panel,
                      child: Icon(Icons.bolt, color: AppColors.brightMint),
                    ),
                    const SizedBox(width: 14),
                    Text(
                      'Choose your safe space',
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.w900),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 44),
              const Center(
                child: Text(
                  'What kind of support feels right today?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textLight,
                    fontSize: 38,
                    fontWeight: FontWeight.w900,
                    height: 1.14,
                  ),
                ),
              ),
              const SizedBox(height: 48),
              _RoleCard(
                title: 'Continue as User',
                subtitle:
                    'Begin with reflection, mood support, sessions, and a calm companion.',
                onTap: () {
                  context.read<AuthProvider>().continueAsUser();
                  context.go('/auth/user/login');
                },
              ),
              const SizedBox(height: 22),
              _RoleCard(
                title: 'Continue as Professional',
                subtitle:
                    'Sign in for practitioner access, verification, and session management.',
                onTap: () {
                  context.read<AuthProvider>().continueAsProfessional();
                  context.go('/auth/professional/login');
                },
              ),
              const Spacer(),
              const Center(
                child: Text(
                  'You can begin gently. Deeper care is always close.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textMuted, height: 1.4),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.cardBackground,
      borderRadius: BorderRadius.circular(10),
      elevation: 8,
      shadowColor: Colors.black.withValues(alpha: 0.07),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: ConstrainedBox(
          constraints:
              const BoxConstraints(minHeight: 138, minWidth: double.infinity),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: AppColors.textLight),
                ),
                const SizedBox(height: 8),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style:
                      const TextStyle(color: AppColors.textMuted, height: 1.35),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
