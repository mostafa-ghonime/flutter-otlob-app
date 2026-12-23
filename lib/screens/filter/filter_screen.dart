import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/design_system/components/focus_ring.dart';
import 'package:otlob_app/dev/state_harness.dart';
import 'package:otlob_app/models/product.dart';
import 'package:otlob_app/motion/app_motion.dart';
import 'package:otlob_app/router/router_extensions.dart';
import 'package:otlob_app/routes.dart';
import 'package:otlob_app/state/cart_actions.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/widgets/app_bottom_nav.dart';
import 'package:otlob_app/widgets/empty_state.dart';
import 'package:otlob_app/widgets/fade_slide_in.dart';
import 'package:otlob_app/widgets/filter_pill_bar.dart';
import 'package:otlob_app/widgets/nav_marks.dart';
import 'package:otlob_app/widgets/otlob_snack.dart';
import 'package:otlob_app/widgets/primary_button.dart';
import 'package:otlob_app/widgets/product_card.dart';
import 'package:otlob_app/widgets/search_field.dart';
import 'package:otlob_app/widgets/shimmer.dart';

/// One screen behind both "filter by brand" and "filter by category". The
/// design draws them twice; here they differ only by the list they receive.
class FilterScreen extends ConsumerStatefulWidget {
  const FilterScreen({required this.title, required this.products, super.key});

  final String title;
  final List<Product> products;

  @override
  ConsumerState<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends ConsumerState<FilterScreen> {
  static const List<String> _sorts = <String>[
    'Relevance',
    'Price',
    'Price',
    'A – Z',
  ];

  /// The two price pills carry their direction as an icon: the text face has no
  /// arrow glyph, so the character drew as a stub.
  static const List<IconData?> _sortIcons = <IconData?>[
    null,
    Icons.arrow_upward_rounded,
    Icons.arrow_downward_rounded,
    null,
  ];

  int _sortIndex = 0;
  String _query = '';

  /// Whether the results have had their entrance. The skeleton holds the page
  /// until they have, so the shell is never painted over an empty body.
  bool _entered = false;

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(AppMotion.base + AppMotion.staggerAt(2), () {
      if (mounted) {
        setState(() => _entered = true);
      }
    });
    // A search with no match, for the state captures. Row 148.
    if (forcedState('filter') == 'noresults') {
      _query = 'saffron tonic';
    }
  }

  List<Product> get _results {
    final query = _query.trim().toLowerCase();
    final filtered = widget.products
        .where(
          (product) =>
              query.isEmpty ||
              product.name.toLowerCase().contains(query) ||
              product.brand.toLowerCase().contains(query),
        )
        .toList();

    switch (_sortIndex) {
      case 1:
        filtered.sort((a, b) => a.price.compareTo(b.price));
      case 2:
        filtered.sort((a, b) => b.price.compareTo(a.price));
      case 3:
        filtered.sort((a, b) => a.name.compareTo(b.name));
      default:
        break;
    }
    return filtered;
  }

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

  @override
  Widget build(BuildContext context) {
    final results = _results;

    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(64),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
            child: Row(
              children: <Widget>[
                Semantics(
                  button: true,
                  label: 'Back',
                  child: FocusRing(
                    onTap: () => context.popIfPossible(),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.line),
                      ),
                      // The same arrow every other pushed page uses: this
                      // screen was the only one left on a chevron.
                      child: const Icon(
                        Icons.arrow_back_rounded,
                        size: 24,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                // The title is data: a brand name is longer than a category,
                // and at a larger text size it has to truncate rather than
                // push the app bar off the screen.
                Flexible(
                  child: Text(
                    widget.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.section.copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          if (!_entered && results.isNotEmpty) const _ResultsSkeleton(),
          ListView(
        padding: const EdgeInsets.fromLTRB(10, 6, 10, AppBottomNav.clearance + 12),
        children: <Widget>[
          SearchField(
            // The filter frame crops do not reach this field, so it follows the
            // home field: radius 16, no hairline. Row 142.
            radius: 16,
            showBorder: false,
            hint: 'Search products...',
            badgeCount: _sortIndex == 0 ? 0 : 1,
            onChanged: (value) => setState(() => _query = value),
          ),
          const SizedBox(height: 14),
          FilterPillBar(
            options: _sorts,
            icons: _sortIcons,
            selectedIndex: _sortIndex,
            scrollable: true,
            onSelected: (index) => setState(() => _sortIndex = index),
          ),
          const SizedBox(height: 16),
          // The count leads the grid and enters on its first step: it used to
          // paint alone over an empty page while the cards were still rising.
          FadeSlideIn(
            delay: AppMotion.staggerAt(0),
            child: Text(
              '${results.length} ${results.length == 1 ? 'item' : 'items'}',
              style: AppTextStyles.meta.copyWith(color: AppColors.muted),
            ),
          ),
          const SizedBox(height: 12),
          if (results.isEmpty)
            EmptyState(
              eyebrow: widget.title,
              mark: NavMarkKind.search,
              tint: AppColors.tintPeach,
              title: 'No products found',
              message:
                  'Nothing in ${widget.title} matches your search. Try a different word.',
              actionLabel: 'Clear search',
              onAction: () => setState(() => _query = ''),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: results.length,
              // The card's own height at this text size, from the width the
              // two columns leave. A fixed ratio clips the words at 200%.
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: ProductCard.columnsFor(context),
                mainAxisSpacing: 17,
                crossAxisSpacing: 18,
                mainAxisExtent: ProductCard.heightFor(
                  context,
                  // The frame's 0.70 ratio, with a floor: a card narrower than
                  // the frame's own cannot keep the ratio and still hold its
                  // picture and its two lines of name, so it stops shrinking in
                  // height at the height its content needs.
                  base:
                      ((MediaQuery.sizeOf(context).width - 58) /
                              ProductCard.columnsFor(context) /
                              0.70)
                          .clamp(280.0, 600.0),
                ),
              ),
              itemBuilder: (context, index) {
                final product = results[index];
                // Cards arrive on the app's 55ms step. Row 157.
                return FadeSlideIn(
                  delay: AppMotion.staggerAt(index),
                  child: ProductCard(
                    product: product,
                    onTap: () =>
                        context.push(AppRoutes.productPath(product.id)),
                    onAdd: () => _addToCart(product),
                  ),
                );
              },
            ),
          // A short result set used to stop in the middle of the page and
          // leave the rest of the screen empty, which reads as a list that
          // failed to finish loading. Two items is the worst case: the eye
          // counts them and then waits for a third that never comes. So a
          // short list closes on purpose, with a line that says it is the
          // whole set and a way back into the menu.
          if (results.isNotEmpty && results.length <= 4) ...<Widget>[
            const SizedBox(height: 26),
            // After the last card, never before it: the closing line is the
            // end of the list, so it cannot be on screen before the list is.
            FadeSlideIn(
              delay: AppMotion.staggerAt(results.length),
              child: _ListClose(title: widget.title),
            ),
          ],
        ],
          ),
        ],
      ),
    );
  }
}

/// The grid before the grid: the count and two cards drawn as blocks, so the
/// page has its shape while the results take their first step.
class _ResultsSkeleton extends StatelessWidget {
  const _ResultsSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(10, 6, 10, AppBottomNav.clearance + 12),
      physics: const NeverScrollableScrollPhysics(),
      children: <Widget>[
        const SizedBox(height: 52),
        const SizedBox(height: 14),
        const SizedBox(height: 44),
        const SizedBox(height: 16),
        const ShimmerBox(height: 12, width: 70, radius: 6),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            for (var i = 0; i < 2; i++) ...<Widget>[
              if (i == 1) const SizedBox(width: 18),
              Expanded(
                child: ShimmerBox(
                  height: ProductCard.heightFor(
                    context,
                    base:
                        ((MediaQuery.sizeOf(context).width - 58) /
                                ProductCard.columnsFor(context) /
                                0.70)
                            .clamp(280.0, 600.0),
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

/// The end of a short list, said out loud instead of left blank.
class _ListClose extends StatelessWidget {
  const _ListClose({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Container(
          height: 1,
          margin: const EdgeInsets.symmetric(horizontal: 10),
          color: AppColors.line,
        ),
        const SizedBox(height: 20),
        Text(
          'That is all of $title.',
          textAlign: TextAlign.center,
          style: AppTextStyles.body.copyWith(
            color: AppColors.inkSoft,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Everything here is in the menu right now.',
          textAlign: TextAlign.center,
          style: AppTextStyles.meta.copyWith(color: AppColors.muted),
        ),
        const SizedBox(height: 18),
        SizedBox(
          width: 220,
          child: PrimaryButton(
            label: 'Browse the menu',
            tone: ButtonTone.soft,
            height: 46,
            onPressed: () => context.popIfPossible(),
          ),
        ),
      ],
    );
  }
}
