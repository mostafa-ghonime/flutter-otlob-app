import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/design_system/components/focus_ring.dart';
import 'package:otlob_app/design_system/tokens/radius.dart';
import 'package:otlob_app/dev/state_harness.dart';
import 'package:otlob_app/features/product/product_providers.dart';
import 'package:otlob_app/models/option_group.dart';
import 'package:otlob_app/models/product.dart';
import 'package:otlob_app/motion/app_motion.dart';
import 'package:otlob_app/router/router_extensions.dart';
import 'package:otlob_app/state/cart_actions.dart';
import 'package:otlob_app/state/favourites_providers.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/utils/currency.dart';
import 'package:otlob_app/widgets/cart_flight.dart';
import 'package:otlob_app/widgets/error_retry.dart';
import 'package:otlob_app/widgets/hero_image.dart';
import 'package:otlob_app/widgets/lift_fade_in.dart';
import 'package:otlob_app/widgets/meta_chip.dart';
import 'package:otlob_app/widgets/option_group_view.dart';
import 'package:otlob_app/widgets/otlob_snack.dart';
import 'package:otlob_app/widgets/primary_button.dart';
import 'package:otlob_app/widgets/qty_stepper.dart';
import 'package:otlob_app/widgets/rating_badge.dart';

/// Product page. The design draws two versions of it, with and without the
/// option groups; this one screen handles both, because the groups are simply
/// absent when the product has none.
class ProductDetailsScreen extends ConsumerStatefulWidget {
  const ProductDetailsScreen({required this.product, super.key});

  final Product product;

  @override
  ConsumerState<ProductDetailsScreen> createState() =>
      _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends ConsumerState<ProductDetailsScreen> {
  final TextEditingController _instructions = TextEditingController();
  final Map<String, String> _selected = <String, String>{};
  int _quantity = 1;

  @override
  void initState() {
    super.initState();
    for (final group in widget.product.optionGroups) {
      _selected[group.id] = group.defaultOption.id;
    }
  }

  @override
  void dispose() {
    _instructions.dispose();
    super.dispose();
  }

  List<ProductOption> get _selectedOptions {
    return <ProductOption>[
      for (final OptionGroup group in widget.product.optionGroups)
        group.options.firstWhere((option) => option.id == _selected[group.id]),
    ];
  }

  /// What the add control is saying. The cart takes the dish at the tap, but
  /// the control is not allowed to say the dish arrived until it has: while
  /// the disc is in the air it says `Adding`, and it says `Added` only when
  /// the disc lands. A confirmation that runs ahead of the arrival is the
  /// one detail that gives the whole movement away.
  _AddStage _stage = _AddStage.idle;

  num get _unitPrice =>
      widget.product.price +
      _selectedOptions.fold<num>(0, (sum, option) => sum + option.extraPrice);

  num get _total => _unitPrice * _quantity;

  /// Where the add button is, so the thing that flies to the cart leaves from
  /// the control the reader actually pressed.
  final GlobalKey _addKey = GlobalKey();

  Future<void> _addToCart() async {
    if (_stage != _AddStage.idle) {
      return;
    }
    setState(() => _stage = _AddStage.adding);
    final from = _addButtonCentre();
    final added = await addProductToCart(
      context,
      ref,
      widget.product,
      quantity: _quantity,
      options: _selectedOptions,
    );
    if (!mounted) {
      return;
    }
    if (!added) {
      setState(() => _stage = _AddStage.idle);
      return;
    }
    // The tap is honest about what has happened: the dish is on its way, not
    // in the cart. The copy says so, and it says so on the screen the reader
    // is looking at, then on the one they land on.
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        // Lifted clear of the action capsule and the rows above it: on this
        // page the bar is taller than the app's default, and a message at the
        // default height lands across the option the reader just chose.
        OtlobSnack.message('Adding ${widget.product.name} to cart'),
      );
    if (from != null) {
      unawaited(CartFlight.launch(context, from: from));
    }
    // The disc's own duration: the word changes when the thing lands, not on
    // a timer of its own.
    await Future<void>.delayed(AppMotion.of(context, AppMotion.page));
    if (!mounted) {
      return;
    }
    setState(() => _stage = _AddStage.added);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        // Floating, and clear of the bottom bar: a snackbar pinned to the
        // bottom sits exactly on top of the next screen's primary button and
        // swallows the tap for as long as it lives.
        OtlobSnack.message('${widget.product.name} added'),
      );
    context.popIfPossible();
  }

  Offset? _addButtonCentre() {
    final box = _addKey.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize) {
      return null;
    }
    return box.localToGlobal(box.size.center(Offset.zero));
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    final details = ref.watch(productDetailsProvider(product.id));
    final failed =
        details.hasError ||
        details.value?.isFailure == true ||
        forcedState('product') == 'error';
    if (details.isLoading || forcedState('product') == 'loading') {
      return _ProductDetailsSkeleton(
        product: product,
        onBack: () => context.popIfPossible(),
      );
    }
    if (failed) {
      return Scaffold(
        backgroundColor: AppColors.surfaceAlt,
        appBar: AppBar(
          leading: FocusHalo(
            shape: BoxShape.circle,
            child: IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              tooltip: 'Back',
              onPressed: () => context.popIfPossible(),
            ),
          ),
        ),
        body: ErrorRetry(
          subject: product.name,
          message: 'This product could not be loaded just now.',
          onRetry: () => ref.invalidate(productDetailsProvider(product.id)),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      body: ListView(
        // Room at the foot for the action capsule, which floats over the list:
        // without it the last thing on the page, the instructions field, came
        // to rest under the capsule.
        padding: const EdgeInsets.only(bottom: 128),
        children: <Widget>[
          // The dish itself, full bleed, with the controls floating over it in
          // glass circles - the pattern every food app in this class uses,
          // because the photograph is the argument and the controls are not.
          HeroImage(
            heroTag: 'product-image-${product.id}',
            icon: product.icon,
            tint: product.tint,
            imageAsset: product.imageAsset,
            height: 300,
            isFavourite: ref
                .watch(favouritesProvider)
                .isFavouriteProduct(product.id),
            onBack: () => context.popIfPossible(),
            onFavourite: () =>
                ref.read(favouritesProvider).toggleProduct(product.id),
            onShare: () => ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                OtlobSnack.message('Sharing is not part of this build.'),
              ),
          ),
          // The sheet rides up over the foot of the photograph, so the page
          // reads as one surface: the picture carries the top, the paper
          // carries everything a person has to decide with.
          // The sheet rises the last few points as it arrives, so the page
          // opens with the picture already there and the paper catching up to
          // it - the same order the splash hands over in.
          LiftFadeIn(
            pixels: 18,
            child: Transform.translate(
              offset: const Offset(0, -26),
              child: Container(
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(OtlobRadius.sheet),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            product.brand.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.label.copyWith(
                              color: AppColors.muted,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        RatingBadge(rating: product.rating ?? 4.5),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      product.name,
                      style: AppTextStyles.screenTitle.copyWith(
                        fontSize: 24,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                    children: <Widget>[
                      Flexible(
                        child: Text(
                          formatEgp(_unitPrice),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.price.copyWith(
                            fontSize: 22,
                            color: AppColors.primaryStrong,
                          ),
                        ),
                      ),
                      if (product.isDiscounted) ...<Widget>[
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            formatEgp(product.oldPrice!),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.meta.copyWith(
                              fontSize: 13,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        ),
                      ],
                      if (product.reviewCount != null) ...<Widget>[
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            '${product.reviewCount} reviews',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.right,
                            style: AppTextStyles.meta.copyWith(
                              fontSize: 11.5,
                              color: AppColors.muted,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (product.optionGroups.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 8),
                    Text(
                      <String>[
                        for (final ProductOption option in _selectedOptions)
                          option.label,
                      ].join(' · '),
                      style: AppTextStyles.meta.copyWith(
                        fontSize: 12,
                        color: AppColors.mutedBlue,
                      ),
                    ),
                    if (product.tags.isNotEmpty) ...<Widget>[
                  ],
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: <Widget>[
                          for (final String tag in product.tags) MetaChip(tag),
                        ],
                      ),
                    ],
                    const SizedBox(height: 22),
                    const _SectionLabel('About this item'),
                    const SizedBox(height: 8),
                    Text(
                      product.description,
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.mutedBlue,
                        height: 1.45,
                      ),
                    ),
                    if (product.optionGroups.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 24),
                      for (final OptionGroup group in product.optionGroups)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 18),
                          child: OptionGroupView(
                            group: group,
                            selectedOptionId: _selected[group.id]!,
                            onSelected: (option) =>
                                setState(() => _selected[group.id] = option.id),
                          ),
                        ),
                    ],
                    const SizedBox(height: 4),
                    // The allergy line is the one sentence on this page that is
                    // a warning, so it is the one block with a warning's colour.
                    Container(
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                      decoration: BoxDecoration(
                        color: AppColors.warningSoft,
                        borderRadius: BorderRadius.circular(OtlobRadius.field),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const Icon(
                            Icons.info_outline_rounded,
                            size: 17,
                            color: AppColors.warning,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Allergies? Call the kitchen after you place the order.',
                              style: AppTextStyles.meta.copyWith(
                                fontSize: 12,
                                color: AppColors.inkSoft,
                                height: 1.35,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    const _SectionLabel('Special instructions'),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _instructions,
                      maxLines: 3,
                      style: AppTextStyles.body.copyWith(color: AppColors.ink),
                      decoration: const InputDecoration(
                        // Neutral on purpose: this page is the same for a coffee,
                        // a cake and a burger, and "no onions" on a caramel
                        // frappuccino is the kind of detail that tells a person
                        // the app was not looked at.
                        hintText: 'Anything the kitchen should know?',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      // The action rides at the foot of the page in its own capsule, the way
      // the navigation does: it is one more object over the content, not a
      // band welded to the bottom of the screen.
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: LiftFadeIn(
          child: Container(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(OtlobRadius.sheet),
              border: Border.all(color: AppColors.line),
              boxShadow: const <BoxShadow>[
                BoxShadow(
                  color: Color(0x142A1A12),
                  blurRadius: 24,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: Row(
              children: <Widget>[
                QtyStepper(
                  quantity: _quantity,
                  canDecrement: _quantity > 1,
                  onDecrement: () {
                    if (_quantity > 1) {
                      setState(() => _quantity--);
                    }
                  },
                  onIncrement: () => setState(() => _quantity++),
                ),
                const SizedBox(width: 10),
                Expanded(
                  key: _addKey,
                  child: AnimatedSwitcher(
                    duration: AppMotion.of(context, AppMotion.base),
                    switchInCurve: AppMotion.enter,
                    switchOutCurve: AppMotion.exit,
                    child: _stage != _AddStage.idle
                        ? Container(
                            key: ValueKey<String>(_stage.name),
                            height: 52,
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(
                                OtlobRadius.pill,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                if (_stage == _AddStage.added) ...<Widget>[
                                  const Icon(
                                    Icons.check_rounded,
                                    size: 20,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 8),
                                ],
                                Text(
                                  _stage == _AddStage.added
                                      ? 'Added'
                                      : 'Adding',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : PrimaryButton(
                            key: const ValueKey<String>('add'),
                            label: 'Add to cart',
                            trailingLabel: formatEgp(_total),
                            radius: OtlobRadius.pill,
                            onPressed: _addToCart,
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

/// The product page while its details are still arriving.
///
/// The photograph and the controls are real here, not blocks: the picture is
/// the one thing the page already knows (it came from the card that was
/// tapped), so it is on screen on the first frame, it is where the flying
/// photograph lands, and the top of the page is never a blank band while the
/// rest of the details are read.
class _ProductDetailsSkeleton extends StatelessWidget {
  const _ProductDetailsSkeleton({required this.product, this.onBack});

  final Product product;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      body: ListView(
        padding: const EdgeInsets.only(bottom: 128),
        children: <Widget>[
          HeroImage(
            heroTag: 'product-image-${product.id}',
            icon: product.icon,
            tint: product.tint,
            imageAsset: product.imageAsset,
            height: 300,
            onBack: onBack,
          ),
          Transform.translate(
            offset: const Offset(0, -26),
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(OtlobRadius.sheet),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _Bar(width: 90, height: 12),
                  SizedBox(height: 12),
                  _Bar(width: 220, height: 26),
                  SizedBox(height: 14),
                  _Bar(width: 120, height: 20),
                  SizedBox(height: 26),
                  _Bar(width: double.infinity, height: 80, radius: 16),
                  SizedBox(height: 18),
                  _Bar(width: double.infinity, height: 96, radius: 18),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.width, required this.height, this.radius = 10});

  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

/// The small caps line that opens a block on the sheet.
class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: AppTextStyles.label.copyWith(color: AppColors.muted),
    );
  }
}

/// The add control's three states. The cart takes the dish on the first one;
/// the words follow the disc, not the tap.
enum _AddStage { idle, adding, added }
