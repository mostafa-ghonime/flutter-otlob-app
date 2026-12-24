import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/brand/app_photo.dart';

import 'package:otlob_app/design_system/tokens/radius.dart';
import 'package:otlob_app/motion/app_motion.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/widgets/primary_button.dart';
import 'package:otlob_app/widgets/scene/scene_material.dart';

/// A search that found nothing.
///
/// The fourth arrangement, and the one that has to carry the reader's own
/// words: the query is set into a search bar that lies across the screen at a
/// slight angle, with the magnifier struck through, and the photograph of what
/// they were hoping for is thrown wide behind it, tilted the other way and
/// cropped by the edge. The bar is the object of the screen, so there is no
/// glass and no paper - and the way out is the same bar's clear button, given
/// the weight of the one saturated action.
class SearchEmptyScene extends StatefulWidget {
  const SearchEmptyScene({
    required this.query,
    required this.onClear,
    super.key,
  });

  final String query;
  final VoidCallback onClear;

  @override
  State<SearchEmptyScene> createState() => _SearchEmptySceneState();
}

class _SearchEmptySceneState extends State<SearchEmptyScene>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.page + AppMotion.base,
  );

  static const String _photo =
      'assets/imagery/products/treated/margherita-pizza.jpg';

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) {
      return;
    }
    _started = true;
    unawaited(precacheImage(AppPhoto.providerFor(context, _photo, 480), context));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      if (AppMotion.reduced(context)) {
        _controller.value = 1;
      } else {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Animation<double> _slice(double start, double end) {
    return CurvedAnimation(
      parent: _controller,
      curve: Interval(start, end, curve: AppMotion.enter),
    );
  }

  @override
  Widget build(BuildContext context) {
    final photo = _slice(0, 0.58);
    final bar = _slice(0.14, 0.80);
    final words = _slice(0.40, 1);
    final button = _slice(0.58, 1);

    return ClipRect(
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[AppColors.surfaceAlt, Color(0xFFF6EFE6)],
          ),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) =>
              SingleChildScrollView(
            child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SizedBox(
              height: constraints.hasBoundedHeight
                  ? (constraints.maxHeight * 0.04).clamp(0, 40)
                  : 8,
            ),
            // What they were hoping to find, thrown wide and cropped by the
            // edge, tilted away from the bar that crosses it.
            SizedBox(
              height: 330,
              child: Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  Positioned(
                    left: -46,
                    right: -46,
                    top: -6,
                    child: ScenePhotoCard(
                      asset: _photo,
                      size: const Size(480, 324),
                      radius: 28,
                      progress: photo,
                      angle: 0.14,
                      restAngle: 0.07,
                    ),
                  ),
                  // The search bar, laid across the photograph.
                  Positioned(
                    left: 20,
                    right: 20,
                    bottom: -26,
                    child: Transform.rotate(
                      angle: -0.028,
                      child: SceneArrival(
                        progress: bar,
                        from: 26,
                        child: _SearchBar(query: widget.query),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 52),
            SizedBox(
              height: constraints.hasBoundedHeight
                  ? (constraints.maxHeight * 0.10).clamp(0, 110)
                  : 52,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SceneArrival(
                    progress: words,
                    from: 16,
                    child: Text(
                      'Nothing matched',
                      style: AppTextStyles.cardTitle.copyWith(
                        fontSize: 24,
                        height: 1.15,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SceneArrival(
                    progress: words,
                    from: 20,
                    child: Text(
                      'Try a dish, a brand, or a category - or clear the search '
                      'and start again.',
                      style: AppTextStyles.body.copyWith(
                        // Muted slate on this near-white page is 4.4 and 4.2 to
                        // 1: under the 4.5 a body line needs. Ink at 78% is
                        // 7.4 to 1 on the same tone and still reads secondary.
                        color: AppColors.ink.withValues(alpha: 0.78),
                        height: 1.45,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SceneArrival(
                    progress: button,
                    from: 22,
                    child: PrimaryButton(
                      label: 'Clear the search',
                      onPressed: widget.onClear,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The reader's own words, in the app's search bar, with the magnifier struck
/// through: the thing they typed is the subject of the screen.
class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(OtlobRadius.xl),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.16),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Color.lerp(AppColors.surface, AppColors.primary, 0.18),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.search_off_rounded,
              size: 20,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              query,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.cardTitle.copyWith(
                fontSize: 17,
                height: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
