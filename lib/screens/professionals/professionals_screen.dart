import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../widgets/gradient_scaffold.dart';
import '../../widgets/professional_card.dart';
import 'mock_professionals.dart';

class ProfessionalsScreen extends StatelessWidget {
  const ProfessionalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      appBar: AppBar(title: const Text('Deeper support')),
      child: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemBuilder: (context, index) {
          final professional = mockProfessionals[index];
          final card = ProfessionalCard(
            professional: professional,
            onViewProfile: () => context.go('/professionals/${professional.id}'),
          );
          if (index != 0) return card;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Talk to someone who understands.',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900, height: 1.12),
              ),
              const SizedBox(height: 8),
              const Text(
                'When you want more than a check-in, verified professionals are here as a calm next step.',
                style: TextStyle(color: AppColors.textMuted, height: 1.45),
              ),
              const SizedBox(height: 18),
              card,
            ],
          );
        },
        separatorBuilder: (_, __) => const SizedBox(height: 14),
        itemCount: mockProfessionals.length,
      ),
    );
  }
}
