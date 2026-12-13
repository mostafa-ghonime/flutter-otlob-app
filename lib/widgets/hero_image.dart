import 'package:flutter/material.dart';

import '../motion/app_motion.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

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
    final Widget picture = imageAsset == null
        ? Icon(
            icon,
            size: height * 0.34,
            color: AppColors.ink.withValues(alpha: 0.55),
          )
        : Image.asset(
            imageAsset!,
            width: double.infinity,
            height: height,
            fit: BoxFit.cover,
            frameBuilder: (
              BuildContext context,
              Widget child,
              int? frame,
              bool wasSynchronouslyLoaded,
            ) {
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
            errorBuilder: (_, __, ___) => Icon(
              icon,
              size: height * 0.34,
              color: AppColors.ink.withValues(alpha: 0.55),
            ),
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
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
            ),
            alignment: Alignment.center,
            clipBehavior: Clip.antiAlias,
            child: heroTag == null ? picture : Hero(tag: heroTag!, child: picture),
          ),
          Positioned(
            top: 14,
            left: 16,
            right: 16,
            child: Row(
              children: <Widget>[
                _CircleButton(
                  icon: Icons.arrow_back_rounded,
                  label: 'Back',
                  onTap: onBack,
                ),
                const Spacer(),
                if (onShare != null)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _CircleButton(icon: Icons.ios_share_rounded, label: 'Share', onTap: onShare),
                  ),
                if (onFavourite != null)
                  _CircleButton(
                    icon: isFavourite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    label: isFavourite ? 'Remove from favourites' : 'Add to favourites',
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
                      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                      decoration: BoxDecoration(
                        color: i == 0 ? AppColors.primary : AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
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

class _CircleButton extends StatefulWidget {
  const _CircleButton({
    required this.icon,
    required this.label,
    this.onTap,
    this.color = AppColors.ink,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Color color;

  @override
  State<_CircleButton> createState() => _CircleButtonState();
}

class _CircleButtonState extends State<_CircleButton> {
  bool _held = false;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: widget.label,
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
            child: Icon(widget.icon, size: 18, color: widget.color),
          ),
        ),
      ),
    );
  }
}
