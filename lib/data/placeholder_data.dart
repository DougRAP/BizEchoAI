import 'package:flutter/material.dart';

import '../models/review.dart';
import '../models/scheduled_post.dart';
import '../models/social_platform.dart';
import '../theme/app_colors.dart';

/// Static demo content so every screen looks alive before the backend exists.
class Demo {
  Demo._();

  // ---- Business / owner ----------------------------------------------------
  static const String ownerFirstName = 'Sarah';
  static const String businessName = 'Bloom Café';
  static const String businessEmoji = '🌿';

  // ---- Home: quick stats ---------------------------------------------------
  static const List<QuickStat> quickStats = [
    QuickStat(
      label: 'Posts this week',
      value: '5',
      icon: Icons.auto_awesome_rounded,
      tint: AppColors.primary,
    ),
    QuickStat(
      label: 'New reviews',
      value: '3',
      icon: Icons.reviews_rounded,
      tint: AppColors.sage,
    ),
    QuickStat(
      label: 'Avg rating',
      value: '4.8',
      icon: Icons.star_rounded,
      tint: AppColors.star,
    ),
  ];

  // ---- Home: recent activity ----------------------------------------------
  static const List<ActivityItem> recentActivity = [
    ActivityItem(
      title: 'Post published to Instagram',
      subtitle: '“Fresh sourdough, still warm ☀️”',
      timeAgo: '2h ago',
      icon: Icons.check_circle_rounded,
      tint: AppColors.success,
    ),
    ActivityItem(
      title: 'New 5-star review from Maya',
      subtitle: 'Google Business',
      timeAgo: '5h ago',
      icon: Icons.star_rounded,
      tint: AppColors.star,
    ),
    ActivityItem(
      title: 'Voice note turned into 3 posts',
      subtitle: 'Ready to review',
      timeAgo: 'Yesterday',
      icon: Icons.mic_rounded,
      tint: AppColors.primary,
    ),
  ];

  // ---- Reviews -------------------------------------------------------------
  static const List<Review> reviews = [
    Review(
      author: 'Maya Thompson',
      initials: 'MT',
      platform: SocialPlatform.google,
      rating: 5,
      text:
          'Absolutely love this place! The oat flat white is the best in town and the staff always remember my name. My new morning ritual ☕️',
      timeAgo: '5h ago',
      needsReply: true,
      suggestedReply:
          'Maya, you just made our morning! Thank you so much — your oat flat white will be waiting. See you tomorrow! 💚',
    ),
    Review(
      author: 'James Okoro',
      initials: 'JO',
      platform: SocialPlatform.facebook,
      rating: 5,
      text:
          'Great little spot for a weekend brunch. The banana bread is unreal and it’s super cosy inside.',
      timeAgo: 'Yesterday',
      needsReply: true,
      suggestedReply:
          'Thanks so much, James! We bake that banana bread fresh every morning — so glad you loved it. Come back soon! 🍌',
    ),
    Review(
      author: 'Priya Nair',
      initials: 'PN',
      platform: SocialPlatform.google,
      rating: 4,
      text:
          'Lovely coffee and friendly team. Gets a little busy at peak times but worth the short wait.',
      timeAgo: '2 days ago',
      needsReply: false,
    ),
    Review(
      author: 'Tom Fletcher',
      initials: 'TF',
      platform: SocialPlatform.google,
      rating: 5,
      text:
          'Best flat white and the pastries are always fresh. Highly recommend the almond croissant.',
      timeAgo: '4 days ago',
      needsReply: false,
    ),
  ];

  // ---- Schedule ------------------------------------------------------------
  static const List<ScheduledPost> schedule = [
    ScheduledPost(
      caption: 'Weekend special: maple pecan latte is back ☕🍁',
      emoji: '☕',
      platforms: [SocialPlatform.instagram, SocialPlatform.facebook],
      dayLabel: 'Today',
      time: '9:00 AM',
      status: PostStatus.scheduled,
    ),
    ScheduledPost(
      caption: 'Behind the scenes: this morning’s sourdough bake 🍞',
      emoji: '🍞',
      platforms: [SocialPlatform.instagram],
      dayLabel: 'Today',
      time: '4:30 PM',
      status: PostStatus.scheduled,
    ),
    ScheduledPost(
      caption: 'Meet Ella, the smile behind your morning coffee 👋',
      emoji: '👩‍🍳',
      platforms: [SocialPlatform.instagram, SocialPlatform.google],
      dayLabel: 'Tomorrow',
      time: '11:00 AM',
      status: PostStatus.draft,
    ),
    ScheduledPost(
      caption: 'New brunch menu drops this Saturday. Who’s in? 🥑',
      emoji: '🥑',
      platforms: [
        SocialPlatform.instagram,
        SocialPlatform.facebook,
        SocialPlatform.google,
      ],
      dayLabel: 'Fri 11 Jul',
      time: '8:00 AM',
      status: PostStatus.scheduled,
    ),
  ];

  // ---- Insights ------------------------------------------------------------
  static const List<InsightStat> insightStats = [
    InsightStat(
      label: 'Reach',
      value: '3,240',
      delta: '+18%',
      positive: true,
      icon: Icons.visibility_rounded,
      tint: AppColors.primary,
    ),
    InsightStat(
      label: 'Engagement',
      value: '612',
      delta: '+9%',
      positive: true,
      icon: Icons.favorite_rounded,
      tint: AppColors.instagram,
    ),
    InsightStat(
      label: 'New followers',
      value: '84',
      delta: '+12%',
      positive: true,
      icon: Icons.person_add_alt_1_rounded,
      tint: AppColors.sage,
    ),
    InsightStat(
      label: 'Posts',
      value: '5',
      delta: 'this week',
      positive: true,
      icon: Icons.grid_view_rounded,
      tint: AppColors.google,
    ),
  ];

  /// Reach over the last 7 days (relative 0..1 heights for the mini bar chart).
  static const List<DayBar> reachByDay = [
    DayBar('M', 0.45),
    DayBar('T', 0.60),
    DayBar('W', 0.38),
    DayBar('T', 0.72),
    DayBar('F', 0.90),
    DayBar('S', 1.0),
    DayBar('S', 0.66),
  ];

  // ---- Insights: "This month" variant ------------------------------------
  static const List<InsightStat> insightStatsMonth = [
    InsightStat(
      label: 'Reach',
      value: '12.4k',
      delta: '+22%',
      positive: true,
      icon: Icons.visibility_rounded,
      tint: AppColors.primary,
    ),
    InsightStat(
      label: 'Engagement',
      value: '2,180',
      delta: '+15%',
      positive: true,
      icon: Icons.favorite_rounded,
      tint: AppColors.instagram,
    ),
    InsightStat(
      label: 'New followers',
      value: '312',
      delta: '+19%',
      positive: true,
      icon: Icons.person_add_alt_1_rounded,
      tint: AppColors.sage,
    ),
    InsightStat(
      label: 'Posts',
      value: '21',
      delta: 'this month',
      positive: true,
      icon: Icons.grid_view_rounded,
      tint: AppColors.google,
    ),
  ];

  /// Reach over the last 4 weeks, for the "This month" chart view.
  static const List<DayBar> reachByWeek = [
    DayBar('W1', 0.55),
    DayBar('W2', 0.70),
    DayBar('W3', 0.82),
    DayBar('W4', 1.0),
  ];
}

// ---- Small view models -----------------------------------------------------

class QuickStat {
  const QuickStat({
    required this.label,
    required this.value,
    required this.icon,
    required this.tint,
  });
  final String label;
  final String value;
  final IconData icon;
  final Color tint;
}

class ActivityItem {
  const ActivityItem({
    required this.title,
    required this.subtitle,
    required this.timeAgo,
    required this.icon,
    required this.tint,
  });
  final String title;
  final String subtitle;
  final String timeAgo;
  final IconData icon;
  final Color tint;
}

class InsightStat {
  const InsightStat({
    required this.label,
    required this.value,
    required this.delta,
    required this.positive,
    required this.icon,
    required this.tint,
  });
  final String label;
  final String value;
  final String delta;
  final bool positive;
  final IconData icon;
  final Color tint;
}

class DayBar {
  const DayBar(this.label, this.height);
  final String label;
  final double height; // 0..1
}
