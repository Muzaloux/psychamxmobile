import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_icons.dart';
import '../../providers/booking_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/gradient_scaffold.dart';

class BookingConfirmationScreen extends StatelessWidget {
  const BookingConfirmationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final booking = context.watch<BookingProvider>().latestBooking;

    return GradientScaffold(
      appBar: AppBar(title: const Text('You are supported')),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Spacer(),
              AppCard(
                child: Column(
                  children: [
                    const CircleAvatar(radius: 38, child: Icon(AppIcons.success, size: 38)),
                    const SizedBox(height: 18),
                    Text('You have support ahead', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
                    const SizedBox(height: 10),
                    Text(
                      booking == null ? 'We will help you find the right support.' : '${booking.professional.name}\n${booking.timeSlot}',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const Spacer(),
              AppButton(label: 'View my support times', icon: AppIcons.booking, onPressed: () => context.go('/sessions')),
              const SizedBox(height: 10),
              AppButton(label: 'Back home', isOutlined: true, onPressed: () => context.go('/home')),
            ],
          ),
        ),
      ),
    );
  }
}
