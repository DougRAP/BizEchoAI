import 'social_platform.dart';

class Review {
  const Review({
    required this.author,
    required this.initials,
    required this.platform,
    required this.rating,
    required this.text,
    required this.timeAgo,
    required this.needsReply,
    this.suggestedReply,
  });

  final String author;
  final String initials;
  final SocialPlatform platform;
  final int rating; // 1..5
  final String text;
  final String timeAgo;
  final bool needsReply;
  final String? suggestedReply;
}
