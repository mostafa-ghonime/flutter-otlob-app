import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/data/api/error_copy.dart';
import 'package:otlob_app/models/catalog_api_models.dart';
import 'package:otlob_app/screens/brand/brand_menu_screen.dart';
import 'package:otlob_app/state/catalog_providers.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/widgets/app_bottom_nav.dart';
import 'package:otlob_app/widgets/error_retry.dart';
import 'package:otlob_app/widgets/identity_tile.dart';

/// The brands the catalogue sells, which are what this app's restaurants are.
///
/// A brand has a name and a menu; it has no rating, no delivery fee, no hours
/// and no photograph of its own in the catalogue, so the row shows the name and
/// the number of dishes and nothing it would have to invent.
class BrandsScreen extends ConsumerWidget {
  const BrandsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final brands = ref.watch(brandsProvider);
    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      body: SafeArea(
        bottom: false,
        child: brands.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => ErrorRetry(
            subject: 'The brands',
            message: errorSentence(error, subject: 'The brand list'),
            onRetry: () => ref.invalidate(brandsProvider),
          ),
          data: (brands) => ListView(
            padding: const EdgeInsets.fromLTRB(
              20,
              16,
              20,
              26 + AppBottomNav.clearance,
            ),
            children: <Widget>[
              const Text('Brands', style: AppTextStyles.screenTitle),
              const SizedBox(height: 6),
              Text(
                '${brands.length} brands',
                style: AppTextStyles.meta.copyWith(color: AppColors.muted),
              ),
              const SizedBox(height: 18),
              for (final brand in brands) ...<Widget>[
                _BrandRow(brand: brand),
                const SizedBox(height: 10),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _BrandRow extends StatelessWidget {
  const _BrandRow({required this.brand});

  final ApiBrand brand;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) =>
                BrandMenuScreen(brandId: brand.id, brandName: brand.name),
          ),
        ),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.line),
          ),
          child: Row(
            children: <Widget>[
              IdentityTile(name: brand.name),
              const SizedBox(width: 14),
              Expanded(
                child: Text(brand.name, style: AppTextStyles.cardTitle),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}
