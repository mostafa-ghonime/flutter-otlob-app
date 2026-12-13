import 'package:flutter/material.dart';

import '../../data/catalog.dart';
import '../../motion/app_motion.dart';
import '../../widgets/fade_slide_in.dart';
import '../../models/category_item.dart';
import '../../routes.dart';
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
              mainAxisSpacing: 13,
              crossAxisSpacing: 12,
              childAspectRatio: 2.244,
            ),
            itemBuilder: (BuildContext context, int index) {
              final CategoryItem category = Catalog.categories[index];
              // The tiles arrive one after another, capped so a long grid
              // never keeps the last one waiting. Row 155.
              return FadeSlideIn(
                delay: AppMotion.staggerAt(index),
                child: CategoryTile(
                  category: category,
                  onTap: () => Navigator.of(context).push(
                    fadeThroughRoute<void>(
                      builder: (BuildContext context) => FilterScreen(
                        title: category.name,
                        products: Catalog.productsForCategory(category.id),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 24),
          const SectionHeader(title: 'Brands', eyebrow: true),
          const SizedBox(height: 12),
          for (int i = 0; i < Catalog.brands.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              // The brands follow the tiles on the same stagger. Row 155.
              child: FadeSlideIn(
                delay: AppMotion.staggerAt(Catalog.categories.length + i),
                child: BrandListRow(
                  brand: Catalog.brands[i],
                  productCount: Catalog.productsForBrand(
                    Catalog.brands[i].name,
                  ).length,
                  onTap: () => Navigator.of(context).push(
                    fadeThroughRoute<void>(
                      builder: (BuildContext context) => FilterScreen(
                        title: Catalog.brands[i].name,
                        products: Catalog.productsForBrand(
                          Catalog.brands[i].name,
                        ),
                      ),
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
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.restaurants),
          ),
        ],
      ),
    );
  }
}
