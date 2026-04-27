import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_icons.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/booking_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/gradient_scaffold.dart';
import '../professionals/mock_professionals.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key, required this.id});

  final String id;

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  String? _slot;

  @override
  Widget build(BuildContext context) {
    final professional = findProfessional(widget.id);

    return GradientScaffold(
      appBar: AppBar(title: const Text('Choose a time to talk')),
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(professional.name, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
                const SizedBox(height: 6),
                Text('${professional.specialty} - ${professional.priceFcfa} FCFA'),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text('What time feels easiest?', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 12),
          ...professional.availableSlots.map(
            (slot) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                onTap: () => setState(() => _slot = slot),
                leading: Icon(
                  _slot == slot ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                  color: Theme.of(context).colorScheme.primary,
                ),
                title: Text(slot),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                tileColor: AppColors.cardBackground,
                textColor: AppColors.textLight,
              ),
            ),
          ),
          const SizedBox(height: 10),
          AppButton(
            label: 'Save this support time',
            icon: AppIcons.success,
            onPressed: _slot == null
                ? null
                : () {
                    context.read<BookingProvider>().confirm(professional: professional, timeSlot: _slot!);
                    context.go('/booking-confirmation');
                  },
          ),
        ],
      ),
    );
  }
}
