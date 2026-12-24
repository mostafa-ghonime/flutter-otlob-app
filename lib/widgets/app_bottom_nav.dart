import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/components/focus_ring.dart';
import 'package:otlob_app/design_system/components/glass.dart';
import 'package:otlob_app/design_system/tokens/radius.dart';
import 'package:otlob_app/motion/app_motion.dart';
import 'package:otlob_app/motion/overlay_depth.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/widgets/cart_flight.dart';
import 'package:otlob_app/widgets/nav_marks.dart';
import 'package:otlob_app/widgets/press_scale.dart';


/// The five destinations, on a capsule that floats over the page.
///
/// It is not a Material bottom bar wearing glass. The bar is one control with a
/// position rather than five buttons with states:
///
/// * one raised disc travels between destinations on a spring that overshoots
///   and settles, so the bar has mass;
/// * the mark it arrives at turns a few degrees as it fills, because a change
///   of state should be a movement and not a colour swap;
/// * the light inside the capsule and the rim along its top edge follow the
///   disc, so the bar answers to where the reader is;
/// * the five marks are drawn for this app (see nav_marks.dart), each with a
///   real filled counterpart rather than the same outline in another colour.
///
/// Under reduced motion the disc is simply at its destination and the marks do
/// not turn: the bar still says where you are, it just does not travel.
class AppBottomNav extends StatefulWidget {
  const AppBottomNav({
    required this.currentIndex,
    required this.onSelected,
    required this.cartCount,
    super.key,
  });

  /// Where the cart sits in the bar, measured rather than assumed: the disc
  /// that flies from an add button lands on the real mark, so moving the bar
  /// cannot leave it landing in the air beside it.
  static final GlobalKey cartAnchorKey = GlobalKey(debugLabel: 'cart-anchor');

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

  static const List<({NavMarkKind kind, String label})> _items =
      <({NavMarkKind kind, String label})>[
        (kind: NavMarkKind.home, label: 'Home'),
        (kind: NavMarkKind.explore, label: 'Explore'),
        (kind: NavMarkKind.cart, label: 'Cart'),
        (kind: NavMarkKind.orders, label: 'Orders'),
        (kind: NavMarkKind.profile, label: 'Profile'),
      ];

  @override
  State<AppBottomNav> createState() => _AppBottomNavState();
}

class _AppBottomNavState extends State<AppBottomNav>
    with TickerProviderStateMixin {
  late final AnimationController _travel = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 460),
  );

  /// The frame stepping back while a sheet or a dialog is in front of it.
  late final AnimationController _back = AnimationController(
    vsync: this,
    duration: AppMotion.base,
    value: 1,
  );

  void _onDepth() {
    if (AppMotion.reduced(context)) {
      _back.value = OverlayDepth.depth.value > 0 ? 0 : 1;
      return;
    }
    if (OverlayDepth.depth.value > 0) {
      _back.reverse();
    } else {
      _back.forward();
    }
  }

  late double _from = widget.currentIndex.toDouble();
  late double _to = widget.currentIndex.toDouble();

  @override
  void didUpdateWidget(AppBottomNav old) {
    super.didUpdateWidget(old);
    if (widget.currentIndex != old.currentIndex) {
      _from = _position;
      _to = widget.currentIndex.toDouble();
      _travel.forward(from: 0);
    }
  }

  @override
  void initState() {
    super.initState();
    OverlayDepth.depth.addListener(_onDepth);
  }

  @override
  void dispose() {
    OverlayDepth.depth.removeListener(_onDepth);
    _back.dispose();
    _travel.dispose();
    super.dispose();
  }

  /// A spring, not an ease: the disc overshoots by a hair and settles back.
  double get _position {
    if (AppMotion.reduced(context)) {
      return _to;
    }
    final t = Curves.easeOutBack.transform(_travel.value.clamp(0, 1));
    return _from + (_to - _from) * t;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _back,
      builder: (context, child) {
        // Behind a sheet the bar sinks and dims a little: it is still there,
        // it is just no longer the surface being used. It comes back with the
        // same curve it left on.
        final back = CurvedAnimation(
          parent: _back,
          curve: AppMotion.enter,
          reverseCurve: AppMotion.exit,
        ).value;
        return Opacity(
          opacity: 0.75 + 0.25 * back,
          child: Transform.translate(
            offset: Offset(0, 10 * (1 - back)),
            child: child,
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppBottomNav.inset,
          0,
          AppBottomNav.inset,
          AppBottomNav.air,
        ),
        child: SafeArea(
          top: false,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppBottomNav.radius),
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
              borderRadius: BorderRadius.circular(AppBottomNav.radius),
              child: BackdropFilter(
                // Glass, in the order it is built: blur what is behind, then
                // lift its colour so what shows through looks richer rather than
                // washed out. The saturation pass is what separates a pane of
                // glass from a frosted sticker.
                //
                // It is a saturation matrix, not a brightness one: every row
                // sums to 1, so grey stays grey and nothing is pushed past
                // white. The first version multiplied each channel by 1.5 and
                // subtracted, which sent every light pixel - cream page, white
                // card, a pale photograph - straight to 255. The capsule went
                // opaque over exactly the content it was meant to show.
                filter: ImageFilter.compose(
                  outer: const ColorFilter.matrix(glassSaturationMatrix),
                  inner: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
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
                        AppColors.surface.withValues(alpha: 0.50),
                        AppColors.surface.withValues(alpha: 0.40),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(AppBottomNav.radius),
                    border: Border.all(
                      color: AppColors.surface.withValues(alpha: 0.65),
                    ),
                  ),
                  child: LayoutBuilder(
                    builder: (context, box) {
                      return AnimatedBuilder(
                        animation: _travel,
                        builder: (context, child) {
                          final itemWidth =
                              box.maxWidth / AppBottomNav._items.length;
                          final centre = (_position + 0.5) * itemWidth;
                          final glowLeft = (centre - 70).clamp(
                            0.0,
                            mathMax(0, box.maxWidth - 140),
                          );
                          return Stack(
                            children: <Widget>[
                              Positioned(
                                left: glowLeft,
                                top: 0,
                                width: 140,
                                height: AppBottomNav.height,
                                child: IgnorePointer(
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: RadialGradient(
                                        colors: <Color>[
                                          Colors.white.withValues(alpha: 0.16),
                                          Colors.white.withValues(alpha: 0),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              // The top rim brightens where the light lands.
                              Positioned(
                                left: glowLeft,
                                top: 0.6,
                                width: 140,
                                height: 1.6,
                                child: IgnorePointer(
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(OtlobRadius.pill),
                                      gradient: LinearGradient(
                                        colors: <Color>[
                                          Colors.white.withValues(alpha: 0),
                                          Colors.white.withValues(alpha: 0.75),
                                          Colors.white.withValues(alpha: 0),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              // The disc, on its way between destinations.
                              Positioned(
                                left: centre - 21,
                                top: 3,
                                width: 42,
                                height: 42,
                                child: IgnorePointer(
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: AppColors.surface.withValues(
                                        alpha: 0.94,
                                      ),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: AppColors.surface.withValues(
                                          alpha: 0.9,
                                        ),
                                      ),
                                      boxShadow: <BoxShadow>[
                                        BoxShadow(
                                          color: AppColors.ink.withValues(
                                            alpha: 0.14,
                                          ),
                                          blurRadius: 12,
                                          offset: const Offset(0, 4),
                                        ),
                                        BoxShadow(
                                          color: AppColors.ink.withValues(
                                            alpha: 0.05,
                                          ),
                                          blurRadius: 2,
                                          offset: const Offset(0, 1),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(
                                height: AppBottomNav.height,
                                child: Row(
                                  children: <Widget>[
                                    for (
                                      int i = 0;
                                      i < AppBottomNav._items.length;
                                      i++
                                    )
                                      Expanded(
                                        child: KeyedSubtree(
                                          key:
                                              AppBottomNav._items[i].kind ==
                                                  NavMarkKind.cart
                                              ? AppBottomNav.cartAnchorKey
                                              : null,
                                          child: _NavItem(
                                            kind: AppBottomNav._items[i].kind,
                                            label: AppBottomNav._items[i].label,
                                            selected: i == widget.currentIndex,
                                            onTap: () => widget.onSelected(i),
                                            badgeCount:
                                                AppBottomNav._items[i].kind ==
                                                    NavMarkKind.cart
                                                ? widget.cartCount
                                                : 0,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A clamp whose bounds cannot cross, so a narrow bar cannot throw.
double mathMax(double a, double b) => a > b ? a : b;

class _NavItem extends StatefulWidget {
  const _NavItem({
    required this.kind,
    required this.label,
    required this.selected,
    required this.onTap,
    this.badgeCount = 0,
  });

  final NavMarkKind kind;
  final String label;
  final bool selected;
  final int badgeCount;
  final VoidCallback onTap;

  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem> with TickerProviderStateMixin {
  /// The badge's own pop, on a count change and never on first build.
  late final AnimationController _pop = AnimationController(
    vsync: this,
    duration: AppMotion.base,
  );
  /// The number the badge shows: the cart's count minus what is still in the
  /// air. A dish that has been thrown at the cart has not arrived yet, so the
  /// badge waits for it to land before it counts it.
  late int _shownCount = widget.badgeCount - _inFlight;

  int get _inFlight =>
      widget.kind == NavMarkKind.cart ? CartFlight.inFlight.value : 0;

  /// Takes the displayed count from the cart's count and the flights in the
  /// air, and pops the badge when it goes up - which is now the moment a disc
  /// lands rather than the moment the button was pressed.
  void _syncCount() {
    final now = widget.badgeCount - _inFlight;
    if (now == _shownCount) {
      return;
    }
    final up = now > _shownCount;
    _shownCount = now;
    if (up && now > 0 && !AppMotion.reduced(context)) {
      _pop.forward(from: 0);
    }
  }

  void _onFlightChanged() {
    if (!mounted) {
      return;
    }
    setState(_syncCount);
  }

  /// The mark answering the disc that just landed on it: the cart is the one
  /// destination something can arrive at from another screen.
  late final AnimationController _land = AnimationController(
    vsync: this,
    duration: AppMotion.slow,
  );

  void _onLanded() {
    if (widget.kind != NavMarkKind.cart || AppMotion.reduced(context)) {
      return;
    }
    _land.forward(from: 0);
  }

  @override
  void initState() {
    super.initState();
    if (widget.kind == NavMarkKind.cart) {
      CartFlight.landings.addListener(_onLanded);
      CartFlight.inFlight.addListener(_onFlightChanged);
    }
  }

  @override
  void didUpdateWidget(_NavItem old) {
    super.didUpdateWidget(old);
    _syncCount();
  }

  @override
  void dispose() {
    if (widget.kind == NavMarkKind.cart) {
      CartFlight.landings.removeListener(_onLanded);
      CartFlight.inFlight.removeListener(_onFlightChanged);
    }
    _land.dispose();
    _pop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selected = widget.selected;
    final color = selected ? AppColors.primaryStrong : AppColors.muted;
    final pop = Tween<double>(
      begin: 1,
      end: 1.18,
    ).animate(CurvedAnimation(parent: _pop, curve: AppMotion.press));
    // One bump: up on the way in, settling back on the way out. A single
    // overshoot curve would leave it held at the top.
    final landScale =
        TweenSequence<double>(<TweenSequenceItem<double>>[
          TweenSequenceItem<double>(
            tween: Tween<double>(
              begin: 1,
              end: 1.16,
            ).chain(CurveTween(curve: AppMotion.enter)),
            weight: 32,
          ),
          TweenSequenceItem<double>(
            tween: Tween<double>(
              begin: 1.16,
              end: 1,
            ).chain(CurveTween(curve: AppMotion.exit)),
            weight: 68,
          ),
        ]).animate(_land);
    final morph = AppMotion.of(context, AppMotion.fast);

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
                ScaleTransition(
                  scale: landScale,
                  child: SizedBox(
                    height: 42,
                    child: Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.center,
                      children: <Widget>[
                        // The mark arrives: it turns a few degrees as it fills.
                        AnimatedSwitcher(
                          duration: morph,
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeIn,
                          transitionBuilder:
                              (child, a) {
                                return FadeTransition(
                                  opacity: a,
                                  child: RotationTransition(
                                    turns: Tween<double>(
                                      begin: 0.035,
                                      end: 0,
                                    ).animate(a),
                                    child: ScaleTransition(
                                      scale: Tween<double>(
                                        begin: 0.86,
                                        end: 1,
                                      ).animate(a),
                                      child: child,
                                    ),
                                  ),
                                );
                              },
                          child: NavMark(
                            key: ValueKey<bool>(selected),
                            kind: widget.kind,
                            filled: selected,
                            color: color,
                            size: 22,
                          ),
                        ),
                        if (_shownCount > 0)
                          Positioned(
                            right: 12,
                            top: 2,
                            child: IgnorePointer(
                              child: ScaleTransition(
                                scale: pop,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                  height: 15,
                                  constraints: const BoxConstraints(
                                    minWidth: 15,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary,
                                    borderRadius: BorderRadius.circular(OtlobRadius.sm),
                                    border: Border.all(
                                      color: AppColors.surface,
                                      width: 1.4,
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    '$_shownCount',
                                    style: AppTextStyles.label.copyWith(
                                      color: AppColors.onPrimary,
                                      fontSize: 8.5,
                                      letterSpacing: 0,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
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
