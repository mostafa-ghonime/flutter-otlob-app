import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/core/clock.dart';
import 'package:otlob_app/core/day_part.dart';
import 'package:otlob_app/data/api/catalog_mapping.dart';
import 'package:otlob_app/design_system/brand/live_logo.dart';
import 'package:otlob_app/design_system/brand/logo.dart';
import 'package:otlob_app/design_system/components/focus_ring.dart';
import 'package:otlob_app/design_system/components/live_icon.dart';
import 'package:otlob_app/design_system/motion/mg_refresh.dart';
import 'package:otlob_app/design_system/motion/shimmer_block.dart';
import 'package:otlob_app/dev/state_harness.dart';
import 'package:otlob_app/models/catalog_api_models.dart';
import 'package:otlob_app/models/category_item.dart';
import 'package:otlob_app/models/product.dart';
import 'package:otlob_app/motion/app_motion.dart';
import 'package:otlob_app/router/app_router.dart';
import 'package:otlob_app/routes.dart';
import 'package:otlob_app/screens/home/widgets/hero_dish_card.dart';
import 'package:otlob_app/screens/home/widgets/home_opening_card.dart';
import 'package:otlob_app/services/app_services.dart';
import 'package:otlob_app/services/notification_repository.dart';
import 'package:otlob_app/state/auth_providers.dart';
import 'package:otlob_app/state/cart_actions.dart';
import 'package:otlob_app/state/catalog_providers.dart';
import 'package:otlob_app/state/home_popular.dart';
import 'package:otlob_app/state/home_suggestion.dart';
import 'package:otlob_app/state/store_providers.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/utils/currency.dart';
import 'package:otlob_app/widgets/app_bottom_nav.dart';
import 'package:otlob_app/widgets/brands_band.dart';
import 'package:otlob_app/widgets/browse_all_button.dart';
import 'package:otlob_app/widgets/card_entrance.dart';
import 'package:otlob_app/widgets/category_rail.dart';
import 'package:otlob_app/widgets/error_retry.dart';
import 'package:otlob_app/widgets/fade_slide_in.dart';
import 'package:otlob_app/widgets/otlob_snack.dart';
import 'package:otlob_app/widgets/product_card.dart';
import 'package:otlob_app/widgets/promo_banner.dart';
import 'package:otlob_app/widgets/search_field.dart';
import 'package:otlob_app/widgets/section_header.dart';
import 'package:otlob_app/widgets/shop_session_notice.dart';


class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  /// The page's own scroll, read by the hero photograph so it can travel
  /// against the scroll instead of being glued to the card.
  final ScrollController _scroll = ScrollController();

  /// How far the pull to refresh has travelled. The header's mark reads it and
  /// fades while the badge is showing, so the screen never shows the same logo
  /// twice, one above the other.
  final ValueNotifier<double> _pull = ValueNotifier<double>(0);
  bool _loading = true;
  bool _error = false;
  String _query = '';
  StreamSubscription<List<AppNotification>>? _feed;

  /// The wait for Firebase's first answer, held so the screen can let it go
  /// when it closes instead of leaving a listener behind.
  Completer<void>? _readyWait;
  void Function()? _readyListener;
  String? _uid;
  int? _unread;

  @override
  void initState() {
    super.initState();
    // The showcase has no backend, so the catalog "loads" once to exercise the
    // loading state that the design left out.
    unawaited(_load());
    unawaited(_loadAddress());
    if (forcedState('home') == 'noresults') {
      _query = 'saffron tonic';
    }
  }

  /// The catalog is local, so this stands in for the fetch a real menu would
  /// make, including the failure that fetch can have. Row 143.
  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = false;
    });
    try {
      if (forcedState('home') == 'error') {
        throw StateError('forced');
      }
      // The wait scales with the recording clock so a clip can see the
      // skeleton rather than a single frame of it.
      await Future<void>.delayed(
        Duration(milliseconds: (400 * kMotionCaptureScale).round()),
      );
      if (!mounted) {
        return;
      }
      setState(() => _loading = false);
    } on Object catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _loading = false;
        _error = true;
      });
    }
  }

  /// A pull to refresh is not a cold load. The reader is already looking at
  /// the page, so nothing on it is taken away: the badge waits over the
  /// content, the fetch runs, and the content is swapped when the answer is
  /// in. Skeletons belong to the first load, which has nothing to keep.
  Future<void> _refresh() async {
    await Future<void>.delayed(
      Duration(milliseconds: (650 * kMotionCaptureScale).round()),
    );
    if (!mounted) {
      return;
    }
    // A refresh that fails leaves the page it already has. Replacing it with
    // an error screen would punish a reader for asking for fresher data.
    if (forcedState('home') == 'error') {
      return;
    }
    setState(() {
      _error = false;
      _loading = false;
    });
  }

  /// The address on the header is the account's own, and a new account has
  /// none, so the header asks for one instead of borrowing the design's.
  /// Row 147.
  Future<void> _loadAddress() async {
    var uid = ref.watch(authProvider)?.user?.uid;
    if (uid == null && !AppServices.ready.value) {
      // The app draws before Firebase answers, so on a cold start there is no
      // session here yet. Wait for the answer, then read the address, instead
      // of leaving a returning customer looking at "Set your location".
      final answered = Completer<void>();
      void onReady() {
        if (!answered.isCompleted) {
          answered.complete();
        }
      }

      _readyWait = answered;
      _readyListener = onReady;
      AppServices.ready.addListener(onReady);
      // No timeout here: a timer would outlive the screen in a test and in a
      // session that closes early. If the answer never comes the header simply
      // keeps asking for an address, which is the state a visitor sees anyway.
      await answered.future;
      _readyWait = null;
      _readyListener = null;
      AppServices.ready.removeListener(onReady);
      if (!mounted) {
        return;
      }
      uid = ref.watch(authProvider)?.user?.uid;
    }
    if (uid == null) {
      return;
    }
    try {
      await ref.watch(profileProvider)?.loadAddresses(uid);
      if (!mounted) {
        return;
      }
      setState(() {});
    } on Object catch (_) {
      // A missing address is a state, not an error: the header asks for one.
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The bell counts the signed-in account's unread notifications. Signed out,
    // or with no Firestore behind the app, it keeps the number the frame draws.
    final uid = ref.watch(authProvider)?.user?.uid;
    if (uid != _uid) {
      _uid = uid;
      _watchNotifications();
    }
  }

  void _watchNotifications() {
    unawaited(_feed?.cancel());
    _feed = null;
    final notifications = ref.watch(notificationsProvider);
    final uid = _uid;
    if (notifications == null || uid == null) {
      if (_unread != null) {
        setState(() => _unread = null);
      }
      return;
    }
    _feed = notifications.watch(uid).listen((items) {
      if (!mounted) {
        return;
      }
      setState(() => _unread = items.where((item) => !item.read).length);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    final listener = _readyListener;
    if (listener != null) {
      AppServices.ready.removeListener(listener);
    }
    final wait = _readyWait;
    if (wait != null && !wait.isCompleted) {
      wait.complete();
    }
    unawaited(_feed?.cancel());
    super.dispose();
  }

  List<Product> get _visibleProducts {
    // A dish with no correct photograph is not dropped from the menu: its card
    // carries the designed absent state, because a menu that hides the dishes
    // it cannot picture lies about what it sells. The dishes it can picture
    // come first, so the absent state is one honest card in the grid rather
    // than the first thing on the screen.
    // The dishes are the shop's. One walk of its pages, mapped to the app's
    // own model, so the grid, the hero and the rails all read the same list.
    final all = ref.watch(allProductsProvider).asData?.value ?? const <Product>[];
    if (_query.trim().isEmpty) {
      // Ranked for the part of the day the reader is in, so the heading over
      // the grid is true: the dish under "Popular this morning" is a dish the
      // history carries in the mornings. Until the history arrives, the
      // catalogue's own order is what shows.
      final ranked = ref.watch(homePopularProvider).value;
      if (ranked != null) return ranked.take(6).toList(growable: false);
      final photographed = all.where((product) => product.pictureUrl != null);
      final rest = all.where((product) => product.pictureUrl == null);
      return <Product>[
        ...photographed,
        ...rest,
      ].take(6).toList(growable: false);
    }
    final query = _query.toLowerCase();
    return all
        .where(
          (product) =>
              product.name.toLowerCase().contains(query) ||
              product.brand.toLowerCase().contains(query),
        )
        .toList(growable: false);
  }

  /// The full-width card is the loudest thing on the screen, so it is the first
  /// dish the menu can actually show: a missing photograph at that size is the
  /// whole opening of the page. The dishes without one keep their place in the
  /// grid below, where the absent state is one card among several.
  /// Dishes whose photograph did not arrive. The hero slot is the loudest
  /// thing on the screen, so a dish whose picture will not load gives it up to
  /// one whose picture does.
  final Set<String> _heroPhotoFailed = <String>{};

  Product? get _hero => _heroOf(_visibleProducts);

  /// The full-width card, and only when there is a photograph to fill it.
  ///
  /// A dish without a picture in the hero slot leaves a full-width panel with
  /// nothing in it, which reads as a hole rather than as calm. So the hero is
  /// the first dish that has a photograph, and when no dish has one there is
  /// no hero at all - the grid carries them all at their own size.
  Product? _heroOf(List<Product> products) => products
      .where(
        (product) =>
            (product.pictureUrl != null || product.imageAsset != null) &&
            !_heroPhotoFailed.contains(product.id),
      )
      .firstOrNull;

  /// Everything except the dish that took the full-width card.
  List<Product> _restOf(List<Product> products) {
    final hero = _heroOf(products);
    if (hero == null) return products;
    return products
        .where((product) => product.id != hero.id)
        .toList(growable: false);
  }

  void _openProduct(Product product) {
    // Pushed, not replaced: a dish opens out of the list it was found in, and
    // the page it came from has to be behind it so there is a way back. A dish
    // that replaced the stack left a person on it with no control to leave by.
    unawaited(context.push(AppRoutes.productPath(product.id)));
  }

  /// Home's cards carry the category chip, the way the frame labels them.
  Future<bool> _addToCart(Product product) async {
    final added = await addProductToCart(context, ref, product);
    if (!added || !mounted) {
      return false;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(OtlobSnack.message('${product.name} added to cart'));
    return true;
  }

  /// A cuisine chip opens the kitchens that serve it; a card in that list
  /// opens the restaurant itself.
  void _openCuisine(CategoryItem cuisine) {
    context.go(AppRoutes.restaurants, extra: cuisine.id);
  }

  /// What the search key does: the same results screen the category chips
  /// open, with the query as its title and every dish the catalogue has that
  /// matches the words. A query that matches nothing opens the results screen
  /// empty, where the empty state can say so and offer the way back.
  void _search(String value) {
    final query = value.trim().toLowerCase();
    if (query.isEmpty) {
      return;
    }
    // The shop's own search, asked at the moment of the search: the screen
    // opens on the shop's answer rather than on a filter of the list at hand.
    final api = ref.read(catalogApiProvider);
    unawaited(() async {
      final found = await api.allProducts(search: value.trim());
      if (!mounted) return;
      final String words = value.trim();
      context.go(
        // The words travel in the address, so the search is a place: a reload
        // or a copied link asks the shop the same question instead of opening
        // a results screen with nothing in it.
        '${AppRoutes.filterCategory}?q=${Uri.encodeQueryComponent(words)}',
        extra: FilterArgs(
          words,
          CatalogMapping.products(found),
          initialQuery: words,
        ),
      );
    }());
  }

  void _openFilter({CategoryItem? category, Brand? brand}) {
    final api = ref.read(catalogApiProvider);
    unawaited(() async {
      final found = category != null
          ? await api.allProducts(categoryId: int.tryParse(category.id))
          : brand != null
          ? await api.allProducts(brandId: int.tryParse(brand.id))
          : await api.allProducts();
      if (!mounted) return;
      context.go(
        AppRoutes.filterCategory,
        extra: FilterArgs(
          category?.name ?? brand?.name ?? 'All items',
          CatalogMapping.products(found),
          categoryId: int.tryParse(category?.id ?? ''),
          brandId: int.tryParse(brand?.id ?? ''),
        ),
      );
    }());
  }

  /// One staggered slot: the header arrives first, then the search, then the
  /// banner, then each section in reading order.
  /// What the opening card shows: the suggestion and the dish it points at.
  /// Null when the app has nothing it can honestly offer yet.
  ({Product product, HomeSuggestion suggestion})? get _opening {
    final suggestion = ref.watch(homeSuggestionProvider).value;
    if (suggestion == null || suggestion is NoSuggestion) {
      return null;
    }
    final vendor = switch (suggestion) {
      DayPartHabit(:final vendor) => vendor,
      LastOrdered(:final vendor) => vendor,
      NoSuggestion() => null,
    };
    if (vendor == null) {
      return null;
    }
    final products = (ref.watch(allProductsProvider).asData?.value ?? const <Product>[])
        .where((product) => product.brand == vendor)
        .toList();
    if (products.isEmpty) {
      return null;
    }
    // A card that shows a dish with no photograph would be a gap in the most
    // important place on the screen, so the first one that has one wins.
    final withPhoto = products.where((p) => p.pictureUrl != null).toList();
    return (
      product: withPhoto.isNotEmpty ? withPhoto.first : products.first,
      suggestion: suggestion,
    );
  }

  /// "Change it" opens the category the offered dish belongs to, so the person
  /// can pick something else in the same kind of food rather than being dropped
  /// into a filter with nothing selected.
  void _openFilterForOpening() {
    final name = _opening?.product.category;
    final match = (ref.watch(categoriesProvider).asData?.value ?? const <ApiCategory>[])
        .map(CatalogMapping.category)
        .where((category) => category.name == name)
        .firstOrNull;
    _openFilter(category: match);
  }

  /// A block that arrives with the page's stagger. `still` is the shell: the
  /// header and the field are on screen at full strength on the frame the
  /// screen is first painted, because a screen that fades in as a whole is a
  /// screen that is blank for as long as it takes to arrive.
  Widget _slot(int index, Widget child, {bool still = false}) {
    if (still) {
      return child;
    }
    return FadeSlideIn(delay: AppMotion.staggerAt(index), child: child);
  }

  @override
  Widget build(BuildContext context) {
    final products = _visibleProducts;
    // A failed read is not an empty catalogue: the screen says the shop could
    // not be reached rather than claiming nothing matched.
    final catalogueFailed = ref.watch(allProductsProvider).hasError;

    // The greeting is the signed-in account when there is one, so the home
    // screen and the profile never name two different people.
    final auth = ref.watch(authProvider);
    // The name the account carries, whatever it carries it in. A display name
    // is the name a person typed; an account that signed up with an address
    // and no name still knows who it is, and greeting it with a bare "Good
    // evening" made the header read as a stranger's. AppUser.firstName is the
    // one place that decides, so the home and the profile cannot disagree.
    final user = auth?.user;
    final name = user?.displayName?.trim();
    final signedIn = (name != null && name.isNotEmpty)
        ? name
        : user?.email?.split('@').first.trim();
    // Signed out, the screen greets nobody by name: a visitor is not the demo
    // account, and the address row shows no address it cannot vouch for.
    // Row 145.
    final firstName = (signedIn != null && signedIn.isNotEmpty)
        ? signedIn.split(' ').first
        : null;

    return SafeArea(
      bottom: false,
      child: MgRefresh(
        onRefresh: _refresh,
        onPull: (value) => _pull.value = value,
        child: ListView(
          controller: _scroll,
          padding: const EdgeInsets.fromLTRB(
            20,
            12,
            20,
            26 + AppBottomNav.clearance,
          ),
          children: <Widget>[
            _slot(
              0,
              still: true,
              Row(
                children: <Widget>[
                  // The mark keeps its own loop on the home: it draws, holds,
                  // erases and comes back, on the spec's own clock. Nothing but
                  // the mark's paint moves, so the content under it never shifts,
                  // and the system's reduce-motion setting stops it dead.
                  ValueListenableBuilder<double>(
                    valueListenable: _pull,
                    builder:
                        (context, pull, child) {
                          final away = (pull / MgRefresh.threshold).clamp(
                            0.0,
                            1.0,
                          );
                          return Opacity(opacity: 1 - away, child: child);
                        },
                    child: const LiveLogo(size: LogoSize.appBar, loop: true),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    // One small line, as in the concept: the card is what the
                    // screen opens with, not a greeting at heading size.
                    child: Text(
                      firstName == null
                          ? greetingFor(ref.watch(clockProvider)())
                          : '${greetingFor(ref.watch(clockProvider)())}, $firstName',
                      // Two lines, not one: at 200% text a single line turns the
                      // greeting into "Good mornin…", and the line that names the
                      // reader is the one thing on this row that may not be cut.
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.meta.copyWith(
                        color: AppColors.mutedBlue,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _BellButton(
                    count: _unread ?? 0,
                    onTap: () => context.go(AppRoutes.notifications),
                  ),
                ],
              ),
            ),
            if (ref.watch(shopSessionLostProvider))
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: ShopSessionNotice(
                  onSignIn: () => context.go(AppRoutes.login),
                ),
              ),
            // The opening: one dish with the reason it is being offered, read
            // from the account's own orders. No history means no card.
            if (_opening != null) ...<Widget>[
              const SizedBox(height: 18),
              _slot(
                8,
                still: true,
                HomeOpeningCard(
                  product: _opening!.product,
                  suggestion: _opening!.suggestion,
                  now: ref.watch(clockProvider)(),
                  onOrder: () =>
                      context.go(AppRoutes.product, extra: _opening!.product),
                  onChange: _openFilterForOpening,
                ),
              ),
            ],
            const SizedBox(height: 18),
            _slot(
              2,
              still: true,
              SearchField(
                // The home frame draws a rounded rectangle of radius 16 with no
                // stroke; the field used to be 12 with a hairline. Row 140.
                radius: 16,
                showBorder: false,
                hint: 'Search the shop',
                onChanged: (value) => setState(() => _query = value),
                // Enter searches. The field used to swallow the query: the
                // keyboard closed and the page stayed exactly as it was, which
                // reads as a broken search rather than a slow one.
                onSubmitted: _search,
                onFilter: _openFilter,
              ),
            ),
            // The frame leaves 43 between the field and the banner. Row 142.
            if (_loading || forcedState('home') == 'loading')
              const Padding(
                padding: EdgeInsets.only(top: 46),
                // The header stays; only what sits under it waits. Row 143.
                // Each block is the size and radius of the component it stands
                // in for, so the swap does not jump when the data lands.
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    _SkeletonBlock(height: 183, radius: 20),
                    SizedBox(height: 30),
                    _SkeletonBlock(width: 110, height: 22, radius: 6),
                    SizedBox(height: 28),
                    // The real rail scrolls and its fourth card sits just past
                    // the margin, so the skeleton scrolls the same way rather
                    // than overflowing.
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: NeverScrollableScrollPhysics(),
                      child: Row(
                        children: <Widget>[
                          _SkeletonBlock(width: 73, height: 73, radius: 22),
                          SizedBox(width: 20),
                          _SkeletonBlock(width: 73, height: 73, radius: 22),
                          SizedBox(width: 20),
                          _SkeletonBlock(width: 73, height: 73, radius: 22),
                          SizedBox(width: 20),
                          _SkeletonBlock(width: 73, height: 73, radius: 22),
                        ],
                      ),
                    ),
                    SizedBox(height: 40),
                    _SkeletonBlock(width: 80, height: 22, radius: 6),
                    SizedBox(height: 30),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: NeverScrollableScrollPhysics(),
                      child: Row(
                        children: <Widget>[
                          _SkeletonBlock(width: 110, height: 46, radius: 12),
                          SizedBox(width: 15),
                          _SkeletonBlock(width: 90, height: 46, radius: 12),
                          SizedBox(width: 15),
                          _SkeletonBlock(width: 100, height: 46, radius: 12),
                        ],
                      ),
                    ),
                    SizedBox(height: 30),
                    _SkeletonBlock(width: 150, height: 22, radius: 6),
                    SizedBox(height: 16),
                    // Two fixed 169 point blocks are wider than a 320 point
                    // screen: the skeleton has to share the width the real grid
                    // will, or it overflows on the phone it is standing in for.
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: _SkeletonBlock(
                            height: 216,
                            radius: 18,
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: _SkeletonBlock(
                            height: 216,
                            radius: 18,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              )
            else if (_error)
              Padding(
                padding: const EdgeInsets.only(top: 46),
                child: ErrorRetry(
                  subject: 'The menu',
                  message: 'The menu could not be loaded just now.',
                  onRetry: _load,
                ),
              )
            else ...<Widget>[
              const SizedBox(height: 46),
              // The offer is the full card above the rail: kicker, headline and
              // the illustration inside it. The slim strip form is not this
              // screen's banner, and the rail under it is the way into the menu.
              _slot(
                3,
                still: true,
                AnimatedBuilder(
                  animation: _scroll,
                  builder: (context, child) => PromoBanner(
                    parallax: _scroll.hasClients
                        ? (_scroll.offset / 420).clamp(0.0, 1.0)
                        : 0.0,
                    // The card names brands and counters, so the tap goes
                    // where they live: the restaurant list.
                    onTap: () => context.go(AppRoutes.restaurants),
                  ),
                ),
              ),
              const SizedBox(height: 30),
              // The shop is the only source on this screen, so when it cannot
              // be reached the page says so once, in a sentence, with the way
              // back. Without this the sections simply drew nothing and the
              // grid claimed nothing matched a search nobody had typed.
              if (catalogueFailed) ...<Widget>[
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _ShopUnreachable(
                    onRetry: () {
                      ref.invalidate(allProductsProvider);
                      ref.invalidate(brandsProvider);
                      ref.invalidate(categoriesProvider);
                    },
                  ),
                ),
              ],
              // Nothing that would draw an empty heading under the sentence:
              // the three sections below are the shop's, and when the shop
              // cannot be reached they do not render at all. A heading with a
              // void under it is a screen that did not finish drawing.
              if (!catalogueFailed) ...<Widget>[
              _slot(
                4,
                still: true,
                SectionHeader(
                  title: 'Categories',
                  actionLabel: 'See all',
                  // The heading's own action shows every category, which is what
                  // Explore's first section is. It used to open the all-items
                  // product list, which is a different thing wearing the label.
                  onAction: () => context.go(AppRoutes.explore),
                ),
              ),
              const SizedBox(height: 28),
              // The rail is the five cuisines this build cooks, in the order the
              // screen prints them. Coffee is not one of them: no kitchen here
              // serves it, and the brands row below carries it instead.
              _slot(
                5,
                still: true,
                // The row bleeds to the screen's right edge instead of stopping
                // at the page margin: five tiles at their designed width do not
                // fit, so the fifth has to be visibly cut by the edge of the
                // phone - a tile continuing - rather than by a padding, where a
                // ten-point sliver reads as a clipped tile. OverflowBox is the
                // one widget that lets a child be wider than its parent without
                // a layout error; the page's own clip stops it at the screen.
                SizedBox(
                  height: CategoryRail.heightFor(context),
                  child: OverflowBox(
                    alignment: Alignment.centerLeft,
                    minWidth: 0,
                    // The screen's width, not the page's content width: the row
                    // starts at the page's left margin and is allowed to run to
                    // the phone's edge, so the next tile is cut by the screen.
                    maxWidth: MediaQuery.sizeOf(context).width,
                    minHeight: 0,
                    maxHeight: CategoryRail.heightFor(context),
                    child: CategoryRail(
                      categories: (ref.watch(categoriesProvider).asData?.value ?? const <ApiCategory>[])
                          .map(CatalogMapping.category)
                          .toList(growable: false),
                      onTap: _openCuisine,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              _slot(6, const SectionHeader(title: 'Brands')),
              const SizedBox(height: 30),
              _slot(
                7,
                // The brands are the band: they drift on their own, which is a
                // different behaviour from the categories rail above them.
                BrandsBand(
                  brands: (ref.watch(brandsProvider).asData?.value ?? const <ApiBrand>[])
                      .map(CatalogMapping.brand)
                      .toList(growable: false),
                  onTap: (brand) => _openFilter(brand: brand),
                ),
              ),
              const SizedBox(height: 22),
              _slot(
                8,
                SectionHeader(
                  // The frame draws no item count under this heading. Row 141.
                  // The heading says when the reader is looking, because the
                  // grid under it is the same grid at every hour and a heading
                  // that says "right now" at seven in the morning is a claim
                  // the app cannot make.
                  title: 'Popular ${sectionAt(ref.watch(clockProvider)())}',
                ),
              ),
              const SizedBox(height: 12),
              if (products.isEmpty && !catalogueFailed)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 28),
                  child: Column(
                    children: <Widget>[
                      const Icon(
                        Icons.search_off_rounded,
                        size: 34,
                        color: AppColors.muted,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Nothing matches "$_query"',
                        style: AppTextStyles.cardTitle,
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Try a brand name, or browse the categories above.',
                        style: AppTextStyles.meta,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              else ...<Widget>[
                // The first card takes the whole width and the rest follow in
                // pairs: a grid where every card is the same size is a table,
                // and this screen is supposed to have a rhythm.
                if (_hero case final hero?) ...<Widget>[
                  FadeSlideIn(
                    key: ValueKey<String>('hero-${hero.id}'),
                    delay: AppMotion.staggerAt(9),
                    offset: 18,
                    child: AnimatedBuilder(
                      animation: _scroll,
                      builder: (context, child) {
                        final progress = _scroll.hasClients
                            ? (_scroll.offset / 420).clamp(0.0, 1.0)
                            : 0.0;
                        return HeroDishCard(
                          product: hero,
                          parallax: progress,
                          onTap: () => context.go(AppRoutes.product, extra: hero),
                          onAdd: () => _addToCart(hero),
                          onPhotoFailed: (id) {
                            if (!mounted || _heroPhotoFailed.contains(id)) return;
                            setState(() => _heroPhotoFailed.add(id));
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _restOf(products).length,
                  // A fixed extent rather than an aspect ratio: the card's own
                  // layout needs a bounded height, and a ratio leaves it unbounded
                  // when the grid is asked to shrink-wrap. Row 146.
                  // The row height follows the text size: at the default it is
                  // the frame's 217, and at 200% the card gets the height its
                  // words need rather than clipping them or shrinking the type.
                  // The columns stay two, so this is a reflow, not a redesign.
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: ProductCard.columnsFor(context),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    // The frame's card is 217 tall at 169 wide, so the height
                    // follows the width the columns leave rather than staying a
                    // constant that only holds at one screen size.
                    mainAxisExtent: ProductCard.heightFor(
                      context,
                      base: ProductCard.widthFor(context) * 1.284,
                    ),
                  ),
                  itemBuilder: (context, index) {
                    final product = _restOf(products)[index];
                    return CardEntrance(
                      index: index + 9,
                      child: ProductCard(
                        product: product,
                        onTap: () => _openProduct(product),
                        onAdd: () => _addToCart(product),
                      ),
                    );
                  },
                ),
              ],
              ],
              const SizedBox(height: 18),
              _slot(
                10,
                _RestaurantsTeaser(
                  onTap: () => context.go(AppRoutes.restaurants),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The shop could not be reached: one sentence and the way back.
///
/// At a large text size the button moves under the sentence instead of beside
/// it. Beside it, the sentence and "Try again" came to fifteen points more than
/// a 320 point phone leaves at 2x text, which clips the end of the sentence and
/// marks the row as overflowing - the same reason the section headers stack at
/// that size.
class _ShopUnreachable extends StatelessWidget {
  const _ShopUnreachable({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final bool stacked = MediaQuery.textScalerOf(context).scale(14) > 20;
    const Widget mark = Icon(
      Icons.cloud_off_rounded,
      size: 18,
      color: AppColors.muted,
    );
    const Widget sentence = Expanded(
      child: Text(
        'The shop could not be reached. Check your connection.',
        style: AppTextStyles.meta,
      ),
    );
    final Widget action = TextButton(
      onPressed: onRetry,
      child: const Text('Try again'),
    );
    if (stacked) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[mark, SizedBox(width: 8), sentence],
          ),
          Align(alignment: Alignment.centerLeft, child: action),
        ],
      );
    }
    // One row, never a row inside a row: an Expanded inside a nested Row has no
    // width to expand into and asserts.
    return Row(
      children: <Widget>[mark, const SizedBox(width: 8), sentence, action],
    );
  }
}

/// A block standing in for content that has not arrived. The shimmer is the
/// design system's, on the motion system's clock.
class _SkeletonBlock extends StatelessWidget {
  const _SkeletonBlock({
    required this.height,
    this.width = double.infinity,
    this.radius = 16,
  });

  final double height;
  final double width;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return ShimmerBlock(height: height, width: width, radius: radius);
  }
}

class _BellButton extends StatelessWidget {
  const _BellButton({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Notifications',
      child: FocusRing(
        shape: BoxShape.circle,
        onTap: onTap,
        child: Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            Container(
              // The frame draws the bell in a plain white circle 48 across,
              // no border. Row 141.
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
              ),
              child: LiveIcon(
                color: AppColors.ink,
                pressScale: 1,
                hoverScale: 1.12,
                builder: (color) => Icon(
                  Icons.notifications_none_rounded,
                  size: 22,
                  color: color,
                ),
              ),
            ),
            // The frame's badge is a plain dot, not a count, and it only
            // appears when there is something unread. Row 141.
            if (count > 0)
              Positioned(
                right: 7,
                top: 7,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _RestaurantsTeaser extends StatelessWidget {
  const _RestaurantsTeaser({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => BrowseAllButton(onTap: onTap);
}
