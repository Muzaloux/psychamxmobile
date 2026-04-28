import '../../models/feed_post.dart';

final mockFeedPosts = [
  FeedPost(
    id: '1',
    title: 'Small breathing resets for busy days',
    description:
        'Three simple ways to settle your body when the day starts to feel too loud.',
    imageUrl: 'breathing',
    category: 'Self care',
    createdAt: DateTime.now().subtract(const Duration(hours: 4)),
  ),
  FeedPost(
    id: '2',
    title: 'How to ask for support without overexplaining',
    description:
        'A gentle script for telling someone you trust that you need a little steadiness.',
    imageUrl: 'support',
    category: 'Relationships',
    createdAt: DateTime.now().subtract(const Duration(days: 1)),
  ),
  FeedPost(
    id: '3',
    title: 'When stress shows up in the body',
    description:
        'Recognising headaches, tight shoulders, and sleep changes as signals worth listening to.',
    imageUrl: 'stress',
    category: 'Awareness',
    createdAt: DateTime.now().subtract(const Duration(days: 2)),
  ),
];
