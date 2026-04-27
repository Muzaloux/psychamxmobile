import 'package:flutter/foundation.dart';

import '../models/community_post.dart';
import '../models/report.dart';
import '../models/user_moderation.dart';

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
  static const currentUserId = 'mock-user-001';
  static const currentUserEmail = 'demo@psycham.app';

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

  final List<CommunityPost> _posts = [
    CommunityPost(
      id: 'post-1',
      userId: 'seed-user-1',
      anonymousName: 'Anonymous User',
      content: 'I had a heavy morning, but reading one kind message helped me breathe again.',
      moodTag: 'Low',
      createdAt: DateTime.now().subtract(const Duration(minutes: 24)),
    ),
    CommunityPost(
      id: 'post-2',
      userId: 'seed-user-2',
      anonymousName: 'Anonymous User',
      content: 'Today I am trying to be gentle with myself, even though it feels unfamiliar.',
      moodTag: 'Reflective',
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
    ),
  ];

  final List<CommunityPost> _flaggedPosts = [];
  final List<Report> _reports = [];
  final Map<String, UserModeration> _moderation = {
    currentUserId: const UserModeration(userId: currentUserId, email: currentUserEmail),
  };

  List<CommunityPost> get posts => List.unmodifiable(_posts);
  List<CommunityPost> get flaggedPosts => List.unmodifiable(_flaggedPosts);
  List<Report> get reports => List.unmodifiable(_reports);
  List<UserModeration> get moderationUsers => List.unmodifiable(_moderation.values);
  UserModeration get currentUserModeration => _moderation[currentUserId]!;
  bool get isCurrentUserBanned => currentUserModeration.banned;

  List<String> scanSensitiveWords(String text) {
    final lowerText = text.toLowerCase();
    return sensitiveWords.where((word) {
      final pattern = RegExp(r'(^|[^a-zA-Z])' + RegExp.escape(word.toLowerCase()) + r'([^a-zA-Z]|$)');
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
    return flaggedWords.any((word) => const ['suicide', 'die', 'harm'].contains(word));
  }

  CommunitySubmitResult submitPost({
    required String content,
    required String moodTag,
  }) {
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
        message: 'Your account has been suspended due to repeated community safety violations.',
      );
    }

    final flaggedWords = scanSensitiveWords(trimmed);
    final categories = categoriesFor(flaggedWords);

    if (flaggedWords.isNotEmpty && hasSelfHarmConcern(flaggedWords)) {
      _flaggedPosts.insert(
        0,
        _buildPost(trimmed, moodTag, flagged: true, flaggedWords: flaggedWords),
      );
      notifyListeners();
      return CommunitySubmitResult(
        status: CommunitySubmitStatus.crisisSupport,
        message: 'You Are Not Alone. Your safety matters right now. Please reach urgent support or talk to a professional.',
        flaggedWords: flaggedWords,
        flaggedCategories: categories,
      );
    }

    if (flaggedWords.isNotEmpty) {
      final nextCount = user.violationCount + 1;
      final banned = nextCount >= 3;
      _moderation[currentUserId] = user.copyWith(
        violationCount: nextCount,
        banned: banned,
        bannedReason: banned ? 'Repeated community safety violations' : null,
        bannedAt: banned ? DateTime.now() : null,
      );
      _flaggedPosts.insert(
        0,
        _buildPost(trimmed, moodTag, flagged: true, flaggedWords: flaggedWords),
      );
      notifyListeners();

      if (banned) {
        return CommunitySubmitResult(
          status: CommunitySubmitStatus.banned,
          message: 'Your account has been suspended due to repeated community safety violations.',
          flaggedWords: flaggedWords,
          flaggedCategories: categories,
        );
      }

      return CommunitySubmitResult(
        status: nextCount == 1 ? CommunitySubmitStatus.warning : CommunitySubmitStatus.finalWarning,
        message: nextCount == 1
            ? 'Your message contains language that may harm others or violate our community rules. Please edit it before posting.'
            : 'Final warning: your message still contains language that may harm others or violate our community rules. Please edit it before posting.',
        flaggedWords: flaggedWords,
        flaggedCategories: categories,
      );
    }

    _posts.insert(0, _buildPost(trimmed, moodTag));
    notifyListeners();
    return const CommunitySubmitResult(
      status: CommunitySubmitStatus.accepted,
      message: 'Your anonymous reflection was shared safely.',
    );
  }

  void reportPost(String postId, String reason) {
    _reports.insert(
      0,
      Report(
        postId: postId,
        reportedBy: currentUserId,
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
  }

  CommunityPost _buildPost(
    String content,
    String moodTag, {
    bool flagged = false,
    List<String> flaggedWords = const [],
  }) {
    return CommunityPost(
      id: 'post-${DateTime.now().microsecondsSinceEpoch}',
      userId: currentUserId,
      anonymousName: 'Anonymous User',
      content: content,
      moodTag: moodTag,
      createdAt: DateTime.now(),
      flagged: flagged,
      flaggedWords: flaggedWords,
    );
  }
}
