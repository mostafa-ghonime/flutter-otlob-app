import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otlob_app/services/ratings_store.dart';
import 'package:otlob_app/state/auth_providers.dart';
import 'package:otlob_app/state/store_providers.dart';

/// Whose ratings the app is showing.
///
/// The shop's account when there is one, because that is the account a person
/// orders with; the app's own account next; nothing at all when nobody is
/// signed in, and then the stars are not drawn - a rating that cannot be kept
/// for anybody is a control that does nothing.
final Provider<String?> ratingsOwnerProvider = Provider<String?>((ref) {
  final shop = ref.watch(apiSessionProvider);
  final shopEmail = shop?.email.trim().toLowerCase() ?? '';
  if (shopEmail.isNotEmpty) {
    return 'shop:$shopEmail';
  }
  final uid = ref.watch(authProvider)?.user?.uid ?? '';
  if (uid.isNotEmpty) {
    return 'app:$uid';
  }
  return null;
});

/// The person's own ratings, one per dish, on this device.
///
/// Keyed by the shop's product id, which is the id every screen already uses,
/// and scoped to the account above. Changing account rebuilds this and reads
/// that account's ratings, so one person's stars never show up under another
/// person's name.
class RatingsModel extends Notifier<Map<String, int>> {
  String? _owner;

  @override
  Map<String, int> build() {
    final owner = ref.watch(ratingsOwnerProvider);
    _owner = owner;
    if (owner == null) {
      return const <String, int>{};
    }
    unawaited(_load(owner));
    return const <String, int>{};
  }

  Future<void> _load(String owner) async {
    final saved = await RatingsStore.read(owner);
    // The account may have changed while the read was in flight; the older
    // answer is not this account's.
    if (_owner != owner) {
      return;
    }
    state = saved;
  }

  /// The person's rating of one dish, or null when they have not rated it.
  int? ratingOf(int productId) => state['$productId'];

  /// Rates a dish. Tapping the star that is already the rating takes it back,
  /// which is the only way to undo one.
  void rate(int productId, int stars) {
    final owner = _owner;
    if (owner == null) {
      return;
    }
    final next = Map<String, int>.from(state);
    if (next['$productId'] == stars) {
      next.remove('$productId');
    } else {
      next['$productId'] = stars.clamp(1, 5);
    }
    state = next;
    unawaited(RatingsStore.write(owner, next));
  }
}

final NotifierProvider<RatingsModel, Map<String, int>> ratingsProvider =
    NotifierProvider<RatingsModel, Map<String, int>>(RatingsModel.new);
