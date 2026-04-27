import 'package:http/http.dart' as http;

class PocketBaseService {
  PocketBaseService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  http.Client get client => _client;

  Future<void> signIn({
    required String email,
    required String password,
  }) async {}

  Future<void> createBooking({
    required String professionalId,
    required String timeSlot,
  }) async {}

  Future<void> saveMood({
    required String mood,
  }) async {}
}
