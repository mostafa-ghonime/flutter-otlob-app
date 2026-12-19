import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otlob_app/core/result.dart';
import 'package:otlob_app/features/product/product_repository.dart';
import 'package:otlob_app/models/product.dart';

final Provider<ProductRepository> productRepositoryProvider =
    Provider<ProductRepository>((ref) => const ProductRepository());

/// One product, by id. The screen watches this and gets the three states it
/// draws: loading, a product, or a failure it can retry.
// The family's concrete type is not exported by flutter_riverpod, so the
// annotation the linter asks for cannot be written here.
// ignore: specify_nonobvious_property_types
final productDetailsProvider = FutureProvider.family<Result<Product>, String>(
  (ref, id) => ref.watch(productRepositoryProvider).fetch(id),
);
