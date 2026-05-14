import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_icons.dart';
import '../../core/theme/app_colors.dart';
import '../../models/professional.dart';
import '../../providers/booking_provider.dart';
import '../../services/supabase_service.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/gradient_scaffold.dart';
import '../../widgets/psycham_back_button.dart';
import '../professionals/mock_professionals.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key, required this.id});

  final String id;

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  String? _slot;
  String? _sessionType;
  String? _paymentMethod;
  final _paymentPhone = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _paymentPhone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final supabase = const SupabaseService();

    return GradientScaffold(
      appBar: AppBar(
        title: const Text('Choose a time to talk'),
        leading:
            PsychamBackButton(fallbackLocation: '/professionals/${widget.id}'),
      ),
      child: FutureBuilder<Professional>(
        future: supabase.isConfigured
            ? supabase.getProfessional(widget.id)
            : Future.value(findProfessional(widget.id)),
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
          _sessionType ??= professional.sessionTypes.first;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 170),
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(professional.name,
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w900)),
                    const SizedBox(height: 6),
                    Text(
                        '${professional.specialty} - ${professional.priceFcfa} FCFA'),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text('How would you like to meet?',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w900)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: professional.sessionTypes
                    .map((type) => ChoiceChip(
                          label: Text(type),
                          selected: _sessionType == type,
                          onSelected: (_) =>
                              setState(() => _sessionType = type),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 20),
              Text('What time feels easiest?',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w900)),
              const SizedBox(height: 12),
              ...professional.availableSlots.map(
                (slot) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    onTap: () => setState(() => _slot = slot),
                    leading: Icon(
                      _slot == slot
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    title: Text(slot),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18)),
                    tileColor: Theme.of(context).brightness == Brightness.dark
                        ? AppColors.darkSurface
                        : AppColors.cardBackground,
                    textColor: Theme.of(context).brightness == Brightness.dark
                        ? AppColors.darkCreamText
                        : AppColors.textLight,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Booking summary',
                        style: TextStyle(
                            fontSize: 19, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 8),
                    Text('Session type: ${_sessionType ?? 'Chat Session'}'),
                    Text('Selected time: ${_slot ?? 'Choose a gentle time'}'),
                    Text('Total: ${professional.priceFcfa} FCFA'),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Text('How would you like to pay?',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w900)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _PaymentMethodCard(
                      title: 'MTN Mobile Money',
                      icon: Icons.phone_android_rounded,
                      selected: _paymentMethod == 'MTN Mobile Money',
                      onTap: () =>
                          setState(() => _paymentMethod = 'MTN Mobile Money'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _PaymentMethodCard(
                      title: 'Orange Money',
                      icon: Icons.account_balance_wallet_rounded,
                      selected: _paymentMethod == 'Orange Money',
                      onTap: () =>
                          setState(() => _paymentMethod = 'Orange Money'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _paymentPhone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Mobile money phone number',
                  prefixIcon: Icon(Icons.phone_rounded),
                ),
              ),
              if (_error != null ||
                  context.watch<BookingProvider>().error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    _error ?? context.watch<BookingProvider>().error!,
                    style: const TextStyle(
                        color: AppColors.crisisRed,
                        fontWeight: FontWeight.w800),
                  ),
                ),
              const SizedBox(height: 16),
              Consumer<BookingProvider>(
                builder: (context, booking, _) {
                  return AppButton(
                    label: booking.loading
                        ? 'Confirming payment...'
                        : 'Pay and Confirm Booking',
                    icon: AppIcons.payment,
                    onPressed: booking.loading
                        ? null
                        : () => _payAndConfirm(professional),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _payAndConfirm(Professional professional) async {
    if (_slot == null) {
      setState(() => _error = 'Choose a gentle time before paying.');
      return;
    }
    if (_sessionType == null) {
      setState(() => _error = 'Choose a session type.');
      return;
    }
    if (_paymentMethod == null) {
      setState(() => _error = 'Choose MTN MoMo or Orange Money.');
      return;
    }
    if (_paymentPhone.text.trim().length < 9) {
      setState(() => _error = 'Enter a valid payment phone number.');
      return;
    }
    setState(() => _error = null);
    final success = await context.read<BookingProvider>().payAndConfirm(
          professional: professional,
          timeSlot: _slot!,
          sessionType: _sessionType!,
          paymentMethod: _paymentMethod!,
          paymentPhone: _paymentPhone.text.trim(),
        );
    if (success && mounted) context.go('/booking-confirmation');
  }
}

class _PaymentMethodCard extends StatelessWidget {
  const _PaymentMethodCard({
    required this.title,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected
              ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.22)
              : (dark ? AppColors.darkSurface : AppColors.lightCream),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: selected
                ? Theme.of(context).colorScheme.primary
                : (dark ? AppColors.darkDivider : AppColors.line),
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 8),
            Text(title,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w900)),
          ],
        ),
      ),
    );
  }
}
