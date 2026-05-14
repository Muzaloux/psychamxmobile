import 'dart:io';

import 'package:flutter/foundation.dart';

import '../models/community_post.dart';
import '../models/community_comment.dart';
import '../models/report.dart';
import '../models/user_moderation.dart';
import '../core/errors/friendly_error.dart';
import '../services/supabase_service.dart';

enum CommunitySubmitStatus {
  accepted,
  warning,
  finalWarning,
  banned,
  alreadyBanned,
  crisisSupport,
}

class CommunitySubmitResult {
  const CommunitySubmitResult({
    required this.status,
    required this.message,
    this.flaggedWords = const [],
    this.flaggedCategories = const [],
  });

  final CommunitySubmitStatus status;
  final String message;
  final List<String> flaggedWords;
  final List<String> flaggedCategories;
}

class CommunityProvider extends ChangeNotifier {
  CommunityProvider({SupabaseService? supabaseService})
      : _supabase = supabaseService ?? const SupabaseService();

  static const currentUserId = 'local-anonymous-user';
  static const currentUserEmail = '';

  final SupabaseService _supabase;

  final List<String> sensitiveWords = const [
    'murder',
    'kill',
    'suicide',
    'rape',
    'abuse',
    'threat',
    'worthless',
    'idiot',
    'stupid',
    'hate',
    'attack',
    'die',
    'harm',
    'bully',
    'blackmail',
  ];

  final Map<String, List<String>> categoryWords = const {
    'cyberbullying': ['bully', 'worthless', 'idiot', 'stupid'],
    'hate speech': ['hate'],
    'harassment': ['bully', 'blackmail', 'threat'],
    'threats': ['threat', 'attack', 'kill'],
    'sexual abuse language': ['rape'],
    'violent intent': ['murder', 'kill', 'attack', 'harm'],
    'self-harm language': ['suicide', 'die', 'harm'],
    'exploitation': ['blackmail'],
    'insults': ['idiot', 'stupid', 'worthless'],
    'discriminatory terms': ['hate'],
  };

  final List<String> reportReasons = const [
    'harassment',
    'bullying',
    'hate speech',
    'threat',
    'self-harm concern',
    'inappropriate content',
    'misinformation',
  ];
  final Set<String> _acceptedLocalUsers = {};

  final List<CommunityPost> _posts = [
    CommunityPost(
      id: 'peace-unity-post',
      userId: 'psycham-care-team',
      anonymousName: 'PSYCHAM Care Circle',
      content:
          'A small reminder for today: peace can begin as one gentle breath, one kind reply, one moment where we choose not to carry everything alone.',
      moodTag: 'Hopeful',
      category: 'Support',
      fileUrl: 'assets/backgrounds/community_peace_doves.jpg',
      fileType: 'image',
      likeCount: 8,
      commentCount: 2,
      createdAt: DateTime.now().subtract(const Duration(minutes: 12)),
    ),
    CommunityPost(
      id: 'post-1',
      userId: 'seed-user-1',
      anonymousName: 'Anonymous User',
      content:
          'I had a heavy morning, but reading one kind message helped me breathe again.',
      moodTag: 'Low',
      createdAt: DateTime.now().subtract(const Duration(minutes: 24)),
    ),
    CommunityPost(
      id: 'post-2',
      userId: 'seed-user-2',
      anonymousName: 'Anonymous User',
      content:
          'Today I am trying to be gentle with myself, even though it feels unfamiliar.',
      moodTag: 'Reflective',
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
    ),
  ];

  final List<CommunityPost> _flaggedPosts = [];
  final List<Report> _reports = [];
  final Map<String, UserModeration> _moderation = {
    currentUserId:
        const UserModeration(userId: currentUserId, email: currentUserEmail),
  };
  String _activeUserId = currentUserId;
  String _activeUserEmail = currentUserEmail;
  bool _loading = false;
  String? _error;

  List<CommunityPost> get posts => List.unmodifiable(_posts);
  List<CommunityPost> get flaggedPosts => List.unmodifiable(_flaggedPosts);
  List<Report> get reports => List.unmodifiable(_reports);
  List<UserModeration> get moderationUsers =>
      List.unmodifiable(_moderation.values);
  UserModeration get currentUserModeration =>
      _moderation[_activeUserId] ??
      UserModeration(userId: _activeUserId, email: _activeUserEmail);
  bool get isCurrentUserBanned => currentUserModeration.banned;
  bool get loading => _loading;
  String? get error => _error;
  bool get hasAcceptedGuidelines => _acceptedLocalUsers.contains(_activeUserId);

  void acceptGuidelines() {
    _acceptedLocalUsers.add(_activeUserId);
    notifyListeners();
  }

  Future<void> loadCommunity() async {
    if (!_supabase.isConfigured || _supabase.currentUser == null) return;
    _loading = true;
    notifyListeners();
    try {
      final user = _supabase.currentUser!;
      _activeUserId = user.id;
      _activeUserEmail = user.email ?? '';
      final remotePosts = await _supabase.listCommunityPosts();
      final moderation =
          await _supabase.getUserModeration(user.id, email: user.email);
      _posts
        ..clear()
        ..addAll(remotePosts.where((post) => !post.flagged));
      _ensurePeacePost();
      _flaggedPosts
        ..clear()
        ..addAll(remotePosts.where((post) => post.flagged));
      _moderation[_activeUserId] = moderation;
      _error = null;
    } catch (error) {
      _error = friendlyError(error);
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void _ensurePeacePost() {
    if (_posts.any((post) => post.id == 'peace-unity-post')) return;
    _posts.insert(
      0,
      CommunityPost(
        id: 'peace-unity-post',
        userId: 'psycham-care-team',
        anonymousName: 'PSYCHAM Care Circle',
        content:
            'A small reminder for today: peace can begin as one gentle breath, one kind reply, one moment where we choose not to carry everything alone.',
        moodTag: 'Hopeful',
        category: 'Support',
        fileUrl: 'assets/backgrounds/community_peace_doves.jpg',
        fileType: 'image',
        likeCount: 8,
        commentCount: 2,
        createdAt: DateTime.now().subtract(const Duration(minutes: 12)),
      ),
    );
  }

  List<String> scanSensitiveWords(String text) {
    final lowerText = text.toLowerCase();
    return sensitiveWords.where((word) {
      final pattern = RegExp(r'(^|[^a-zA-Z])' +
          RegExp.escape(word.toLowerCase()) +
          r'([^a-zA-Z]|$)');
      return pattern.hasMatch(lowerText);
    }).toList();
  }

  List<String> categoriesFor(List<String> flaggedWords) {
    final matched = <String>{};
    for (final entry in categoryWords.entries) {
      if (entry.value.any(flaggedWords.contains)) matched.add(entry.key);
    }
    return matched.toList();
  }

  bool hasSelfHarmConcern(List<String> flaggedWords) {
    return flaggedWords
        .any((word) => const ['suicide', 'die', 'harm'].contains(word));
  }

  Future<CommunitySubmitResult> submitPost({
    required String content,
    required String moodTag,
    String category = 'Reflection',
    File? imageFile,
  }) async {
    final trimmed = content.trim();
    if (trimmed.isEmpty) {
      return const CommunitySubmitResult(
        status: CommunitySubmitStatus.warning,
        message: 'Write a little about what you are feeling before posting.',
      );
    }

    final user = currentUserModeration;
    if (user.banned) {
      return const CommunitySubmitResult(
        status: CommunitySubmitStatus.alreadyBanned,
        message:
            'Your account has been suspended due to repeated community safety violations.',
      );
    }

    final flaggedWords = scanSensitiveWords(trimmed);
    final categories = categoriesFor(flaggedWords);
    String? fileUrl;
    String? fileType;
    if (imageFile != null) {
      if (await imageFile.length() > 5 * 1024 * 1024) {
        return const CommunitySubmitResult(
          status: CommunitySubmitStatus.warning,
          message: 'Image must be less than 5MB.',
        );
      }
      final extension = imageFile.path.split('.').last.toLowerCase();
      if (!const ['jpg', 'jpeg', 'png', 'webp'].contains(extension)) {
        return const CommunitySubmitResult(
          status: CommunitySubmitStatus.warning,
          message: 'Please choose a JPG, PNG, or WEBP image.',
        );
      }
      if (_supabase.isConfigured && _supabase.currentUser != null) {
        try {
          fileUrl = await _supabase.uploadCommunityImage(imageFile);
          fileType = 'image';
        } catch (error) {
          _error = friendlyError(error);
          return const CommunitySubmitResult(
            status: CommunitySubmitStatus.warning,
            message: 'We couldn’t upload your image. Please try again.',
          );
        }
      } else {
        fileUrl = imageFile.path;
        fileType = 'image';
      }
    }

    if (flaggedWords.isNotEmpty && hasSelfHarmConcern(flaggedWords)) {
      final post = await _createPost(trimmed, moodTag, category,
          flagged: true,
          flaggedWords: flaggedWords,
          fileUrl: fileUrl,
          fileType: fileType);
      _flaggedPosts.insert(0, post);
      notifyListeners();
      return CommunitySubmitResult(
        status: CommunitySubmitStatus.crisisSupport,
        message:
            'You Are Not Alone. Your safety matters right now. Please reach urgent support or talk to a professional.',
        flaggedWords: flaggedWords,
        flaggedCategories: categories,
      );
    }

    if (flaggedWords.isNotEmpty) {
      final remoteModeration =
          _supabase.isConfigured && _supabase.currentUser != null
              ? await _supabase.incrementViolation(
                  flaggedWords: flaggedWords, selfHarmConcern: false)
              : null;
      final nextCount =
          remoteModeration?.violationCount ?? user.violationCount + 1;
      final banned = remoteModeration?.banned ?? nextCount >= 3;
      _moderation[_activeUserId] = remoteModeration ??
          user.copyWith(
            violationCount: nextCount,
            banned: banned,
            bannedReason:
                banned ? 'Repeated community safety violations' : null,
            bannedAt: banned ? DateTime.now() : null,
          );
      final post = await _createPost(trimmed, moodTag, category,
          flagged: true,
          flaggedWords: flaggedWords,
          fileUrl: fileUrl,
          fileType: fileType);
      _flaggedPosts.insert(0, post);
      notifyListeners();

      if (banned) {
        return CommunitySubmitResult(
          status: CommunitySubmitStatus.banned,
          message:
              'Your account has been suspended due to repeated community safety violations.',
          flaggedWords: flaggedWords,
          flaggedCategories: categories,
        );
      }

      return CommunitySubmitResult(
        status: nextCount == 1
            ? CommunitySubmitStatus.warning
            : CommunitySubmitStatus.finalWarning,
        message: nextCount == 1
            ? 'Your message contains language that may harm others or violate our community rules. Please edit it before posting.'
            : 'Final warning: your message still contains language that may harm others or violate our community rules. Please edit it before posting.',
        flaggedWords: flaggedWords,
        flaggedCategories: categories,
      );
    }

    final post = await _createPost(trimmed, moodTag, category,
        fileUrl: fileUrl, fileType: fileType);
    _posts.insert(0, post);
    notifyListeners();
    return const CommunitySubmitResult(
      status: CommunitySubmitStatus.accepted,
      message: 'Your anonymous reflection was shared safely.',
    );
  }

  Future<CommunitySubmitResult> submitComment({
    required String postId,
    required String content,
  }) async {
    final trimmed = content.trim();
    if (trimmed.isEmpty) {
      return const CommunitySubmitResult(
        status: CommunitySubmitStatus.warning,
        message: 'Write a short comment before sharing support.',
      );
    }
    if (isCurrentUserBanned) {
      return const CommunitySubmitResult(
        status: CommunitySubmitStatus.alreadyBanned,
        message:
            'Your account has been suspended due to repeated community safety violations.',
      );
    }
    final flaggedWords = scanSensitiveWords(trimmed);
    if (flaggedWords.isNotEmpty && hasSelfHarmConcern(flaggedWords)) {
      return CommunitySubmitResult(
        status: CommunitySubmitStatus.crisisSupport,
        message:
            'You Are Not Alone. Your safety matters right now. Please reach urgent support or talk to a professional.',
        flaggedWords: flaggedWords,
        flaggedCategories: categoriesFor(flaggedWords),
      );
    }
    if (flaggedWords.isNotEmpty) {
      final remoteModeration =
          _supabase.isConfigured && _supabase.currentUser != null
              ? await _supabase.incrementViolation(
                  flaggedWords: flaggedWords, selfHarmConcern: false)
              : null;
      final user = currentUserModeration;
      final nextCount =
          remoteModeration?.violationCount ?? user.violationCount + 1;
      final banned = remoteModeration?.banned ?? nextCount >= 3;
      _moderation[_activeUserId] = remoteModeration ??
          user.copyWith(
            violationCount: nextCount,
            banned: banned,
            bannedReason:
                banned ? 'Repeated community safety violations' : null,
            bannedAt: banned ? DateTime.now() : null,
          );
      notifyListeners();
      return CommunitySubmitResult(
        status: banned
            ? CommunitySubmitStatus.banned
            : nextCount == 1
                ? CommunitySubmitStatus.warning
                : CommunitySubmitStatus.finalWarning,
        message: banned
            ? 'Your account has been suspended due to repeated community safety violations.'
            : nextCount == 1
                ? 'Your message contains language that may harm others or violate our community rules. Please edit it before posting.'
                : 'This is your final warning. Repeated violations may lead to account suspension.',
        flaggedWords: flaggedWords,
        flaggedCategories: categoriesFor(flaggedWords),
      );
    }

    final comment = await _createComment(postId, trimmed);
    final index = _posts.indexWhere((post) => post.id == postId);
    if (index != -1) {
      final post = _posts[index];
      _posts[index] = post.copyWith(
        comments: [...post.comments, comment],
        commentCount: post.commentCount + 1,
      );
    }
    notifyListeners();
    return const CommunitySubmitResult(
      status: CommunitySubmitStatus.accepted,
      message: 'Your anonymous support was shared.',
    );
  }

  Future<void> toggleLike(String postId) async {
    final index = _posts.indexWhere((post) => post.id == postId);
    if (index == -1) return;
    final post = _posts[index];
    final liked = !post.likedByCurrentUser;
    _posts[index] = post.copyWith(
      likedByCurrentUser: liked,
      likeCount:
          liked ? post.likeCount + 1 : (post.likeCount - 1).clamp(0, 999999),
    );
    notifyListeners();
    if (_supabase.isConfigured && _supabase.currentUser != null) {
      await _supabase.toggleCommunityLike(postId, post.likedByCurrentUser);
    }
  }

  Future<void> reportComment(String commentId, String reason) async {
    if (_supabase.isConfigured && _supabase.currentUser != null) {
      await _supabase.reportComment(commentId, reason);
    }
  }

  Future<void> reportPost(String postId, String reason) async {
    _reports.insert(
      0,
      Report(
        postId: postId,
        reportedBy: _activeUserId,
        reason: reason,
        createdAt: DateTime.now(),
      ),
    );

    final index = _posts.indexWhere((post) => post.id == postId);
    if (index != -1) {
      final post = _posts[index];
      _posts[index] = post.copyWith(reportCount: post.reportCount + 1);
    }
    notifyListeners();
    if (_supabase.isConfigured && _supabase.currentUser != null) {
      try {
        await _supabase.reportPost(postId, reason);
      } catch (error) {
        _error = friendlyError(error);
        notifyListeners();
      }
    }
  }

  void deletePost(String postId) {
    _posts.removeWhere((post) => post.id == postId);
    _flaggedPosts.removeWhere((post) => post.id == postId);
    notifyListeners();
  }

  void banUser(String userId, String reason) {
    final user = _moderation[userId];
    if (user == null) return;
    _moderation[userId] = user.copyWith(
      banned: true,
      bannedReason: reason,
      bannedAt: DateTime.now(),
    );
    notifyListeners();
    if (_supabase.isConfigured) _supabase.banUser(userId, reason);
  }

  void unbanUser(String userId) {
    final user = _moderation[userId];
    if (user == null) return;
    _moderation[userId] = UserModeration(
      userId: user.userId,
      email: user.email,
      violationCount: user.violationCount,
    );
    notifyListeners();
    if (_supabase.isConfigured) _supabase.unbanUser(userId);
  }

  Future<CommunityPost> _createPost(
    String content,
    String moodTag,
    String category, {
    bool flagged = false,
    List<String> flaggedWords = const [],
    String? fileUrl,
    String? fileType,
  }) async {
    if (_supabase.isConfigured && _supabase.currentUser != null) {
      return _supabase.createCommunityPost(
          content: content,
          moodTag: moodTag,
          category: category,
          fileUrl: fileUrl,
          fileType: fileType,
          flagged: flagged,
          flaggedWords: flaggedWords);
    }
    return _buildPost(content, moodTag,
        category: category,
        flagged: flagged,
        flaggedWords: flaggedWords,
        fileUrl: fileUrl,
        fileType: fileType);
  }

  Future<CommunityComment> _createComment(String postId, String content) async {
    if (_supabase.isConfigured && _supabase.currentUser != null) {
      return _supabase.createCommunityComment(
        postId: postId,
        content: content,
        flagged: false,
        flaggedWords: const [],
      );
    }
    return CommunityComment(
      id: 'comment-${DateTime.now().microsecondsSinceEpoch}',
      postId: postId,
      userId: _activeUserId,
      anonymousName: 'Anonymous User',
      content: content,
      createdAt: DateTime.now(),
    );
  }

  CommunityPost _buildPost(
    String content,
    String moodTag, {
    String category = 'Reflection',
    bool flagged = false,
    List<String> flaggedWords = const [],
    String? fileUrl,
    String? fileType,
  }) {
    return CommunityPost(
      id: 'post-${DateTime.now().microsecondsSinceEpoch}',
      userId: _activeUserId,
      anonymousName: 'Anonymous User',
      content: content,
      moodTag: moodTag,
      category: category,
      fileUrl: fileUrl,
      fileType: fileType,
      createdAt: DateTime.now(),
      flagged: flagged,
      flaggedWords: flaggedWords,
    );
  }
}
