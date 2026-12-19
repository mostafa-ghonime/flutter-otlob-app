import 'package:otlob_app/core/result.dart';
import 'package:otlob_app/data/catalog.dart';
import 'package:otlob_app/dev/state_harness.dart';
import 'package:otlob_app/models/product.dart';

/// Reads a product before the screen can price it.
///
/// The catalog is bundled in this build, so the answer comes from memory, but
/// the screen goes through a repository so it never talks to the data source
/// itself. When the menu moves to Firestore, this is the only class that
/// changes.
class ProductRepository {
  const ProductRepository();

  /// The wait stands in for a fetch, and the failure path is reachable through
  /// the state harness so the error state can be seen and tested.
  Future<Result<Product>> fetch(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (forcedState('product') == 'error') {
      return const FailureResult<Product>(
        Failure(
          'This product could not be loaded just now.',
          code: 'product.fetch',
        ),
      );
    }
    final product = Catalog.maybeProductById(id);
    if (product == null) {
      return const FailureResult<Product>(
        Failure('This product is not on the menu.', code: 'product.missing'),
      );
    }
    return Ok<Product>(product);
  }
}
