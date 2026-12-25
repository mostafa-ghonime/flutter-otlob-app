import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/core/clock.dart';
import 'package:otlob_app/core/opening_hours.dart';
import 'package:otlob_app/data/api/catalog_mapping.dart';
import 'package:otlob_app/data/api/error_copy.dart';
import 'package:otlob_app/design_system/components/focus_ring.dart';
import 'package:otlob_app/design_system/icons/otlob_icon.dart';
import 'package:otlob_app/design_system/tokens/colors.dart';
import 'package:otlob_app/dev/state_harness.dart';
import 'package:otlob_app/models/restaurant.dart';
import 'package:otlob_app/motion/app_motion.dart';
import 'package:otlob_app/router/router_extensions.dart';
import 'package:otlob_app/routes.dart';
import 'package:otlob_app/state/catalog_providers.dart';
import 'package:otlob_app/state/favourites_providers.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/widgets/empty_state.dart';
import 'package:otlob_app/widgets/error_retry.dart';
import 'package:otlob_app/widgets/fade_slide_in.dart';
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
  /// The three filters this screen used to offer - open now, fast delivery,
  /// offers - needed opening hours, a delivery time and a promo. The API sends
  /// none of the three, so they are gone rather than left as controls that
  /// cannot answer.
  int _filterIndex = 0;
  String _query = '';
  final TextEditingController _searchController = TextEditingController();

  /// Whether the list has had its entrance. The skeleton holds the page until
  /// it has, so no frame carries the count and the sort over an empty list.
  bool _entered = false;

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
    // The forced error and loading states belong to the design harness, and
    // the real ones now come from the request itself.
  }


  List<Restaurant> _resultsFrom(List<Restaurant> source) {
    final query = _query.trim().toLowerCase();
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
    return List<Restaurant>.unmodifiable(matches);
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
      // The list is the API's, so the screen's own loading and failure states
      // are the request's: a skeleton while it answers, and a sentence that
      // says which failure it was, with a retry.
      body: ref.watch(brandsProvider).when(
        loading: () => const LoadingList(itemCount: 3),
        error: (error, _) => ErrorRetry(
          subject: 'Near you',
          message: errorSentence(error, subject: 'The restaurant list'),
          onRetry: () => ref.invalidate(brandsProvider),
        ),
        data: (brands) => _buildList(
          brands.map(CatalogMapping.restaurantFromBrand).toList(growable: false),
        ),
      ),
    );
  }

  Widget _buildList(List<Restaurant> source) {
    final results = _resultsFrom(source);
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
        const SizedBox(height: 18),
        // The count, and nothing beside it. This list has one order - the
        // shop's own - so a control offering a choice of orders would be
        // offering choices the screen does not make. The sorts live where the
        // API honours them: the brand menu and the explore results.
        Text(
          // The count follows the list: no results, no spots. Row 149.
          // The list is the shop's brands, in the shop's order. "Curated"
          // would be a claim about how they were chosen, and nothing here
          // chose them.
          '${results.length} ${results.length == 1 ? 'PLACE' : 'PLACES'}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.label.copyWith(color: AppColors.mutedBlue),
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
                  // The id is the shop's and the list is the device's: the
                  // heart saves it, and the favourites screen looks it up at
                  // the shop when it opens.
                  isFavourite: ref
                      .watch(favouritesProvider)
                      .isFavouriteRestaurant(results[i].id),
                  onFavourite: () => ref
                      .read(favouritesProvider)
                      .toggleRestaurant(results[i].id),
                  // The heart stays drawn, and stores nothing. These are the
                  // shop's brands, and the Favourites screen can only list ids
                  // it can resolve from the catalogue that ships in the app -
                  // which no longer holds them. Until it can, a heart here
                  // filled itself and bumped the Saved count while the list
                  // stayed empty, so the save it offered was one it could not
                  // keep.
                  // A brand opens its own menu at the shop. There is no other
                  // page for it: the app draws no restaurant the shop does not
                  // have, and the shop's word for a brand is its menu.
                  onTap: () {
                    final id = int.tryParse(results[i].id);
                    if (id != null) context.go(AppRoutes.restaurantPath('$id'));
                  },
                ),
              ),
            ),
      ],
        ),
      ],
    );
  }
}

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
