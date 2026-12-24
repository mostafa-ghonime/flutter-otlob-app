import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/brand/live_logo.dart';
import 'package:otlob_app/design_system/design_system.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/widgets/nav_marks.dart';
import 'package:otlob_app/widgets/primary_button.dart';

/// The page a list shows when it has nothing in it.
///
/// This is not a centred paragraph. It is the same stage the category tiles
/// use: a tint, the drawn mark at tile size standing on it, a headline that
/// names what is missing, one line that says what to do, and one action - the
/// only saturated thing on the screen. An empty state is the app inviting
/// someone in, not the app reporting a failure.
class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.title,
    required this.message,
    this.mark,
    this.tint,
    this.eyebrow,
    this.actionLabel,
    this.onAction,
    this.headerHeight = 0,
    super.key,
  });

  final String title;
  final String message;

  /// The drawn mark the state stands on. Null keeps the monogram, which is the
  /// right picture for a list with no subject of its own.
  final NavMarkKind? mark;

  /// The stage the mark stands on. The tiles take their tint from the object
  /// they show; an empty state takes it from the place it belongs to.
  final Color? tint;

  final String? eyebrow;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// The height of whatever the screen draws above this state - an app bar, a
  /// page title. The composition centres on the whole screen rather than on the
  /// space left under the header, so two screens with different headers still
  /// put the stage on the same line.
  final double headerHeight;

  /// Where the stage starts, measured from the top of the space the screen
  /// gives this state.
  ///
  /// Not a centred block: a longer headline would push the stage up and the
  /// three empty states would sit on three different baselines. The composition
  /// is anchored from the top instead, so the stage, the eyebrow and the
  /// headline line up across screens whatever the copy underneath, and only the
  /// foot of the block moves.
  /// The measure the whole composition sits in - stage, eyebrow, headline,
  /// message and action - centred with air on both sides.
  ///
  /// Wide enough for the longest headline on one line at 22, narrow enough
  /// that the message breaks a word before the column edge instead of running
  /// into it: at this width every line of copy ends well inside the block.
  static const double _measure = 312;

  double _topGap(double available) {
    const double nominalBlock = 470;
    final centred = (available - nominalBlock) / 2;
    // Half the header, because centring inside the body below a header of
    // height h puts the block h/2 lower than centring on the whole screen.
    return math.max(24, centred - headerHeight / 2);
  }

  @override
  Widget build(BuildContext context) {
    // Scrollable, because the stage, the headline and the message at 200% text
    // are taller than the space a screen leaves for an empty state.
    // Centred when it fits, and scrolled from the top when it does not. A bare
    // Center inside a scroll view keeps the content centred even when it is
    // taller than the screen, which clips the stage at the top edge - the cart's
    // stage was half cut off on a phone.
    return LayoutBuilder(
      builder: (context, constraints) {
        // A screen can hand this state a bounded body of its own, or a place in
        // a list that is already scrolling. In a list the height is unbounded:
        // there is nothing to centre in, a scroll view of its own would throw,
        // and an infinite minHeight would take the whole screen down. So the
        // state draws itself from the top with a fixed gap instead.
        final bounded = constraints.hasBoundedHeight;
        final Widget block = Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            bounded ? _topGap(constraints.maxHeight) : 8,
            16,
            bounded ? 20 : 8,
          ),
          // Top centre, not centre: the composition is anchored from the top
          // so a longer line cannot lift the stage off its line. Centre would
          // centre it again inside the space left under the header.
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _measure),
              child: Column(
                children: <Widget>[
                  if (mark != null)
                    _Stage(mark: mark!, tint: tint)
                  else
                    const LiveLogo(size: LogoSize.card),
                  const SizedBox(height: 24),
                  if (eyebrow != null) ...<Widget>[
                    Text(
                      eyebrow!.toUpperCase(),
                      textAlign: TextAlign.center,
                      style: AppTextStyles.meta.copyWith(
                        color: AppColors.muted,
                        letterSpacing: 1.8,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.display.copyWith(
                      fontSize: 22,
                      height: 1.16,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 10),
                  // The headline and the line under it share one measure, the
                  // column the stage sits in. Text set to the screen's width runs
                  // its lines out to the edges, and a block with no margin reads as
                  // text that overflowed rather than as a composition.
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyMuted.copyWith(height: 1.45),
                  ),
                  if (actionLabel != null && onAction != null) ...<Widget>[
                    const SizedBox(height: 26),
                    SizedBox(
                      width: 232,
                      child: PrimaryButton(
                        label: actionLabel!,
                        onPressed: onAction,
                        height: 52,
                        radius: 18,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
        if (!bounded) {
          return block;
        }
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: block,
          ),
        );
      },
    );
  }
}

/// The tint, the mark and the shadow under it: the tile language, applied to a
/// screen that has no object to show.
class _Stage extends StatelessWidget {
  const _Stage({required this.mark, this.tint});

  final NavMarkKind mark;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 168,
      height: 168,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: tint ?? AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(OtlobRadius.sheet),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.05),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: NavMark(
        kind: mark,
        filled: false,
        color: AppColors.ink,
        // Half the stage, the same share the mark carries on a category tile.
        size: 118,
        // The bar's own weight is for a 22 point mark. At tile size the mark
        // takes the house weight or it reads as a thin sketch beside the tiles.
        weight: 3.1,
      ),
    );
  }
}
