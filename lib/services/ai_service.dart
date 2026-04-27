import 'package:http/http.dart' as http;

class AiService {
  AiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  http.Client get client => _client;

  Future<String> sendMessage(String message) async {
    await Future<void>.delayed(const Duration(milliseconds: 650));
    return 'You sound like you have been carrying a lot. It is okay to pause here. Let us take this one step at a time.';
  }
}
