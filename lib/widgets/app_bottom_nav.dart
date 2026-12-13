import 'package:flutter/material.dart';

import '../motion/app_motion.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// The five destination bar from the design, with the cart badge reading the
/// cart model.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    required this.currentIndex,
    required this.onSelected,
    required this.cartCount,
    super.key,
  });

  final int currentIndex;
  final ValueChanged<int> onSelected;
  final int cartCount;

  static const List<({IconData icon, IconData active, String label})> _items =
      <({IconData icon, IconData active, String label})>[
    (icon: Icons.home_outlined, active: Icons.home_rounded, label: 'Home'),
    (icon: Icons.explore_outlined, active: Icons.explore_rounded, label: 'Explore'),
    (icon: Icons.shopping_bag_outlined, active: Icons.shopping_bag_rounded, label: 'Cart'),
    (icon: Icons.receipt_long_outlined, active: Icons.receipt_long_rounded, label: 'Orders'),
    (icon: Icons.person_outline_rounded, active: Icons.person_rounded, label: 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: const Border(top: BorderSide(color: AppColors.line)),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: <Widget>[
              for (int i = 0; i < _items.length; i++)
                Expanded(
                  child: _NavItem(
                    icon: _items[i].icon,
                    activeIcon: _items[i].active,
                    label: _items[i].label,
                    selected: i == currentIndex,
                    badgeCount: i == 2 ? cartCount : 0,
                    onTap: () => onSelected(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.badgeCount = 0,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final int badgeCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color color = selected ? AppColors.primary : AppColors.muted;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 1, end: selected ? 1.14 : 1),
                  duration: AppMotion.of(context, AppMotion.base),
                  curve: AppMotion.press,
                  builder: (BuildContext context, double scale, Widget? child) {
                    return Transform.scale(scale: scale, child: child);
                  },
                  child: AnimatedSwitcher(
                    duration: AppMotion.of(context, AppMotion.fast),
                    child: Icon(
                      selected ? activeIcon : icon,
                      key: ValueKey<bool>(selected),
                      size: 23,
                      color: color,
                    ),
                  ),
                ),
                Positioned(
                  right: -7,
                  top: -5,
                  child: IgnorePointer(
                    child: AnimatedScale(
                      scale: badgeCount > 0 ? 1 : 0.6,
                      duration: AppMotion.of(context, AppMotion.fast),
                      curve: AppMotion.press,
                      child: AnimatedOpacity(
                        opacity: badgeCount > 0 ? 1 : 0,
                        duration: AppMotion.of(context, AppMotion.fast),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          height: 16,
                          constraints: const BoxConstraints(minWidth: 16),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(color: AppColors.surface, width: 1.5),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '$badgeCount',
                            style: AppTextStyles.label.copyWith(
                              color: Colors.white,
                              fontSize: 9,
                              letterSpacing: 0,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: AppTextStyles.label.copyWith(
                fontSize: 9.5,
                letterSpacing: 0,
                color: color,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
