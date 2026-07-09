import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class NavDestination {
  const NavDestination({
    required this.label,
    required this.icon,
    required this.activeIcon,
    this.isHero = false,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
  final bool isHero; // Voice gets a lifted, always-teal treatment
}

/// Custom bottom navigation bar: Home | Voice | Reviews | Schedule | Insights.
/// Clean, calm, generous touch targets. Voice is highlighted as the hero.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const List<NavDestination> destinations = [
    NavDestination(
      label: 'Home',
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
    ),
    NavDestination(
      label: 'Voice',
      icon: Icons.mic_none_rounded,
      activeIcon: Icons.mic_rounded,
      isHero: true,
    ),
    NavDestination(
      label: 'Reviews',
      icon: Icons.star_outline_rounded,
      activeIcon: Icons.star_rounded,
    ),
    NavDestination(
      label: 'Schedule',
      icon: Icons.calendar_today_outlined,
      activeIcon: Icons.calendar_today_rounded,
    ),
    NavDestination(
      label: 'Insights',
      icon: Icons.insights_outlined,
      activeIcon: Icons.insights_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: const Border(top: BorderSide(color: AppColors.border)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2A3B4C).withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Row(
            children: List.generate(destinations.length, (i) {
              return Expanded(
                child: _NavItem(
                  destination: destinations[i],
                  selected: i == currentIndex,
                  onTap: () => onTap(i),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final NavDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    if (destination.isHero) {
      return _HeroItem(
        selected: selected,
        onTap: onTap,
        destination: destination,
      );
    }

    final color = selected ? AppColors.tealText : AppColors.textMuted;
    return InkResponse(
      onTap: onTap,
      radius: 40,
      highlightColor: Colors.transparent,
      splashColor: AppColors.primary.withValues(alpha: 0.06),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            selected ? destination.activeIcon : destination.icon,
            color: color,
            size: 25,
          ),
          const SizedBox(height: 4),
          Text(
            destination.label,
            style: AppText.caption.copyWith(
              color: color,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroItem extends StatelessWidget {
  const _HeroItem({
    required this.selected,
    required this.onTap,
    required this.destination,
  });

  final bool selected;
  final VoidCallback onTap;
  final NavDestination destination;

  @override
  Widget build(BuildContext context) {
    return InkResponse(
      onTap: onTap,
      radius: 44,
      highlightColor: Colors.transparent,
      splashColor: AppColors.primary.withValues(alpha: 0.08),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              gradient: AppColors.tealGradient,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.38),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
              border: selected
                  ? Border.all(color: Colors.white, width: 2.5)
                  : null,
            ),
            child: const Icon(Icons.mic_rounded, color: Colors.white, size: 24),
          ),
          const SizedBox(height: 3),
          Text(
            destination.label,
            style: AppText.caption.copyWith(
              color: selected ? AppColors.tealText : AppColors.textSecondary,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
