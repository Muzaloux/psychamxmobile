import 'professional.dart';

class SessionBooking {
  const SessionBooking({
    required this.id,
    required this.professionalId,
    required this.sessionDate,
    required this.sessionTime,
    required this.sessionType,
    required this.status,
    required this.priceXaf,
    this.paymentStatus = 'pending',
    this.paymentId,
    this.bookingReference,
    this.paymentMethod,
    this.paymentPhone,
    this.transactionReference,
    this.professional,
    this.createdAt,
  });

  final String id;
  final String professionalId;
  final DateTime sessionDate;
  final String sessionTime;
  final String sessionType;
  final String status;
  final int priceXaf;
  final String paymentStatus;
  final String? paymentId;
  final String? bookingReference;
  final String? paymentMethod;
  final String? paymentPhone;
  final String? transactionReference;
  final Professional? professional;
  final DateTime? createdAt;

  factory SessionBooking.fromMap(Map<String, dynamic> map) {
    final professionalMap = map['professionals'];
    return SessionBooking(
      id: map['id'] as String,
      professionalId: map['professional_id'] as String,
      sessionDate: DateTime.parse(map['session_date'] as String),
      sessionTime: map['session_time'] as String,
      sessionType: (map['session_type'] as String?) ?? 'chat',
      status: (map['status'] as String?) ?? 'pending',
      priceXaf: (map['price_xaf'] as num?)?.toInt() ?? 0,
      paymentStatus: (map['payment_status'] as String?) ?? 'pending',
      paymentId: map['payment_id'] as String?,
      bookingReference: map['booking_reference'] as String?,
      paymentMethod: map['payment_method'] as String?,
      paymentPhone: map['payment_phone'] as String?,
      transactionReference: map['transaction_reference'] as String?,
      professional: professionalMap is Map<String, dynamic>
          ? Professional.fromMap(professionalMap)
          : null,
      createdAt: map['created_at'] == null
          ? null
          : DateTime.parse(map['created_at'] as String),
    );
  }

  SessionBooking copyWith({
    String? id,
    String? professionalId,
    DateTime? sessionDate,
    String? sessionTime,
    String? sessionType,
    String? status,
    int? priceXaf,
    String? paymentStatus,
    String? paymentId,
    String? bookingReference,
    String? paymentMethod,
    String? paymentPhone,
    String? transactionReference,
    Professional? professional,
    DateTime? createdAt,
  }) {
    return SessionBooking(
      id: id ?? this.id,
      professionalId: professionalId ?? this.professionalId,
      sessionDate: sessionDate ?? this.sessionDate,
      sessionTime: sessionTime ?? this.sessionTime,
      sessionType: sessionType ?? this.sessionType,
      status: status ?? this.status,
      priceXaf: priceXaf ?? this.priceXaf,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      paymentId: paymentId ?? this.paymentId,
      bookingReference: bookingReference ?? this.bookingReference,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentPhone: paymentPhone ?? this.paymentPhone,
      transactionReference: transactionReference ?? this.transactionReference,
      professional: professional ?? this.professional,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
