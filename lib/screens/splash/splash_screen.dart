import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/design_system/brand/app_photo.dart';
import 'package:otlob_app/design_system/brand/splash_ground.dart';
import 'package:otlob_app/design_system/design_system.dart';
import 'package:otlob_app/motion/app_motion.dart';
import 'package:otlob_app/routes.dart';
import 'package:otlob_app/services/app_services.dart';
import 'package:otlob_app/services/launch_memory.dart';
import 'package:otlob_app/state/catalog_providers.dart';

/// The first screen: the monogram arriving, then the app opens.
///
/// The arrival is the mark's own motion, one controller: the M
/// drawing as one stroke, the route travelling with the dot on its tip, the
/// bowl sweeping and closing around the landed dot, the bar, and one coral
/// ring. It reads as an order arriving, which is the idea the mark is built
/// on. The hold is the safety net for a test or a slow frame: the app opens on
/// the animation finishing, or on the hold, whichever comes first.
/// The whole splash, one constant: every launch opens on the same four
/// seconds, because the draw is the slow thing here and a second, shorter
/// arrival would be a different piece of motion rather than a faster one. The
/// mark's own clock is [MarkArrivalLength.opening]; this is how long the room
/// is held before the paper rises, which leaves the finished mark on screen for
/// a beat before the app opens.
const Duration kSplashOpening = Duration(milliseconds: 4000);

/// A recording build stretches the opening with the draw, so the paper never
/// rises over a mark that is still being drawn.
const int _captureScale = int.fromEnvironment('MOTION_SCALE', defaultValue: 1);
const double _openingScale = _captureScale < 1 ? 1 : _captureScale * 1.0;

Duration get _opening => Duration(
  milliseconds: (kSplashOpening.inMilliseconds * _openingScale).round(),
);

/// The ground the mark arrives on: a table, a cup, warm light, depth.
const String _ground = SplashGround.asset;

/// The first onboarding slide's photograph, decoded before the handover.
const String _firstSlide = 'assets/imagery/products/treated/cappuccino.jpg';

/// Which arrival to play.
enum SplashMode {
  /// Full on the first launch of this install, short on every launch after.
  auto,

  /// The full arrival, exactly as the mark's motion spec lays it out, on the
  /// first-launch clock.
  full,

  /// The same beats on the returning clock.
  compact,
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({this.holdFor, this.mode = SplashMode.auto, super.key});

  /// How long the mark is on screen at most before the app opens. Left null,
  /// it follows the arrival: [kSplashOpening], the same on every launch.
  final Duration? holdFor;

  final SplashMode mode;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  Timer? _hold;
  Timer? _nameDelay;
  bool _opened = false;
  SplashMode? _mode;

  /// The name, settling under the mark once the mark has landed. Its own
  /// controller so it can start on the arrival's clock rather than with the
  /// frame, and on the tokens like every other entrance in the app.
  late final AnimationController _name = AnimationController(
    vsync: this,
    duration: AppMotion.slow,
  );

  /// The page opening out of the mark: the mark grows and clears while the
  /// room goes to paper, and the next screen is there when it lands. A cut
  /// makes a splash a delay; this makes it the first frame of the app.
  late final AnimationController _openOut = AnimationController(
    vsync: this,
    duration: AppMotion.base,
  );

  /// Ink to photograph: the frame is empty while the launch and the image are
  /// read, so the room arrives as a fade rather than as a pop.
  /// The next screen's photographs, started with the draw so the handover never
  /// waits for them: warming after the open-out would leave the frame on bare
  /// paper while the decode ran.
  Future<void>? _warmFuture;

  late final AnimationController _reveal = AnimationController(
    vsync: this,
    duration: AppMotion.base,
  );

  /// The room's own life over the opening: a slow push-in on the photograph, a
  /// band of light travelling the wood, grain that drifts, and the warm light
  /// behind the mark swelling as the coral route lands. One clock, so the whole
  /// treatment is timed to the draw rather than running beside it.
  late final AnimationController _fx = AnimationController(
    vsync: this,
    duration: _opening,
  );

  @override
  void initState() {
    super.initState();
    unawaited(_resolve());
    // The shop's brands and categories are asked for once, here, while the
    // splash is on screen: the onboarding slide that names them is two taps
    // later, and it must never be the thing that waits.
    unawaited(_warmShopNames());
  }

  /// Asks the shop for the two lists the onboarding names. A failure is not
  /// handled here on purpose: the slide draws its pictures without names, and
  /// the screens that need the lists ask again with their own sentences.
  Future<void> _warmShopNames() async {
    final container = ProviderScope.containerOf(context, listen: false);
    try {
      await Future.wait(<Future<Object?>>[
        container.read(brandsProvider.future),
        container.read(categoriesProvider.future),
      ]);
    } on Object {
      // Nothing to say here: the slide simply has no names to draw.
    }
  }

  Future<void> _resolve() async {
    final mode = switch (widget.mode) {
      SplashMode.auto =>
        await LaunchMemory.arrivalSeen() ? SplashMode.compact : SplashMode.full,
      final fixed => fixed,
    };
    if (!mounted) {
      return;
    }
    // The ground is a photograph, so the splash waits for it instead of
    // opening on an empty field and letting the room arrive late behind the
    // mark. Read after the first frame: the image needs the inherited
    // MediaQuery, which is not there while initState is still running.
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) {
      return;
    }
    // Capped: a decode that never finishes - a test binding, a corrupted
    // cache, a platform that cannot draw the format - must not hold the app on
    // a screen with nothing to press.
    await precacheImage(const AssetImage(_ground), context).timeout(
      const Duration(milliseconds: 800),
      onTimeout: () {},
    );
    if (!mounted) {
      return;
    }
    setState(() => _mode = mode);
    // The ground was decoded before the first frame, so there is nothing to
    // fade in: the room is there from the frame the app opens on. Only the
    // fallback path - an asset that was not preloaded - fades.
    // The ground was decoded before the first frame, so there is nothing to
    // fade in: the room is there from the frame the app opens on.
    _reveal.value = 1;
    if (!AppMotion.reduced(context)) {
      _fx.forward();
    } else {
      _fx.value = 1;
    }
    _warmFuture = _warm(AppServices.auth?.isSignedIn ?? false);
    if (mode == SplashMode.full) {
      unawaited(LaunchMemory.markArrivalSeen());
    }
    // The hold follows the arrival it is holding for, plus the frame it takes
    // the app to open: a hold that outlives the animation leaves the finished
    // mark sitting there, which is the "is it broken?" pause this screen is
    // meant to avoid.
    // The mark draws first and the name answers it, a beat after the bowl
    // closes: one object arriving, not two things fading in together.
    final arrival = (3600 * _openingScale).round();
    // Read after the first frame: the reduced-motion setting is inherited, and
    // this runs from initState.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      if (AppMotion.reduced(context)) {
        _name.value = 1;
        return;
      }
      _nameDelay = Timer(Duration(milliseconds: (arrival * 0.62).round()), () {
        if (mounted) {
          _name.forward();
        }
      });
    });
    _hold = Timer(widget.holdFor ?? _opening, _open);
  }

  void _open() {
    if (!mounted || _opened) {
      return;
    }
    _opened = true;
    _hold?.cancel();
    _nameDelay?.cancel();
    if (AppMotion.reduced(context)) {
      unawaited(_navigate());
      return;
    }
    _openOut.forward();
    // Navigate when the open-out lands, on a clock rather than on the ticker:
    // a route change that waits for a controller is a route change that can be
    // dropped.
    // Hand over while the paper is still rising: home paints under the last of
    // the open-out instead of after it, so no frame is left holding nothing.
    Timer(AppMotion.base * 0.55, _navigate);
  }

  /// Where the splash hands over, from persisted state rather than from a fixed
  /// sequence: a session goes home, and without one the opening slides play on a
  /// first launch and never again - after that the door.
  Future<void> _navigate() async {
    if (!mounted) {
      return;
    }
    if (AppServices.auth?.isSignedIn ?? false) {
      await _warmFuture;
      if (!mounted) {
        return;
      }
      context.go(AppRoutes.home);
      return;
    }
    final seen = await LaunchMemory.onboardingSeen();
    if (!mounted) {
      return;
    }
    await _warmFuture;
    if (!mounted) {
      return;
    }
    context.go(seen ? AppRoutes.login : AppRoutes.onboarding);
    if (!seen) {
      unawaited(LaunchMemory.markOnboardingSeen());
    }
  }

  /// The next screen's own photographs, decoded before the handover.
  ///
  /// A destination that is shown before its pictures are ready is a screen with
  /// an empty body for half a second, which reads as broken. The wait is capped
  /// so a slow decode can never hold the app on the splash.
  ///
  /// Warmed at the size the next screen draws them, not at the file's own
  /// 1200: a full-size copy is a cost with no benefit, because the card asks
  /// for its own size a moment later and the cache ends up holding both. Home
  /// draws its first dish as the wide card and the rest in the two-column grid,
  /// so each photograph is warmed once, at the size its card will ask for.
  Future<void> _warm(bool home) async {
    final width = MediaQuery.sizeOf(context).width;
    // Home's dishes are the shop's, and their pictures are URLs the app has
    // not asked for yet, so there is nothing here to warm for it. What the
    // splash itself draws is the only picture it can name in advance.
    final pictures = home
        ? <ImageProvider<Object>>[]
        : <ImageProvider<Object>>[
            AppPhoto.providerFor(context, _firstSlide, width),
          ];
    await Future.wait(<Future<void>>[
      for (final provider in pictures)
        precacheImage(provider, context).catchError((Object _) {}),
    ]).timeout(
      const Duration(milliseconds: 800),
      onTimeout: () => <void>[],
    );
  }

  @override
  void dispose() {
    _hold?.cancel();
    _nameDelay?.cancel();
    _name.dispose();
    _openOut.dispose();
    _reveal.dispose();
    _fx.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mode = _mode;
    final size = MediaQuery.sizeOf(context).width * 0.52;
    return Scaffold(
      backgroundColor: OtlobColors.ink,
      // A splash has nothing to press, so the keyboard has nothing to land on:
      // excluding focus keeps a Tab from stopping on a full-screen nothing.
      body: ExcludeFocus(
        // Nothing at all until the launch is known: a mark that jumps size
        // when the answer arrives is worse than a moment of paper.
        child: AnimatedBuilder(
          animation: Listenable.merge(<Listenable>[_reveal, _openOut, _fx]),
          builder: (context, _) {
            final out = Curves.easeInCubic.transform(_openOut.value);
            final t = Curves.easeOutCubic.transform(_fx.value);
            final w = MediaQuery.sizeOf(context).width;
            // The warm light behind the mark peaks as the route closes.
            final glow =
                1 - ((_fx.value - 0.78).abs() / 0.22).clamp(0.0, 1.0);
            return Stack(
              fit: StackFit.expand,
              children: <Widget>[
                // The ground is a photograph, not a colour: a table, a cup,
                // warm light falling across it, depth behind. The mark arrives
                // into a room rather than onto a swatch.
                Opacity(
                  opacity: _reveal.value,
                  child: Transform.scale(
                    scale: 1.02 + 0.07 * t,
                    child: SplashGround.image == null
                      ? Image.asset(
                          SplashGround.asset,
                          fit: BoxFit.cover,
                        )
                      : RawImage(
                          image: SplashGround.image,
                          fit: BoxFit.cover,
                        ),
                  ),
                ),
                // Ink from the top down, so the frame has a floor and a ceiling.
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[
                        Color(0x8C0A192F),
                        Color(0x4D0A192F),
                        Color(0xE60A192F),
                      ],
                      stops: <double>[0, 0.42, 1],
                    ),
                  ),
                ),
                // One warm light, where the mark lands.
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment(0, -0.22),
                      radius: 0.62,
                      colors: <Color>[Color(0x4DFF6B4A), Color(0x00FF6B4A)],
                    ),
                  ),
                ),
                IgnorePointer(
                  child: Opacity(
                    opacity: 0.07,
                    child: Transform.translate(
                      offset: Offset(-26 * t, -18 * t),
                      child: Transform.scale(
                        scale: 1.12,
                        child: const Image(
                          image: AssetImage('assets/imagery/grain.png'),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                ),
                // One band of light travelling the wood, timed to the draw.
                IgnorePointer(
                  child: ClipRect(
                    child: Transform.translate(
                      offset: Offset((t * 2 - 1) * w * 1.5, 0),
                      child: const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: <Color>[
                              Color(0x00FFE6C7),
                              Color(0x1AFFE6C7),
                              Color(0x00FFE6C7),
                            ],
                            stops: <double>[0.36, 0.5, 0.64],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                // The warm light swelling behind the mark as the route lands.
                IgnorePointer(
                  child: Opacity(
                    opacity: 0.55 * glow,
                    child: const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          center: Alignment(-0.18, 0.16),
                          radius: 0.55,
                          colors: <Color>[Color(0xFFFF6B4A), Color(0x00FF6B4A)],
                        ),
                      ),
                    ),
                  ),
                ),
                // The page opening out of the mark: paper rises under the
                // strokes, so the room never cuts to nothing and home arrives
                // on the same ground the splash left.
                IgnorePointer(
                  // The rise stops at four fifths. Measured on the previous
                  // build, 0.94 of the paper pushed every pixel of the room
                  // above 0.85 luminance, which is a flat sheet for as long as
                  // the next screen takes to paint, not a room under paper. At
                  // 0.8 the ink at the top of the frame stays a midtone, so
                  // every frame of the handover carries something.
                  child: Opacity(
                    opacity: out * 0.8,
                    child: const ColoredBox(color: OtlobColors.paper),
                  ),
                ),
                if (mode != null)
                  Align(
                    alignment: const Alignment(-0.18, 0.16),
                    child: Transform.scale(
                      scale: 1 + out * 2.4,
                      child: Opacity(
                        opacity: (1 - out * out).clamp(0.0, 1.0),
                        child: MgMarkArrival(
                          size: size,
                          tone: MgTone.onInk,
                          loop: false,
                          // One arrival on every launch: the slow draw, on the
                          // four-second opening.
                          length: MarkArrivalLength.opening,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
