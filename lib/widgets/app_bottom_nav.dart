import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/components/focus_ring.dart';
import 'package:otlob_app/design_system/components/live_icon.dart';
import 'package:otlob_app/design_system/icons/otlob_icon.dart';
import 'package:otlob_app/design_system/tokens/motion.dart';
import 'package:otlob_app/motion/app_motion.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/widgets/press_scale.dart';

/// The five destinations, on a capsule that floats over the page.
///
/// The bar is not a strip pinned to the edge of the screen: it is a rounded
/// pane inset from both sides with air under it, so the page can be seen
/// continuing behind and beneath it. It is translucent and blurred, which is
/// what makes it belong to the content rather than sit on top of it: a
/// photograph scrolling under the bar changes the colour of the bar.
///
/// The current destination sits in a raised white circle with its own shadow,
/// its icon in the brand colour and its label heavier. The other four are quiet
/// line icons with quiet labels. One raised thing, and it is the one you are on.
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

  /// How far the capsule is inset from the screen's edges, and how much air is
  /// left under it. The page scrolls through both.
  static const double inset = 14;
  static const double air = 10;
  static const double height = 70;
  static const double radius = 34;

  /// The space a page needs at its foot so its last row can be scrolled clear of
  /// the capsule rather than coming to rest behind it.
  static const double clearance = height + air + 22;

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
    return Padding(
      padding: const EdgeInsets.fromLTRB(inset, 0, inset, air),
      child: SafeArea(
        top: false,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: AppColors.ink.withValues(alpha: 0.10),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
              BoxShadow(
                color: AppColors.ink.withValues(alpha: 0.06),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(radius),
            child: BackdropFilter(
              // Glass, in the order it is built: blur what is behind, then
              // lift its colour so what shows through looks richer rather than
              // washed out. The saturation pass is what separates a pane of
              // glass from a frosted sticker.
              filter: ImageFilter.compose(
                outer: const ColorFilter.matrix(<double>[
                  1.5, 0, 0, 0, -12, //
                  0, 1.5, 0, 0, -10, //
                  0, 0, 1.5, 0, -8, //
                  0, 0, 0, 1, 0, //
                ]),
                inner: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  // A sheen rather than a fill: brighter at the top edge where
                  // the light catches it, weaker at the bottom, and translucent
                  // enough that a saturated photograph tints the whole capsule.
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[
                      AppColors.surface.withValues(alpha: 0.52),
                      AppColors.surface.withValues(alpha: 0.30),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(radius),
                  border: Border.all(
                    color: AppColors.surface.withValues(alpha: 0.70),
                  ),
                ),
                child: Stack(
                  children: <Widget>[
                    // The inner highlight, a hair inside the rim, is most of
                    // the illusion: it is the edge of a pane that has thickness.
                    Positioned.fill(
                      child: Padding(
                        padding: const EdgeInsets.all(1.4),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(radius - 1.4),
                            border: Border.all(
                              color: AppColors.surface.withValues(alpha: 0.22),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      height: height,
                      child: Row(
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
                    ),
                  ],
                ),
              ),
            ),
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
    final bool selected = widget.selected;
    final int badgeCount = widget.badgeCount;
    final Color color = selected ? AppColors.primary : AppColors.muted;
    final Animation<double> pop = Tween<double>(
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
          radius: 22,
          child: InkWell(
            onTap: widget.onTap,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Stack(
                  clipBehavior: Clip.none,
                  children: <Widget>[
                    // The raised circle. It grows under the destination you are
                    // on and shrinks away from the one you left, so the tap has
                    // an answer in the bar itself before the screen changes.
                    AnimatedContainer(
                      duration: OtlobMotion.settle.duration,
                      curve: OtlobMotion.settle.curve,
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.surface.withValues(alpha: 0.92)
                            : AppColors.surface.withValues(alpha: 0),
                        shape: BoxShape.circle,
                        // The border and both shadows stay in the list at
                        // every state and only their colour moves. Tweening
                        // between a list of two shadows and an empty one is
                        // what threw "text shadow blur radius should be
                        // non-negative" while the bar animated.
                        border: Border.all(
                          color: AppColors.surface.withValues(
                            alpha: selected ? 0.9 : 0,
                          ),
                        ),
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: AppColors.ink.withValues(
                              alpha: selected ? 0.14 : 0,
                            ),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                          BoxShadow(
                            color: AppColors.ink.withValues(
                              alpha: selected ? 0.05 : 0,
                            ),
                            blurRadius: 2,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      child: Center(
                        child: LiveIcon(
                          selected: selected,
                          selectedMark: false,
                          color: color,
                          pulse: true,
                          builder: (Color? iconColor) => OtlobIcon(
                            kind: widget.kind,
                            size: 21,
                            color: iconColor ?? color,
                            weight: selected ? 1.35 : 1,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: -4,
                      top: -3,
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
                                    color: AppColors.surface,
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
                Text(
                  widget.label,
                  style: AppTextStyles.label.copyWith(
                    fontSize: 9.5,
                    letterSpacing: 0,
                    color: selected ? AppColors.ink : AppColors.muted,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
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
