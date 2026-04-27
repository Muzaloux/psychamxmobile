import 'package:flutter/foundation.dart';

enum UserRole { user, professional }

class AuthProvider extends ChangeNotifier {
  UserRole? _role;
  final Map<String, bool> _bannedEmails = {};
  String? _email;

  UserRole? get role => _role;
  bool get isUser => _role == UserRole.user;
  String? get email => _email;

  bool isEmailBanned(String email) => _bannedEmails[email.toLowerCase()] ?? false;

  void continueAsUser() {
    if (isEmailBanned(_email ?? 'demo@psycham.app')) return;
    _role = UserRole.user;
    notifyListeners();
  }

  void continueAsProfessional() {
    _role = UserRole.professional;
    notifyListeners();
  }

  bool loginWithEmail(String email) {
    final normalized = email.toLowerCase();
    if (isEmailBanned(normalized)) return false;
    _email = normalized;
    _role = UserRole.user;
    notifyListeners();
    return true;
  }

  void markEmailBanned(String email) {
    _bannedEmails[email.toLowerCase()] = true;
    if (_email?.toLowerCase() == email.toLowerCase()) _role = null;
    notifyListeners();
  }

  void restoreEmail(String email) {
    _bannedEmails[email.toLowerCase()] = false;
    notifyListeners();
  }
}
