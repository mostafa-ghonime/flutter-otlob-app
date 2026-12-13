import 'package:flutter/material.dart';

import '../../dev/state_harness.dart';
import '../../data/catalog.dart';
import '../../motion/app_motion.dart';
import '../../widgets/fade_slide_in.dart';
import '../../models/restaurant.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_retry.dart';
import '../../widgets/filter_pill_bar.dart';
import '../../widgets/loading_list.dart';
import '../../widgets/restaurant_card.dart';
import '../../widgets/search_field.dart';
import '../restaurant/restaurant_details_screen.dart';
import '../../routes.dart';

class RestaurantsScreen extends StatefulWidget {
  const RestaurantsScreen({super.key});

  @override
  State<RestaurantsScreen> createState() => _RestaurantsScreenState();
}

class _RestaurantsScreenState extends State<RestaurantsScreen> {
  static const List<String> _filters = <String>[
    'All',
    'Open Now',
    'Fast Delivery',
    'Offers',
  ];

  final Set<String> _favourites = <String>{};
  int _filterIndex = 0;
  String _query = '';
  _LoadState _state = _LoadState.loading;

  @override
  void initState() {
    super.initState();
    final String? forced = forcedState('restaurants');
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
    Future<void>.delayed(const Duration(milliseconds: 500)).then((_) {
      if (mounted) {
        setState(() => _state = _LoadState.ready);
      }
    });
  }

  List<Restaurant> get _results {
    final String query = _query.trim().toLowerCase();
    return Catalog.restaurants
        .where((Restaurant restaurant) {
          final bool matchesQuery =
              query.isEmpty ||
              restaurant.name.toLowerCase().contains(query) ||
              restaurant.tags.any(
                (String tag) => tag.toLowerCase().contains(query),
              );
          final bool matchesFilter = switch (_filterIndex) {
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
          child: GestureDetector(
            onTap: () => Navigator.of(context).maybePop(),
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
            icon: Icons.map_outlined,
            tooltip: 'Map',
            onTap: () => setState(() => _query = ''),
          ),
          const SizedBox(width: 10),
          _RoundHeaderButton(
            icon: Icons.tune_rounded,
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
    final List<Restaurant> results = _results;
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
          onChanged: (String value) => setState(() => _query = value),
        ),
        const SizedBox(height: 14),
        FilterPillBar(
          options: _filters,
          selectedIndex: _filterIndex,
          scrollable: true,
          onSelected: (int index) => setState(() => _filterIndex = index),
        ),
        const SizedBox(height: 18),
        Row(
          children: <Widget>[
            Text(
              // The count follows the list: no results, no spots. Row 149.
              '${results.length} ${results.length == 1 ? 'CURATED SPOT' : 'CURATED SPOTS'}',
              style: AppTextStyles.label.copyWith(color: AppColors.mutedBlue),
            ),
            const Spacer(),
            Text(
              'Sort by: Recommended',
              style: AppTextStyles.meta.copyWith(
                color: AppColors.inkSoft,
                fontWeight: FontWeight.w500,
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
            icon: Icons.storefront_outlined,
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
                  isFavourite: _favourites.contains(results[i].id),
                  onFavourite: () => setState(() {
                    if (!_favourites.remove(results[i].id)) {
                      _favourites.add(results[i].id);
                    }
                  }),
                  onTap: () => Navigator.of(context).push(
                    fadeThroughRoute<void>(
                      builder: (BuildContext context) =>
                          RestaurantDetailsScreen(restaurant: results[i]),
                    ),
                  ),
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
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.dot = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool dot;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: tooltip,
      child: GestureDetector(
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
              Icon(icon, size: 20, color: AppColors.ink),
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
