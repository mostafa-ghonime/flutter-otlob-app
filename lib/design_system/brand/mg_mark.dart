import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/design_system/tokens/colors.dart';

/// The OTLOB monogram, drawn from its geometry rather than scaled from an
/// image: one unit box, 1000 by 1000, origin top left, y down.
///
/// The letters and the route are separate paths, so the same widget serves the
/// static mark, the lockup and the four-second splash. Nothing here is redrawn
/// by eye: every number comes from the mark's own spec.

/// The mark's own colours, from the spec, kept apart from the UI tokens so a
/// change to the interface can never repaint the logo.
abstract final class MgColors {
  static const Color ink = OtlobColors.markInk;
  static const Color cream = OtlobColors.cream;
  static const Color coral = OtlobColors.brand;
}

/// Which of the two grounds the mark is drawn on.
enum MgTone {
  /// Ink letters, coral route, on paper.
  onPaper,

  /// Cream letters, coral route, on ink.
  onInk,

  /// One colour: letters, route and dot in ink, for a coral ground or a
  /// single-colour print.
  monoInk,

  /// One colour on an ink ground.
  monoCream,
}

/// The geometry, in the spec's own units.
abstract final class MgGeometry {
  static const double box = 1000;

  static const double letterStroke = 76;
  static const double routeStroke = 28;
  static const double dotRadius = 26;

  /// The M, as one continuous stroke.
  static Path lettersM() => Path()
    ..moveTo(0, 330)
    ..lineTo(0, 0)
    ..lineTo(155, 318)
    ..lineTo(310, 0)
    ..lineTo(310, 330);

  /// The G's bowl, from 0 to `sweep` degrees: 0 is three o'clock and the
  /// aperture is the gap that is left at the upper right.
  static Path bowl(double sweepDegrees) => Path()
    ..addArc(
      Rect.fromCircle(center: const Offset(628, 165), radius: 172),
      0,
      sweepDegrees * math.pi / 180,
    );

  /// Part of the G's bowl, between two angles: the segment the light trails
  /// behind while the bowl is sweeping.
  static Path bowlSegment(double fromDegrees, double toDegrees) => Path()
    ..addArc(
      Rect.fromCircle(center: const Offset(628, 165), radius: 172),
      fromDegrees * math.pi / 180,
      (toDegrees - fromDegrees) * math.pi / 180,
    );

  /// The G's bar: the flat stub that keeps the letter from reading as an O.
  static Path bar() => Path()
    ..moveTo(800, 165)
    ..lineTo(710, 165);

  /// The route: out along the bottom, up the right side, and in through the
  /// aperture to the tip.
  static Path route() => Path()
    ..moveTo(190, 505)
    ..lineTo(790, 505)
    ..arcToPoint(
      const Offset(900, 395),
      radius: const Radius.circular(110),
      clockwise: false,
    )
    ..lineTo(900, 190)
    ..arcToPoint(
      const Offset(810, 100),
      radius: const Radius.circular(90),
      clockwise: false,
    );

  /// Where the dot comes to rest, in the counter.
  static const Offset dotRest = Offset(660, 110);

  /// Where the route ends, in the aperture.
  static const Offset routeTip = Offset(810, 100);

  /// What the mark actually inks, in the spec's units.
  ///
  /// The spec's box is 1000 square, but its own drawing is not inside that
  /// square: the M's stroke reaches 38 units left of the origin and the G's
  /// bowl 45 above it, so a painter that maps the box straight onto the widget
  /// cuts the letters on two sides and leaves the mark in the top left corner
  /// of its own box. These are the two ink bounds, letters only and with the
  /// route, and the painter fits one of them inside the widget instead.
  static const Rect inkLetters = Rect.fromLTRB(-38, -45, 838, 368);

  static const Rect inkWithRoute = Rect.fromLTRB(-38, -45, 914, 519);

  /// Air kept inside the widget's own box, on every side, so no parent's clip
  /// can reach the mark and the mark never touches an edge it is placed on.
  static const double safeInset = 0.06;

  /// The hop from the tip into the counter.
  static const Offset hopControl = Offset(730, 66);
}

/// The mark at rest, for an app bar, a card or an empty state.
class MgMark extends StatelessWidget {
  const MgMark({
    required this.size,
    this.tone = MgTone.onPaper,
    this.showRoute,
    super.key,
  });

  final double size;
  final MgTone tone;

  /// Overrides the size rule: the route and the dot are only drawn when there
  /// is room for them to read as their own shapes.
  final bool? showRoute;

  /// The smallest size the route is drawn at, in points.
  ///
  /// The spec's floor is 48 device pixels for the route to read as its own
  /// shape. Every screen in this app draws at 2x, so 24 points is exactly that
  /// floor and a header mark, at 32, is 64 device pixels past it. Below 24 the
  /// letters carry the mark alone, which is the rule the spec gives in one
  /// colour.
  static const double routeFrom = 24;

  @override
  Widget build(BuildContext context) {
    final withRoute = showRoute ?? size >= routeFrom;
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _MgPainter(
          tone: tone,
          showRoute: withRoute,
          beats: MgBeats.spec,
          // The static mark: every element complete, no ring, no fade.
          time: null,
        ),
      ),
    );
  }
}

/// The mark arriving, exactly as its motion spec describes: the M drawing, the
/// route travelling with the dot on its tip, the bowl sweeping, the bar, the
/// dot hopping into the counter, the bowl closing, one coral ring, then the
/// whole mark fading so the loop restarts on an empty field.
class MgMarkArrival extends StatefulWidget {
  const MgMarkArrival({
    required this.size,
    this.tone = MgTone.onPaper,
    this.loop = true,
    this.length = MarkArrivalLength.screen,
    this.clearSpace = true,
    this.onComplete,
    this.stopAt,
    super.key,
  });

  final double size;
  final MgTone tone;
  final bool loop;

  /// Stops a one-shot arrival where the drawing ends instead of playing the
  /// spec's fade-out. The fade belongs to a mark that is about to be replaced;
  /// a mark a pointer is resting on has nowhere to go, and erasing itself under
  /// the cursor reads as a fault. 0.6 is the end of the drawing on the spec's
  /// clock.
  final double? stopAt;

  /// How long the beats take. The sequence is the same at every length; only
  /// the clock changes, and it changes because the space it plays in does.
  final MarkArrivalLength length;

  /// Off only where the layout already guarantees the room.
  final bool clearSpace;

  /// Called once when the arrival has finished and the mark is at rest.
  final VoidCallback? onComplete;

  @override
  State<MgMarkArrival> createState() => _MgMarkArrivalState();
}

/// The clock the beat table is written against.
const int _compactLength = 1400;

/// How long the arrival plays, which is the one thing that changes from one
/// surface to the next. A surface asks for a length rather than passing a
/// number, so the tempo is decided in one place instead of at nine call sites.
///
/// Four seconds is a video length. A splash that holds for four seconds reads
/// as broken rather than as considered, and a mark in a header cannot take a
/// second of anybody's attention, so the same beats run at four tempos.
enum MarkArrivalLength {
  /// The app's first frame on a first launch.
  firstLaunch(1600),

  /// The splash's opening: the whole draw with every beat at a length a person
  /// can read, because on this screen the drawing is the event rather than an
  /// entrance that happens while something else is being looked at. It runs on
  /// [MgBeats.slow], whose numbers are milliseconds of its own clock rather
  /// than spec time, so the draw reads as slow motion instead of a sweep.
  opening(3600),

  /// The app's first frame on every launch after that.
  returning(900),

  /// A screen that opens on the mark: login, onboarding, a confirmation.
  screen(1000),

  /// The mark in a row beside text, where it is 26 points wide. The stroke
  /// drawing cannot survive that size: the M's first diagonal is 13 points
  /// long, so drawing it over 300 ms moves two points of ink per frame, which
  /// reads as a flicker rather than as a drawing. So this length plays the two
  /// beats that do survive it, the mark arriving and the dot landing last.
  inline(320),

  /// The mark kept on a screen that holds it for as long as it is open, at the
  /// spec's own length: draw, hold, erase, return. Long enough that the hold is
  /// the part the eye rests on and the drawing is an occasional event rather
  /// than a flicker.
  looping(4000);

  const MarkArrivalLength(this.milliseconds);

  final int milliseconds;
}

/// Spec time to compact time, through the spec's beats: the drawing, the
/// route, the bowl, the hop, the close, the ring, the hold, the fade. Every
/// beat keeps its order and its shape; the long settled hold is what gives
/// way, because that is the part that is only waiting.
const List<List<double>> _compactBeats = <List<double>>[
  <double>[0, 0],
  <double>[150, 60],
  <double>[600, 250],
  <double>[950, 340],
  <double>[1300, 540],
  <double>[1460, 640],
  <double>[1700, 760],
  <double>[2050, 880],
  <double>[3350, 1180],
  <double>[3920, 1380],
];

/// Spec time for a moment of a shorter clock.
///
/// The beat table above is the spec's beats written against [_compactLength].
/// A surface that asks for [MarkArrivalLength] gets the same beats on its own
/// clock: the elapsed time is scaled onto the table's clock and then read back
/// through it, so every beat keeps its order and its shape and only the length
/// of the whole changes.
double _specTime(double elapsed, double duration) {
  if (duration <= 0) {
    return 0;
  }
  return _unwarp(elapsed / duration * _compactLength);
}

double _unwarp(double t) {
  for (var i = 1; i < _compactBeats.length; i++) {
    final from = _compactBeats[i - 1];
    final to = _compactBeats[i];
    if (t <= to[1]) {
      final p = (t - from[1]) / (to[1] - from[1]);
      return from[0] + (to[0] - from[0]) * p;
    }
  }
  return _compactBeats.last[0];
}

/// Where the drawing's beats fall, in milliseconds.
///
/// Two tables rather than one: the spec's own beats, which every short surface
/// plays on its compressed clock, and the splash's slow table, whose numbers
/// are already milliseconds of the splash's clock. The slow table gives the
/// route a full nine tenths of a second on its own at the end, after the
/// letters are up, so the coral line is the last thing drawn and the dot is
/// where it lands rather than where it stops.
class MgBeats {
  const MgBeats({
    required this.mFrom,
    required this.mTo,
    required this.sweepFrom,
    required this.sweepTo,
    required this.barFrom,
    required this.barTo,
    required this.routeFrom,
    required this.routeTo,
    required this.hopTo,
    required this.closeFrom,
    required this.closeTo,
    required this.ringFrom,
    required this.ringTo,
    required this.fadeFrom,
    required this.fadeTo,
  });

  final double mFrom;
  final double mTo;
  final double sweepFrom;
  final double sweepTo;
  final double barFrom;
  final double barTo;
  final double routeFrom;
  final double routeTo;
  final double hopTo;
  final double closeFrom;
  final double closeTo;
  final double ringFrom;
  final double ringTo;
  final double fadeFrom;
  final double fadeTo;

  /// The spec's beats, in spec time. Every surface but the splash runs these
  /// through [_specTime] onto its own length.
  static const MgBeats spec = MgBeats(
    mFrom: 150,
    mTo: 600,
    sweepFrom: 950,
    sweepTo: 1400,
    barFrom: 980,
    barTo: 1140,
    routeFrom: 550,
    routeTo: 1300,
    hopTo: 1460,
    closeFrom: 1500,
    closeTo: 1700,
    ringFrom: 1700,
    ringTo: 2050,
    fadeFrom: 3350,
    fadeTo: 3920,
  );

  /// The splash's slow table: M, then the bowl, then the bar, then the route
  /// travelling alone for 0.9 s and the dot landing on its tip. The draw is
  /// 3.5 s; the fade sits past the end of the clock because this table is only
  /// ever used by a one-shot arrival that ends at rest.
  static const MgBeats slow = MgBeats(
    mFrom: 200,
    mTo: 1100,
    sweepFrom: 1050,
    sweepTo: 2000,
    barFrom: 1100,
    barTo: 1330,
    routeFrom: 2050,
    routeTo: 2950,
    hopTo: 3250,
    closeFrom: 3250,
    closeTo: 3520,
    ringFrom: 3300,
    ringTo: 3780,
    fadeFrom: 9000,
    fadeTo: 9000,
  );
}

/// A recording build can stretch the arrival (`--dart-define=MOTION_SCALE=4`),
/// so a capture at a few frames a second still shows the beats in order and the
/// light trailing the tip. One in every shipped build.
const int _captureScale = int.fromEnvironment('MOTION_SCALE', defaultValue: 1);
const double _arrivalScale = _captureScale < 1 ? 1 : _captureScale * 1.0;

/// How far the light on the tip trails the tip itself, and how long it takes to
/// go once its stroke has landed. A trace that sits on the tip reads as a
/// highlight stuck to the pen; one that snaps off reads as a glitch. It lags by
/// about a fifth of a second and then dies out over four tenths.
const double kTraceLagMs = 175;
const double kTraceFadeMs = 400;

class _MgMarkArrivalState extends State<MgMarkArrival>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(
        vsync: this,
        duration: Duration(
          milliseconds: (widget.length.milliseconds * _arrivalScale).round(),
        ),
      )..addStatusListener((status) {
        if (status != AnimationStatus.completed) {
          return;
        }
        // The spec ends by fading the mark out, which is right for a splash
        // that is about to be replaced and wrong for every screen that keeps
        // the mark: the login screen was drawing its arrival and then painting
        // the mark at zero opacity for the rest of the session. Once a one-shot
        // arrival has finished, the mark is simply at rest.
        if (!widget.loop && mounted) {
          setState(() => _settled = true);
        }
        widget.onComplete?.call();
      });

  /// True once a one-shot arrival has finished, so the mark is drawn at rest.
  bool _settled = false;

  /// True when the system asks for motion to be reduced. Read here rather than
  /// in initState because MediaQuery is not available yet at that point, and
  /// re-read on every dependency change because the setting can be turned on
  /// while the app is open.
  bool _reduced = false;

  /// Whether the arrival has been started once, so a later dependency change
  /// cannot replay a one-shot that has already finished.
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduce != _reduced) {
      _reduced = reduce;
      if (reduce) {
        // The mark at rest: no drawing, no hold, no erase. A loop that cannot
        // be turned off is exactly what the setting exists to stop.
        _controller.stop();
      }
    }
    if (!_reduced && !_started) {
      _started = true;
      if (widget.loop) {
        _controller.repeat();
      } else if (widget.stopAt != null) {
        _controller.animateTo(
          widget.stopAt!,
          duration: Duration(
            milliseconds: (widget.length.milliseconds * _arrivalScale *
                    widget.stopAt!)
                .round(),
          ),
        );
      } else {
        _controller.forward();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_reduced) {
      return MgMark(size: widget.size, tone: widget.tone);
    }
    final inline = widget.length == MarkArrivalLength.inline && !_settled;
    // The splash's opening runs on its own clock, in milliseconds, so its
    // beats are real time rather than spec time.
    final slow = widget.length == MarkArrivalLength.opening;
    final elapsed = _controller.value * widget.length.milliseconds;
    final mark = SizedBox.square(
      dimension: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => CustomPaint(
          painter: _MgPainter(
            tone: widget.tone,
            showRoute: true,
            beats: slow ? MgBeats.slow : MgBeats.spec,
            time: _settled || inline
                ? null
                : slow
                ? elapsed
                : _specTime(elapsed, widget.length.milliseconds.toDouble()),
            inline: inline ? _controller.value : null,
          ),
        ),
      ),
    );
    final sized = widget.clearSpace
        ? Padding(
            // The same quarter of the mark's width the logo component leaves;
            // it is written here rather than imported, because the logo
            // component is built on this widget and not the other way round.
            padding: EdgeInsets.all(widget.size * 0.25),
            child: mark,
          )
        : mark;
    if (!inline) {
      return sized;
    }
    // The two-beat version also lifts: the mark settles into place as it
    // arrives, which is what makes a 320 ms arrival read as an arrival rather
    // than as a fade.
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final p = _MgPainter._easeOut(
          _MgPainter._window(_controller.value, 0, 0.6),
        );
        return Transform.scale(scale: 0.94 + 0.06 * p, child: child);
      },
      child: sized,
    );
  }
}

class _MgPainter extends CustomPainter {
  _MgPainter({
    required this.tone,
    required this.showRoute,
    required this.beats,
    required this.time,
    this.inline,
  });

  final MgTone tone;
  final bool showRoute;

  /// Where the beats fall on this surface's clock.
  final MgBeats beats;

  /// Milliseconds since the arrival started, or null for the mark at rest.
  final double? time;

  /// 0..1 for the two-beat version, which draws no strokes: the mark arrives
  /// and the dot lands last. Null for the full sequence.
  final double? inline;

  static final Path _m = MgGeometry.lettersM();
  static final Path _bar = MgGeometry.bar();
  static final Path _route = MgGeometry.route();
  static final List<PathMetric> _mMetrics = _m.computeMetrics().toList();

  /// Light on the leading tip of a stroke being drawn.
  ///
  /// The light trails the tip by [kTraceLagMs] and then dies out over
  /// [kTraceFadeMs], so it reads as a pen moving through the dark rather than
  /// as a highlight stuck to the end of the line. It is only ever as long as
  /// the distance the tip has covered in that lag, and once the stroke has
  /// landed it collapses to the tip and fades: the mark is clean when it is
  /// whole, which is what stops it reading as a glow around the letter.
  static void _traceTip(
    Canvas canvas,
    PathMetric metric,
    double tip,
    double lag,
    double life,
    double width,
  ) {
    if (life <= 0 || tip <= 0.001) {
      return;
    }
    final tipLength = metric.length * tip;
    final lagLength = metric.length * lag;
    // Never shorter than a stub, so the last of the light has somewhere to
    // live while it fades.
    final double from = math.min(
      lagLength,
      tipLength - metric.length * 0.004,
    );
    final trail = metric.extractPath(from, tipLength);
    // Light added to the room rather than paint laid over it: a pale stroke on
    // a pale ground reads as a faded line, an additive one reads as the lamp
    // the pen is carrying.
    final glow = Paint()
      ..color = const Color(0xFFFFF1DC).withValues(alpha: 0.38 * life)
      ..style = PaintingStyle.stroke
      ..strokeWidth = width * 1.35
      ..strokeCap = StrokeCap.round
      ..blendMode = BlendMode.plus
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
    canvas.drawPath(trail, glow);
    final core = Paint()
      ..color = const Color(0xFFFFFAF2).withValues(alpha: 0.6 * life)
      ..style = PaintingStyle.stroke
      ..strokeWidth = width * 0.8
      ..strokeCap = StrokeCap.round
      ..blendMode = BlendMode.plus
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.4);
    canvas.drawPath(trail, core);
  }

  /// How much light is on a stroke at [t]: full while it is moving, then gone
  /// over [kTraceFadeMs] once it has landed.
  static double _traceLife(double t, double from, double to) {
    if (t <= from) {
      return 0;
    }
    if (t <= to) {
      return 1;
    }
    return (1 - (t - to) / kTraceFadeMs).clamp(0.0, 1.0);
  }

  static final List<PathMetric> _barMetrics = _bar.computeMetrics().toList();
  static final List<PathMetric> _routeMetrics = _route
      .computeMetrics()
      .toList();

  static double _easeInOut(double p) =>
      p < 0.5 ? 2 * p * p : 1 - math.pow(-2 * p + 2, 2) / 2;

  static double _easeOut(double p) => 1 - math.pow(1 - p, 3).toDouble();

  static double _easeOutBack(double p, double s) =>
      1 + (s + 1) * math.pow(p - 1, 3) + s * math.pow(p - 1, 2);

  /// A 0..1 progress for a window of the timeline.
  static double _window(double t, double from, double to) {
    if (t <= from) {
      return 0;
    }
    if (t >= to) {
      return 1;
    }
    return (t - from) / (to - from);
  }

  @override
  void paint(Canvas canvas, Size size) {
    // The ink is fitted into the box, centred, with air on every side, so the
    // mark is whole at every size and in whatever it is given.
    final ink = showRoute ? MgGeometry.inkWithRoute : MgGeometry.inkLetters;
    final room = size.shortestSide * (1 - 2 * MgGeometry.safeInset);
    final scale = room / math.max(ink.width, ink.height);
    canvas
      ..save()
      ..translate(
        (size.width - ink.width * scale) / 2 - ink.left * scale,
        (size.height - ink.height * scale) / 2 - ink.top * scale,
      )
      ..scale(scale);

    final letters = switch (tone) {
      MgTone.onPaper || MgTone.monoInk => MgColors.ink,
      MgTone.onInk || MgTone.monoCream => MgColors.cream,
    };
    // One colour means the route and the dot take the letters' colour too.
    final accent = switch (tone) {
      MgTone.monoInk || MgTone.monoCream => letters,
      _ => MgColors.coral,
    };
    final t = time;
    final b = beats;
    // The whole group fades at the end of the loop; frame zero is empty.
    final fade = t == null ? 0.0 : _window(t, b.fadeFrom, b.fadeTo);
    // The two-beat version arrives as a whole rather than stroke by stroke, so
    // its own progress is the group's opacity.
    final appear = inline == null ? 1.0 : _easeOut(_window(inline!, 0, 0.6));

    canvas.saveLayer(
      ink.inflate(MgGeometry.letterStroke),
      Paint()..color = Color.fromRGBO(255, 255, 255, appear * (1 - fade)),
    );

    final letterPaint = Paint()
      ..color = letters
      ..style = PaintingStyle.stroke
      ..strokeWidth = MgGeometry.letterStroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // M, one continuous stroke: in from a slow start, through its middle, and
    // settling rather than stopping dead at the end.
    final double mProgress = t == null ? 1.0 : _easeInOut(_window(t, b.mFrom, b.mTo));
    if (mProgress > 0) {
      final mLag = t == null
          ? mProgress
          : _easeInOut(_window(t - kTraceLagMs, b.mFrom, b.mTo));
      final double mLife = t == null ? 0 : _traceLife(t, b.mFrom, b.mTo);
      for (final metric in _mMetrics) {
        canvas.drawPath(
          metric.extractPath(0, metric.length * mProgress),
          letterPaint,
        );
        _traceTip(
          canvas,
          metric,
          mProgress,
          mLag,
          mLife,
          MgGeometry.letterStroke,
        );
      }
    }

    // G bowl: sweeps to 300 degrees, then closes the last 20 around the dot.
    double bowlSweepAt(double clock) {
      if (clock < b.sweepFrom) {
        return 0;
      }
      if (clock < b.sweepTo) {
        return 300 * _easeInOut(_window(clock, b.sweepFrom, b.sweepTo));
      }
      if (clock < b.closeFrom) {
        return 300;
      }
      if (clock < b.closeTo) {
        return 300 + 20 * _easeInOut(_window(clock, b.closeFrom, b.closeTo));
      }
      return 320;
    }

    final bowlSweep = t == null ? 320.0 : bowlSweepAt(t);
    if (bowlSweep > 0) {
      canvas.drawPath(MgGeometry.bowl(bowlSweep), letterPaint);
      if (t != null) {
        // The bowl is a swept shape rather than a measured path, so the light
        // is the arc the sweep has covered since the lag, and it fades from
        // whichever of the two sweeps finished last.
        final sweepLag = bowlSweepAt(t - kTraceLagMs);
        final double bowlLife = math.max(
          _traceLife(t, b.sweepFrom, b.sweepTo),
          _traceLife(t, b.closeFrom, b.closeTo),
        );
        if (sweepLag < bowlSweep - 0.5 && bowlLife > 0) {
          final trail = MgGeometry.bowlSegment(sweepLag, bowlSweep);
          final glow = Paint()
            ..color = const Color(0xFFFFF1DC).withValues(alpha: 0.38 * bowlLife)
            ..style = PaintingStyle.stroke
            ..strokeWidth = MgGeometry.letterStroke * 1.35
            ..strokeCap = StrokeCap.round
            ..blendMode = BlendMode.plus
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
          canvas.drawPath(trail, glow);
          final core = Paint()
            ..color = const Color(0xFFFFFAF2).withValues(alpha: 0.6 * bowlLife)
            ..style = PaintingStyle.stroke
            ..strokeWidth = MgGeometry.letterStroke * 0.8
            ..strokeCap = StrokeCap.round
            ..blendMode = BlendMode.plus
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.4);
          canvas.drawPath(trail, core);
        }
      }
    }

    // The bar, once the bowl is open enough to carry it.
    final barProgress = t == null
        ? 1.0
        : _easeInOut(_window(t, b.barFrom, b.barTo));
    if (barProgress > 0) {
      final barPaint = Paint()
        ..color = letters
        ..style = PaintingStyle.stroke
        ..strokeWidth = MgGeometry.letterStroke
        ..strokeCap = StrokeCap.butt;
      final barLag = t == null
          ? barProgress
          : _easeInOut(_window(t - kTraceLagMs, b.barFrom, b.barTo));
      final double barLife = t == null ? 0 : _traceLife(t, b.barFrom, b.barTo);
      for (final metric in _barMetrics) {
        canvas.drawPath(
          metric.extractPath(0, metric.length * barProgress),
          barPaint,
        );
        _traceTip(
          canvas,
          metric,
          barProgress,
          barLag,
          barLife,
          MgGeometry.letterStroke,
        );
      }
    }

    // The route, last and the slowest to give up its ground: a full 0.9 s on
    // the splash's clock, eased in and out so the dot rides a hand rather than
    // a constant speed, and the hop lands it in the counter.
    final routeProgress = t == null
        ? 1.0
        : _easeInOut(_window(t, b.routeFrom, b.routeTo));
    if (showRoute) {
      if (routeProgress > 0) {
        final routePaint = Paint()
          ..color = accent
          ..style = PaintingStyle.stroke
          ..strokeWidth = MgGeometry.routeStroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;
        final routeLag = t == null
            ? routeProgress
            : _easeInOut(_window(t - kTraceLagMs, b.routeFrom, b.routeTo));
        final double routeLife = t == null
            ? 0
            : _traceLife(t, b.routeFrom, b.routeTo);
        for (final metric in _routeMetrics) {
          canvas.drawPath(
            metric.extractPath(0, metric.length * routeProgress),
            routePaint,
          );
          _traceTip(
            canvas,
            metric,
            routeProgress,
            routeLag,
            routeLife,
            MgGeometry.routeStroke,
          );
        }
      }

      // Where the dot is: on the route's tip until the route lands, then
      // hopping into the counter. Before the route starts there is nothing for
      // it to ride, so it is not drawn: a dot floating on an empty field reads
      // as a speck, not as an order.
      var dot = MgGeometry.dotRest;
      var drawDot = true;
      if (t != null) {
        if (t < b.routeFrom) {
          drawDot = false;
        } else if (t < b.routeTo) {
          final metric = _routeMetrics.first;
          final tangent = metric.getTangentForOffset(
            metric.length * routeProgress,
          );
          dot = tangent?.position ?? MgGeometry.routeTip;
        } else if (t < b.hopTo) {
          final p = _easeOutBack(_window(t, b.routeTo, b.hopTo), 1.6);
          final u = 1 - p;
          dot =
              MgGeometry.routeTip * (u * u) +
              MgGeometry.hopControl * (2 * u * p) +
              MgGeometry.dotRest * (p * p);
        }
      }
      // In the two-beat version the dot is the second beat: it lands after the
      // mark has arrived, and it lands with the same small overshoot the full
      // sequence gives it at the end of its hop.
      final dotScale = inline == null
          ? 1.0
          : _easeOutBack(_window(inline!, 0.45, 1), 1.9);
      if (drawDot && dotScale > 0.01) {
        canvas.drawCircle(
          dot,
          MgGeometry.dotRadius * dotScale,
          Paint()..color = accent,
        );
      }

      // One ring leaving the dot once it has landed.
      if (t != null && t >= b.ringFrom && t < b.ringTo) {
        final p = _easeOut(_window(t, b.ringFrom, b.ringTo));
        final opacity = 0.42 * math.pow(1 - p, 1.4);
        canvas.drawCircle(
          MgGeometry.dotRest,
          MgGeometry.dotRadius + 4 + 100 * p,
          Paint()
            ..color = MgColors.coral.withValues(alpha: opacity)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 6,
        );
      }
    }

    canvas
      ..restore()
      ..restore();
  }

  @override
  bool shouldRepaint(_MgPainter old) =>
      old.time != time ||
      old.beats != beats ||
      old.inline != inline ||
      old.tone != tone ||
      old.showRoute != showRoute;
}

/// The lockup: the monogram to the left of the wordmark, with the route's line
/// running on into the coral rule under the name as one unbroken stroke.
class MgLockup extends StatelessWidget {
  const MgLockup({
    required this.markSize,
    this.tone = MgTone.onPaper,
    this.wordmark = 'OTLOB',
    this.tagline,
    super.key,
  });

  final double markSize;
  final MgTone tone;
  final String wordmark;
  final String? tagline;

  @override
  Widget build(BuildContext context) {
    final onInk = tone == MgTone.onInk;
    final textColor = onInk ? MgColors.cream : MgColors.ink;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        MgMark(size: markSize, tone: tone),
        SizedBox(width: markSize * 0.22),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              wordmark,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w700,
                fontSize: markSize * 0.34,
                letterSpacing: markSize * 0.045,
                color: textColor,
                height: 1,
              ),
            ),
            SizedBox(height: markSize * 0.06),
            // The rule is the route's line continuing under the word.
            Container(
              height: markSize * 0.03,
              width: markSize * 0.86,
              decoration: BoxDecoration(
                color: MgColors.coral,
                borderRadius: BorderRadius.circular(markSize),
              ),
            ),
            if (tagline != null) ...<Widget>[
              SizedBox(height: markSize * 0.07),
              Text(
                tagline!,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: markSize * 0.115,
                  color: onInk ? MgColors.cream : MgColors.ink,
                  letterSpacing: 0.4,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
