import 'package:flutter/foundation.dart';

import '../models/professional.dart';

class Booking {
  const Booking({
    required this.professional,
    required this.timeSlot,
  });

  final Professional professional;
  final String timeSlot;
}

class BookingProvider extends ChangeNotifier {
  Booking? _latestBooking;

  Booking? get latestBooking => _latestBooking;

  void confirm({
    required Professional professional,
    required String timeSlot,
  }) {
    _latestBooking = Booking(professional: professional, timeSlot: timeSlot);
    notifyListeners();
  }
}
