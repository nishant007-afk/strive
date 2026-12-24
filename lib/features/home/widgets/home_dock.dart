import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme_colors.dart';

/// Floating pill dock: a stadium bar hovering over the content, active tab
/// shown as a tinted pill behind the icon with a small label beneath.
class HomeDock extends StatelessWidget {
  final int currentIndex;
  final int journeyCount;
  final ValueChanged<int> onSelect;

  const HomeDock({
    required this.currentIndex,
    required this.journeyCount,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Container(
          height: 68,
          decoration: BoxDecoration(
            color: AppThemeColors.card(context),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: AppThemeColors.border(context),
              width: 1,
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            children: [
              Expanded(
                child: HomeDockItem(
                  label: 'Today',
                  icon: Icons.today_outlined,
                  activeIcon: Icons.today_rounded,
                  active: currentIndex == 0,
                  onTap: () => onSelect(0),
                ),
              ),
              Expanded(
                child: HomeDockItem(
                  label: 'Journey',
                  icon: Icons.timeline_outlined,
                  activeIcon: Icons.timeline_rounded,
                  badge: journeyCount,
                  active: currentIndex == 1,
                  onTap: () => onSelect(1),
                ),
              ),
              Expanded(
                child: HomeDockItem(
                  label: 'Explore',
                  icon: Icons.explore_outlined,
                  activeIcon: Icons.explore_rounded,
                  active: currentIndex == 2,
                  onTap: () => onSelect(2),
                ),
              ),
              Expanded(
                child: HomeDockItem(
                  label: 'Coach',
                  icon: Icons.self_improvement_outlined,
                  activeIcon: Icons.self_improvement_rounded,
                  active: currentIndex == 3,
                  onTap: () => onSelect(3),
                ),
              ),
              Expanded(
                child: HomeDockItem(
                  label: 'Profile',
                  icon: Icons.person_outlined,
                  activeIcon: Icons.person_rounded,
                  active: currentIndex == 4,
                  onTap: () => onSelect(4),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HomeDockItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final int badge;
  final bool active;
  final VoidCallback onTap;

  const HomeDockItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.active,
    required this.onTap,
    this.badge = 0,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = AppColors.primary;
    final inactiveColor = AppThemeColors.textTertiary(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        height: 68,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: active
                    ? activeColor.withValues(alpha: 0.14)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Badge(
                isLabelVisible: badge > 0,
                label: Text('$badge'),
                child: AnimatedScale(
                  scale: active ? 1.08 : 1.0,
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOut,
                  child: Icon(
                    active ? activeIcon : icon,
                    size: 22,
                    color: active ? activeColor : inactiveColor,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.manrope(
                fontSize: 10,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                color: active ? activeColor : inactiveColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
