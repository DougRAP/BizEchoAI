import 'package:flutter/material.dart';

import '../../data/placeholder_data.dart';
import '../../models/review.dart';
import '../../models/social_platform.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/app_card.dart';
import '../../widgets/common.dart';
import '../../widgets/primary_button.dart';

enum _Filter { all, needsReply, replied }

class ReviewsScreen extends StatefulWidget {
  const ReviewsScreen({super.key});

  @override
  State<ReviewsScreen> createState() => _ReviewsScreenState();
}

class _ReviewsScreenState extends State<ReviewsScreen> {
  _Filter _filter = _Filter.all;

  List<Review> get _filtered {
    switch (_filter) {
      case _Filter.all:
        return Demo.reviews;
      case _Filter.needsReply:
        return Demo.reviews.where((r) => r.needsReply).toList();
      case _Filter.replied:
        return Demo.reviews.where((r) => !r.needsReply).toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    final reviews = _filtered;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
          children: [
            Text('Reviews', style: AppText.h1),
            const SizedBox(height: 4),
            Text('Keep every customer feeling heard.', style: AppText.body),
            const SizedBox(height: 20),
            const _SummaryCard(),
            const SizedBox(height: 20),
            _FilterBar(
              current: _filter,
              needsReplyCount: Demo.reviews.where((r) => r.needsReply).length,
              onChanged: (f) => setState(() => _filter = f),
            ),
            const SizedBox(height: 16),
            if (reviews.isEmpty)
              EmptyState(
                icon: Icons.reviews_rounded,
                title: _filter == _Filter.needsReply
                    ? 'You’re all caught up'
                    : 'No reviews yet',
                message: _filter == _Filter.needsReply
                    ? 'Every review has a reply. Nice work! 🎉'
                    : 'New reviews from Google and Facebook will show up here as customers leave them.',
              )
            else
              ...reviews.map(
                (r) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _ReviewCard(review: r),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('4.8', style: AppText.display.copyWith(fontSize: 40)),
              const SizedBox(height: 4),
              const StarRating(rating: 5, size: 16),
              const SizedBox(height: 4),
              Text('128 reviews', style: AppText.caption),
            ],
          ),
          const SizedBox(width: 20),
          Container(width: 1, height: 84, color: AppColors.divider),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                _MiniStat(
                  icon: Icons.reply_rounded,
                  label: 'Response rate',
                  value: '92%',
                  tint: AppColors.primary,
                ),
                SizedBox(height: 12),
                _MiniStat(
                  icon: Icons.schedule_rounded,
                  label: 'Avg reply time',
                  value: '2h',
                  tint: AppColors.sage,
                ),
                SizedBox(height: 12),
                _MiniStat(
                  icon: Icons.trending_up_rounded,
                  label: 'This month',
                  value: '+14',
                  tint: AppColors.star,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.icon,
    required this.label,
    required this.value,
    required this.tint,
  });
  final IconData icon;
  final String label;
  final String value;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: tint),
        const SizedBox(width: 10),
        Expanded(child: Text(label, style: AppText.caption)),
        Text(value, style: AppText.bodyStrong.copyWith(fontSize: 14)),
      ],
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.current,
    required this.needsReplyCount,
    required this.onChanged,
  });
  final _Filter current;
  final int needsReplyCount;
  final ValueChanged<_Filter> onChanged;

  @override
  Widget build(BuildContext context) {
    final items = [
      (_Filter.all, 'All', null),
      (_Filter.needsReply, 'Needs reply', needsReplyCount),
      (_Filter.replied, 'Replied', null),
    ];
    return Row(
      children: items.map((it) {
        final active = it.$1 == current;
        return Padding(
          padding: const EdgeInsets.only(right: 10),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onChanged(it.$1),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
              decoration: BoxDecoration(
                color: active ? AppColors.primary : AppColors.surface,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: active ? AppColors.primary : AppColors.border,
                ),
              ),
              child: Row(
                children: [
                  Text(
                    it.$2,
                    style: AppText.label.copyWith(
                      color: active ? Colors.white : AppColors.textSecondary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (it.$3 != null && it.$3! > 0) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: active
                            ? Colors.white.withValues(alpha: 0.25)
                            : AppColors.primary,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${it.$3}',
                        style: AppText.caption.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review});
  final Review review;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              InitialsAvatar(
                initials: review.initials,
                color: review.platform.color,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(review.author, style: AppText.bodyStrong),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        StarRating(rating: review.rating, size: 14),
                        const SizedBox(width: 8),
                        Text(review.timeAgo, style: AppText.caption),
                      ],
                    ),
                  ],
                ),
              ),
              PlatformBadge(platform: review.platform),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            review.text,
            style: AppText.body.copyWith(
              color: AppColors.textPrimary,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          if (review.needsReply)
            _SuggestedReply(text: review.suggestedReply ?? '')
          else
            const SoftPill(
              label: 'Replied',
              color: AppColors.success,
              icon: Icons.check_rounded,
            ),
        ],
      ),
    );
  }
}

class _SuggestedReply extends StatelessWidget {
  const _SuggestedReply({required this.text});
  final String text;

  // Opens the (placeholder) reply editor. Shared by the tappable card and
  // both Edit affordances.
  void _openEditor(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ReplyEditorSheet(initialText: text),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Whole card is tappable → opens the editor.
        Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => _openEditor(context),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.18),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.auto_awesome_rounded,
                        size: 14,
                        color: AppColors.primaryDark,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Suggested reply',
                        style: AppText.caption.copyWith(
                          color: AppColors.primaryDark,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      const Icon(
                        Icons.edit_rounded,
                        size: 14,
                        color: AppColors.primaryDark,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    text,
                    style: AppText.body.copyWith(
                      color: AppColors.textPrimary,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {},
                child: Container(
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: AppColors.tealGradient,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.send_rounded,
                        color: Colors.white,
                        size: 17,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Send reply',
                        style: AppText.button.copyWith(fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Semantics(
              button: true,
              label: 'Edit reply',
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _openEditor(context),
                child: Container(
                  height: 48,
                  width: 48,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.edit_outlined,
                    color: AppColors.textPrimary,
                    size: 20,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Placeholder editor sheet: an editable text field seeded with the suggested
/// reply. Wiring to a real send/save comes with the backend.
class _ReplyEditorSheet extends StatefulWidget {
  const _ReplyEditorSheet({required this.initialText});
  final String initialText;

  @override
  State<_ReplyEditorSheet> createState() => _ReplyEditorSheetState();
}

class _ReplyEditorSheetState extends State<_ReplyEditorSheet> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialText,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Lift above the keyboard.
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text('Edit reply', style: AppText.h3),
            const SizedBox(height: 4),
            Text('Make it yours before sending.', style: AppText.caption),
            const SizedBox(height: 16),
            TextField(
              controller: _controller,
              minLines: 3,
              maxLines: 6,
              autofocus: true,
              style: AppText.body.copyWith(color: AppColors.textPrimary),
              decoration: InputDecoration(
                filled: true,
                fillColor: AppColors.surfaceAlt,
                contentPadding: const EdgeInsets.all(14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 18),
            PrimaryButton(
              label: 'Send reply',
              icon: Icons.send_rounded,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}
