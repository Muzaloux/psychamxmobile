import 'package:flutter/foundation.dart';

import '../core/config/supabase_config.dart';
import '../core/errors/friendly_error.dart';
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
    if (_email != null && isEmailBanned(_email!)) {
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
    _role = UserRole.professional;
    _error = null;
    notifyListeners();
  }

  Future<bool> loginWithEmail(
    String email, {
    String? password,
    UserRole selectedRole = UserRole.user,
  }) async {
    final normalized = email.toLowerCase();
    if (isEmailBanned(normalized)) {
      _error =
          'Your account has been suspended due to repeated community safety violations.';
      notifyListeners();
      return false;
    }

    if (!_supabase.isConfigured) {
      _error = SupabaseConfig.missingConfigMessage;
      notifyListeners();
      return false;
    }

    if (password == null || password.isEmpty) {
      _error = 'Enter your password to continue.';
      notifyListeners();
      return false;
    }

    return _runAuth(() async {
      final profile =
          await _supabase.signIn(email: normalized, password: password);
      await _ensureSelectedRole(profile, selectedRole);
      _setProfile(profile);
      return true;
    });
  }

  Future<bool> signUp({
    required String email,
    required String password,
    required UserRole role,
    String? fullName,
    String? specialty,
    String? phone,
    String? location,
  }) async {
    if (!_supabase.isConfigured) {
      _error = SupabaseConfig.missingConfigMessage;
      notifyListeners();
      return false;
    }

    return _runAuth(() async {
      final profile = await _supabase.signUp(
        email: email.toLowerCase(),
        password: password,
        fullName: fullName,
        role: _toAppRole(role),
        specialty: specialty,
        phone: phone,
        location: location,
      );
      if (role == UserRole.professional) {
        await _supabase.signOut();
        _profile = null;
        _email = null;
        _role = null;
        _error =
            'Your professional account has been created. Please complete verification on the web dashboard before appearing to users.';
        return true;
      }
      await _ensureSelectedRole(profile, role);
      _setProfile(profile);
      return true;
    });
  }

  Future<bool> sendPasswordResetEmail(String email) async {
    if (!_supabase.isConfigured) {
      _error = SupabaseConfig.missingConfigMessage;
      notifyListeners();
      return false;
    }
    final normalized = email.trim().toLowerCase();
    if (!normalized.contains('@')) {
      _error = 'Enter a valid email address.';
      notifyListeners();
      return false;
    }
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      await _supabase.sendPasswordResetEmail(normalized);
      return true;
    } catch (error) {
      if (kDebugMode) {
        debugPrint('PSYCHAM password reset email error: $error');
      }
      _error = _cleanAuthError(error);
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> updatePassword(String password) async {
    if (!_supabase.isConfigured) {
      _error = SupabaseConfig.missingConfigMessage;
      notifyListeners();
      return false;
    }
    if (password.length < 6) {
      _error = 'Use a password with at least 6 characters.';
      notifyListeners();
      return false;
    }
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      await _supabase.updatePassword(password);
      await refreshProfile();
      return true;
    } catch (error) {
      if (kDebugMode) {
        debugPrint('PSYCHAM password update error: $error');
      }
      _error = _cleanAuthError(error);
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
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

  Future<bool> refreshProfile() async {
    if (!_supabase.isConfigured) {
      _error = SupabaseConfig.missingConfigMessage;
      notifyListeners();
      return false;
    }
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final profile = await _supabase.requireCurrentProfile();
      await _ensureMobileUser(profile);
      _setProfile(profile, notify: false);
      return true;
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

  void updateProfile(Profile profile) {
    _setProfile(profile);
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
    await _ensureSelectedRole(profile, UserRole.user);
  }

  Future<void> _ensureSelectedRole(
      Profile profile, UserRole selectedRole) async {
    final moderation =
        await _supabase.getUserModeration(profile.id, email: profile.email);
    if (profile.isBanned || moderation.banned) {
      if (_supabase.isConfigured) await _supabase.signOut();
      throw StateError(
          'Your account has been suspended due to repeated community safety violations.');
    }

    if (selectedRole == UserRole.user &&
        profile.role == AppUserRole.professional) {
      if (_supabase.isConfigured) await _supabase.signOut();
      throw StateError(
          'Professional accounts are managed on the web dashboard.');
    }
    if (selectedRole == UserRole.user && profile.role == AppUserRole.admin) {
      if (_supabase.isConfigured) await _supabase.signOut();
      throw StateError('Admin access is managed on the web dashboard.');
    }

    if (selectedRole == UserRole.professional &&
        profile.role == AppUserRole.user) {
      if (_supabase.isConfigured) await _supabase.signOut();
      throw StateError(
          'This account is registered as a user. Please use User Login.');
    }
    if (selectedRole == UserRole.professional &&
        profile.role == AppUserRole.professional) {
      if (_supabase.isConfigured) await _supabase.signOut();
      throw StateError(
          'Professional accounts are managed on the web dashboard.');
    }
    if (selectedRole == UserRole.professional &&
        profile.role == AppUserRole.admin) {
      if (_supabase.isConfigured) await _supabase.signOut();
      throw StateError('Admin access is managed on the web dashboard.');
    }

    if (profile.role == AppUserRole.professional) {
      if (_supabase.isConfigured) await _supabase.signOut();
      throw StateError(
          'Professional accounts are managed on the web dashboard.');
    }
    if (profile.role == AppUserRole.admin) {
      if (_supabase.isConfigured) await _supabase.signOut();
      throw StateError('Admin access is managed on the web dashboard.');
    }
  }

  Future<bool> _runAuth(Future<bool> Function() task) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      return await task();
    } catch (error) {
      if (kDebugMode) {
        debugPrint('PSYCHAM auth error: $error');
      }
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

  AppUserRole _toAppRole(UserRole role) {
    return switch (role) {
      UserRole.professional => AppUserRole.professional,
      UserRole.admin => AppUserRole.admin,
      UserRole.user => AppUserRole.user,
    };
  }

  String _cleanAuthError(Object error) {
    return friendlyError(error, fallback: 'Something went wrong. Try again.');
  }
}
