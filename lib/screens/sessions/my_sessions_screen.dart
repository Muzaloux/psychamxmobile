import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_icons.dart';
import '../../providers/booking_provider.dart';
import '../../widgets/app_card.dart';
import '../../widgets/gradient_scaffold.dart';

class MySessionsScreen extends StatelessWidget {
  const MySessionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final booking = context.watch<BookingProvider>().latestBooking;

    return GradientScaffold(
      appBar: AppBar(title: const Text('My support times')),
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (booking == null)
            const AppCard(
              child: Column(
                children: [
                  Icon(AppIcons.booking, size: 42),
                  SizedBox(height: 12),
                  Text("We'll help you find the right support."),
                ],
              ),
            )
          else
            AppCard(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const CircleAvatar(child: Icon(AppIcons.session)),
                title: Text(booking.professional.name),
                subtitle: Text('${booking.professional.specialty}\n${booking.timeSlot}'),
                trailing: const Icon(AppIcons.verified, color: Colors.green),
              ),
            ),
          const SizedBox(height: 16),
          const AppCard(
            child: Text('Privacy note: support details are stored locally in this MVP. PocketBase integration will handle authenticated storage later.'),
          ),
        ],
      ),
    );
  }
}
