import 'package:flutter/material.dart';

import '../../data/catalog.dart';
import '../../models/category_item.dart';
import '../../routes.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/category_tile.dart';
import '../../widgets/page_title.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/section_header.dart';
import '../filter/filter_screen.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 26),
        children: <Widget>[
          const PageTitle(
            title: 'Explore',
            subtitle: 'Browse by category or brand',
          ),
          const SizedBox(height: 20),
          const SectionHeader(title: 'Categories', eyebrow: true),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: Catalog.categories.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 2.3,
            ),
            itemBuilder: (BuildContext context, int index) {
              final CategoryItem category = Catalog.categories[index];
              return CategoryTile(
                category: category,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (BuildContext context) => FilterScreen(
                      title: category.name,
                      products: Catalog.productsForCategory(category.id),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 24),
          const SectionHeader(title: 'Brands', eyebrow: true),
          const SizedBox(height: 12),
          for (final brand in Catalog.brands)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: BrandListRow(
                brand: brand,
                productCount: Catalog.productsForBrand(brand.name).length,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (BuildContext context) => FilterScreen(
                      title: brand.name,
                      products: Catalog.productsForBrand(brand.name),
                    ),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: 'Browse all restaurants',
            icon: Icons.storefront_outlined,
            tone: ButtonTone.ghost,
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.restaurants),
          ),
          const SizedBox(height: 18),
          Text(
            'Prices include VAT. Delivery is calculated at checkout.',
            textAlign: TextAlign.center,
            style: AppTextStyles.meta.copyWith(fontSize: 11),
          ),
        ],
      ),
    );
  }
}
