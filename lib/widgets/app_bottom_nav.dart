import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/components/focus_ring.dart';
import 'package:otlob_app/design_system/components/live_icon.dart';
import 'package:otlob_app/design_system/icons/otlob_icon.dart';
import 'package:otlob_app/design_system/tokens/motion.dart';
import 'package:otlob_app/motion/app_motion.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/widgets/press_scale.dart';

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

  // The app's own icons, not Material's: one weight, one corner, one family.
  static const List<({IconKind kind, String label})> _items =
      <({IconKind kind, String label})>[
        (kind: IconKind.home, label: 'Home'),
        (kind: IconKind.search, label: 'Explore'),
        (kind: IconKind.bag, label: 'Cart'),
        (kind: IconKind.receipt, label: 'Orders'),
        (kind: IconKind.profile, label: 'Profile'),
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
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final double itemWidth = constraints.maxWidth / _items.length;
              return Stack(
                children: <Widget>[
                  // The selection travels. A tint that switches on under the
                  // new destination and off under the old one tells you where
                  // you are but not that you moved; a marker that slides tells
                  // you both, and it is the one piece of motion on this bar
                  // that a person will actually watch.
                  AnimatedPositioned(
                    duration: OtlobMotion.settle.duration,
                    curve: OtlobMotion.settle.curve,
                    left: itemWidth * currentIndex + (itemWidth - 48) / 2,
                    top: 8,
                    width: 48,
                    height: 30,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.22),
                        ),
                      ),
                    ),
                  ),
                  Row(
                    children: <Widget>[
                      for (int i = 0; i < _items.length; i++)
                        Expanded(
                          child: _NavItem(
                            kind: _items[i].kind,
                            label: _items[i].label,
                            selected: i == currentIndex,
                            badgeCount: i == 2 ? cartCount : 0,
                            onTap: () => onSelected(i),
                          ),
                        ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatefulWidget {
  const _NavItem({
    required this.kind,
    required this.label,
    required this.selected,
    required this.onTap,
    this.badgeCount = 0,
  });

  final IconKind kind;
  final String label;
  final bool selected;
  final int badgeCount;
  final VoidCallback onTap;

  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem>
    with SingleTickerProviderStateMixin {
  /// The badge's own pop. It runs when the count changes, never on first build,
  /// so a number that arrives with the screen does not jump at the reader.
  late final AnimationController _pop = AnimationController(
    vsync: this,
    duration: AppMotion.base,
  );
  late int _lastCount = widget.badgeCount;

  @override
  void didUpdateWidget(_NavItem old) {
    super.didUpdateWidget(old);
    if (widget.badgeCount != _lastCount) {
      _lastCount = widget.badgeCount;
      if (widget.badgeCount > 0 && !AppMotion.reduced(context)) {
        _pop.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selected = widget.selected;
    final badgeCount = widget.badgeCount;
    // Selected is the strongest ink the bar has, not a second coral: the coral
    // is what a pointer says, and a state that shares its colour with hover
    // tells a mouse user nothing about where they already are. The dot under
    // the drawing carries the selection on its own, for anyone who cannot
    // separate two corals.
    final color = selected ? AppColors.ink : AppColors.muted;
    final pop = Tween<double>(
      begin: 1,
      end: 1.18,
    ).animate(CurvedAnimation(parent: _pop, curve: AppMotion.press));

    return Semantics(
      button: true,
      selected: selected,
      label: widget.label,
      child: PressScale(
        scale: 0.94,
        child: FocusHalo(
          radius: 16,
          child: InkWell(
            onTap: widget.onTap,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Stack(
                  clipBehavior: Clip.none,
                  children: <Widget>[
                    TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 1, end: selected ? 1.08 : 1),
                      duration: AppMotion.of(context, AppMotion.base),
                      curve: AppMotion.press,
                      builder: (context, scale, child) {
                        return Transform.scale(scale: scale, child: child);
                      },
                      // The glyph itself carries the state: the current
                      // destination is the same drawing at a heavier weight.
                      // The dot that used to sit under it is gone, so the
                      // travelling marker is the bar's only selection mark.
                      child: AnimatedContainer(
                        duration: AppMotion.of(context, AppMotion.fast),
                        child: LiveIcon(
                          selected: selected,
                          selectedMark: false,
                          color: color,
                          pulse: true,
                          builder: (Color? iconColor) => OtlobIcon(
                            kind: widget.kind,
                            size: 23,
                            color: iconColor ?? color,
                            weight: selected ? 1.45 : 1,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: -7,
                      top: -5,
                      child: IgnorePointer(
                        child: ScaleTransition(
                          scale: pop,
                          child: AnimatedScale(
                            scale: badgeCount > 0 ? 1 : 0.6,
                            duration: AppMotion.of(context, AppMotion.fast),
                            curve: AppMotion.press,
                            child: AnimatedOpacity(
                              opacity: badgeCount > 0 ? 1 : 0,
                              duration: AppMotion.of(context, AppMotion.fast),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                height: 16,
                                constraints: const BoxConstraints(minWidth: 16),
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(9),
                                  border: Border.all(
                                    color: AppColors.surface,
                                    width: 1.5,
                                  ),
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
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  widget.label,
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
        ),
      ),
    );
  }
}
