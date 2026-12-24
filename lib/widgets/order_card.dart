import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/design_system.dart';
import 'package:otlob_app/models/order.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/utils/currency.dart';
import 'package:otlob_app/widgets/press_scale.dart';
import 'package:otlob_app/widgets/product_thumb.dart';
import 'package:otlob_app/widgets/status_chip.dart';

/// One order in the history.
///
/// The card answers the finger, the keyboard and the mouse: it scales under a
/// press, and it draws the same coral ring every other focusable surface in
/// the app draws. Under the header it carries the route the order is on, so
/// the state is a line rather than a word.
class OrderCard extends StatefulWidget {
  const OrderCard({required this.order, this.onTap, super.key});

  final Order order;
  final VoidCallback? onTap;

  @override
  State<OrderCard> createState() => _OrderCardState();
}

class _OrderCardState extends State<OrderCard> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    return FocusableActionDetector(
      onShowFocusHighlight: (value) => setState(() => _focused = value),
      mouseCursor: SystemMouseCursors.click,
      child: PressScale(
        onTap: widget.onTap,
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(OtlobRadius.card),
            border: Border.all(color: AppColors.line),
            boxShadow: OtlobFocus.shadows(focused: _focused),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Text(
                    'Order ${order.number}',
                    style: AppTextStyles.cardTitle.copyWith(fontSize: 15),
                  ),
                  const Spacer(),
                  StatusChip(status: order.status),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                formatDate(order.placedAt),
                style: AppTextStyles.meta.copyWith(fontSize: 12),
              ),
              if (order.status != OrderStatus.cancelled) ...<Widget>[
                const SizedBox(height: 18),
                _OrderTrack(status: order.status),
              ],
              if (order.photos.isNotEmpty) ...<Widget>[
                const SizedBox(height: 17),
                Row(
                  children: <Widget>[
                    for (var i = 0; i < order.photos.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: _Thumb(
                          photo: order.photos[i],
                          // The photographs stand for the order, and there are
                          // fewer of them than there are items once a quantity
                          // goes above one. The last one says how many more, so
                          // the count on the card is accounted for.
                          more: i == order.photos.length - 1
                              ? order.itemCount - order.photos.length
                              : 0,
                        ),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 20),
              Container(height: 1, color: AppColors.line),
              const SizedBox(height: 18),
              Row(
                children: <Widget>[
                  // Two lines, not one: on one line the dish and the store
                  // fought for the same room and at 320 the dish was cut
                  // mid-name ("Spaghetti P..."). The dish gets the width and
                  // the store sits under it.
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          order.dishesLine,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.meta.copyWith(
                            fontSize: 12,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          order.vendor,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.meta.copyWith(fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    formatEgp(order.total),
                    style: AppTextStyles.price.copyWith(fontSize: 15),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({required this.photo, required this.more});

  final String photo;
  final int more;

  @override
  Widget build(BuildContext context) {
    final thumb = ProductThumb(
      icon: Icons.restaurant_rounded,
      tint: 0,
      imageAsset: photo,
      size: 50,
      radius: 12,
    );
    if (more <= 0) {
      return thumb;
    }
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        thumb,
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.ink.withValues(alpha: 0.56),
              borderRadius: BorderRadius.circular(OtlobRadius.chip),
            ),
            child: Center(
              child: Text(
                '+$more',
                style: AppTextStyles.meta.copyWith(
                  color: AppColors.surface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Where the order is, drawn as a line rather than said as a word.
///
/// Three stops, the same three the order actually passes through. The stop it
/// has reached is coral, the ones ahead of it are the hairline, so the state
/// reads at a glance and without reading.
class _OrderTrack extends StatelessWidget {
  const _OrderTrack({required this.status});

  final OrderStatus status;

  static const List<String> _stops = <String>[
    'Placed',
    'Preparing',
    'Delivered',
  ];

  @override
  Widget build(BuildContext context) {
    final reached = switch (status) {
      OrderStatus.placed => 0,
      OrderStatus.processing => 1,
      OrderStatus.delivered => 2,
      OrderStatus.cancelled => 0,
    };
    return Row(
      children: <Widget>[
        for (int i = 0; i < _stops.length; i++) ...<Widget>[
          if (i > 0)
            Expanded(
              child: Container(
                height: 2,
                margin: const EdgeInsets.only(bottom: 18),
                color: i <= reached ? AppColors.primary : AppColors.line,
              ),
            ),
          _Stop(label: _stops[i], reached: i <= reached),
        ],
      ],
    );
  }
}

class _Stop extends StatelessWidget {
  const _Stop({required this.label, required this.reached});

  final String label;
  final bool reached;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        AnimatedContainer(
          duration: OtlobMotion.of(context, OtlobMotion.base),
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: reached ? AppColors.primary : AppColors.surface,
            shape: BoxShape.circle,
            border: Border.all(
              color: reached ? AppColors.primary : AppColors.line,
              width: 2,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: AppTextStyles.meta.copyWith(
            fontSize: 10,
            color: reached ? AppColors.ink : AppColors.muted,
          ),
        ),
      ],
    );
  }
}
