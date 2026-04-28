import 'package:flutter/foundation.dart';

import '../core/config/supabase_config.dart';
import '../models/profile.dart';
import '../services/supabase_service.dart';

enum UserRole { user, professional, admin }

class AuthProvider extends ChangeNotifier {
  AuthProvider({SupabaseService? supabaseService})
      : _supabase = supabaseService ?? const SupabaseService();

  final SupabaseService _supabase;
  UserRole? _role;
  final Map<String, bool> _bannedEmails = {};
  String? _email;
  Profile? _profile;
  bool _loading = false;
  String? _error;

  UserRole? get role => _role;
  bool get isUser => _role == UserRole.user;
  String? get email => _email;
  Profile? get profile => _profile;
  bool get loading => _loading;
  String? get error => _error;
  bool get isConfigured => SupabaseConfig.isConfigured;

  bool isEmailBanned(String email) =>
      _bannedEmails[email.toLowerCase()] ?? false;

  void continueAsUser() {
    if (isEmailBanned(_email ?? 'demo@psycham.app')) {
      _error =
          'Your account has been suspended due to repeated community safety violations.';
      notifyListeners();
      return;
    }
    _error = null;
    _role = UserRole.user;
    notifyListeners();
  }

  void continueAsProfessional() {
    _role = null;
    _error = 'Please use the professional web dashboard.';
    notifyListeners();
  }

  Future<bool> loginWithEmail(String email, {String? password}) async {
    final normalized = email.toLowerCase();
    if (isEmailBanned(normalized)) {
      _error =
          'Your account has been suspended due to repeated community safety violations.';
      notifyListeners();
      return false;
    }

    if (_supabase.isConfigured && password != null && password.isNotEmpty) {
      return _runAuth(() async {
        final profile =
            await _supabase.signIn(email: normalized, password: password);
        await _ensureMobileUser(profile);
        _setProfile(profile);
        return true;
      });
    }

    _email = normalized;
    _role = UserRole.user;
    notifyListeners();
    return true;
  }

  Future<bool> signUp({
    required String email,
    required String password,
    required UserRole role,
    String? fullName,
  }) async {
    if (role != UserRole.user) {
      _error = role == UserRole.admin
          ? 'Please use the admin dashboard.'
          : 'Please use the professional web dashboard.';
      notifyListeners();
      return false;
    }

    if (!_supabase.isConfigured) {
      _email = email.toLowerCase();
      _role = UserRole.user;
      notifyListeners();
      return true;
    }

    return _runAuth(() async {
      final profile = await _supabase.signUp(
        email: email.toLowerCase(),
        password: password,
        fullName: fullName,
        role: AppUserRole.user,
      );
      await _ensureMobileUser(profile);
      _setProfile(profile);
      return true;
    });
  }

  Future<void> restoreSession() async {
    if (!_supabase.isConfigured) return;
    _loading = true;
    notifyListeners();
    try {
      final profile = await _supabase.currentProfile();
      if (profile != null) {
        await _ensureMobileUser(profile);
        _setProfile(profile, notify: false);
      }
    } catch (error) {
      _profile = null;
      _email = null;
      _role = null;
      _error = _cleanAuthError(error);
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    if (_supabase.isConfigured) await _supabase.signOut();
    _profile = null;
    _email = null;
    _role = null;
    notifyListeners();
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

  Future<void> _ensureMobileUser(Profile profile) async {
    final moderation =
        await _supabase.getUserModeration(profile.id, email: profile.email);
    if (profile.isBanned || moderation.banned) {
      if (_supabase.isConfigured) await _supabase.signOut();
      throw StateError(
          'Your account has been suspended due to repeated community safety violations.');
    }
    if (profile.role == AppUserRole.professional) {
      if (_supabase.isConfigured) await _supabase.signOut();
      throw StateError('Please use the professional web dashboard.');
    }
    if (profile.role == AppUserRole.admin) {
      if (_supabase.isConfigured) await _supabase.signOut();
      throw StateError('Please use the admin dashboard.');
    }
  }

  Future<bool> _runAuth(Future<bool> Function() task) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      return await task();
    } catch (error) {
      _profile = null;
      _email = null;
      _role = null;
      _error = _cleanAuthError(error);
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void _setProfile(Profile profile, {bool notify = true}) {
    _profile = profile;
    _email = profile.email;
    _role = switch (profile.role) {
      AppUserRole.professional => UserRole.professional,
      AppUserRole.admin => UserRole.admin,
      AppUserRole.user => UserRole.user,
    };
    if (notify) notifyListeners();
  }

  String _cleanAuthError(Object error) {
    return error
        .toString()
        .replaceFirst('Exception: ', '')
        .replaceFirst('Bad state: ', '');
  }
}
