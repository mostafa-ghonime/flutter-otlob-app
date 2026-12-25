import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/data/api/api_config.dart';
import 'package:otlob_app/data/api/api_exception.dart';
import 'package:otlob_app/data/api/catalog_mapping.dart';
import 'package:otlob_app/data/api/error_copy.dart';
import 'package:otlob_app/design_system/design_system.dart';
import 'package:otlob_app/models/account_models.dart';
import 'package:otlob_app/models/basket_models.dart';
import 'package:otlob_app/models/cart_line.dart';
import 'package:otlob_app/models/order_models.dart';
import 'package:otlob_app/routes.dart';
import 'package:otlob_app/state/delivery_choice.dart';
import 'package:otlob_app/state/store_providers.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/utils/currency.dart';
import 'package:otlob_app/widgets/app_bottom_nav.dart';
import 'package:otlob_app/widgets/cart_empty_scene.dart';
import 'package:otlob_app/widgets/cart_item_card.dart';
import 'package:otlob_app/widgets/error_retry.dart';
import 'package:otlob_app/widgets/page_title.dart';
import 'package:otlob_app/widgets/primary_button.dart';

/// The cart when the shop holds it.
///
/// The server's basket is the cart, not a copy of it: every change here is a
/// request, and what the screen shows is what the shop answered. The shop has
/// no way to remove a single line - POST sets a line's quantity and DELETE
/// empties the whole basket - so a line is removed by clearing the basket, and
/// the screen says that before it does it rather than after.
class ServerCart extends ConsumerStatefulWidget {
  const ServerCart({super.key});

  @override
  ConsumerState<ServerCart> createState() => _ServerCartState();
}

class _ServerCartState extends ConsumerState<ServerCart> {
  /// The delivery method the person chose, kept for the session.
  ///
  /// It was a field of the screen's state, so leaving the cart and coming back
  /// forgot it and the checkout asked again. The shop's methods are the shop's,
  /// and the choice between them belongs to the person for as long as the app
  /// is open: it lives in the provider that outlives this screen.
  int? get _methodId => ref.read(deliveryChoiceProvider);
  set _methodId(int? id) => ref.read(deliveryChoiceProvider.notifier).chosen = id;
  bool _busy = false;
  String? _failure;
  PlacedOrder? _placed;

  /// The store the order came from, read off the basket before the shop empties
  /// it: the confirmation names it, and after the clear there is nothing left to
  /// read it from.
  String? _store;

  /// The delivery method the person picked, in the shop's own words. The order
  /// carries the method's cost but not its name, and a receipt whose total
  /// includes a charge it never shows does not add up on screen.
  String? _methodLabel;

  /// True when the order went through but the shop would not empty the basket.
  bool _basketLeft = false;

  @override
  void initState() {
    super.initState();
    // The address is asked for as soon as this screen opens, so the first
    // press of Place order finds the answer in hand. The request and the
    // button were racing: the press reported "the shop needs a delivery
    // address" on an account that has one, and the second press went through.
    unawaited(
      ref.read(addressProvider.future).then<void>(
        (_) {},
        onError: (Object _) {},
      ),
    );
  }

  Future<void> _setQuantity(BasketLine line, int quantity) async {
    if (quantity < 1 || _busy) return;
    setState(() => _busy = true);
    try {
      await ref.read(storeApiProvider).addToBasket(productId: line.productId, quantity: quantity);
      ref.invalidate(basketProvider);
    } on ApiException catch (error) {
      if (mounted) {
        setState(
          () => _failure = errorSentence(error, subject: 'the basket'),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Takes one line out.
  ///
  /// The shop can set a line's quantity or empty the basket, and nothing in
  /// between, so removing one line is: read the basket, empty it, put every
  /// other line back with the quantity it had, then read it back and check it
  /// is what was intended. If any step fails the screen says what the basket
  /// now holds, read from the shop rather than assumed, and offers the retry.
  Future<void> _removeLine(BasketLine line) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _failure = null;
    });
    final api = ref.read(storeApiProvider);
    final before = ref.read(basketProvider).asData?.value ?? CustomerBasket.empty;
    final remaining = before.lines.where((l) => l.productId != line.productId).toList();
    String? problem;
    CustomerBasket? replayed;
    try {
      replayed = await api.replaceBasket(remaining);
    } on ApiException catch (error) {
      problem = errorSentence(error, subject: 'the basket');
    }

    // Whatever happened, the basket is read back before anything is said.
    CustomerBasket after;
    try {
      after = replayed ?? await api.basket();
    } on ApiException catch (error) {
      ref.invalidate(basketProvider);
      if (mounted) {
        setState(() {
          _busy = false;
          _failure = 'The basket could not be read back after the change. ${errorSentence(error, subject: 'the basket')} Retry to see what it holds.';
        });
      }
      return;
    }
    ref.invalidate(basketProvider);

    final wanted = <int, int>{for (final kept in remaining) kept.productId: kept.quantity};
    final actual = <int, int>{for (final kept in after.lines) kept.productId: kept.quantity};
    final matches = wanted.length == actual.length &&
        wanted.entries.every((entry) => actual[entry.key] == entry.value);

    if (mounted) {
      setState(() {
        _busy = false;
        _failure = matches
            ? null
            : problem != null
            ? 'The basket could not be changed (${problem.isEmpty ? 'the shop refused it' : problem}). It now holds ${after.itemCount} ${after.itemCount == 1 ? 'item' : 'items'}.'
            : 'The basket now holds ${after.itemCount} ${after.itemCount == 1 ? 'item' : 'items'}, which is not what was intended. Check it before placing the order.';
      });
    }
  }

  Future<void> _clearBasket() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Empty the basket?'),
        content: const Text(
          'The shop can empty a basket but cannot take one line out of it. '
          'Emptying it removes every item.',
        ),
        actions: <Widget>[
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Keep it')),
          TextButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Empty it')),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ref.read(storeApiProvider).clearBasket();
      ref.invalidate(basketProvider);
    } on ApiException catch (error) {
      if (mounted) setState(() => _failure = errorSentence(error, subject: 'the basket'));
    }
  }

  Future<void> _placeOrder(CustomerBasket basket, List<DeliveryMethod> methods) async {
    final method = methods.where((m) => m.id == _methodId).firstOrNull;
    if (method == null) {
      setState(() => _failure = 'Choose how it should be delivered first.');
      return;
    }
    // Read from the cache, but the cache is warmed the moment this screen
    // opens (see initState): the first press after the shop's sign-in used to
    // find the address request still in flight and answer "the shop needs a
    // delivery address" on an account that has one.
    final PostalAddress? address = ref.read(addressProvider).asData?.value;
    if (address == null || address.isEmpty) {
      setState(() => _failure = 'The shop needs a delivery address before it can take the order.');
      return;
    }
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      final api = ref.read(storeApiProvider);
      final basket = ref.read(basketProvider).asData?.value;
      final store = basket?.lines
          .map((line) => line.brand)
          .whereType<String>()
          .where((brand) => brand.trim().isNotEmpty)
          .firstOrNull;
      final order = await api.placeOrder(
        deliveryMethodId: method.id,
        address: address,
      );
      // The shop takes the order and leaves the basket exactly as it was, so
      // the same lines sit in the cart afterwards and the badge keeps counting
      // what was just bought. The app empties it here. If that fails the order
      // still stands - it is the basket that did not clear - and the receipt
      // says so rather than leaving a cart the person thinks is gone.
      var basketLeft = false;
      try {
        await api.clearBasket();
      } on ApiException {
        basketLeft = true;
      }
      ref.invalidate(basketProvider);
      ref.invalidate(shopOrdersProvider);
      if (mounted) {
        setState(() {
          _placed = order;
          _store = store;
          _methodLabel = <String>[method.description, method.deliveryTime]
              .where((part) => part.trim().isNotEmpty)
              .join(' · ');
          _basketLeft = basketLeft;
        });
      }
    } on ApiException catch (error) {
      if (mounted) setState(() => _failure = errorSentence(error, subject: 'the basket'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final placed = _placed;
    if (placed != null) {
      return _Placed(
        order: placed,
        store: _store,
        methodLabel: _methodLabel,
        basketLeft: _basketLeft,
        onDone: () => context.go(AppRoutes.orders),
        onKeepShopping: () => context.go(AppRoutes.home),
      );
    }

    final basket = ref.watch(basketProvider);
    return basket.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => ErrorRetry(
        subject: 'Your basket',
        message: errorSentence(error, subject: 'the basket'),
        onRetry: () => ref.invalidate(basketProvider),
      ),
      data: (basket) {
        if (basket.lines.isEmpty) {
          return SafeArea(
            bottom: false,
            child: CartEmptyScene(onBrowse: () => context.go(AppRoutes.explore)),
          );
        }
        final methods = ref.watch(deliveryMethodsProvider).asData?.value ?? const <DeliveryMethod>[];
        // A capture build preselects the shop's first method so a frame can
        // show a total built on a choice. A shipped build never does: the
        // person picks.
        final chosenId = _methodId ?? (captureToken.isNotEmpty ? methods.firstOrNull?.id : null);
        final method = methods.where((m) => m.id == chosenId).firstOrNull;
        final total = basket.subtotal + (method?.cost ?? 0);
        return SafeArea(
          bottom: false,
          child: Column(
            children: <Widget>[
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  children: <Widget>[
                    PageTitle(
                      title: 'Your Cart',
                      subtitle:
                          '${basket.itemCount} ${basket.itemCount == 1 ? 'item' : 'items'} · ${formatEgp(basket.subtotal)}',
                    ),
                    const SizedBox(height: 18),
                    for (final line in basket.lines)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 32),
                        child: CartItemCard(
                          line: CartLine(
                            product: CatalogMapping.productFromBasket(line),
                            quantity: line.quantity,
                          ),
                          onIncrement: () => _setQuantity(line, line.quantity + 1),
                          onDecrement: () => _setQuantity(line, line.quantity - 1),
                          onRemove: () => _removeLine(line),
                        ),
                      ),
                    if (methods.isNotEmpty) ...<Widget>[
                      const Text('Delivery', style: AppTextStyles.cardTitle),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: <Widget>[
                          for (final method in methods)
                            ChoiceChip(
                              // The shop's own words for how it delivers, not
                              // its internal code: a person reads "1-2 Days"
                              // and not "UPS1".
                              label: Text(
                                '${method.deliveryTime.isNotEmpty ? method.deliveryTime : (method.description.isNotEmpty ? method.description : method.shortName)} · ${formatEgp(method.cost)}',
                              ),
                              selected: method.id == chosenId,
                              onSelected: (_) => setState(() => _methodId = method.id),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ],
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        const Text('Subtotal', style: AppTextStyles.body),
                        Text(formatEgp(basket.subtotal), style: AppTextStyles.cardTitle),
                      ],
                    ),
                    if (method != null) ...<Widget>[
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          // The shop's own words for the method, the same ones
                          // the chip carries: a code is not a sentence a
                          // customer reads.
                          Text(
                            'Delivery (${method.deliveryTime.isNotEmpty ? method.deliveryTime : method.description})',
                            style: AppTextStyles.body,
                          ),
                          Text(formatEgp(method.cost), style: AppTextStyles.body),
                        ],
                      ),
                    ],
                    const SizedBox(height: 12),
                    const Divider(color: AppColors.line),
                    const SizedBox(height: 8),
                    // The sum ends in the number the button charges: a
                    // breakdown that stops short of its total makes a person
                    // add it up themselves.
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        const Text('Total', style: AppTextStyles.cardTitle),
                        Text(formatEgp(total), style: AppTextStyles.cardTitle),
                      ],
                    ),
                    const SizedBox(height: 18),
                    // Destructive, and out of the thumb's way: under the sum,
                    // quiet, and still asking before it does anything.
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: _clearBasket,
                        style: TextButton.styleFrom(foregroundColor: AppColors.muted),
                        child: const Text('Empty the basket'),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12 + AppBottomNav.clearance),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    if (_failure != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          _failure!,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.meta.copyWith(color: AppColors.danger),
                        ),
                      ),
                    PrimaryButton(
                      label: _busy ? 'Placing…' : 'Place order',
                      trailingLabel: formatEgp(total),
                      onPressed: _busy ? null : () => _placeOrder(basket, methods),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// What the shop answered, drawn as the app's confirmation.
///
/// This was a receipt on its own: an order number, a status, the lines, a total
/// and one button, with a spacer holding the rest of the page empty. So a person
/// who had just placed an order never saw the heading, the sentence that says
/// which order and which store, or the way back to shopping - the screen he
/// meets first after paying was the thinnest one in the app. It is the same
/// confirmation the app already draws, with the shop's own numbers in it.
class _Placed extends StatelessWidget {
  const _Placed({
    required this.order,
    required this.onDone,
    required this.onKeepShopping,
    this.store,
    this.methodLabel,
    this.basketLeft = false,
  });

  final PlacedOrder order;
  final VoidCallback onDone;
  final VoidCallback onKeepShopping;

  /// The store the order went to, when the basket still knew it.
  final String? store;

  /// The delivery method in the shop's words, when one was picked.
  final String? methodLabel;

  /// The order stands; the basket it came from is still holding its lines.
  final bool basketLeft;

  @override
  Widget build(BuildContext context) {
    final named = store == null || store!.trim().isEmpty
        ? 'Order ${order.id} is placed. You can follow it from your orders.'
        : 'Order ${order.id} is with ${store!.trim()}. '
              'You can follow it from your orders.';
    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight - 48),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                const OtlobLogoArrival(size: LogoSize.hero, loop: false),
                const SizedBox(height: 26),
                const Text(
                  'Order placed',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.screenTitle,
                ),
                const SizedBox(height: 8),
                Text(
                  named,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMuted,
                ),
                const SizedBox(height: 24),
                _ShopReceipt(
                  order: order,
                  methodLabel: methodLabel,
                  basketLeft: basketLeft,
                ),
                const SizedBox(height: 24),
                PrimaryButton(label: 'See my orders', onPressed: onDone),
                const SizedBox(height: 8),
                PrimaryButton(
                  label: 'Keep shopping',
                  tone: ButtonTone.ghost,
                  shadow: false,
                  onPressed: onKeepShopping,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The shop's own record of the order, in the card the app uses for receipts.
class _ShopReceipt extends StatelessWidget {
  const _ShopReceipt({
    required this.order,
    this.methodLabel,
    this.basketLeft = false,
  });

  final PlacedOrder order;
  final String? methodLabel;
  final bool basketLeft;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(OtlobRadius.card),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        children: <Widget>[
          _ShopLine(label: 'Order', value: '${order.id}'),
          const SizedBox(height: 10),
          if (order.status.isNotEmpty) ...<Widget>[
            _ShopLine(label: 'Status', value: order.status),
            const SizedBox(height: 10),
          ],
          for (final line in order.lines) ...<Widget>[
            _ShopLine(
              label: line.quantity > 1
                  ? '${line.name} \u00d7 ${line.quantity}'
                  : line.name,
              value: formatEgp(line.price * line.quantity),
            ),
            const SizedBox(height: 10),
          ],
          // The shop's own arithmetic, shown: the lines, then what delivery
          // cost, then the total it charged. The method's words ride on the
          // delivery row, so the 10 EGP is a charge with a name on it.
          if (order.subTotal != null) ...<Widget>[
            _ShopLine(label: 'Subtotal', value: formatEgp(order.subTotal!)),
            const SizedBox(height: 10),
          ],
          if (order.deliveryCost != null) ...<Widget>[
            _ShopLine(label: 'Delivery', value: formatEgp(order.deliveryCost!)),
            if (methodLabel != null && methodLabel!.trim().isNotEmpty) ...<Widget>[
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  methodLabel!.trim(),
                  style: AppTextStyles.meta,
                ),
              ),
            ],
            const SizedBox(height: 10),
          ],
          const Divider(height: 18),
          _ShopLine(label: 'Total', value: formatEgp(order.total), strong: true),
          if (basketLeft) ...<Widget>[
            const SizedBox(height: 12),
            Text(
              'The shop would not empty your basket, so the same items are still in the cart.',
              textAlign: TextAlign.center,
              style: AppTextStyles.meta.copyWith(color: AppColors.mutedBlue),
            ),
          ],
        ],
      ),
    );
  }
}

/// One line of the receipt: the shop's label on the left, its value on the right.
class _ShopLine extends StatelessWidget {
  const _ShopLine({required this.label, required this.value, this.strong = false});

  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(child: Text(label, style: AppTextStyles.meta)),
        const SizedBox(width: 12),
        Text(
          value,
          style: strong
              ? AppTextStyles.cardTitle
              : AppTextStyles.body,
        ),
      ],
    );
  }
}
