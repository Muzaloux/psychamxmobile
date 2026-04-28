import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/app_icons.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/booking_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/gradient_scaffold.dart';
import '../../widgets/psycham_back_button.dart';

class BookingConfirmationScreen extends StatelessWidget {
  const BookingConfirmationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final booking = context.watch<BookingProvider>().latestBooking;
    final confirmed = booking?.paymentStatus == 'confirmed';

    return GradientScaffold(
      appBar: AppBar(
        title: const Text('You are supported'),
        leading: const PsychamBackButton(fallbackLocation: '/sessions'),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Spacer(),
              AppCard(
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 42,
                      backgroundColor: confirmed
                          ? Theme.of(context)
                              .colorScheme
                              .primary
                              .withValues(alpha: 0.18)
                          : AppColors.crisisRed.withValues(alpha: 0.14),
                      child: Icon(
                        confirmed ? AppIcons.success : AppIcons.warning,
                        size: 40,
                        color: confirmed
                            ? Theme.of(context).colorScheme.primary
                            : AppColors.crisisRed,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                        confirmed
                            ? 'Your session has been booked'
                            : 'Payment is not confirmed yet',
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w900)),
                    const SizedBox(height: 10),
                    Text(
                      booking == null
                          ? 'We will help you find the right support.'
                          : '${booking.professional.name}\n${booking.professional.specialty}\n${booking.timeSlot}\n${booking.sessionType}\n${booking.amountPaid ?? booking.professional.priceFcfa} FCFA paid with ${booking.paymentMethod ?? 'Mobile Money'}\nReference: ${booking.bookingReference ?? 'Pending'}\nStatus: ${confirmed ? 'Confirmed' : booking.status}',
                      textAlign: TextAlign.center,
                    ),
                    if (confirmed) ...[
                      const SizedBox(height: 16),
                      AppButton(
                        label: 'Call Professional',
                        icon: Icons.phone_rounded,
                        onPressed: booking?.professional.phone == null
                            ? () => ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text(
                                          'Phone contact will be available after professional confirmation.')),
                                )
                            : () => launchUrl(Uri(
                                  scheme: 'tel',
                                  path: booking!.professional.phone,
                                )),
                      ),
                      const SizedBox(height: 10),
                      AppButton(
                        label: 'View Professional Profile',
                        icon: AppIcons.profile,
                        isOutlined: true,
                        onPressed: () => context
                            .go('/professionals/${booking!.professional.id}'),
                      ),
                    ],
                  ],
                ),
              ),
              const Spacer(),
              AppButton(
                  label: 'View My Sessions',
                  icon: AppIcons.booking,
                  onPressed: () => context.go('/sessions')),
              const SizedBox(height: 10),
              AppButton(
                  label: 'Back home',
                  isOutlined: true,
                  onPressed: () => context.go('/home')),
            ],
          ),
        ),
      ),
    );
  }
}
