import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_icons.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/gradient_scaffold.dart';
import 'mock_professionals.dart';

class ProfessionalProfileScreen extends StatelessWidget {
  const ProfessionalProfileScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final professional = findProfessional(id);

    return GradientScaffold(
      appBar: AppBar(title: const Text('Someone to support you')),
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const CircleAvatar(radius: 34, child: Icon(AppIcons.support, size: 34)),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(professional.name, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
                          Text(professional.specialty, style: const TextStyle(color: AppColors.textMuted)),
                        ],
                      ),
                    ),
                    const Icon(AppIcons.verified, color: AppColors.brightMint),
                  ],
                ),
                const SizedBox(height: 18),
                Text(professional.bio),
                const SizedBox(height: 16),
                _InfoRow(label: 'Experience', value: professional.experience),
                _InfoRow(label: 'Language', value: professional.language),
                _InfoRow(label: 'Price', value: '${professional.priceFcfa} FCFA'),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text('Gentle times to talk', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: professional.availableSlots.map((slot) => Chip(label: Text(slot), avatar: const Icon(AppIcons.schedule, size: 18))).toList(),
          ),
          const SizedBox(height: 24),
          AppButton(label: 'Talk to a Professional', icon: AppIcons.booking, onPressed: () => context.go('/professionals/$id/book')),
        ],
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
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 92, child: Text(label, style: const TextStyle(color: AppColors.textMuted))),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w700))),
        ],
      ),
    );
  }
}
