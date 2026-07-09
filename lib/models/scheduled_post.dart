import 'social_platform.dart';

enum PostStatus { scheduled, draft, published }

extension PostStatusX on PostStatus {
  String get label {
    switch (this) {
      case PostStatus.scheduled:
        return 'Scheduled';
      case PostStatus.draft:
        return 'Draft';
      case PostStatus.published:
        return 'Published';
    }
  }
}

class ScheduledPost {
  const ScheduledPost({
    required this.caption,
    required this.emoji,
    required this.platforms,
    required this.dayLabel,
    required this.time,
    required this.status,
  });

  final String caption;
  final String emoji; // stands in for a thumbnail while there are no assets
  final List<SocialPlatform> platforms;
  final String dayLabel; // e.g. "Today", "Tomorrow", "Fri 11 Jul"
  final String time; // e.g. "9:00 AM"
  final PostStatus status;
}
