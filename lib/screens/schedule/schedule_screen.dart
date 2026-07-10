import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/placeholder_data.dart';
import '../../models/scheduled_post.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/app_card.dart';
import '../../widgets/common.dart';

class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({super.key});

  // Group posts by their day label, preserving insertion order.
  Map<String, List<ScheduledPost>> get _grouped {
    final map = <String, List<ScheduledPost>>{};
    for (final p in Demo.schedule) {
      map.putIfAbsent(p.dayLabel, () => []).add(p);
    }
    return map;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Schedule', style: AppText.h1),
                      const SizedBox(height: 4),
                      Text(
                        'Your content calendar, sorted.',
                        style: AppText.body,
                      ),
                    ],
                  ),
                ),
                _NewPostButton(onTap: () => context.go('/voice')),
              ],
            ),
            const SizedBox(height: 20),
            const _WeekStrip(),
            const SizedBox(height: 24),
            if (Demo.schedule.isEmpty)
              const EmptyState(
                icon: Icons.event_note_rounded,
                title: 'Nothing scheduled yet',
                message:
                    'Record a quick voice note and your ready-to-post content will line up here.',
              )
            else
              for (final entry in _grouped.entries) ...[
                _DayHeader(label: entry.key, count: entry.value.length),
                const SizedBox(height: 12),
                ...entry.value.map(
                  (p) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _ScheduledCard(post: p),
                  ),
                ),
                const SizedBox(height: 12),
              ],
          ],
        ),
      ),
    );
  }
}

class _NewPostButton extends StatelessWidget {
  const _NewPostButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          gradient: AppColors.tealGradient,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.3),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.add_rounded, color: Colors.white, size: 18),
            const SizedBox(width: 4),
            Text('New', style: AppText.label.copyWith(color: Colors.white)),
          ],
        ),
      ),
    );
  }
}

class _WeekStrip extends StatelessWidget {
  const _WeekStrip();

  @override
  Widget build(BuildContext context) {
    const dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final now = DateTime.now();
    // Start from Monday of the current week.
    final monday = now.subtract(Duration(days: now.weekday - 1));

    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(7, (i) {
          final date = monday.add(Duration(days: i));
          final isToday = date.day == now.day && date.month == now.month;
          final hasPosts = i <= 4; // demo: posts earlier in the week
          return Column(
            children: [
              Text(
                dayNames[i],
                style: AppText.caption.copyWith(
                  color: isToday ? AppColors.primary : AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: isToday ? AppColors.tealGradient : null,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '${date.day}',
                  style: AppText.bodyStrong.copyWith(
                    fontSize: 14,
                    color: isToday ? Colors.white : AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  color: hasPosts ? AppColors.sage : Colors.transparent,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({required this.label, required this.count});
  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(label, style: AppText.h3),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.surfaceAlt,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            '$count',
            style: AppText.caption.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

class _ScheduledCard extends StatelessWidget {
  const _ScheduledCard({required this.post});
  final ScheduledPost post;

  Color get _statusColor {
    switch (post.status) {
      case PostStatus.scheduled:
        return AppColors.primary;
      case PostStatus.draft:
        return AppColors.warning;
      case PostStatus.published:
        return AppColors.success;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 54,
            height: 54,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.surfaceAlt,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(post.emoji, style: const TextStyle(fontSize: 26)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.schedule_rounded,
                      size: 13,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(width: 4),
                    Text(post.time, style: AppText.caption),
                    const Spacer(),
                    SoftPill(label: post.status.label, color: _statusColor),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  post.caption,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.bodyStrong.copyWith(fontSize: 14, height: 1.4),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    for (final p in post.platforms) ...[
                      PlatformBadge(platform: p, size: 24),
                      const SizedBox(width: 6),
                    ],
                    const Spacer(),
                    Semantics(
                      button: true,
                      label: 'Post options',
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {},
                        child: const SizedBox(
                          width: 40,
                          height: 40,
                          child: Icon(
                            Icons.more_horiz_rounded,
                            color: AppColors.textMuted,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
