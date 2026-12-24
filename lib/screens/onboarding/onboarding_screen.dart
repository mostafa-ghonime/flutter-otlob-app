import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/brand/app_photo.dart';
import 'package:otlob_app/design_system/brand/logo.dart';
import 'package:otlob_app/design_system/brand/mg_mark.dart';
import 'package:otlob_app/design_system/components/focus_ring.dart';
import 'package:otlob_app/design_system/motion/shimmer_block.dart';
import 'package:otlob_app/design_system/tokens/colors.dart';
import 'package:otlob_app/design_system/tokens/radius.dart';
import 'package:otlob_app/motion/app_motion.dart';
import 'package:otlob_app/routes.dart';
import 'package:otlob_app/state/catalog_providers.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/widgets/primary_button.dart';
import 'package:otlob_app/widgets/staggered_column.dart';

/// Three page introduction. Skip and Get Started both land on the login
/// screen, which is the only way into the app.
///
/// Each page is a photograph of the thing it is about, running to the top and
/// the sides of the screen and dissolving into the page at its lower edge, so
/// the words are carried by the picture rather than floating under a panel. The
/// photograph holds still while the page moves and settles as the page lands,
/// which is the same material the cards are built from.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const List<_OnboardingPageData> _pages = <_OnboardingPageData>[
    _OnboardingPageData(
      visual: _SlideVisual.photo,
      photo: 'assets/imagery/products/treated/cappuccino.jpg',
      eyebrow: 'Delivered',
      title: 'Your favourite coffee,\ndelivered fast',
      body:
          'Fresh from the roastery. Order ahead and have it delivered straight to your door in Cairo.',
    ),
    _OnboardingPageData(
      visual: _SlideVisual.brandRow,
      photo: 'assets/imagery/products/treated/pepperoni-pizza.jpg',
      eyebrow: 'Brands',
      title: 'Browse brands &\ncategories you love',
      body:
          'Explore curated collections, from local roasteries to famous names - find your favourite in seconds.',
    ),
    _OnboardingPageData(
      visual: _SlideVisual.order,
      photo: 'assets/imagery/products/treated/glazed-donuts.jpg',
      eyebrow: 'Order ahead',
      title: 'Ready when\nyou are',
      body:
          'Order ahead from the brands you already know, and have it brought to your door.',
    ),
  ];

  final PageController _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _finish() {
    context.go(AppRoutes.login);
  }

  void _next() {
    if (_index == _pages.length - 1) {
      _finish();
      return;
    }
    _controller.nextPage(duration: AppMotion.page, curve: AppMotion.enter);
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _index == _pages.length - 1;
    final height = MediaQuery.sizeOf(context).height;
    // The photograph takes the top of the screen and the page's own colour
    // takes the rest, so the two are one surface rather than a panel on a page.
    // The words need a fixed box so the pager has a height, and the photograph
    // takes everything above it: no void between the picture and the words, and
    // none under the words before the rail.
    final wordsHeight = (height * 0.24).clamp(176.0, 232.0);

    return Scaffold(
      backgroundColor: OtlobColors.paper,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 12, 0),
              child: Row(
                children: <Widget>[
                  // One app, one mark: the header used to spell the name in
                  // text, so the first screen a person sees carried a second
                  // brand that the rest of the app never used.
                  const OtlobLogoArrival(
                    size: LogoSize.appBar,
                    clearSpace: false,
                    loop: false,
                    length: MarkArrivalLength.inline,
                  ),
                  const Spacer(),
                  FocusHalo(
                    radius: 10,
                    child: TextButton(
                      onPressed: _finish,
                      style: TextButton.styleFrom(
                        foregroundColor: OtlobColors.ink.withValues(
                          alpha: 0.70,
                        ),
                      ),
                      child: Text(
                        'Skip',
                        style: AppTextStyles.meta.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ClipRect(
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    _PagePhoto(controller: _controller, pages: _pages),
                    // The join: the photograph's own colour dissolving into the
                    // page over its last 60 points, so the picture and the words
                    // are one surface. The width is explicit: an Align gives its
                    // child loose constraints, and a SizedBox with only a height
                    // is zero wide, which is a fade that paints nothing.
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: IgnorePointer(
                        child: SizedBox(
                          width: double.infinity,
                          height: 60,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: <Color>[
                                  OtlobColors.paper.withValues(alpha: 0),
                                  OtlobColors.paper.withValues(alpha: 0.15),
                                  OtlobColors.paper.withValues(alpha: 0.42),
                                  OtlobColors.paper.withValues(alpha: 0.72),
                                  OtlobColors.paper.withValues(alpha: 0.92),
                                  OtlobColors.paper,
                                ],
                                stops: const <double>[
                                  0,
                                  0.2,
                                  0.42,
                                  0.64,
                                  0.84,
                                  1,
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(
              height: wordsHeight,
              child: PageView.builder(
                controller: _controller,
                itemCount: _pages.length,
                onPageChanged: (index) => setState(() => _index = index),
                itemBuilder: (context, index) {
                  final page = _pages[index];
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(26, 18, 26, 0),
                    // The page scrolls when it has to: at 200% text the words
                    // alone are taller than the screen, and a Column that cannot
                    // scroll clipped 660 pixels of them.
                    child: SingleChildScrollView(
                      child: StaggeredColumn(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          _Eyebrow(
                            index: index,
                            count: _pages.length,
                            label: page.eyebrow,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            page.title,
                            style: AppTextStyles.display.copyWith(
                              fontSize: 30,
                              height: 1.14,
                              letterSpacing: -0.6,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            page.body,
                            style: AppTextStyles.body.copyWith(
                              // Muted blue on the warm page measures 4.2 to 1,
                              // under the 4.5 a body line needs. Ink at 78% is
                              // 7.4 and still reads secondary.
                              color: OtlobColors.ink.withValues(alpha: 0.78),
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(26, 8, 26, 20),
              child: Column(
                children: <Widget>[
                  _Rail(index: _index, count: _pages.length),
                  const SizedBox(height: 16),
                  PrimaryButton(
                    label: isLast ? 'Get Started' : 'Next',
                    onPressed: _next,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The photograph for each page, moving slower than the page so the picture
/// holds while the words travel, and settling to its own size as the page lands.
class _PagePhoto extends StatelessWidget {
  const _PagePhoto({required this.controller, required this.pages});

  final PageController controller;
  final List<_OnboardingPageData> pages;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        double page = 0;
        if (controller.hasClients && controller.position.haveDimensions) {
          page = controller.page ?? 0;
        }
        return LayoutBuilder(
          builder: (context, constraints) {
            return Stack(
              fit: StackFit.expand,
              children: <Widget>[
                for (int i = 0; i < pages.length; i++)
                  // Each picture slides against the page, never faster than it,
                  // and only the two on screen are drawn.
                  Opacity(
                    opacity: (1 - (page - i).abs()).clamp(0.0, 1.0),
                    child: Transform.translate(
                      offset: Offset(
                        (page - i) * constraints.maxWidth * 0.18,
                        0,
                      ),
                      child: Transform.scale(
                        scale:
                            1.04 -
                            0.04 * (1 - (page - i).abs()).clamp(0.0, 1.0),
                        child: switch (pages[i].visual) {
                          _SlideVisual.photo => AppPhoto(
                            asset: pages[i].photo,
                          ),
                          _SlideVisual.brandRow => const _BrandRow(),
                          _SlideVisual.order => const _OrderCard(),
                        },
                      ),
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}

/// The brands slide: three shopfronts standing in a row on the page, each a
/// photograph of a place rather than a plate of food, because the slide is
/// about where the food comes from.
class _BrandRow extends ConsumerWidget {
  const _BrandRow();

  /// The same 24 point drop on the outer columns of both shelves: one
  /// deliberate gesture, identical parts. The middle column is never scaled or
  /// inset, so all six tiles are the same size and their edges line up.
  static const double _drop = 24;
  static const double _gutter = 14;

  Widget _shelf(List<Widget> tiles) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        for (int i = 0; i < tiles.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(width: _gutter),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: i.isEven ? _drop : 0),
              child: tiles[i],
            ),
          ),
        ],
      ],
    );
  }

  /// Three slots, filled by whatever the shop has answered with.
  List<Widget> _tiles(
    List<({String name, String? photo})> items,
    String kind,
  ) {
    return <Widget>[
      for (var i = 0; i < 3; i++)
        _ShelfTile(
          name: i < items.length ? items[i].name : null,
          kind: kind,
          index: i,
        ),
    ];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Every name comes with its own picture, and both come from the shop. The
    // lists are asked for once at launch, so this slide is never the thing
    // that waits; before the answer the tiles are the app's own surface with
    // no name on them.
    final shelf = ref.watch(onboardingShelfProvider).asData?.value;
    final brands = shelf?.brands ?? const <({String name, String? photo})>[];
    final categories =
        shelf?.categories ?? const <({String name, String? photo})>[];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _shelf(_tiles(brands, 'Brand')),
          const SizedBox(height: 14),
          _shelf(_tiles(categories, 'Category')),
        ],
      ),
    );
  }
}

/// One tile on the shelf: a dish photograph with its name on the same ink floor
/// the cards use, and a small word saying whether it is a shop or a category.
class _ShelfTile extends StatelessWidget {
  const _ShelfTile({
    required this.name,
    required this.kind,
    this.index = 0,
  });

  /// The shop's word for this tile, or null before the shop has answered.
  final String? name;
  final String kind;

  /// Which column of the shelf this tile stands in, so the tint follows the
  /// column and the two shelves share one rhythm.
  final int index;

  /// One column is the spine: the app's ink, filled, with the words in paper.
  /// The other two are paper, with the name in ink and its initial in the
  /// app's coral. Three colours in total, and the eye lands on the spine.
  bool get _dark => index == 0;

  @override
  Widget build(BuildContext context) {
    final label = name;
    final dark = _dark;
    // Before the shop answers, the tile keeps its shape and shows where its
    // words will land, on the app's own shimmer: a shelf filling, not a shelf
    // that failed to draw. The failure case looks the same, so an offline
    // launch reads as deliberate too.
    if (label == null) {
      return AspectRatio(
        aspectRatio: 0.56,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(OtlobRadius.card),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: dark ? OtlobColors.ink : AppColors.surface,
            ),
            child: const Padding(
              padding: EdgeInsets.fromLTRB(12, 14, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  ShimmerBlock(width: 52, height: 52, radius: 10),
                  Spacer(),
                  ShimmerBlock(height: 1, radius: 1),
                  SizedBox(height: 10),
                  ShimmerBlock(width: 34, height: 7, radius: 3),
                  SizedBox(height: 8),
                  ShimmerBlock(width: 72, height: 14, radius: 4),
                ],
              ),
            ),
          ),
        ),
      );
    }
    return AspectRatio(
      // Tall cards: the two shelves fill the height the other slides give their
      // picture, and stop 55 points above the words, the same gap slide one
      // leaves, so the three slides land on one row.
      aspectRatio: 0.56,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(OtlobRadius.card),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: dark ? OtlobColors.ink : AppColors.surface,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                // The initial, set at the head of the tile: the index's own
                // mark, so a tile with no photograph still has a subject.
                  Text(
                    label.characters.first.toUpperCase(),
                    style: AppTextStyles.display.copyWith(
                      fontSize: 84,
                      height: 0.92,
                      letterSpacing: -2,
                      color: dark
                          ? OtlobColors.paper.withValues(alpha: 0.20)
                          : AppColors.primary,
                    ),
                  ),
                const Spacer(),
                // A hairline above the words, the width of the tile: the one
                // structural rule the grid keeps.
                  Container(
                    height: 1,
                    color: dark
                        ? OtlobColors.paper.withValues(alpha: 0.28)
                        : OtlobColors.ink.withValues(alpha: 0.14),
                  ),
                const SizedBox(height: 8),
                  Text(
                    kind.toUpperCase(),
                    style: AppTextStyles.label.copyWith(
                      color: dark
                          ? OtlobColors.paper.withValues(alpha: 0.75)
                          : OtlobColors.ink.withValues(alpha: 0.45),
                      fontSize: 9,
                      letterSpacing: 1,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                const SizedBox(height: 4),
                  // The name fits the tile: one line, shrunk to the width it
                  // has rather than cut.
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.bottomLeft,
                    child: Text(
                      label,
                      maxLines: 1,
                      softWrap: false,
                      style: AppTextStyles.cardTitle.copyWith(
                        color: dark ? OtlobColors.paper : AppColors.ink,
                        fontSize: 17,
                        height: 1.05,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
/// The last slide: the order itself, not another dish. A receipt standing on
/// the page with the food already on its way, because the slide is about what
/// happens after the tap rather than about more food.
class _OrderCard extends StatelessWidget {
  const _OrderCard();

  // One shop's own menu: all three are Starbucks dishes in the catalogue, so
  // the receipt from Starbucks is an order it could actually take.
  static const List<({String photo, String name, String price})> _items =
      <({String photo, String name, String price})>[
    (
      photo: 'assets/imagery/products/treated/iced-coffee.jpg',
      name: 'Iced Coffee',
      price: 'EGP 240',
    ),
    (
      photo: 'assets/imagery/products/treated/matcha-latte.jpg',
      name: 'Matcha Latte',
      price: 'EGP 130',
    ),
    (
      photo: 'assets/imagery/products/treated/caramel-frappuccino.jpg',
      name: 'Double Caramel Frappuccino',
      price: 'EGP 200',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    // Anchored where the photographs on the other two slides start, so the three
    // slides open at the same height, and given the content a receipt actually
    // has - the shop, the delivery, the arrival - so it is a tall object rather
    // than a small one with a void under it.
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 22, 24, 0),
      child: Align(
        alignment: Alignment.topCenter,
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          decoration: BoxDecoration(
            color: OtlobColors.surface,
            borderRadius: BorderRadius.circular(OtlobRadius.card),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: OtlobColors.ink.withValues(alpha: 0.10),
                blurRadius: 30,
                offset: const Offset(0, 14),
              ),
              BoxShadow(
                color: OtlobColors.ink.withValues(alpha: 0.06),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(OtlobRadius.chip),
                    child: const SizedBox(
                      width: 38,
                      height: 38,
                      child: AppPhoto(
                        asset:
                            'assets/imagery/restaurants/treated/starbucks.jpg',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Starbucks',
                          style: AppTextStyles.cardTitle.copyWith(fontSize: 17),
                        ),
                        Text(
                          'Order #2148',
                          style: AppTextStyles.label.copyWith(
                            color: OtlobColors.ink.withValues(alpha: 0.62),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryTint,
                      borderRadius: BorderRadius.circular(OtlobRadius.card),
                    ),
                    child: Text(
                      'On its way',
                      style: AppTextStyles.label.copyWith(
                        color: AppColors.primaryStrong,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              for (final item in _items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 9),
                  child: Row(
                    children: <Widget>[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(OtlobRadius.md),
                        child: SizedBox(
                          width: 46,
                          height: 46,
                          child: AppPhoto(asset: item.photo),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          item.name,
                          style: AppTextStyles.body.copyWith(
                            color: OtlobColors.ink.withValues(alpha: 0.88),
                          ),
                        ),
                      ),
                      // The gap the row needs: without it a long dish name runs
                      // straight into its price, because the name takes every
                      // point the price does not.
                      const SizedBox(width: 14),
                      Text(
                        item.price,
                        style: AppTextStyles.body.copyWith(
                          color: OtlobColors.ink.withValues(alpha: 0.7),
                          fontFeatures: const <FontFeature>[
                            FontFeature.tabularFigures(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              const Divider(height: 14),
              const _Line(label: 'Subtotal', value: 'EGP 570'),
              const SizedBox(height: 8),
              const _Line(label: 'Delivery', value: 'EGP 25'),
              const SizedBox(height: 8),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'Total',
                      style: AppTextStyles.cardTitle.copyWith(fontSize: 16),
                    ),
                  ),
                  Text(
                    // 570 + 25, and the items above sum to 570: the illustration
                    // has to add up or it is lying about a number.
                    'EGP 595',
                    style: AppTextStyles.cardTitle.copyWith(fontSize: 18),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const _Line(label: 'Paid with', value: 'Card ending 4421'),
              const SizedBox(height: 6),
              const _Line(label: 'Note', value: 'Leave at the door'),
              const Divider(height: 16),
              Row(
                children: <Widget>[
                  const Icon(
                    Icons.schedule_rounded,
                    size: 18,
                    color: AppColors.primaryStrong,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Arriving 12:40',
                      style: AppTextStyles.body.copyWith(
                        color: OtlobColors.ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(
                    Icons.place_rounded,
                    size: 18,
                    color: OtlobColors.ink.withValues(alpha: 0.45),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '22 El Nil St, Zamalek, Cairo',
                      style: AppTextStyles.body.copyWith(
                        color: OtlobColors.ink.withValues(alpha: 0.7),
                      ),
                    ),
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

/// A receipt's quiet line: label on the left, figure on the right, both in the
/// same secondary ink so only the total carries weight.
class _Line extends StatelessWidget {
  const _Line({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles.body.copyWith(
      color: OtlobColors.ink.withValues(alpha: 0.66),
    );
    return Row(
      children: <Widget>[
        Expanded(child: Text(label, style: style)),
        Text(
          value,
          style: style.copyWith(
            fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _Eyebrow extends StatelessWidget {
  const _Eyebrow({
    required this.index,
    required this.count,
    required this.label,
  });

  final int index;
  final int count;
  final String label;

  @override
  Widget build(BuildContext context) {
    // A Wrap, not a Row: at 200% text on a 320 point page the three parts are
    // wider than the screen, and a Row overflowed by 141 pixels.
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 10,
      runSpacing: 4,
      children: <Widget>[
        Text(
          '${(index + 1).toString().padLeft(2, '0')} / '
          '${count.toString().padLeft(2, '0')}',
          style: AppTextStyles.label.copyWith(
            color: AppColors.primaryStrong,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
          ),
        ),
        Container(
          width: 18,
          height: 1,
          color: AppColors.primaryStrong.withValues(alpha: 0.5),
        ),
        Text(
          label.toUpperCase(),
          style: AppTextStyles.label.copyWith(
            color: OtlobColors.ink.withValues(alpha: 0.70),
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }
}

/// Three segments that fill as the pages are read, rather than three dots.
class _Rail extends StatelessWidget {
  const _Rail({required this.index, required this.count});

  final int index;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        for (int i = 0; i < count; i++)
          Expanded(
            child: AnimatedContainer(
              duration: AppMotion.base,
              curve: AppMotion.enter,
              height: 3,
              margin: EdgeInsets.only(right: i == count - 1 ? 0 : 6),
              decoration: BoxDecoration(
                color: i <= index ? AppColors.primary : AppColors.line,
                borderRadius: BorderRadius.circular(OtlobRadius.pill),
              ),
            ),
          ),
      ],
    );
  }
}

/// What a slide is a picture of. Each slide gets its own composition rather
/// than the same frame with a different photograph in it.
enum _SlideVisual { photo, brandRow, order }

class _OnboardingPageData {
  const _OnboardingPageData({
    required this.visual,
    required this.photo,
    required this.eyebrow,
    required this.title,
    required this.body,
  });

  final _SlideVisual visual;
  final String photo;
  final String eyebrow;
  final String title;
  final String body;
}
