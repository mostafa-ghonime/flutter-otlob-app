import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/core/clock.dart';
import 'package:otlob_app/core/opening_hours.dart';
import 'package:otlob_app/data/catalog.dart';
import 'package:otlob_app/design_system/components/focus_ring.dart';
import 'package:otlob_app/design_system/icons/otlob_icon.dart';
import 'package:otlob_app/design_system/tokens/colors.dart';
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
import 'package:otlob_app/widgets/nav_marks.dart';
import 'package:otlob_app/widgets/restaurant_card.dart';
import 'package:otlob_app/widgets/search_field.dart';
import 'package:otlob_app/widgets/shimmer.dart';

/// The four ways the list can be ordered. The row prints the mode's own name
/// and nothing else, so the label never has to be cut to fit.
enum RestaurantSort {
  recommended('Recommended'),
  topRated('Top rated'),
  fastest('Fastest'),
  nearest('Nearest');

  const RestaurantSort(this.label);

  final String label;
}

class RestaurantsScreen extends ConsumerStatefulWidget {
  const RestaurantsScreen({this.cuisineId, super.key});

  /// The cuisine a home chip opened, or null when the list is every kitchen.
  final String? cuisineId;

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
  RestaurantSort _sort = RestaurantSort.recommended;
  String _query = '';
  final TextEditingController _searchController = TextEditingController();
  // The catalog is local, so the list is ready the moment the screen opens.
  // The skeleton stays reachable through the forced state so the design's
  // loading row can still be reviewed, but a person who taps a cuisine does
  // not watch a list they could already be reading build itself from nothing.
  _LoadState _state = _LoadState.ready;

  /// Whether the list has had its entrance. The skeleton holds the page until
  /// it has, so no frame carries the count and the sort over an empty list.
  bool _entered = false;

  @override
  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(AppMotion.base + AppMotion.staggerAt(2), () {
      if (mounted) {
        setState(() => _entered = true);
      }
    });
    final forced = forcedState('restaurants');
    if (forced == 'noresults') {
      _query = 'saffron tonic';
      _searchController.text = _query;
    }
    if (forced == 'error') {
      _state = _LoadState.failed;
      return;
    }
    if (forced == 'loading') {
      _state = _LoadState.loading;
      return;
    }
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
    final cuisine = widget.cuisineId;
    final source = cuisine == null
        ? Catalog.restaurants
        : Catalog.restaurantsForCuisine(cuisine);
    final matches = source
        .where((restaurant) {
          final matchesQuery =
              query.isEmpty ||
              restaurant.name.toLowerCase().contains(query) ||
              restaurant.tags.any((tag) => tag.toLowerCase().contains(query));
          final matchesFilter = switch (_filterIndex) {
            1 => openingStatusAt(restaurant, ref.watch(clockProvider)()).isOpen,
            2 => restaurant.hasFastDelivery,
            3 => restaurant.promo != null,
            _ => true,
          };
          return matchesQuery && matchesFilter;
        })
        .toList(growable: true);
    switch (_sort) {
      case RestaurantSort.recommended:
        break;
      case RestaurantSort.topRated:
        matches.sort((a, b) => b.rating.compareTo(a.rating));
      case RestaurantSort.fastest:
        matches.sort(
          (a, b) =>
              _minutes(a.deliveryTime).compareTo(_minutes(b.deliveryTime)),
        );
      case RestaurantSort.nearest:
        matches.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    }
    return List<Restaurant>.unmodifiable(matches);
  }

  /// The lower bound of a delivery window, in minutes, so "20–30 min" orders
  /// ahead of "35–45 min" without reading the label.
  static int _minutes(String window) {
    final digits = RegExp(r'\d+').firstMatch(window)?.group(0);
    return digits == null ? 1 << 20 : int.parse(digits);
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
                widget.cuisineId == null
                    ? 'Restaurants'
                    : Catalog.cuisineName(widget.cuisineId!),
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
          subject: 'Near you',
          message: 'We could not load the restaurants near you.',
          onRetry: _load,
        ),
        _LoadState.ready => _buildList(),
      },
    );
  }

  Widget _buildList() {
    final results = _results;
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        if (!_entered && results.isNotEmpty) const _RowsSkeleton(),
        ListView(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 26),
      children: <Widget>[
        SearchField(
          // The restaurants frame draws the field as a full pill with no
          // stroke. Row 140.
          controller: _searchController,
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
        // At the default text size the count and the sort control share one
        // line; at 2.0x on a 320 point screen they cannot, so the control
        // moves under the count rather than cutting the mode's name or
        // overflowing the row.
        Builder(
          builder: (context) {
            final count = Text(
              // The count follows the list: no results, no spots. Row 149.
              '${results.length} ${results.length == 1 ? 'CURATED SPOT' : 'CURATED SPOTS'}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.label.copyWith(color: AppColors.mutedBlue),
            );
            final wide = MediaQuery.textScalerOf(context).scale(14) > 20;
            final sort = PopupMenuButton<RestaurantSort>(
              initialValue: _sort,
              tooltip: 'Sort the list',
              // No inner padding: the label and the chevron are the whole
              // control, and 16 points of padding is what pushed it 4.8 over
              // the row at 2.0x text on a 320 point screen.
              padding: EdgeInsets.zero,
              onSelected: (value) => setState(() => _sort = value),
              itemBuilder: (context) => <PopupMenuEntry<RestaurantSort>>[
                for (final mode in RestaurantSort.values)
                  PopupMenuItem<RestaurantSort>(
                    value: mode,
                    child: Text(mode.label),
                  ),
              ],
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  // The label is the mode's own name, sized to its content and
                  // never shortened: it is the one thing on this row that says
                  // what the list is ordered by.
                  Text(
                    _sort.label,
                    maxLines: 1,
                    softWrap: false,
                    style: AppTextStyles.meta.copyWith(
                      color: AppColors.inkSoft,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  // At 2.0x text the chevron is the 18 points that do not
                  // fit; the label alone still opens the menu.
                  if (!wide)
                    const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 18,
                      color: AppColors.inkSoft,
                    ),
                ],
              ),
            );
            if (wide) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[count, const SizedBox(height: 4), sort],
              );
            }
            return Row(
              children: <Widget>[
                Expanded(child: count),
                const SizedBox(width: 8),
                sort,
              ],
            );
          },
        ),
        const SizedBox(height: 12),
        if (results.isEmpty)
          Builder(builder: (context) {
            // The action has to undo whatever emptied the screen. It used to
            // read "Reset filters" even when no filter was on and the search
            // term was the whole cause, so pressing it changed nothing and the
            // screen still said nothing matched.
            final search = _query.trim();
            final filtering = _filterIndex != 0;
            final String label;
            final String message;
            if (search.isNotEmpty && !filtering) {
              label = 'Clear search';
              message =
                  'Nothing matches "$search". Try a different dish or kitchen.';
            } else if (search.isEmpty && filtering) {
              label = 'Reset filters';
              message =
                  'No restaurants fit this filter right now. Try another one.';
            } else if (search.isNotEmpty && filtering) {
              label = 'Clear search and filters';
              message = 'Nothing matches "$search" with this filter on.';
            } else {
              label = 'Refresh';
              message = 'We could not find any restaurants near you right now.';
            }
            return EmptyState(
              eyebrow: 'Nearby',
              mark: NavMarkKind.search,
              tint: AppColors.tintBlue,
              title: 'No restaurants match',
              message: message,
              actionLabel: label,
              onAction: () => setState(() {
                if (search.isNotEmpty) {
                  _query = '';
                  _searchController.clear();
                }
                if (filtering) _filterIndex = 0;
              }),
            );
          })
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
                      context.go(AppRoutes.restaurantInListPath(results[i].id)),
                ),
              ),
            ),
      ],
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
              OtlobIcon(kind: kind, size: 20),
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
                      color: OtlobColors.brandDeep,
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

/// The list before the list: three card blocks under the header the screen has
/// already painted. It sits behind the rows as they rise, so the page is never
/// a count and a sort control over nothing.
class _RowsSkeleton extends StatelessWidget {
  const _RowsSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 150, 20, 26),
      physics: const NeverScrollableScrollPhysics(),
      children: <Widget>[
        for (var i = 0; i < 3; i++)
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: ShimmerBox(height: 300),
          ),
      ],
    );
  }
}
