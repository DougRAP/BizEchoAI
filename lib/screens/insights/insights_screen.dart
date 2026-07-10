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

  bool get _isWeek => _period == 0;

  @override
  Widget build(BuildContext context) {
    final stats = _isWeek ? Demo.insightStats : Demo.insightStatsMonth;
    final chartData = _isWeek ? Demo.reachByDay : Demo.reachByWeek;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
          children: [
            Text('Insights', style: AppText.h1),
            const SizedBox(height: 4),
            Text('See what’s working — in plain English.', style: AppText.body),
            const SizedBox(height: 18),
            _PeriodToggle(
              value: _period,
              onChanged: (v) => setState(() => _period = v),
            ),
            const SizedBox(height: 20),
            _StatGrid(stats: stats),
            const SizedBox(height: 20),
            _ReachChartCard(
              data: chartData,
              title: _isWeek ? 'Reach this week' : 'Reach this month',
              subtitle: _isWeek
                  ? '3,240 people saw your posts'
                  : '12,400 people saw your posts',
              delta: _isWeek ? '+18%' : '+22%',
            ),
            const SizedBox(height: 20),
            const SectionHeader(title: 'Top performing post'),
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
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: value == i ? AppColors.surface : Colors.transparent,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: value == i ? AppColors.subtleShadow : null,
                  ),
                  child: Text(
                    i == 0 ? 'This week' : 'This month',
                    style: AppText.label.copyWith(
                      color: value == i
                          ? AppColors.textPrimary
                          : AppColors.textSecondary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Two-column stat grid that sizes each cell to its content, so it grows
/// gracefully at large text scales instead of overflowing. (Audit F1)
class _StatGrid extends StatelessWidget {
  const _StatGrid({required this.stats});
  final List<InsightStat> stats;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < stats.length; i += 2) {
      final left = stats[i];
      final right = i + 1 < stats.length ? stats[i + 1] : null;
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _StatTile(stat: left)),
              const SizedBox(width: 12),
              Expanded(
                child: right == null
                    ? const SizedBox()
                    : _StatTile(stat: right),
              ),
            ],
          ),
        ),
      );
      if (i + 2 < stats.length) rows.add(const SizedBox(height: 12));
    }
    return Column(children: rows);
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.stat});
  final InsightStat stat;

  @override
  Widget build(BuildContext context) {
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
                  color: stat.tint.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(stat.icon, size: 18, color: stat.tint),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  stat.delta,
                  textAlign: TextAlign.right,
                  style: AppText.caption.copyWith(
                    color: stat.positive
                        ? AppColors.success
                        : AppColors.textMuted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(stat.value, style: AppText.h1.copyWith(fontSize: 22)),
          const SizedBox(height: 2),
          Text(stat.label, style: AppText.caption),
        ],
      ),
    );
  }
}

class _ReachChartCard extends StatefulWidget {
  const _ReachChartCard({
    required this.data,
    required this.title,
    required this.subtitle,
    required this.delta,
  });

  final List<DayBar> data;
  final String title;
  final String subtitle;
  final String delta;

  @override
  State<_ReachChartCard> createState() => _ReachChartCardState();
}

class _ReachChartCardState extends State<_ReachChartCard>
    with SingleTickerProviderStateMixin {
  // Gentle looping shimmer over the bars — a light "loading" shine even though
  // the data is static for now.
  late final AnimationController _shimmer = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat();

  int get _peakIndex {
    var peak = 0;
    for (var i = 1; i < widget.data.length; i++) {
      if (widget.data[i].height > widget.data[peak].height) peak = i;
    }
    return peak;
  }

  @override
  void dispose() {
    _shimmer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const barHeight = 120.0;
    final data = widget.data;
    final peak = _peakIndex;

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
                    Text(widget.title, style: AppText.h3),
                    const SizedBox(height: 2),
                    Text(widget.subtitle, style: AppText.caption),
                  ],
                ),
              ),
              SoftPill(
                label: widget.delta,
                color: AppColors.success,
                icon: Icons.trending_up_rounded,
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Bars in a fixed-height band, with a soft shimmer sweeping across.
          SizedBox(
            height: barHeight,
            child: AnimatedBuilder(
              animation: _shimmer,
              builder: (context, child) {
                final center = -0.4 + _shimmer.value * 1.8; // left → right
                return ShaderMask(
                  // srcATop tints only the painted bars, not the gaps between.
                  blendMode: BlendMode.srcATop,
                  shaderCallback: (rect) => LinearGradient(
                    begin: Alignment(center - 0.35, 0),
                    end: Alignment(center + 0.35, 0),
                    colors: [
                      Colors.white.withValues(alpha: 0.0),
                      Colors.white.withValues(alpha: 0.28),
                      Colors.white.withValues(alpha: 0.0),
                    ],
                    stops: const [0.0, 0.5, 1.0],
                  ).createShader(rect),
                  child: child,
                );
              },
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (var i = 0; i < data.length; i++)
                    Container(
                      width: 26,
                      height: barHeight * data[i].height,
                      decoration: BoxDecoration(
                        gradient: i == peak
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
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          // Labels in their own row so they never clip at large text. (F18)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var i = 0; i < data.length; i++)
                SizedBox(
                  width: 26,
                  child: Text(
                    data[i].label,
                    textAlign: TextAlign.center,
                    style: AppText.caption.copyWith(
                      color: i == peak
                          ? AppColors.tealText
                          : AppColors.textMuted,
                      fontWeight: i == peak ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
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
                Text(
                  '“Fresh sourdough, still warm ☀️”',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.bodyStrong.copyWith(fontSize: 14),
                ),
                const SizedBox(height: 8),
                Row(
                  children: const [
                    _Metric(
                      icon: Icons.favorite_rounded,
                      value: '248',
                      tint: AppColors.instagram,
                    ),
                    SizedBox(width: 16),
                    _Metric(
                      icon: Icons.visibility_rounded,
                      value: '1.2k',
                      tint: AppColors.primary,
                    ),
                    SizedBox(width: 16),
                    _Metric(
                      icon: Icons.mode_comment_rounded,
                      value: '31',
                      tint: AppColors.sage,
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
        Text(
          value,
          style: AppText.caption.copyWith(fontWeight: FontWeight.w700),
        ),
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
            child: const Icon(
              Icons.lightbulb_rounded,
              color: AppColors.primaryDark,
              size: 22,
            ),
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
