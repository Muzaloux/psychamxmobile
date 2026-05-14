import 'package:flutter/foundation.dart';

import '../models/booking.dart';
import '../models/professional.dart';
import '../core/errors/friendly_error.dart';
import '../services/supabase_service.dart';

class Booking {
  const Booking({
    required this.professional,
    required this.timeSlot,
    this.sessionType = 'Chat Session',
    this.paymentMethod,
    this.paymentPhone,
    this.amountPaid,
    this.bookingReference,
    this.paymentStatus = 'pending',
    this.status = 'payment_pending',
  });

  final Professional professional;
  final String timeSlot;
  final String sessionType;
  final String? paymentMethod;
  final String? paymentPhone;
  final int? amountPaid;
  final String? bookingReference;
  final String paymentStatus;
  final String status;
}

class BookingProvider extends ChangeNotifier {
  BookingProvider({SupabaseService? supabaseService})
      : _supabase = supabaseService ?? const SupabaseService();

  final SupabaseService _supabase;
  Booking? _latestBooking;
  final List<SessionBooking> _sessions = [];
  bool _loading = false;
  String? _error;

  Booking? get latestBooking => _latestBooking;
  List<SessionBooking> get sessions => List.unmodifiable(_sessions);
  bool get loading => _loading;
  String? get error => _error;

  Future<void> confirm({
    required Professional professional,
    required String timeSlot,
    String sessionType = 'Chat Session',
  }) {
    _latestBooking = Booking(
        professional: professional,
        timeSlot: timeSlot,
        sessionType: sessionType);
    notifyListeners();
    return _saveRemoteBooking(professional, timeSlot);
  }

  Future<bool> payAndConfirm({
    required Professional professional,
    required String timeSlot,
    required String sessionType,
    required String paymentMethod,
    required String paymentPhone,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      if (!_validPaymentPhone(paymentPhone)) {
        throw StateError('Enter a valid mobile money phone number.');
      }

      final reference = _bookingReference();
      final pending = SessionBooking(
        id: 'local-$reference',
        professionalId: professional.id,
        sessionDate: DateTime.now(),
        sessionTime: timeSlot,
        sessionType: sessionType,
        status: 'payment_pending',
        priceXaf: professional.priceFcfa,
        paymentStatus: 'pending',
        paymentMethod: paymentMethod,
        paymentPhone: paymentPhone,
        bookingReference: reference,
        professional: professional,
        createdAt: DateTime.now(),
      );
      _sessions.insert(0, pending);
      _latestBooking = Booking(
        professional: professional,
        timeSlot: timeSlot,
        sessionType: sessionType,
        paymentMethod: paymentMethod,
        paymentPhone: paymentPhone,
        amountPaid: professional.priceFcfa,
        bookingReference: reference,
        paymentStatus: 'pending',
        status: 'payment_pending',
      );
      notifyListeners();

      await Future<void>.delayed(const Duration(milliseconds: 1100));
      final confirmed = pending.copyWith(
        status: 'confirmed',
        paymentStatus: 'confirmed',
        paymentId: 'pay-$reference',
        transactionReference: 'TX-$reference',
      );
      _sessions[0] = confirmed;
      _latestBooking = Booking(
        professional: professional,
        timeSlot: timeSlot,
        sessionType: sessionType,
        paymentMethod: paymentMethod,
        paymentPhone: paymentPhone,
        amountPaid: professional.priceFcfa,
        bookingReference: reference,
        paymentStatus: 'confirmed',
        status: 'confirmed',
      );

      await _saveRemotePaidBooking(
        professional: professional,
        timeSlot: timeSlot,
        sessionType: sessionType,
        paymentMethod: paymentMethod,
        paymentPhone: paymentPhone,
        reference: reference,
      );
      _loading = false;
      notifyListeners();
      return true;
    } catch (error) {
      _error =
          friendlyError(error, fallback: 'Something went wrong. Try again.');
      _latestBooking = _latestBooking == null
          ? null
          : Booking(
              professional: professional,
              timeSlot: timeSlot,
              sessionType: sessionType,
              paymentMethod: paymentMethod,
              paymentPhone: paymentPhone,
              amountPaid: professional.priceFcfa,
              bookingReference: _latestBooking!.bookingReference,
              paymentStatus: 'failed',
              status: 'failed',
            );
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> loadSessions() async {
    if (!_supabase.isConfigured || _supabase.currentUser == null) return;
    _loading = true;
    notifyListeners();
    try {
      final rows = await _supabase.listMyBookings();
      _sessions
        ..clear()
        ..addAll(rows);
      _error = null;
    } catch (error) {
      _error = friendlyError(error);
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> _saveRemoteBooking(
      Professional professional, String timeSlot) async {
    if (!_supabase.isConfigured || _supabase.currentUser == null) return;
    try {
      final booking = await _supabase.createBooking(
          professional: professional, timeSlot: timeSlot);
      _sessions.insert(0, booking);
      _error = null;
    } catch (error) {
      _error = friendlyError(error);
    }
    notifyListeners();
  }

  Future<void> _saveRemotePaidBooking({
    required Professional professional,
    required String timeSlot,
    required String sessionType,
    required String paymentMethod,
    required String paymentPhone,
    required String reference,
  }) async {
    if (!_supabase.isConfigured || _supabase.currentUser == null) return;
    try {
      final booking = await _supabase.createPaidBooking(
        professional: professional,
        timeSlot: timeSlot,
        sessionType: sessionType,
        paymentMethod: paymentMethod,
        paymentPhone: paymentPhone,
        bookingReference: reference,
      );
      if (_sessions.isNotEmpty && _sessions.first.id.startsWith('local-')) {
        _sessions[0] = booking;
      } else {
        _sessions.insert(0, booking);
      }
      _error = null;
    } catch (error) {
      _error = friendlyError(error);
    }
  }

  bool _validPaymentPhone(String value) {
    final digits = value.replaceAll(RegExp(r'[^0-9+]'), '');
    return digits.length >= 9;
  }

  String _bookingReference() {
    final now = DateTime.now().millisecondsSinceEpoch.toRadixString(36);
    return 'PSY-${now.toUpperCase()}';
  }
}
