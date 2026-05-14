import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/profile.dart';
import 'supabase_service.dart';

class ProfileService {
  const ProfileService(
      {SupabaseService supabaseService = const SupabaseService()})
      : _supabase = supabaseService;

  final SupabaseService _supabase;

  Future<Profile> loadProfile() async {
    return _supabase.requireCurrentProfile();
  }

  Future<Profile> updateProfile({
    required String nickname,
    required String phone,
    File? avatarFile,
  }) async {
    if (!_supabase.isConfigured || _supabase.currentUser == null) {
      throw StateError('Please sign in before continuing.');
    }

    final client = Supabase.instance.client;
    final userId = _supabase.currentUserId;
    String? avatarUrl;
    if (avatarFile != null) {
      final extension = avatarFile.path.split('.').last.toLowerCase();
      if (!const ['jpg', 'jpeg', 'png', 'webp'].contains(extension)) {
        throw StateError('Please choose a JPG, PNG, or WEBP image.');
      }
      if (await avatarFile.length() > 5 * 1024 * 1024) {
        throw StateError('Image must be less than 5MB.');
      }
      final path =
          '$userId/profile_avatar_${DateTime.now().millisecondsSinceEpoch}.$extension';
      try {
        await client.storage.from('avatars').upload(path, avatarFile,
            fileOptions: FileOptions(
              upsert: true,
              contentType: _contentTypeForExtension(extension),
            ));
        avatarUrl = client.storage.from('avatars').getPublicUrl(path);
      } catch (error) {
        _logSupabaseError('Avatar upload failed', error);
        throw StateError(
            'We couldn’t upload your image right now. Please try again.');
      }
    }
    final update = {
      'nickname': nickname.trim(),
      'phone': phone.trim().isEmpty ? null : phone.trim(),
      if (avatarUrl != null) 'avatar_url': avatarUrl,
    };
    try {
      final row = await client
          .from('profiles')
          .update(update)
          .eq('id', userId)
          .select()
          .single();
      return Profile.fromMap(row);
    } catch (error) {
      _logSupabaseError('Profile update failed', error);
      throw StateError(
          'We couldn’t save your profile right now. Please try again.');
    }
  }

  Future<void> acceptCommunityGuidelines() async {
    if (!_supabase.isConfigured || _supabase.currentUser == null) return;
    await Supabase.instance.client
        .from('profiles')
        .update({'community_guidelines_accepted': true}).eq(
            'id', _supabase.currentUserId);
  }

  String _contentTypeForExtension(String extension) {
    return switch (extension) {
      'jpg' || 'jpeg' => 'image/jpeg',
      'png' => 'image/png',
      'webp' => 'image/webp',
      _ => 'application/octet-stream',
    };
  }

  void _logSupabaseError(String label, Object error) {
    if (!kDebugMode) return;
    debugPrint('$label: $error');
    final dynamic dynamicError = error;
    try {
      debugPrint('$label message: ${dynamicError.message}');
    } catch (_) {}
    try {
      debugPrint('$label code: ${dynamicError.code}');
    } catch (_) {}
    try {
      debugPrint('$label details: ${dynamicError.details}');
    } catch (_) {}
    try {
      debugPrint('$label hint: ${dynamicError.hint}');
    } catch (_) {}
  }
}
