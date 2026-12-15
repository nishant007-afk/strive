import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme_colors.dart';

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
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Container(
              height: 64,
              decoration: BoxDecoration(
                color: AppThemeColors.card(context),
                borderRadius: BorderRadius.circular(26),
                border: Border.all(
                  color: AppThemeColors.border(context),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  HomeDockItem(
                    icon: Icons.today_outlined,
                    activeIcon: Icons.today_rounded,
                    active: currentIndex == 0,
                    onTap: () => onSelect(0),
                  ),
                  HomeDockItem(
                    icon: Icons.timeline_outlined,
                    activeIcon: Icons.timeline_rounded,
                    badge: journeyCount,
                    active: currentIndex == 1,
                    onTap: () => onSelect(1),
                  ),
                  HomeDockItem(
                    icon: Icons.explore_outlined,
                    activeIcon: Icons.explore_rounded,
                    active: currentIndex == 2,
                    onTap: () => onSelect(2),
                  ),
                  HomeDockItem(
                    icon: Icons.self_improvement_outlined,
                    activeIcon: Icons.self_improvement_rounded,
                    active: currentIndex == 3,
                    onTap: () => onSelect(3),
                  ),
                  HomeDockItem(
                    icon: Icons.person_outlined,
                    activeIcon: Icons.person_rounded,
                    active: currentIndex == 4,
                    onTap: () => onSelect(4),
                  ),
                ],
              ),
            ),
          ),
    );
  }
}

class HomeDockItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final int badge;
  final bool active;
  final VoidCallback onTap;

  const HomeDockItem({
    required this.icon,
    required this.activeIcon,
    required this.active,
    required this.onTap,
    this.badge = 0,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: 52,
        height: 56,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Badge(
              isLabelVisible: badge > 0,
              label: Text('$badge'),
              child: AnimatedScale(
                scale: active ? 1.15 : 1.0,
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                child: Icon(
                  active ? activeIcon : icon,
                  size: 23,
                  color: active
                      ? AppColors.primary
                      : AppThemeColors.textTertiary(context),
                ),
              ),
            ),
            const SizedBox(height: 5),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: active ? AppColors.primary : Colors.transparent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

