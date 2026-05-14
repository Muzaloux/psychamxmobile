import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_icons.dart';
import '../../core/theme/app_colors.dart';
import '../../models/professional.dart';
import '../../services/supabase_service.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/gradient_scaffold.dart';
import '../../widgets/psycham_back_button.dart';
import 'mock_professionals.dart';

class ProfessionalProfileScreen extends StatelessWidget {
  const ProfessionalProfileScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final supabase = const SupabaseService();
    final dark = Theme.of(context).brightness == Brightness.dark;

    return GradientScaffold(
      appBar: AppBar(
        title: const Text('Someone to support you'),
        leading: const PsychamBackButton(fallbackLocation: '/professionals'),
      ),
      child: FutureBuilder<Professional>(
        future: supabase.isConfigured
            ? supabase.getProfessional(id)
            : Future.value(findProfessional(id)),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              snapshot.data == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError && snapshot.data == null) {
            return const Center(
              child: Text(
                'We couldn’t load this right now. Please try again.',
                textAlign: TextAlign.center,
              ),
            );
          }
          final professional = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 88,
                          height: 88,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: dark
                                ? AppColors.darkElevated
                                : AppColors.mintGreenExact,
                            border: Border.all(
                              color: dark
                                  ? AppColors.darkPrimaryGreen
                                      .withValues(alpha: 0.52)
                                  : AppColors.softGreen,
                              width: 1.5,
                            ),
                          ),
                          child: Icon(
                            AppIcons.profile,
                            color: dark
                                ? AppColors.darkPrimaryGreen
                                : AppColors.primaryGreen,
                            size: 38,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(professional.name,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(fontWeight: FontWeight.w900)),
                              Text(professional.specialty,
                                  style: TextStyle(
                                      color: Theme.of(context).brightness ==
                                              Brightness.dark
                                          ? AppColors.darkMutedText
                                          : AppColors.textMuted)),
                            ],
                          ),
                        ),
                        if (professional.verified)
                          const Icon(AppIcons.verified,
                              color: AppColors.brightMint),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(professional.bio),
                    const SizedBox(height: 16),
                    _InfoRow(
                        label: 'Experience', value: professional.experience),
                    _InfoRow(label: 'Language', value: professional.language),
                    _InfoRow(
                        label: 'Specialties',
                        value: professional.specialties.isEmpty
                            ? 'Support that meets you where you are'
                            : professional.specialties.join(', ')),
                    if (professional.location != null)
                      _InfoRow(
                          label: 'Location', value: professional.location!),
                    _InfoRow(
                        label: 'Price',
                        value: '${professional.priceFcfa} FCFA'),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Text('Gentle times to talk',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w900)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: professional.availableSlots
                    .map((slot) => Chip(
                        label: Text(slot),
                        avatar: const Icon(AppIcons.schedule, size: 18)))
                    .toList(),
              ),
              const SizedBox(height: 18),
              Text('Session type',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w900)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: professional.sessionTypes
                    .map((type) => Chip(
                        label: Text(type),
                        avatar: const Icon(AppIcons.session, size: 18)))
                    .toList(),
              ),
              const SizedBox(height: 24),
              AppButton(
                  label: 'Book Session',
                  icon: AppIcons.booking,
                  onPressed: () => context.go('/professionals/$id/book')),
            ],
          );
        },
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
              width: 92,
              child: Text(label,
                  style: TextStyle(
                      color: dark
                          ? AppColors.darkMutedText
                          : AppColors.textMuted))),
          Expanded(
              child: Text(value,
                  style: const TextStyle(fontWeight: FontWeight.w700))),
        ],
      ),
    );
  }
}
