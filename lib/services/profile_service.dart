import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/profile.dart';
import 'supabase_service.dart';

class ProfileService {
  const ProfileService(
      {SupabaseService supabaseService = const SupabaseService()})
      : _supabase = supabaseService;

  final SupabaseService _supabase;

  Future<Profile> loadProfile() async {
    final profile = await _supabase.currentProfile();
    if (profile != null) return profile;
    return Profile(
      id: 'mock-user-001',
      email: 'demo@psycham.app',
      role: AppUserRole.user,
      fullName: 'PSYCHAM Friend',
      nickname: 'Calm Soul',
      phone: '+237 600 000 000',
      isVerified: true,
      createdAt: DateTime.now().subtract(const Duration(days: 22)),
    );
  }

  Future<Profile> updateProfile({
    required String nickname,
    required String phone,
    File? avatarFile,
  }) async {
    if (!_supabase.isConfigured || _supabase.currentUser == null) {
      return Profile(
        id: 'mock-user-001',
        email: 'demo@psycham.app',
        role: AppUserRole.user,
        fullName: 'PSYCHAM Friend',
        nickname: nickname,
        phone: phone,
        isVerified: true,
        createdAt: DateTime.now().subtract(const Duration(days: 22)),
      );
    }

    final client = Supabase.instance.client;
    final userId = _supabase.currentUserId;
    String? avatarUrl;
    if (avatarFile != null) {
      final extension = avatarFile.path.split('.').last.toLowerCase();
      final path =
          '$userId/avatar-${DateTime.now().millisecondsSinceEpoch}.$extension';
      await client.storage.from('avatars').upload(path, avatarFile,
          fileOptions: const FileOptions(upsert: true));
      avatarUrl = client.storage.from('avatars').getPublicUrl(path);
    }
    final update = {
      'nickname': nickname,
      'phone': phone,
      if (avatarUrl != null) 'avatar_url': avatarUrl,
    };
    final row = await client
        .from('profiles')
        .update(update)
        .eq('id', userId)
        .select()
        .single();
    return Profile.fromMap(row);
  }

  Future<void> acceptCommunityGuidelines() async {
    if (!_supabase.isConfigured || _supabase.currentUser == null) return;
    await Supabase.instance.client
        .from('profiles')
        .update({'community_guidelines_accepted': true}).eq(
            'id', _supabase.currentUserId);
  }
}
