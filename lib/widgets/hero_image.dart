import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/design_system/brand/absent_photo.dart';
import 'package:otlob_app/design_system/brand/app_photo.dart';
import 'package:otlob_app/design_system/components/focus_ring.dart';
import 'package:otlob_app/design_system/components/live_icon.dart';
import 'package:otlob_app/design_system/tokens/radius.dart';
import 'package:otlob_app/motion/app_motion.dart';
import 'package:otlob_app/motion/photo_hero.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';

/// Large tinted hero with the round overlay buttons from the design.
///
/// When [heroTag] is set the photograph flies from the card the reader tapped
/// to this header, so the two screens read as one surface moving, not as two
/// unrelated pages.
class HeroImage extends StatelessWidget {
  const HeroImage({
    required this.icon,
    required this.tint,
    this.imageAsset,
    this.height = 220,
    this.tags = const <String>[],
    this.onBack,
    this.onFavourite,
    this.onShare,
    this.isFavourite = false,
    this.heroTag,
    super.key,
  });

  final IconData icon;
  final int tint;
  final String? imageAsset;
  final double height;
  final List<String> tags;
  final VoidCallback? onBack;
  final VoidCallback? onFavourite;
  final VoidCallback? onShare;
  final bool isFavourite;
  final Object? heroTag;

  @override
  Widget build(BuildContext context) {
    // A dish with no photograph draws the designed state, the same one the
    // cards use: the mark on paper. A grey icon on a tint is neither a
    // photograph nor a deliberate absence, and on the product page, where the
    // picture is the product, it read as a broken image.
    final picture = imageAsset == null
        ? const AbsentPhoto(markFraction: 0.3)
        : AppPhoto(
            asset: imageAsset!,
            width: double.infinity,
            height: height,
            frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
              if (wasSynchronouslyLoaded || AppMotion.reduced(context)) {
                return child;
              }
              return AnimatedOpacity(
                opacity: frame == null ? 0 : 1,
                duration: AppMotion.base,
                curve: AppMotion.enter,
                child: child,
              );
            },
            errorBuilder: (_, _, _) => const AbsentPhoto(markFraction: 0.3),
          );

    return SizedBox(
      height: height,
      child: Stack(
        children: <Widget>[
          Container(
            width: double.infinity,
            height: height,
            decoration: BoxDecoration(
              color: AppColors.tints[tint % AppColors.tints.length],
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(28),
              ),
            ),
            alignment: Alignment.center,
            clipBehavior: Clip.antiAlias,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                // The dish's own mark on the tint, under the photograph. The
                // photograph fades in over it, so the top of the page is never
                // an empty band while a picture decodes - and when the picture
                // is the one flying in from the card, this is what the flight
                // has behind it.
                Center(
                  child: Icon(
                    icon,
                    size: height * 0.22,
                    color: AppColors.surface.withValues(alpha: 0.85),
                  ),
                ),
                if (heroTag == null)
                  picture
                else
                  PhotoHero(
                    tag: heroTag!,
                    radius: 18,
                    // The flight shows the photograph without the fade-in the
                    // page uses: the picture is already decoded (the card that
                    // was tapped painted it a moment ago), and a shuttle that
                    // starts at zero opacity is a flight nobody can see.
                    flightChild: imageAsset == null
                        ? const AbsentPhoto(markFraction: 0.3)
                        : Image.asset(
                            imageAsset!,
                            fit: BoxFit.cover,
                            // One fixed decode for the whole flight: the photo
                            // is drawn at a different size on every frame of
                            // it, and a picture that is re-decoded per frame
                            // paints nothing at all.
                            cacheWidth: 800,
                          ),
                    child: picture,
                  ),
              ],
            ),
          ),
          Positioned(
            top: 14,
            left: 16,
            right: 16,
            child: Row(
              children: <Widget>[
                HeroCircleButton(
                  icon: Icons.arrow_back_rounded,
                  label: 'Back',
                  onTap: onBack,
                ),
                const Spacer(),
                if (onShare != null)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: HeroCircleButton(
                      icon: Icons.ios_share_rounded,
                      label: 'Share',
                      onTap: onShare,
                    ),
                  ),
                if (onFavourite != null)
                  HeroCircleButton(
                    icon: isFavourite
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    label: isFavourite
                        ? 'Remove from favourites'
                        : 'Add to favourites',
                    onTap: onFavourite,
                    color: isFavourite ? AppColors.primary : AppColors.ink,
                  ),
              ],
            ),
          ),
          if (tags.isNotEmpty)
            Positioned(
              left: 18,
              bottom: 16,
              child: Row(
                children: <Widget>[
                  for (int i = 0; i < tags.length; i++) ...<Widget>[
                    if (i > 0) const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: i == 0 ? AppColors.primary : AppColors.surface,
                        borderRadius: BorderRadius.circular(OtlobRadius.card),
                      ),
                      child: Text(
                        tags[i],
                        style: AppTextStyles.meta.copyWith(
                          color: i == 0 ? Colors.white : AppColors.ink,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class HeroCircleButton extends StatefulWidget {
  const HeroCircleButton({
    required this.icon,
    required this.label,
    this.onTap,
    this.color = AppColors.ink,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Color color;

  @override
  State<HeroCircleButton> createState() => HeroCircleButtonState();
}

class HeroCircleButtonState extends State<HeroCircleButton> {
  bool _held = false;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: widget.label,
      child: FocusRing(
        shape: BoxShape.circle,
        onTap: widget.onTap,
        child: GestureDetector(
          onTapDown: (_) => setState(() => _held = true),
          onTapCancel: () => setState(() => _held = false),
          onTapUp: (_) => setState(() => _held = false),
          onTap: widget.onTap,
          child: AnimatedScale(
            scale: _held && !AppMotion.reduced(context) ? 0.9 : 1,
            duration: AppMotion.of(context, AppMotion.fast),
            curve: AppMotion.press,
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.surface.withValues(alpha: 0.94),
                shape: BoxShape.circle,
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: AppColors.ink.withValues(alpha: 0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: LiveIcon(
                color: widget.color,
                pressScale: 1,
                hoverScale: 1.1,
                builder: (color) =>
                    Icon(widget.icon, size: 18, color: color),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
