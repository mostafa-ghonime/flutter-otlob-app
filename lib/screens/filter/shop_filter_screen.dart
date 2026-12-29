import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/data/api/error_copy.dart';
import 'package:otlob_app/screens/filter/filter_screen.dart';
import 'package:otlob_app/state/catalog_providers.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/widgets/primary_button.dart';

/// The filter screen for a question that arrived in the address.
///
/// A reload or a shared link carries the question, not the answer, so the
/// screen asks the shop for it the way explore does: the same loading, the same
/// one sentence when it fails, the same empty state when the shop has nothing
/// under that brand or category. There is no bundled list behind this - a list
/// from a catalogue the shop does not sell would be a page of dishes nobody can
/// order.
class ShopFilterScreen extends ConsumerWidget {
  const ShopFilterScreen({
    required this.title,
    this.brandId,
    this.categoryId,
    this.search,
    super.key,
  });

  final String title;
  final int? brandId;
  final int? categoryId;

  /// The words the address carried, so a cold load of a search address asks
  /// the shop the same question the person typed rather than showing them a
  /// screen with no words in it.
  final String? search;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = ShopFilterQuery(
      search: search,
      brandId: brandId,
      categoryId: categoryId,
    );
    final products = ref.watch(shopFilterProductsProvider(query));
    return products.when(
      loading: () => Scaffold(
        body: SafeArea(
          child: Center(
            child: Text(
              'Asking the shop for $title…',
              style: AppTextStyles.meta,
            ),
          ),
        ),
      ),
      error: (error, _) => Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    errorSentence(error, subject: 'the $title menu'),
                    textAlign: TextAlign.center,
                    style: AppTextStyles.body,
                  ),
                  const SizedBox(height: 16),
                  PrimaryButton(
                    label: 'Try again',
                    onPressed: () =>
                        ref.invalidate(shopFilterProductsProvider(query)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      data: (products) => FilterScreen(
        title: title,
        products: products,
        initialQuery: search ?? '',
      ),
    );
  }
}
