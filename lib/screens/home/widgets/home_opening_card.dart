import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/components/focus_ring.dart';
import 'package:otlob_app/design_system/design_system.dart';
import 'package:otlob_app/models/product.dart';
import 'package:otlob_app/state/home_suggestion.dart';
import 'package:otlob_app/theme/app_text_styles.dart';

/// The one thing the home screen opens with: a dish, and the reason it is being
/// offered. The reason is never typed here, it arrives with the suggestion.
class HomeOpeningCard extends StatelessWidget {
  const HomeOpeningCard({
    required this.product,
    required this.suggestion,
    required this.onOrder,
    required this.onChange,
    super.key,
  });

  final Product product;
  final HomeSuggestion suggestion;
  final VoidCallback onOrder;
  final VoidCallback onChange;

  // The chip names the part of the day the card is about, because that is
  // what the card is counted from: a habit is counted inside mornings, so the
  // chip says "Your morning order" and not "Your Thursday".
  String get _label => switch (suggestion) {
    DayPartHabit(:final part) => 'Your ${part.label} order',
    LastOrdered() => 'Your last order',
    NoSuggestion() => '',
  };

  String get _reason => switch (suggestion) {
    DayPartHabit(:final reason) => reason,
    LastOrdered(:final reason) => reason,
    NoSuggestion() => '',
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 18),
      decoration: BoxDecoration(
        color: OtlobColors.ink,
        borderRadius: BorderRadius.circular(OtlobRadius.sheet),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // Both lines wrap rather than cut: at 320 points with the text
          // doubled, half the row was not enough for "Your last order" and the
          // card said "Your la".
          Wrap(
            spacing: 10,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: OtlobColors.brand,
                    borderRadius: BorderRadius.circular(OtlobRadius.pill),
                  ),
                  child: Text(
                    _label,
                    maxLines: 1,
                    style: AppTextStyles.meta.copyWith(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: OtlobColors.ink,
                    ),
                  ),
                ),
              Text(
                _reason,
                maxLines: 2,
                style: AppTextStyles.meta.copyWith(
                  fontSize: 10.5,
                  color: OtlobColors.cream.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            product.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.display.copyWith(
              fontSize: 30,
              color: OtlobColors.cream,
              height: 1.08,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'From ${product.brand} · ${product.price.toStringAsFixed(0)} EGP',
            style: AppTextStyles.body.copyWith(
              color: OtlobColors.cream.withValues(alpha: 0.66),
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 14,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              FocusRing(
                  onTap: onOrder,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: OtlobColors.brand,
                      borderRadius: BorderRadius.circular(OtlobRadius.pill),
                    ),
                    child: Text(
                      'Order it again',
                      maxLines: 1,
                      style: AppTextStyles.meta.copyWith(
                        fontWeight: FontWeight.w700,
                        color: OtlobColors.ink,
                      ),
                    ),
                  ),
              ),
              GestureDetector(
                onTap: onChange,
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  // A quiet control, not a caption: full cream, and underlined
                  // so it reads as something a finger can press.
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'Change it',
                    style: AppTextStyles.meta.copyWith(
                      color: OtlobColors.cream,
                      decoration: TextDecoration.underline,
                      decorationColor: OtlobColors.cream.withValues(alpha: 0.5),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

String _weekdayName(int weekday) => const <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
][weekday - 1];
