import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/core/clock.dart';
import 'package:otlob_app/core/day_part.dart';
import 'package:otlob_app/design_system/brand/app_photo.dart';
import 'package:otlob_app/design_system/components/focus_ring.dart';
import 'package:otlob_app/design_system/design_system.dart';
import 'package:otlob_app/state/banner_provider.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';

/// The coral promo card on Home: title, subtitle, code and page dots.
///
/// The slides advance on their own, horizontally, and a drag moves them by
/// hand. The index and the clock live in [BannerController] above this widget,
/// so a remount of the tree cannot restart the five seconds.
///
/// The artwork is drawn, not photographed: it is the one place in the app with
/// no real subject to photograph, so it is drawn in the palette on the same
/// geometry language as the mark. It also gets its own column, because a
/// picture behind a headline is a watermark however carefully it is drawn.
class PromoBanner extends StatelessWidget {
  const PromoBanner({
    this.compact = false,
    this.parallax = 0,
    this.onTap,
    super.key,
  });

  /// The slides a reader at [part] may be shown. Empty means the banner has
  /// nothing true to say for that part, and then it says nothing at all.
  static List<BannerSlide> slidesFor(DayPart part) =>
      _PromoBannerBody.slidesFor(part);

  /// A strip rather than a card: one line, no illustration. On the home screen
  /// the dish opens the page and the offer is a footnote, so the drawing that
  /// owned the bottom half of the screen goes away with it.
  final bool compact;

  /// How far the page has scrolled through the card, 0 to 1. The photograph
  /// travels against the scroll inside the card, the way the hero's does.
  final double parallax;

  /// What the card opens. The banner used to answer a tap with nothing at
  /// all: no navigation, no state change, the same frame before and after.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) =>
      _PromoBannerBody(compact: compact, parallax: parallax, onTap: onTap);
}

class _PromoBannerBody extends ConsumerWidget {
  const _PromoBannerBody({
    this.compact = false,
    this.parallax = 0,
    this.onTap,
  });

  final bool compact;
  final double parallax;
  final VoidCallback? onTap;

  /// One motif family, three subjects, and each one matches its own message:
  /// the bag for the order, the cup for the morning, the donut for the sweet.

  /// A slide says only what the app can keep.
  ///
  /// These slides used to promise a percentage, a free delivery and a code.
  /// Nothing in the app applies a discount or reads a code at checkout, so
  /// every one of those sentences was a promise the app could not keep, and a
  /// banner is read before anything else on the screen. What is left says what
  /// the menu actually holds, and says it only in the part of the day it is
  /// true of: coffee and pastry in the morning, the savoury side at night. A
  /// slide whose part of the day is not now simply is not in the carousel, so
  /// the first thing on the screen cannot contradict the clock.
  static List<BannerSlide> slidesFor(DayPart part) => _slides
      .where((slide) => slide.parts.contains(part))
      .toList(growable: false);

  /// The dinner slide is the one slide that names a meal, so its words are
  /// decided by the clock rather than frozen in the list above.
  static BannerSlide _withTodaysWords(BannerSlide slide, DateTime now) {
    if (slide.subject != BannerSubject.sweet) return slide;
    final words = dinnerSlideWordsAt(now);
    return BannerSlide(
      title: words.title,
      subtitle: words.subtitle,
      short: words.subtitle,
      subject: slide.subject,
      photo: slide.photo,
      parts: slide.parts,
    );
  }

  static const List<BannerSlide> _slides = <BannerSlide>[
    BannerSlide(
      title: 'Order ahead',
      subtitle: 'The brands you already know, delivered',
      short: 'The brands you already know',
      subject: BannerSubject.delivery,
      photo: 'assets/imagery/products/treated/truffle-smash.jpg',
      parts: <DayPart>{DayPart.morning, DayPart.afternoon, DayPart.evening},
    ),
    BannerSlide(
      title: "Coffee o'clock",
      subtitle: 'Coffee, cake and donuts, from the counter',
      short: 'Coffee, cake and donuts',
      subject: BannerSubject.morning,
      photo: 'assets/imagery/products/treated/iced-coffee.jpg',
      parts: <DayPart>{DayPart.morning},
    ),
    BannerSlide(
      title: 'Dinner time',
      // The words name what the shop actually sells. "Burgers, sushi and
      // salad" promised a menu this API does not have.
      subtitle: 'Coffee, cake and a cold drink for tonight',
      short: 'Coffee, cake and a cold drink',
      subject: BannerSubject.sweet,
      photo: 'assets/imagery/products/treated/smoky-bacon-bbq.jpg',
      parts: <DayPart>{DayPart.afternoon, DayPart.evening},
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Reduced motion means the slides stay put; the dots still work. The clock
    // itself is run by _BannerStage, which also stops it while the app is not
    // in front of anyone: a timer that keeps turning behind a hidden tab brings
    // the reader back to a banner several slides on, or mid-turn.
    final banner = ref.watch(bannerProvider);
    final reducedMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final slides = slidesFor(dayPartFor(ref.watch(clockProvider)()));
    if (slides.isEmpty) return const SizedBox.shrink();
    final index = banner.index % slides.length;
    final now = ref.watch(clockProvider)();
    final slide = _withTodaysWords(slides[index], now);
    // Six hundred milliseconds: the range a promo carousel turns at. The
    // first version turned in 420, which read as a snap rather than a turn.
    final duration = OtlobMotion.of(context, const Duration(milliseconds: 600));
    return GestureDetector(
      onTap: onTap,
      onHorizontalDragStart: (_) => banner.hold(),
      onHorizontalDragEnd: (details) {
        final velocity = details.primaryVelocity ?? 0;
        if (velocity.abs() >= 120) {
          velocity < 0 ? banner.next() : banner.previous();
        }
        banner.release();
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(OtlobRadius.card),
        child: Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: <Color>[AppColors.primary, Color(0xFFFF7A4D)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              // At a large text size the banner is words and nothing else: the
              // drawing is decoration, and holding space for it pushed the
              // headline into a column of syllables.
              final bigText = MediaQuery.textScalerOf(context).scale(14) > 20;
              final artWidth = (bigText || compact)
                  ? 0.0
                  : constraints.maxWidth * 0.38;
              // The size the card is actually drawn at. The photograph is
              // decoded for this, not for a 1200-point hero it will never be.
              final cardWidth =
                  constraints.hasBoundedWidth && constraints.maxWidth.isFinite
                  ? constraints.maxWidth
                  : null;
              return _BannerStage(
                slides: slides,
                width: cardWidth ?? 0,
                reducedMotion: reducedMotion,
                child: Stack(
                  children: <Widget>[
                    // The card's visual: a real dish from the menu, full bleed,
                    // with the coral kept as the scrim over it. The drawing that
                    // used to sit here was the one place the app stopped using
                    // the photographs it already ships.
                    if (!compact)
                      Positioned.fill(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(OtlobRadius.card),
                          child: Transform.translate(
                            offset: Offset(0, (parallax - 0.5) * 22),
                            child: Transform.scale(
                              scale: 1.08,
                              child: AnimatedSwitcher(
                                duration: duration,
                                switchInCurve: Curves.easeOutCubic,
                                switchOutCurve: Curves.easeInCubic,
                                // A turn, not a crossfade: the dish leaves to
                                // the left while the next one arrives from the
                                // right, so two photographs are never on the card
                                // at once. The switcher hands the outgoing child
                                // an animation running from one to zero, which is
                                // why the offset is chosen by direction.
                                transitionBuilder: (child, animation) {
                                  final incoming =
                                      (child.key as ValueKey<String>?)?.value ==
                                      slide.photo;
                                  return SlideTransition(
                                    position: Tween<Offset>(
                                      begin: Offset(incoming ? 1 : -1, 0),
                                      end: Offset.zero,
                                    ).animate(animation),
                                    child: FadeTransition(
                                      opacity: animation,
                                      child: child,
                                    ),
                                  );
                                },
                                child: AppPhoto(
                                  asset: slide.photo,
                                  key: ValueKey<String>(slide.photo),
                                  // AnimatedSwitcher lays children out loose, so an
                                  // image without a size takes its own and the card
                                  // shows a photograph with a coral strip beside it.
                                  width: cardWidth ?? double.infinity,
                                  height: double.infinity,
                                  alignment: Alignment.centerRight,
                                  errorBuilder: (_, _, _) => CustomPaint(
                                    painter: _BannerArt(subject: slide.subject),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (!compact)
                      Positioned.fill(
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              // Coral over the photograph: strongest where the
                              // words are, clearing towards the dish, so the card
                              // is still the app's coral and the food is still a
                              // photograph rather than a tinted rectangle.
                              gradient: LinearGradient(
                                colors: <Color>[
                                  AppColors.primary.withValues(alpha: 0.94),
                                  AppColors.primary.withValues(alpha: 0.82),
                                  AppColors.primary.withValues(alpha: 0.34),
                                  AppColors.primary.withValues(alpha: 0),
                                ],
                                // The coral has to carry under the last line of
                                // the headline, which reaches past the middle of
                                // the card; it clears only where the words end,
                                // so no line lands on a pale bun and loses its
                                // weight. Past that the dish is the photograph it
                                // is, not a tinted rectangle.
                                stops: const <double>[0, 0.42, 0.60, 0.80],
                              ),
                            ),
                          ),
                        ),
                      ),
                    AnimatedSwitcher(
                      duration: duration,
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      transitionBuilder: (child, animation) {
                        // The strip is one line with its last word hard against
                        // the card's edge, so a full-width slide cut that word in
                        // half on its way in and read as a clipping bug. The
                        // strip crosses a fraction of the distance and leans on
                        // the fade instead; the card, which has room, still
                        // slides.
                        //
                        // The direction is the fix for the defect this shipped
                        // with: one tween for both children sent the outgoing
                        // slide to the right, which is exactly where the incoming
                        // one came from, so for the whole six hundred
                        // milliseconds both headlines were printed on top of each
                        // other with both pills and both dishes behind them. The
                        // outgoing child now leaves to the left.
                        final incoming =
                            (child.key as ValueKey<int>?)?.value == index;
                        final travel = compact ? 0.08 : 1.0;
                        final offset = Tween<Offset>(
                          begin: Offset(incoming ? travel : -travel, 0),
                          end: Offset.zero,
                        ).animate(animation);
                        return ClipRect(
                          child: SlideTransition(
                            position: offset,
                            child: FadeTransition(
                              opacity: animation,
                              child: child,
                            ),
                          ),
                        );
                      },
                      child: _SlideBody(
                        key: ValueKey<int>(index),
                        title: slide.title,
                        subtitle: slide.subtitle,
                        short: slide.short,
                        index: index,
                        count: slides.length,
                        rightInset: artWidth,
                        compact: compact,
                        onDot: (i) => banner
                          ..goTo(i)
                          ..release(),
                      ),
                    ),
                    // One slide is not a carousel: dots that point at pages
                    // which do not exist are a promise the banner cannot keep.
                    if (!compact && slides.length > 1)
                      Positioned(
                        top: 18,
                        right: 20,
                        child: _Dots(
                          index: index,
                          count: slides.length,
                          duration: duration,
                          onDot: (i) => banner
                            ..goTo(i)
                            ..release(),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Runs the carousel's clock, warms its photographs, and keeps both honest
/// while nobody is looking at the page.
///
/// Two things went wrong here in real use. The photographs were decoded when a
/// slide first arrived, so a turn could paint the card with its words on it and
/// no dish at all for as long as the decode took. And the clock ran on a bare
/// a bare periodic timer, which keeps firing behind a hidden tab: the reader came
/// back to a banner several slides on, sometimes caught mid-turn. The pictures
/// are decoded at the size the card draws them before the first turn needs
/// them, and the clock stops when the app is not in front of anyone.
class _BannerStage extends ConsumerStatefulWidget {
  const _BannerStage({
    required this.slides,
    required this.width,
    required this.reducedMotion,
    required this.child,
  });

  final List<BannerSlide> slides;

  /// The width the card is drawn at, in logical points.
  final double width;
  final bool reducedMotion;
  final Widget child;

  @override
  ConsumerState<_BannerStage> createState() => _BannerStageState();
}

class _BannerStageState extends ConsumerState<_BannerStage>
    with WidgetsBindingObserver {
  bool _visible = true;
  double _warmedWidth = 0;
  final Set<String> _warmed = <String>{};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final visible = state == AppLifecycleState.resumed;
    if (visible == _visible) {
      return;
    }
    setState(() => _visible = visible);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _warm();
  }

  @override
  void didUpdateWidget(_BannerStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    _warm();
  }

  /// Decodes every slide the carousel can show, at the width the card draws it,
  /// so the first turn already has its dish. Keyed by width and asset so a
  /// rebuild does not decode again what is already in the cache.
  void _warm() {
    final width = widget.width;
    if (!(width > 0)) {
      return;
    }
    if (width != _warmedWidth) {
      _warmedWidth = width;
      _warmed.clear();
    }
    for (final slide in widget.slides) {
      if (!_warmed.add(slide.photo)) {
        continue;
      }
      // A photograph that will not load is the card's errorBuilder's business;
      // warming it is an optimisation and never a failure of its own.
      precacheImage(
        AppPhoto.providerFor(context, slide.photo, width),
        context,
      ).ignore();
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.read(bannerProvider).setAutoAdvance(_visible && !widget.reducedMotion);
    return widget.child;
  }
}

/// One slide: its words, its drawing, and the parts of the day it is true of.
class BannerSlide {
  const BannerSlide({
    required this.title,
    required this.subtitle,
    required this.short,
    required this.subject,
    required this.photo,
    required this.parts,
  });

  final String title;
  final String subtitle;

  /// The same line in the words the strip can hold on one line. The card sets
  /// the subtitle at 24 points across two lines; the strip has a single line,
  /// and shrinking the type to make the long sentence fit would make it
  /// unreadable at the size it is read.
  final String short;
  final BannerSubject subject;

  /// The photograph the card is built on. The banner is the first thing on the
  /// screen, so it carries a real dish rather than a drawing: the menu has
  /// photographs and a drawn swirl was the one place the app stopped using
  /// them.
  final String photo;
  final Set<DayPart> parts;
}

/// The per-slide shape in the banner's label. Three shapes, one ink, so a
/// glance at the corner tells you the banner moved without reading the words.
class _SlideMark extends StatelessWidget {
  const _SlideMark({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    final shape = index % 3;
    return SizedBox(
      width: 7,
      height: 7,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: shape == 1 ? Colors.transparent : AppColors.onPrimary,
          border: shape == 1
              ? Border.all(color: AppColors.onPrimary, width: 1.6)
              : null,
          borderRadius: BorderRadius.circular(shape == 2 ? 1.5 : 4),
        ),
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({
    required this.index,
    required this.count,
    required this.duration,
    required this.onDot,
  });

  final int index;
  final int count;

  /// The turn's own duration: the dot grows over the same six hundred
  /// milliseconds the card takes to turn, so the two stay in step instead of
  /// the dot snapping to the next slide before the slide has arrived.
  final Duration duration;
  final ValueChanged<int> onDot;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        for (int i = 0; i < count; i++)
          FocusRing(
            onTap: () => onDot(i),
            child: AnimatedContainer(
              duration: duration,
              margin: const EdgeInsets.only(right: 5),
              width: i == index ? 18 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: AppColors.onPrimary.withValues(
                  alpha: i == index ? 1 : 0.35,
                ),
                borderRadius: BorderRadius.circular(OtlobRadius.pill),
              ),
            ),
          ),
      ],
    );
  }
}

class _SlideBody extends StatelessWidget {
  const _SlideBody({
    required this.title,
    required this.subtitle,
    required this.short,
    required this.index,
    required this.count,
    required this.rightInset,
    required this.onDot,
    this.compact = false,
    super.key,
  });

  /// A strip: the offer and its code on one line, no drawing, no dots.
  final bool compact;

  final String title;
  final String subtitle;

  /// The offer in one line's worth of words, for the strip.
  final String short;
  final int index;
  final int count;

  /// The width the artwork owns, so the text keeps out of it.
  final double rightInset;
  final ValueChanged<int> onDot;

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(18, 14, 14, 14),
        child: Row(
          children: <Widget>[
            const Icon(
              Icons.local_offer_rounded,
              size: 16,
              color: OtlobColors.ink,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                short,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.meta.copyWith(
                  color: OtlobColors.ink,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: OtlobColors.ink,
            ),
          ],
        ),
      );
    }
    // A hero line is allowed to scale less than body text: nobody reads a
    // banner the way they read a paragraph, and at full 200% the headline broke
    // into one syllable a line.
    return LabelType(
      child: Padding(
        // Room at the foot for the route, which owns the bottom band.
        padding: EdgeInsets.fromLTRB(20, 17, rightInset + 16, 34),
        // The banner is as tall as its words: a height that only works at
        // normal type clipped 13 pixels of the headline at 200%.
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              decoration: BoxDecoration(
                // Cream on coral: a darker coral on coral separated by nothing
                // and read as a second smudge.
                color: OtlobColors.cream,
                borderRadius: BorderRadius.circular(OtlobRadius.card),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  // Each slide carries its own mark inside the label: a filled
                  // dot, a ring, a bar. A shape rather than a colour on purpose,
                  // because on coral the only colours that clear contrast are the
                  // ink already in use and the cream of the label itself, and a
                  // fourth colour would be invented.
                  _SlideMark(index: index),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.meta.copyWith(
                        color: AppColors.onPrimary,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              subtitle,
              // The frame sets this at 26 over two lines, in a banner 183 tall.
              style: AppTextStyles.section.copyWith(
                color: AppColors.onPrimary,
                fontSize: 24,
                height: 1.24,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

enum BannerSubject { delivery, morning, sweet }

/// The banner's picture, drawn in the mark's own language rather than beside
/// it: one heavy stroke weight, the G's open plate with a terminal entering it,
/// and a route that starts in the text column, travels across and arrives at
/// the dot inside the ring. The subject changes per slide; the language does
/// not, and the route is the thing that ties the words to the picture.
///
/// On a coral ground the accent cannot be coral: the same colour on itself
/// measures 1:1 and disappears. Cream is the palette's other half, so the route
/// and the dot take cream and everything else takes ink at full strength.
class _BannerArt extends CustomPainter {
  const _BannerArt({required this.subject});

  final BannerSubject subject;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.height * 0.038;
    final ink = Paint()
      ..color = AppColors.onPrimary
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final accent = Paint()
      ..color = OtlobColors.cream
      ..style = PaintingStyle.stroke
      // Lighter than the ring: a line travelling, not a stripe dividing the
      // card in two.
      ..strokeWidth = stroke * 0.68
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // The subject's column, and the ring that holds it.
    final cx = size.width * 0.78;
    final cy = size.height * 0.50;
    final r = size.height * 0.26;

    // The plate: an open ring, the way the G is, with the gap at the lower
    // left where the route comes in.
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: r),
      math.pi * 1.22,
      math.pi * 1.56,
      false,
      ink,
    );

    switch (subject) {
      case BannerSubject.delivery:
        _bag(canvas, cx, cy, r, ink);
      case BannerSubject.morning:
        // A rising sun: a true half circle standing on the horizon, so it
        // reads as the sun and not as an umbrella.
        canvas
          ..drawArc(
            Rect.fromCircle(
              center: Offset(cx, cy - r * 0.60),
              radius: r * 0.32,
            ),
            math.pi,
            math.pi,
            false,
            ink,
          )
          // The horizon the sun stands on, so it reads as rising and not as a
          // dome over the cup.
          ..drawLine(
            Offset(cx - r * 0.46, cy - r * 0.60),
            Offset(cx + r * 0.46, cy - r * 0.60),
            ink,
          );
        _cup(canvas, cx, cy + r * 0.26, r * 0.74, ink);
      case BannerSubject.sweet:
        _donut(canvas, cx, cy, r * 0.86, ink);
    }

    // The route: it begins under the copy, runs across the banner and turns
    // into the ring's opening, ending in the dot inside it.
    final dot = Offset(cx - r * 0.30, cy + r * 0.52);
    final laneY = size.height - stroke * 2.2;
    canvas.drawPath(
      Path()
        ..moveTo(size.width * 0.16, laneY)
        ..lineTo(cx - r * 1.85, laneY)
        ..quadraticBezierTo(cx - r * 1.16, laneY, cx - r * 1.02, cy + r * 0.86)
        ..quadraticBezierTo(cx - r * 0.92, cy + r * 0.50, dot.dx, dot.dy),
      accent,
    );
    canvas.drawCircle(dot, stroke * 0.85, Paint()..color = OtlobColors.cream);
  }

  void _cup(Canvas canvas, double cx, double cy, double r, Paint ink) {
    canvas
      ..drawPath(
        Path()
          ..moveTo(cx - r * 0.58, cy - r * 0.55)
          ..lineTo(cx + r * 0.58, cy - r * 0.55)
          ..lineTo(cx + r * 0.42, cy + r * 0.45)
          ..lineTo(cx - r * 0.42, cy + r * 0.45)
          ..close(),
        ink,
      )
      ..drawArc(
        Rect.fromCircle(
          center: Offset(cx + r * 0.68, cy - r * 0.08),
          radius: r * 0.28,
        ),
        -math.pi / 2,
        math.pi,
        false,
        ink,
      );
  }

  void _bag(Canvas canvas, double cx, double cy, double r, Paint ink) {
    canvas
      ..drawPath(
        Path()
          ..moveTo(cx - r * 0.62, cy - r * 0.34)
          ..lineTo(cx + r * 0.62, cy - r * 0.34)
          ..lineTo(cx + r * 0.52, cy + r * 0.48)
          ..lineTo(cx - r * 0.52, cy + r * 0.48)
          ..close(),
        ink,
      )
      // The handle, standing on the bag's top edge.
      ..drawArc(
        Rect.fromCircle(center: Offset(cx, cy - r * 0.34), radius: r * 0.24),
        math.pi,
        math.pi,
        false,
        ink,
      )
      // The fold, across the middle, at the same weight.
      ..drawLine(
        Offset(cx - r * 0.58, cy + r * 0.06),
        Offset(cx + r * 0.58, cy + r * 0.06),
        ink,
      );
  }

  void _donut(Canvas canvas, double cx, double cy, double r, Paint ink) {
    canvas
      ..drawCircle(Offset(cx, cy), r * 0.62, ink)
      ..drawCircle(Offset(cx, cy), r * 0.20, ink);
    // The icing: a wavy line across the top half, three waves wide in total,
    // so it reads as a donut and not as a target or a face.
    final icing = Path()..moveTo(cx - r * 0.36, cy - r * 0.34);
    for (var i = 0; i < 3; i++) {
      icing
        ..relativeQuadraticBezierTo(r * 0.06, -r * 0.13, r * 0.12, 0)
        ..relativeQuadraticBezierTo(r * 0.06, r * 0.13, r * 0.12, 0);
    }
    canvas.drawPath(icing, ink);
  }

  @override
  bool shouldRepaint(_BannerArt oldDelegate) => oldDelegate.subject != subject;
}
