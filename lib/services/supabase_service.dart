import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/config/supabase_config.dart';
import '../models/article.dart';
import '../models/booking.dart';
import '../models/community_post.dart';
import '../models/community_comment.dart';
import '../models/feed_post.dart';
import '../models/mood_log.dart';
import '../models/professional.dart';
import '../models/profile.dart';
import '../models/report.dart';
import '../models/user_moderation.dart';

class SupabaseService {
  const SupabaseService();

  bool get isConfigured => SupabaseConfig.isConfigured;

  SupabaseClient get _client {
    if (!isConfigured) throw StateError(SupabaseConfig.missingConfigMessage);
    return Supabase.instance.client;
  }

  User? get currentUser =>
      isConfigured ? Supabase.instance.client.auth.currentUser : null;

  String get currentUserId {
    final id = currentUser?.id;
    if (id == null) throw StateError('Please sign in before continuing.');
    return id;
  }

  Future<Profile?> currentProfile({bool createIfMissing = true}) async {
    final user = currentUser;
    if (user == null) return null;
    final row =
        await _client.from('profiles').select().eq('id', user.id).maybeSingle();
    if (row == null) {
      return createIfMissing ? _createProfileForAuthUser(user) : null;
    }
    return Profile.fromMap(row);
  }

  Future<Profile> requireCurrentProfile() async {
    final profile = await currentProfile();
    if (profile == null) {
      throw StateError('Please sign in before continuing.');
    }
    return profile;
  }

  Future<Profile> signIn({
    required String email,
    required String password,
  }) async {
    final response =
        await _client.auth.signInWithPassword(email: email, password: password);
    final user = response.user;
    if (user == null) {
      throw const AuthException('Sign in failed. Please check your details.');
    }
    final profile =
        await currentProfile() ?? await _createProfileForAuthUser(user);
    final moderation = await getUserModeration(user.id, email: profile.email);
    if (profile.isBanned || moderation.banned) {
      await _client.auth.signOut();
      throw StateError(
          'Your account has been suspended due to repeated community safety violations.');
    }
    return profile;
  }

  Future<Profile> signUp({
    required String email,
    required String password,
    required AppUserRole role,
    String? fullName,
    String? specialty,
    String? phone,
    String? location,
  }) async {
    final response = await _client.auth.signUp(
      email: email,
      password: password,
      data: {
        'role': role.name,
        'email': email.toLowerCase(),
        'fullName': fullName,
        'name': fullName,
        'phone': phone,
        'field': specialty,
        'profession': specialty,
        'location': location,
      },
    );
    final user = response.user;
    if (user == null) {
      throw const AuthException(
          'Account created. Please confirm your email, then sign in.');
    }

    if (response.session == null && currentUser == null) {
      throw const AuthException('Please confirm your email, then sign in.');
    }

    try {
      return await _createProfileForAuthUser(user);
    } catch (_) {
      final existing = await currentProfile(createIfMissing: false);
      if (existing != null) return existing;
      rethrow;
    }
  }

  Future<Profile> _createProfileForAuthUser(User user) async {
    final metadata = user.userMetadata ?? const <String, dynamic>{};
    final role = AppUserRole.fromString(metadata['role'] as String?);
    final fullName =
        (metadata['fullName'] as String?) ?? (metadata['name'] as String?);
    final phone = metadata['phone'] as String?;
    final specialty =
        (metadata['profession'] as String?) ?? (metadata['field'] as String?);
    final location = metadata['location'] as String?;

    final profileRow = await _client
        .from('profiles')
        .upsert({
          'id': user.id,
          'email': user.email ?? metadata['email'] ?? '',
          'full_name': fullName,
          'role': role.name,
          'phone': phone,
          'is_verified': false,
        })
        .select()
        .single();

    if (role == AppUserRole.professional) {
      await _client.from('professionals').upsert({
        'user_id': user.id,
        'full_name': fullName ?? user.email ?? 'Professional',
        'specialty': specialty ?? 'Professional',
        'profession': specialty ?? 'Professional',
        'phone': phone,
        'location': location,
        'verified': false,
        'price_xaf': 0,
        'languages': <String>[],
        'specialties': specialty == null || specialty.trim().isEmpty
            ? <String>[]
            : <String>[specialty.trim()],
        'session_types': <String>['Chat Session', 'Voice Session'],
        'availability': <String, dynamic>{'slots': <String>[]},
      }, onConflict: 'user_id');
    }

    await _client.from('user_moderation').upsert({
      'user_id': user.id,
      'violation_count': 0,
      'banned': false,
    });

    return Profile.fromMap(profileRow);
  }

  Future<void> signOut() => _client.auth.signOut();

  Future<void> sendPasswordResetEmail(String email) async {
    await _client.auth.resetPasswordForEmail(
      email,
      redirectTo: SupabaseConfig.passwordResetRedirectUrl,
    );
  }

  Future<void> updatePassword(String password) async {
    await _client.auth.updateUser(UserAttributes(password: password));
  }

  Future<List<Professional>> listVerifiedProfessionals({int limit = 40}) async {
    final rows = await _client
        .from('professionals')
        .select()
        .eq('verified', true)
        .order('created_at')
        .limit(limit);
    return rows.map<Professional>((row) => Professional.fromMap(row)).toList();
  }

  Future<Professional> getProfessional(String id) async {
    final row =
        await _client.from('professionals').select().eq('id', id).single();
    return Professional.fromMap(row);
  }

  Future<SessionBooking> createBooking({
    required Professional professional,
    required String timeSlot,
    DateTime? date,
    String sessionType = 'chat',
  }) async {
    final selectedDate = date ?? DateTime.now();
    final row = await _client
        .from('bookings')
        .insert({
          'user_id': currentUserId,
          'professional_id': professional.id,
          'session_date': selectedDate.toIso8601String().split('T').first,
          'session_time': timeSlot,
          'session_type': _sessionTypeForDatabase(sessionType),
          'price_xaf': professional.priceFcfa,
        })
        .select('*, professionals(*)')
        .single();
    return SessionBooking.fromMap(row);
  }

  Future<SessionBooking> createPaidBooking({
    required Professional professional,
    required String timeSlot,
    required String sessionType,
    required String paymentMethod,
    required String paymentPhone,
    required String bookingReference,
    DateTime? date,
  }) async {
    final selectedDate = date ?? DateTime.now();
    final bookingRow = await _client
        .from('bookings')
        .insert({
          'user_id': currentUserId,
          'professional_id': professional.id,
          'session_date': selectedDate.toIso8601String().split('T').first,
          'session_time': timeSlot,
          'session_type': _sessionTypeForDatabase(sessionType),
          'price_xaf': professional.priceFcfa,
          'status': 'payment_pending',
          'payment_status': 'pending',
          'booking_reference': bookingReference,
        })
        .select('*, professionals(*)')
        .single();

    final payment = await _client
        .from('payments')
        .insert({
          'booking_id': bookingRow['id'],
          'user_id': currentUserId,
          'professional_id': professional.id,
          'amount_xaf': professional.priceFcfa,
          'payment_method': paymentMethod,
          'payment_phone': paymentPhone,
          'status': 'confirmed',
          'transaction_reference': 'TX-$bookingReference',
          'confirmed_at': DateTime.now().toIso8601String(),
        })
        .select()
        .single();

    final updated = await _client
        .from('bookings')
        .update({
          'status': 'confirmed',
          'payment_status': 'confirmed',
          'payment_id': payment['id'],
        })
        .eq('id', bookingRow['id'])
        .select('*, professionals(*)')
        .single();

    final map = Map<String, dynamic>.from(updated)
      ..['payment_method'] = paymentMethod
      ..['payment_phone'] = paymentPhone
      ..['transaction_reference'] = payment['transaction_reference'];
    return SessionBooking.fromMap(map);
  }

  Future<List<SessionBooking>> listMyBookings() async {
    final rows = await _client
        .from('bookings')
        .select('*, professionals(*)')
        .eq('user_id', currentUserId)
        .order('session_date', ascending: false)
        .order('created_at', ascending: false);
    return rows
        .map<SessionBooking>((row) => SessionBooking.fromMap(row))
        .toList();
  }

  Future<MoodLog> saveMood(String mood, {String? note}) async {
    final row = await _client
        .from('mood_logs')
        .insert({'user_id': currentUserId, 'mood': mood, 'note': note})
        .select()
        .single();
    return MoodLog.fromMap(row);
  }

  Future<List<MoodLog>> listMoodLogs({int limit = 20}) async {
    final rows = await _client
        .from('mood_logs')
        .select()
        .eq('user_id', currentUserId)
        .order('created_at', ascending: false)
        .limit(limit);
    return rows.map<MoodLog>((row) => MoodLog.fromMap(row)).toList();
  }

  Future<List<FeedPost>> listFeedPosts({int limit = 30}) async {
    final rows = await _client
        .from('feed_posts')
        .select()
        .order('created_at', ascending: false)
        .limit(limit);
    return rows.map<FeedPost>((row) => FeedPost.fromMap(row)).toList();
  }

  Future<List<Article>> listArticles({int limit = 30}) async {
    final rows = await _client
        .from('feed_posts')
        .select()
        .order('created_at', ascending: false)
        .limit(limit);
    return rows.map<Article>((row) => Article.fromFeedPostMap(row)).toList();
  }

  Future<Article> getArticle(String id) async {
    final row = await _client.from('feed_posts').select().eq('id', id).single();
    return Article.fromFeedPostMap(row);
  }

  Future<List<CommunityPost>> listCommunityPosts({int limit = 60}) async {
    final rows = await _client
        .from('community_posts')
        .select()
        .order('created_at', ascending: false)
        .limit(limit);
    final posts =
        rows.map<CommunityPost>((row) => CommunityPost.fromMap(row)).toList();
    if (currentUser == null || posts.isEmpty) return posts;
    final postIds = posts.map((post) => post.id).toList();
    final comments = await _client
        .from('community_comments')
        .select()
        .inFilter('post_id', postIds)
        .order('created_at');
    final likes = await _client
        .from('community_likes')
        .select('post_id')
        .eq('user_id', currentUserId)
        .inFilter('post_id', postIds);
    final likedIds =
        likes.map<String>((row) => row['post_id'] as String).toSet();
    return posts.map((post) {
      final postComments = comments
          .where((row) => row['post_id'] == post.id)
          .map<CommunityComment>((row) => CommunityComment.fromMap(row))
          .toList();
      return post.copyWith(
        comments: postComments,
        likedByCurrentUser: likedIds.contains(post.id),
      );
    }).toList();
  }

  Future<CommunityPost> createCommunityPost({
    required String content,
    required String moodTag,
    required String category,
    required bool flagged,
    required List<String> flaggedWords,
    String? fileUrl,
    String? fileType,
  }) async {
    final row = await _client
        .from('community_posts')
        .insert({
          'user_id': currentUserId,
          'anonymous_name': 'Anonymous User',
          'content': content,
          'mood_tag': moodTag,
          'category': category,
          'file_url': fileUrl,
          'file_type': fileType,
          'flagged': flagged,
          'flagged_words': flaggedWords,
        })
        .select()
        .single();
    return CommunityPost.fromMap(row);
  }

  Future<String> uploadCommunityImage(File file) async {
    final extension = file.path.split('.').last.toLowerCase();
    if (!const ['jpg', 'jpeg', 'png', 'webp'].contains(extension)) {
      throw StateError('Please choose a JPG, PNG, or WEBP image.');
    }
    if (await file.length() > 5 * 1024 * 1024) {
      throw StateError('Image must be less than 5MB.');
    }
    final path =
        '$currentUserId/community-${DateTime.now().millisecondsSinceEpoch}.$extension';
    await _client.storage.from('community-uploads').upload(
          path,
          file,
          fileOptions: FileOptions(
            upsert: true,
            contentType: switch (extension) {
              'jpg' || 'jpeg' => 'image/jpeg',
              'png' => 'image/png',
              'webp' => 'image/webp',
              _ => 'application/octet-stream',
            },
          ),
        );
    return _client.storage.from('community-uploads').getPublicUrl(path);
  }

  Future<UserModeration> getUserModeration(String userId,
      {String? email}) async {
    final row = await _client
        .from('user_moderation')
        .select()
        .eq('user_id', userId)
        .maybeSingle();
    if (row == null) {
      final created = await _client
          .from('user_moderation')
          .insert({'user_id': userId, 'violation_count': 0, 'banned': false})
          .select()
          .single();
      return UserModeration.fromMap(created, email: email);
    }
    return UserModeration.fromMap(row, email: email);
  }

  Future<UserModeration> incrementViolation({
    required List<String> flaggedWords,
    required bool selfHarmConcern,
  }) async {
    final current =
        await getUserModeration(currentUserId, email: currentUser?.email);
    if (selfHarmConcern) return current;
    final data = await _client.rpc('record_community_violation');
    final row = data is Map<String, dynamic>
        ? data
        : Map<String, dynamic>.from(data as Map);
    return UserModeration.fromMap(row, email: currentUser?.email);
  }

  Future<void> reportPost(String postId, String reason) async {
    await _client.from('community_reports').insert({
      'post_id': postId,
      'reported_by': currentUserId,
      'reason': reason,
    });
    await _client
        .rpc('increment_post_report_count', params: {'target_post_id': postId});
  }

  Future<CommunityComment> createCommunityComment({
    required String postId,
    required String content,
    required bool flagged,
    required List<String> flaggedWords,
  }) async {
    final row = await _client
        .from('community_comments')
        .insert({
          'post_id': postId,
          'user_id': currentUserId,
          'anonymous_name': 'Anonymous User',
          'content': content,
          'flagged': flagged,
          'flagged_words': flaggedWords,
        })
        .select()
        .single();
    return CommunityComment.fromMap(row);
  }

  Future<void> toggleCommunityLike(String postId, bool currentlyLiked) async {
    if (currentlyLiked) {
      await _client
          .from('community_likes')
          .delete()
          .eq('post_id', postId)
          .eq('user_id', currentUserId);
    } else {
      await _client
          .from('community_likes')
          .insert({'post_id': postId, 'user_id': currentUserId});
    }
  }

  Future<void> reportComment(String commentId, String reason) async {
    await _client.from('community_reports').insert({
      'comment_id': commentId,
      'reported_by': currentUserId,
      'reason': reason,
    });
  }

  Future<List<Report>> listReports() async {
    final rows = await _client
        .from('reports')
        .select()
        .order('created_at', ascending: false);
    return rows.map<Report>((row) => Report.fromMap(row)).toList();
  }

  Future<List<UserModeration>> listModerationUsers() async {
    final rows = await _client
        .from('user_moderation')
        .select('*, profiles(email)')
        .order('violation_count', ascending: false);
    return rows.map<UserModeration>((row) {
      final profile = row['profiles'];
      return UserModeration.fromMap(row,
          email: profile is Map<String, dynamic>
              ? profile['email'] as String?
              : null);
    }).toList();
  }

  Future<void> banUser(String userId, String reason) async {
    await _client.from('user_moderation').upsert({
      'user_id': userId,
      'banned': true,
      'banned_reason': reason,
      'banned_at': DateTime.now().toIso8601String(),
    }, onConflict: 'user_id');
    await _client.from('profiles').update({'is_banned': true}).eq('id', userId);
  }

  Future<void> unbanUser(String userId) async {
    await _client.from('user_moderation').update({
      'banned': false,
      'banned_reason': null,
      'banned_at': null,
    }).eq('user_id', userId);
    await _client
        .from('profiles')
        .update({'is_banned': false}).eq('id', userId);
  }

  String _sessionTypeForDatabase(String value) {
    final normalized = value.toLowerCase();
    if (normalized.contains('video')) return 'video';
    if (normalized.contains('voice') || normalized.contains('audio')) {
      return 'audio';
    }
    if (normalized.contains('physical') || normalized.contains('in person')) {
      return 'physical';
    }
    return 'chat';
  }
}
