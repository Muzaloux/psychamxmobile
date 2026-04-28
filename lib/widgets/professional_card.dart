import 'package:flutter/material.dart';

import '../core/constants/app_icons.dart';
import '../core/theme/app_colors.dart';
import '../models/professional.dart';
import 'app_button.dart';
import 'app_card.dart';

class ProfessionalCard extends StatelessWidget {
  const ProfessionalCard({
    super.key,
    required this.professional,
    required this.onViewProfile,
  });

  final Professional professional;
  final VoidCallback onViewProfile;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color:
                      dark ? AppColors.darkElevated : AppColors.mintGreenExact,
                  border: Border.all(
                    color: dark
                        ? AppColors.darkPrimaryGreen.withValues(alpha: 0.5)
                        : AppColors.softGreen,
                    width: 1.4,
                  ),
                ),
                child: Icon(
                  AppIcons.profile,
                  color: dark
                      ? AppColors.darkPrimaryGreen
                      : AppColors.primaryGreen,
                  size: 30,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(professional.name,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800)),
                    Text(professional.specialty,
                        style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),
              if (professional.verified)
                const Tooltip(
                    message: 'Verified safe support',
                    child: Icon(AppIcons.verified, color: Colors.green)),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            professional.specialties.isEmpty
                ? 'Support that meets you where you are.'
                : professional.specialties.take(3).join(' • '),
            style: TextStyle(
                color: dark ? AppColors.darkMutedText : AppColors.textMuted,
                height: 1.35,
                fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(
                  label: Text(professional.language),
                  avatar: const Icon(AppIcons.language, size: 18)),
              Chip(
                  label: Text('${professional.priceFcfa} FCFA'),
                  avatar: const Icon(AppIcons.payment, size: 18)),
            ],
          ),
          const SizedBox(height: 14),
          AppButton(
              label: 'Book Session',
              icon: AppIcons.support,
              onPressed: onViewProfile),
        ],
      ),
    );
  }
}
