import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/state/ratings_providers.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';

/// The person's own rating of a dish, as five stars they can press.
///
/// This is not the shop's rating and must never look like one: there is no
/// average, no count and no number of other people anywhere on it. It shows
/// what this account said about this dish, and it is kept on the device.
///
/// Nothing is drawn when nobody is signed in: a star that cannot be kept for
/// anybody is a control that does nothing, and the app has already been bitten
/// by those.
class ProductRating extends ConsumerWidget {
  const ProductRating({required this.productId, super.key});

  final int productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(ratingsOwnerProvider) == null) {
      return const SizedBox.shrink();
    }
    final int mine = ref.watch(ratingsProvider)['$productId'] ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'YOUR RATING',
          style: AppTextStyles.label.copyWith(color: AppColors.muted),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (int star = 1; star <= 5; star++)
              _Star(
                star: star,
                filled: star <= mine,
                onTap: () => ref
                    .read(ratingsProvider.notifier)
                    .rate(productId, star),
              ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          mine == 0
              ? 'Tap a star to rate this dish. Only you can see it.'
              : 'Saved on this device. Tap the same star to take it back.',
          style: AppTextStyles.meta.copyWith(color: AppColors.muted),
        ),
      ],
    );
  }
}

class _Star extends StatelessWidget {
  const _Star({required this.star, required this.filled, required this.onTap});

  final int star;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: filled ? 'Your rating: $star of 5' : 'Rate $star of 5',
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: 22,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
          child: Icon(
            filled ? Icons.star_rounded : Icons.star_outline_rounded,
            size: 30,
            color: filled ? AppColors.primary : AppColors.muted,
          ),
        ),
      ),
    );
  }
}
