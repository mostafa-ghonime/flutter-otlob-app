import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/brand/mg_mark.dart';

/// The sizes the mark is allowed to be, and nothing else.
///
/// Before this, every screen passed its own double: 26 here, 42 there, 72 in an
/// empty state, 120 and 168 elsewhere, with no rule connecting them. A mark at
/// an arbitrary size is a mark that is off-brand at that size, so the set is
/// closed on purpose and a new use has to pick one of these.
enum LogoSize {
  /// In a bar or a row, beside text. Set from the design sheet: the sheet's
  /// header mark stands 15 points tall, and at this size the mark's letters do
  /// the same, with the route inside the same box and air on every side.
  appBar(32),

  /// On a card, a form or a sheet.
  card(42),

  /// A hero: the splash, a confirmation.
  hero(120),

  /// A watermark behind content.
  watermark(168);

  const LogoSize(this.points);

  final double points;
}

/// The surface the mark sits on, which decides its colours.
///
/// The caller says where the mark is, not what colour it should be: the tone
/// follows from the ground, so the mark cannot end up navy on coral or coral on
/// coral because somebody passed the wrong enum.
enum LogoSurface {
  /// Cream and paper grounds.
  paper,

  /// Ink and navy grounds.
  ink,

  /// Coral grounds: one colour, ink, which is the only tone that clears
  /// contrast on coral.
  coral,
}

extension on LogoSurface {
  MgTone get tone => switch (this) {
    LogoSurface.paper => MgTone.onPaper,
    LogoSurface.ink => MgTone.onInk,
    LogoSurface.coral => MgTone.monoInk,
  };
}

/// The app's one mark.
///
/// It carries its own clear space, equal to a quarter of its width on every
/// side, so no caller has to remember to leave room, and it never asks to be
/// clipped: the box it occupies is the clear space plus the mark, which is
/// exactly what a parent's rounded clip needs to contain.
class OtlobLogo extends StatelessWidget {
  const OtlobLogo({
    required this.size,
    this.surface = LogoSurface.paper,
    this.clearSpace = true,
    super.key,
  });

  final LogoSize size;
  final LogoSurface surface;

  /// Off only where the space is already guaranteed by the layout, such as a
  /// watermark that is meant to bleed off an edge by design.
  final bool clearSpace;

  /// A quarter of the mark's width on every side, wherever the mark is used.
  static const double clearSpaceRatio = 0.25;

  static const double _clearSpaceRatio = clearSpaceRatio;

  @override
  Widget build(BuildContext context) {
    final mark = MgMark(size: size.points, tone: surface.tone);
    if (!clearSpace) {
      return mark;
    }
    final space = size.points * _clearSpaceRatio;
    return Padding(padding: EdgeInsets.all(space), child: mark);
  }
}

/// The mark arriving, at the same sizes and on the same surfaces.
class OtlobLogoArrival extends StatelessWidget {
  const OtlobLogoArrival({
    required this.size,
    this.surface = LogoSurface.paper,
    this.loop = true,
    this.length = MarkArrivalLength.screen,
    this.clearSpace = true,
    this.onComplete,
    this.stopAt,
    super.key,
  });

  final LogoSize size;
  final LogoSurface surface;
  final bool loop;
  final MarkArrivalLength length;

  /// Stops a one-shot arrival where the drawing ends, leaving the mark drawn.
  final double? stopAt;

  /// Off only where the space is already guaranteed by the layout.
  final bool clearSpace;
  final VoidCallback? onComplete;

  @override
  Widget build(BuildContext context) {
    return MgMarkArrival(
      size: size.points,
      tone: surface.tone,
      loop: loop,
      length: length,
      clearSpace: clearSpace,
      onComplete: onComplete,
      stopAt: stopAt,
    );
  }
}

/// A screen title that carries the mark.
///
/// The rule the app was missing: wherever a screen states its own name, the
/// mark sits immediately to its left, at [LogoSize.appBar], on the surface the
/// screen uses. Screens that title themselves in the body use this, and the app
/// bars use [BrandBarTitle], so there is one place the mark appears and one
/// size it appears at rather than nine screens each deciding.
class BrandTitle extends StatelessWidget {
  const BrandTitle({
    required this.title,
    this.style,
    this.surface = LogoSurface.paper,
    this.spacing = 12,
    super.key,
  });

  final String title;
  final TextStyle? style;
  final LogoSurface surface;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    // A Flexible title inside a min-size Row still needs the Row to be able to
    // give way, so the title may shrink and the mark never does: an app bar at
    // 320 points has room for the mark and one word, and the word truncates.
    return Row(
      children: <Widget>[
        OtlobLogo(size: LogoSize.appBar, surface: surface, clearSpace: false),
        SizedBox(width: spacing),
        Expanded(
          child: Text(
            title,
            style: style,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

/// The mark as a bar action: the app's signature in the top right of a screen.
///
/// It sits in the actions row rather than beside the title because the title is
/// the first thing that has to give way at 320 points, and a mark that shrinks
/// with a title is a mark at an unapproved size.
class OtlobMarkAction extends StatelessWidget {
  const OtlobMarkAction({this.surface = LogoSurface.paper, super.key});

  final LogoSurface surface;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: Center(
        child: OtlobLogo(
          size: LogoSize.appBar,
          surface: surface,
          clearSpace: false,
        ),
      ),
    );
  }
}
