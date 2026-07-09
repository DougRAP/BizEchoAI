import 'package:flutter/material.dart';

import '../../data/placeholder_data.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/app_card.dart';
import '../../widgets/common.dart';

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key});

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  int _period = 0; // 0 = Week, 1 = Month

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            Text('Insights', style: AppText.h1),
            const SizedBox(height: 4),
            Text('See what’s working — in plain English.',
                style: AppText.body),
            const SizedBox(height: 18),
            _PeriodToggle(
              value: _period,
              onChanged: (v) => setState(() => _period = v),
            ),
            const SizedBox(height: 20),
            _StatGrid(),
            const SizedBox(height: 20),
            const _ReachChartCard(),
            const SizedBox(height: 20),
            SectionHeader(title: 'Top performing post'),
            const SizedBox(height: 12),
            const _TopPostCard(),
            const SizedBox(height: 20),
            const _BestTimeCard(),
          ],
        ),
      ),
    );
  }
}

class _PeriodToggle extends StatelessWidget {
  const _PeriodToggle({required this.value, required this.onChanged});
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: [
          for (var i = 0; i < 2; i++)
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: value == i ? AppColors.surface : Colors.transparent,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: value == i ? AppColors.subtleShadow : null,
                  ),
                  child: Text(i == 0 ? 'This week' : 'This month',
                      style: AppText.label.copyWith(
                        color: value == i
                            ? AppColors.textPrimary
                            : AppColors.textSecondary,
                        fontWeight: FontWeight.w700,
                      )),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _StatGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.55,
      children: Demo.insightStats.map((s) {
        return AppCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: s.tint.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(s.icon, size: 18, color: s.tint),
                  ),
                  const Spacer(),
                  Text(
                    s.delta,
                    style: AppText.caption.copyWith(
                      color: s.positive ? AppColors.success : AppColors.textMuted,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Text(s.value, style: AppText.h1.copyWith(fontSize: 22)),
              const SizedBox(height: 2),
              Text(s.label, style: AppText.caption),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _ReachChartCard extends StatelessWidget {
  const _ReachChartCard();

  @override
  Widget build(BuildContext context) {
    final maxHeight = 120.0;
    final peak = Demo.reachByDay
        .indexWhere((d) => d.height == 1.0); // highlight best day
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Reach this week', style: AppText.h3),
                    const SizedBox(height: 2),
                    Text('3,240 people saw your posts', style: AppText.caption),
                  ],
                ),
              ),
              const SoftPill(
                  label: '+18%',
                  color: AppColors.success,
                  icon: Icons.trending_up_rounded),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: maxHeight + 24,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (var i = 0; i < Demo.reachByDay.length; i++)
                  _Bar(
                    bar: Demo.reachByDay[i],
                    maxHeight: maxHeight,
                    highlight: i == peak,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.bar,
    required this.maxHeight,
    required this.highlight,
  });
  final DayBar bar;
  final double maxHeight;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          width: 26,
          height: maxHeight * bar.height,
          decoration: BoxDecoration(
            gradient: highlight
                ? AppColors.tealGradient
                : LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.primary.withValues(alpha: 0.30),
                      AppColors.primary.withValues(alpha: 0.16),
                    ],
                  ),
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        const SizedBox(height: 8),
        Text(bar.label,
            style: AppText.caption.copyWith(
              color: highlight ? AppColors.primary : AppColors.textMuted,
              fontWeight: highlight ? FontWeight.w700 : FontWeight.w500,
            )),
      ],
    );
  }
}

class _TopPostCard extends StatelessWidget {
  const _TopPostCard();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.sage.withValues(alpha: 0.35),
                  AppColors.primary.withValues(alpha: 0.22),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Text('🍞', style: TextStyle(fontSize: 30)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('“Fresh sourdough, still warm ☀️”',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.bodyStrong.copyWith(fontSize: 14)),
                const SizedBox(height: 8),
                Row(
                  children: const [
                    _Metric(icon: Icons.favorite_rounded, value: '248', tint: AppColors.instagram),
                    SizedBox(width: 16),
                    _Metric(icon: Icons.visibility_rounded, value: '1.2k', tint: AppColors.primary),
                    SizedBox(width: 16),
                    _Metric(icon: Icons.mode_comment_rounded, value: '31', tint: AppColors.sage),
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

class _Metric extends StatelessWidget {
  const _Metric({required this.icon, required this.value, required this.tint});
  final IconData icon;
  final String value;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 15, color: tint),
        const SizedBox(width: 4),
        Text(value, style: AppText.caption.copyWith(fontWeight: FontWeight.w700)),
      ],
    );
  }
}

class _BestTimeCard extends StatelessWidget {
  const _BestTimeCard();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: AppColors.primarySoft,
      border: Border.all(color: AppColors.primary.withValues(alpha: 0.18)),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.lightbulb_rounded,
                color: AppColors.primaryDark, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Best time to post', style: AppText.bodyStrong),
                const SizedBox(height: 2),
                Text(
                  'Your audience is most active around 8am on Saturdays. Try scheduling there!',
                  style: AppText.caption.copyWith(height: 1.45),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
