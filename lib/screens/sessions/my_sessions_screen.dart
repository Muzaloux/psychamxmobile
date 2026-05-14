import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/app_icons.dart';
import '../../core/theme/app_colors.dart';
import '../../models/booking.dart';
import '../../providers/booking_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/gradient_scaffold.dart';

class BookingSessionView {
  const BookingSessionView({
    required this.id,
    required this.professionalName,
    required this.specialty,
    required this.sessionDate,
    required this.sessionTime,
    required this.sessionType,
    required this.status,
    this.professionalId,
    this.professionalPhone,
    this.paymentStatus = 'pending',
    this.bookingReference,
    this.recap,
    this.nextScheduledDate,
  });

  final String id;
  final String? professionalId;
  final String? professionalPhone;
  final String professionalName;
  final String specialty;
  final DateTime sessionDate;
  final String sessionTime;
  final String sessionType;
  final String status;
  final String paymentStatus;
  final String? bookingReference;
  final String? recap;
  final DateTime? nextScheduledDate;

  factory BookingSessionView.fromBooking(SessionBooking booking) {
    return BookingSessionView(
      id: booking.id,
      professionalId: booking.professionalId,
      professionalPhone: booking.professional?.phone,
      professionalName: booking.professional?.name ?? 'Professional',
      specialty: booking.professional?.specialty ?? 'Mental health support',
      sessionDate: booking.sessionDate,
      sessionTime: booking.sessionTime,
      sessionType: booking.sessionType,
      status: booking.status,
      paymentStatus: booking.paymentStatus,
      bookingReference: booking.bookingReference,
    );
  }
}

class MySessionsScreen extends StatefulWidget {
  const MySessionsScreen({super.key});

  @override
  State<MySessionsScreen> createState() => _MySessionsScreenState();
}

class _MySessionsScreenState extends State<MySessionsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<BookingProvider>().loadSessions();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BookingProvider>();
    final latest = provider.latestBooking;
    final now = DateTime.now();
    final sessions = [
      ...provider.sessions.map(BookingSessionView.fromBooking),
      if (latest != null && provider.sessions.isEmpty)
        BookingSessionView(
          id: 'latest',
          professionalId: latest.professional.id,
          professionalPhone: latest.professional.phone,
          professionalName: latest.professional.name,
          specialty: latest.professional.specialty,
          sessionDate: now,
          sessionTime: latest.timeSlot,
          sessionType: latest.sessionType,
          status: latest.status,
          paymentStatus: latest.paymentStatus,
          bookingReference: latest.bookingReference,
        ),
    ];
    final upcoming = sessions
        .where((s) => s.status != 'completed' && s.status != 'cancelled')
        .toList();
    final history = sessions
        .where((s) => s.status == 'completed' || s.status == 'cancelled')
        .toList();
    final next = upcoming.isNotEmpty ? upcoming.first : null;

    return GradientScaffold(
      appBar: AppBar(title: const Text('My Sessions')),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 150),
        children: [
          const Text('My Sessions',
              style: TextStyle(
                  fontSize: 36, fontWeight: FontWeight.w900, height: 1.05)),
          const SizedBox(height: 8),
          const Text(
              'Your support journey, upcoming talks, and past reflections.',
              style: TextStyle(
                  color: AppColors.textMuted,
                  height: 1.45,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 20),
          if (provider.loading)
            const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Center(child: CircularProgressIndicator()),
            ),
          if (provider.error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: AppCard(
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'We couldn’t load this right now. Please try again.',
                      ),
                    ),
                    TextButton(
                      onPressed: provider.loadSessions,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          const Text('Next Scheduled Session',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          if (next == null)
            const AppCard(
                child: Text(
                    'No session is scheduled yet. We’ll help you find the right support.'))
          else
            _SessionCard(
              session: next,
              highlighted: true,
              onRecap: () => _showRecap(context, next),
              onCall: () => _callProfessional(context, next),
              onProfile: () => _viewProfessional(context, next),
              actionLabel: 'View Details',
            ),
          const SizedBox(height: 22),
          const Text('Upcoming Meetings',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          if (upcoming.isEmpty)
            const AppCard(child: Text('No upcoming meetings yet.'))
          else
            ...upcoming.map((s) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _SessionCard(
                  session: s,
                  onRecap: () => _showRecap(context, s),
                  onCall: () => _callProfessional(context, s),
                  onProfile: () => _viewProfessional(context, s),
                  actionLabel: 'Join / View',
                ))),
          const SizedBox(height: 16),
          const Text('Booking History',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          ...history.map((s) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _SessionCard(
                session: s,
                onRecap: () => _showRecap(context, s),
                onCall: () => _callProfessional(context, s),
                onProfile: () => _viewProfessional(context, s),
                actionLabel: 'View Recap',
              ))),
        ],
      ),
    );
  }

  void _showRecap(BuildContext context, BookingSessionView session) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 8, 22, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(session.professionalName,
                style:
                    const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            Text(
                '${DateFormat('MMM d, yyyy').format(session.sessionDate)} • ${session.sessionTime}'),
            const SizedBox(height: 16),
            Text(session.recap ?? 'No recap is available for this session yet.',
                style:
                    const TextStyle(height: 1.45, fontWeight: FontWeight.w600)),
            if (session.nextScheduledDate != null) ...[
              const SizedBox(height: 12),
              Text(
                  'Next suggested date: ${DateFormat('MMM d, yyyy').format(session.nextScheduledDate!)}',
                  style: const TextStyle(
                      color: AppColors.primaryGreen,
                      fontWeight: FontWeight.w900)),
            ],
          ],
        ),
      ),
    );
  }

  void _viewProfessional(BuildContext context, BookingSessionView session) {
    final id = session.professionalId;
    if (id == null) return;
    context.go('/professionals/$id');
  }

  Future<void> _callProfessional(
      BuildContext context, BookingSessionView session) async {
    if (session.status != 'confirmed' && session.status != 'completed') {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Direct call unlocks after booking confirmation.')));
      return;
    }
    final phone = session.professionalPhone;
    if (phone == null || phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text(
              'Phone contact will be available after professional confirmation.')));
      return;
    }
    await launchUrl(Uri(scheme: 'tel', path: phone));
  }
}

class _SessionCard extends StatelessWidget {
  const _SessionCard({
    required this.session,
    required this.onRecap,
    required this.onCall,
    required this.onProfile,
    required this.actionLabel,
    this.highlighted = false,
  });

  final BookingSessionView session;
  final VoidCallback onRecap;
  final VoidCallback onCall;
  final VoidCallback onProfile;
  final String actionLabel;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return AppCard(
      color: highlighted
          ? (dark ? AppColors.darkElevated : AppColors.panel)
          : null,
      child: Column(
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
              backgroundColor:
                  dark ? AppColors.darkSurface : AppColors.mintGreenExact,
              child: const Icon(AppIcons.session),
            ),
            title: Text(session.professionalName,
                style: const TextStyle(fontWeight: FontWeight.w900)),
            subtitle: Text(
                '${session.specialty}\n${DateFormat('MMM d, yyyy').format(session.sessionDate)} at ${session.sessionTime}\n${session.sessionType}'),
            trailing: Text(session.status,
                style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w900)),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Payment: ${session.paymentStatus}${session.bookingReference == null ? '' : ' • ${session.bookingReference}'}',
              style: TextStyle(
                color: dark ? AppColors.darkMutedText : AppColors.textMuted,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 10),
          AppButton(
              label: actionLabel, icon: AppIcons.schedule, onPressed: onRecap),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: AppButton(
                    label: 'Call',
                    icon: Icons.phone_rounded,
                    isOutlined: true,
                    onPressed: onCall),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AppButton(
                    label: 'Profile',
                    icon: AppIcons.profile,
                    isOutlined: true,
                    onPressed: onProfile),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
