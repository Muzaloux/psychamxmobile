import 'package:flutter/material.dart';

import '../core/constants/app_icons.dart';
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
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
                child: Text(professional.name.split(' ').last.substring(0, 1)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(professional.name, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                    Text(professional.specialty, style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),
              if (professional.verified)
                const Tooltip(message: 'Verified safe support', child: Icon(AppIcons.verified, color: Colors.green)),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(label: Text(professional.language), avatar: const Icon(AppIcons.language, size: 18)),
              Chip(label: Text('${professional.priceFcfa} FCFA'), avatar: const Icon(AppIcons.payment, size: 18)),
            ],
          ),
          const SizedBox(height: 14),
          AppButton(label: 'Meet this support person', icon: AppIcons.support, onPressed: onViewProfile),
        ],
      ),
    );
  }
}
