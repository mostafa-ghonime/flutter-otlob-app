import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/data/catalog.dart';
import 'package:otlob_app/design_system/components/focus_ring.dart';
import 'package:otlob_app/design_system/icons/otlob_icon.dart';
import 'package:otlob_app/dev/state_harness.dart';
import 'package:otlob_app/models/restaurant.dart';
import 'package:otlob_app/motion/app_motion.dart';
import 'package:otlob_app/router/router_extensions.dart';
import 'package:otlob_app/routes.dart';
import 'package:otlob_app/state/favourites_providers.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/widgets/empty_state.dart';
import 'package:otlob_app/widgets/error_retry.dart';
import 'package:otlob_app/widgets/fade_slide_in.dart';
import 'package:otlob_app/widgets/filter_pill_bar.dart';
import 'package:otlob_app/widgets/loading_list.dart';
import 'package:otlob_app/widgets/restaurant_card.dart';
import 'package:otlob_app/widgets/search_field.dart';

class RestaurantsScreen extends ConsumerStatefulWidget {
  const RestaurantsScreen({super.key});

  @override
  ConsumerState<RestaurantsScreen> createState() => _RestaurantsScreenState();
}

class _RestaurantsScreenState extends ConsumerState<RestaurantsScreen> {
  static const List<String> _filters = <String>[
    'All',
    'Open Now',
    'Fast Delivery',
    'Offers',
  ];


  int _filterIndex = 0;
  String _query = '';
  _LoadState _state = _LoadState.loading;

  @override
  void initState() {
    super.initState();
    final forced = forcedState('restaurants');
    if (forced == 'noresults') {
      _query = 'saffron tonic';
    }
    if (forced == 'error') {
      _state = _LoadState.failed;
      return;
    }
    if (forced == 'loading') {
      return;
    }
    _load();
  }

  void _load() {
    setState(() => _state = _LoadState.loading);
    unawaited(
      Future<void>.delayed(const Duration(milliseconds: 500)).then((_) {
        if (mounted) {
          setState(() => _state = _LoadState.ready);
        }
      }),
    );
  }

  List<Restaurant> get _results {
    final query = _query.trim().toLowerCase();
    return Catalog.restaurants
        .where((restaurant) {
          final matchesQuery =
              query.isEmpty ||
              restaurant.name.toLowerCase().contains(query) ||
              restaurant.tags.any((tag) => tag.toLowerCase().contains(query));
          final matchesFilter = switch (_filterIndex) {
            1 => restaurant.isOpen,
            2 => restaurant.hasFastDelivery,
            3 => restaurant.promo != null,
            _ => true,
          };
          return matchesQuery && matchesFilter;
        })
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      appBar: AppBar(
        titleSpacing: 0,
        centerTitle: false,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: FocusRing(
            onTap: () => context.popIfPossible(),
            child: Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                // The frame fills the back disc grey with no border. Sampled
                // #EFEFEF off the crop. Row 139.
                color: AppColors.surfaceSoft,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.arrow_back_rounded,
                size: 20,
                color: AppColors.ink,
              ),
            ),
          ),
        ),
        title: Padding(
          // The frame leaves a gap between the back disc and the title block;
          // the title was starting flush against it. Row 139.
          padding: const EdgeInsets.only(left: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                'Discover Near You',
                style: AppTextStyles.meta.copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  // The frame's eyebrow is grey, not the muted blue it used to
                  // carry. Sampled #6E7075 off the crop. Row 139.
                  color: const Color(0xFF6E7075),
                  letterSpacing: 0.2,
                ),
              ),
              Text(
                'Restaurants',
                style: AppTextStyles.screenTitle.copyWith(fontSize: 20),
              ),
            ],
          ),
        ),
        actions: <Widget>[
          _RoundHeaderButton(
            kind: IconKind.location,
            tooltip: 'Map',
            onTap: () => setState(() => _query = ''),
          ),
          const SizedBox(width: 10),
          _RoundHeaderButton(
            kind: IconKind.filter,
            tooltip: 'Filters',
            dot: true,
            onTap: () => setState(() => _filterIndex = 0),
          ),
          const SizedBox(width: 20),
        ],
      ),
      body: switch (_state) {
        _LoadState.loading => const LoadingList(itemCount: 3),
        _LoadState.failed => ErrorRetry(
          message: 'We could not load the restaurants near you.',
          onRetry: _load,
        ),
        _LoadState.ready => _buildList(),
      },
    );
  }

  Widget _buildList() {
    final results = _results;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 26),
      children: <Widget>[
        SearchField(
          // The restaurants frame draws the field as a full pill with no
          // stroke. Row 140.
          radius: 23.5,
          showBorder: false,
          hint: 'Search restaurants or dishes',
          showMic: true,
          showFilter: false,
          onChanged: (value) => setState(() => _query = value),
        ),
        const SizedBox(height: 14),
        FilterPillBar(
          options: _filters,
          selectedIndex: _filterIndex,
          scrollable: true,
          onSelected: (index) => setState(() => _filterIndex = index),
        ),
        const SizedBox(height: 18),
        Row(
          children: <Widget>[
            // Both ends are flexible and both truncate: at 390 points the
            // count and the sort label together are wider than the row, and a
            // fixed pair overflowed by up to 87 pixels.
            Flexible(
              child: Text(
                // The count follows the list: no results, no spots. Row 149.
                '${results.length} ${results.length == 1 ? 'CURATED SPOT' : 'CURATED SPOTS'}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.label.copyWith(color: AppColors.mutedBlue),
              ),
            ),
            const Spacer(),
            Flexible(
              child: Text(
                'Sort by: Recommended',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.meta.copyWith(
                  color: AppColors.inkSoft,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 18,
              color: AppColors.inkSoft,
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (results.isEmpty)
          EmptyState(
            title: 'No restaurants match',
            message: 'Try another filter, or search for a different kitchen.',
            actionLabel: 'Reset filters',
            onAction: () => setState(() {
              _filterIndex = 0;
              _query = '';
            }),
          )
        else
          for (int i = 0; i < results.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              // Rows arrive on the app's 55ms step, capped at eight. Row 159.
              child: FadeSlideIn(
                delay: AppMotion.staggerAt(i),
                child: RestaurantCard(
                  restaurant: results[i],
                  isFavourite: ref
                      .watch(favouritesProvider)
                      .isFavouriteRestaurant(results[i].id),
                  onFavourite: () => ref
                      .read(favouritesProvider)
                      .toggleRestaurant(results[i].id),
                  onTap: () =>
                      context.push(AppRoutes.restaurantPath(results[i].id)),
                ),
              ),
            ),
      ],
    );
  }
}

enum _LoadState { loading, ready, failed }

/// The two round buttons the restaurant frame puts in the header.
class _RoundHeaderButton extends StatelessWidget {
  const _RoundHeaderButton({
    required this.kind,
    required this.tooltip,
    required this.onTap,
    this.dot = false,
  });

  final IconKind kind;
  final String tooltip;
  final VoidCallback onTap;
  final bool dot;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: tooltip,
      child: FocusRing(
        onTap: onTap,
        child: Container(
          width: 42,
          height: 42,
          decoration: const BoxDecoration(
            // The frame draws these circles white with no border. Row 139.
            color: AppColors.surface,
            shape: BoxShape.circle,
          ),
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              OtlobIcon(kind: kind, size: 20, color: AppColors.ink),
              if (dot)
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      // The frame's dot is dark red, not the app's coral.
                      // Sampled #B52603 off the header crop. Row 175.
                      color: Color(0xFFB52603),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
