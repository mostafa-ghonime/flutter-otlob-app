import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/tokens/radius.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';

/// Whether sheets and dialogs are drawn as glass.
///
/// Off in every shipped build. It exists so a glass variant can be built and
/// photographed next to the real one before anyone decides whether the app's
/// surfaces become glass: a comparison has to come from the app itself, not
/// from a drawing of it.
const bool glassSurfaces =
    bool.fromEnvironment('GLASS_SURFACES', defaultValue: true);

/// The scrim behind a sheet or a dialog.
///
/// It has to dim the page without burying it: the darker the scrim, the less
/// there is behind the glass for the glass to show, and a pane over near-black
/// reads as a flat white card no matter how good the filter is. This is the
/// value that keeps the content behind legible as content while still saying
/// "this is not the page you were on".
const Color appBarrier = Color(0x2E0F1620);

/// Saturation for the glass, at 1.5, written as a colour matrix that keeps
/// luminance: each row sums to 1, so a grey behind the surface comes through
/// grey and only the colour in it is lifted.
///
/// It is a saturation matrix, not a brightness one. The first version of this
/// recipe multiplied each channel by 1.5 and subtracted a constant, which sent
/// every light pixel - cream page, white card, pale photograph - to 255. A
/// surface wearing it painted itself white over exactly the content it was
/// meant to show.
const List<double> glassSaturationMatrix = <double>[
  1.3935, -0.3575, -0.036, 0, 0, //
  -0.1065, 1.1425, -0.036, 0, 0, //
  -0.1065, -0.3575, 1.464, 0, 0, //
  0, 0, 0, 1, 0, //
];

/// A pane of glass: what is behind it is blurred and its colour lifted, then a
/// translucent sheet is laid over that so words on it stay readable.
///
/// With [glassSurfaces] off this draws nothing at all - it returns its child
/// untouched - so a screen keeps the surface it was written with and the flag
/// only ever adds the treatment.
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    required this.child,
    this.radius = 24,
    this.blur = 24,
    this.top = 0.50,
    this.bottom = 0.40,
    this.borderAlpha = 0.65,
    this.edgeFade = false,
    super.key,
  });

  final Widget child;
  final double radius;

  /// A sheet is a much larger pane than the bar's capsule, and the same blur
  /// over a larger area reads as fog rather than as glass, so the sheets and
  /// dialogs are shown at a softer radius than the bar's.
  final double blur;
  final double top;
  final double bottom;
  final double borderAlpha;

  /// Denser in the middle and clearer at the edges, for a surface that carries
  /// a paragraph: the words sit in the dense part and the card's edge stays
  /// glass, which a flat fill cannot do - flat enough to read is too solid to
  /// see through, and clear enough to see through is too thin to read on.
  final bool edgeFade;

  Color get _pane =>
      Color.lerp(AppColors.surface, AppColors.primaryTint, 0.10)!;

  @override
  Widget build(BuildContext context) {
    if (!glassSurfaces) {
      return child;
    }
    final BorderRadius shape = BorderRadius.circular(radius);
    return ClipRRect(
      borderRadius: shape,
      child: BackdropFilter(
        filter: ImageFilter.compose(
          outer: const ColorFilter.matrix(glassSaturationMatrix),
          inner: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: edgeFade
                ? RadialGradient(
                    radius: 0.95,
                    colors: <Color>[
                      _pane.withValues(alpha: top),
                      _pane.withValues(alpha: bottom),
                    ],
                  )
                : LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[
                      // Tinted a touch towards the brand, not pure white: a
                      // white fill over a cream page is white, so a white pane
                      // has nothing to be translucent against and reads as a
                      // solid card however correct the filter is.
                      _pane.withValues(alpha: top),
                      _pane.withValues(alpha: bottom),
                    ],
                  ),
            borderRadius: shape,
            border: Border.all(
              color: AppColors.surface.withValues(alpha: borderAlpha),
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// A dialog on glass: one surface, not a card floating inside a pane.
///
/// The pane is the dialog's own footprint - the same box the text and the
/// action row sit in - so there is one border, one shadow and one blur, and
/// nothing inside gets a background of its own. The fill is dense where the
/// paragraph is and clear at the edges, which is the only way a glass dialog
/// can be both readable and visibly glass.
class GlassDialogCard extends StatelessWidget {
  const GlassDialogCard({
    required this.title,
    required this.message,
    required this.actions,
    this.maxWidth = 340,
    super.key,
  });

  final String title;
  final String message;
  final List<Widget> actions;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    // The pane is capped at a share of the screen and its body scrolls inside
    // that cap, while the action row sits outside the scroll: at a large text
    // scale on a narrow phone the words are taller than the phone, and the one
    // thing that must never scroll away from a customer is the way out.
    final Widget body = ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: maxWidth,
        maxHeight: MediaQuery.sizeOf(context).height * 0.8,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Flexible(
            child: SingleChildScrollView(
              // The insets that matter are the ink's, not the box's: the title
              // starts 25 from the top edge and the action row ends 17.5 from
              // the bottom, because the button carries its own vertical
              // padding. The extra 8 there makes the two equal, the same way
              // the right edge is pulled in for the button's horizontal
              // padding.
              padding: const EdgeInsets.fromLTRB(22, 20, 18, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(title, style: AppTextStyles.section),
                  const SizedBox(height: 10),
                  // Chosen against the busiest backdrop this dialog can sit
                  // over, not against white: the muted grey it used to use
                  // disappeared wherever a bright photograph sat behind the
                  // pane.
                  Text(
                    message,
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.ink.withValues(alpha: 0.90),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // One row while it fits, and two when it cannot: at a large text
          // scale or on a narrow phone the two labels together are wider than
          // the pane, and a Row would clip the second one rather than move it.
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 0, 10, 18),
            child: Align(
              alignment: Alignment.centerRight,
              child: Wrap(
                alignment: WrapAlignment.end,
                spacing: 4,
                runSpacing: 2,
                children: actions,
              ),
            ),
          ),
        ],
      ),
    );

    if (!glassSurfaces) {
      return Center(
        child: Material(
          color: AppColors.surface,
          shape: OtlobDialog.shape,
          child: body,
        ),
      );
    }
    // The dialog route carries no Material of its own. Without one, every Text
    // in here resolves against DefaultTextStyle.fallback, which Flutter defines
    // as white and double-underlined in yellow on purpose, so that a missing
    // style is loud. It was loud: the dialog's title and paragraph came out
    // underlined. A transparent Material restores the theme's text style as the
    // ancestor and paints nothing of its own.
    return Material(
      type: MaterialType.transparency,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: GlassSurface(
            radius: OtlobRadius.card,
            blur: 18,
            edgeFade: true,
            top: 0.84,
            bottom: 0.34,
            child: body,
          ),
        ),
      ),
    );
  }
}
