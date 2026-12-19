// A design of the home screen, drawn in code so it can be looked at rather than
// described. Not wired into the app: this is the still that gets approved
// before the screen is rebuilt.
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/data/catalog.dart';
import 'package:otlob_app/design_system/design_system.dart';
import 'package:otlob_app/design_system/glyphs/category_glyph.dart';
import 'package:otlob_app/models/category_item.dart';
import 'package:otlob_app/models/product.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/theme/app_theme.dart';

void main() {
  setUpAll(() async {
    final poppins = FontLoader('Poppins')
      ..addFont(rootBundle.load('assets/fonts/Poppins-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Poppins-Medium.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Poppins-SemiBold.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Poppins-Bold.ttf'));
    await poppins.load();
    final icons = File(
      '/tmp/sdk/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    );
    final loader = FontLoader('MaterialIcons')
      ..addFont(
        Future<ByteData>.value(
          ByteData.sublistView(Uint8List.fromList(icons.readAsBytesSync())),
        ),
      );
    await loader.load();
  });

  testWidgets('home concept', (tester) async {
    tester.view.physicalSize = const Size(390, 844) * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final key = GlobalKey();
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(size: Size(390, 844)),
        child: MaterialApp(
          theme: AppTheme.light,
          debugShowCheckedModeBanner: false,
          home: RepaintBoundary(
            key: key,
            child: const ColoredBox(color: OtlobColors.paper, child: _Concept()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    // The photographs decode asynchronously; without this the still is drawn
    // with empty boxes where the pictures belong.
    await tester.runAsync(() async {
      for (final product in Catalog.products) {
        if (product.imageAsset != null) {
          await precacheImage(
            AssetImage(product.imageAsset!),
            tester.element(find.byType(Scaffold).first),
          );
        }
      }
    });
    await tester.pump();
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      File('/tmp/home-concept.png').writeAsBytesSync(data!.buffer.asUint8List());
    });
  });
}

class _Concept extends StatelessWidget {
  const _Concept();

  @override
  Widget build(BuildContext context) {
    final latte = Catalog.productById('vanilla-latte')!;
    final rows = Catalog.products
        .where((p) => p.imageAsset != null && p.id != latte.id)
        .take(3)
        .toList();
    return Scaffold(
      backgroundColor: OtlobColors.paper,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 0, 32),
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.only(right: 20),
              child: Row(
                children: <Widget>[
                  const OtlobLogo(size: LogoSize.appBar, clearSpace: false),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Thursday, 3:10 pm',
                      style: AppTextStyles.meta.copyWith(
                        color: OtlobColors.inkSoft,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                  const Icon(Icons.notifications_none_rounded, size: 22),
                ],
              ),
            ),
            const SizedBox(height: 18),
            // The opening: one deliberate thing, with the reason attached.
            Padding(
              padding: const EdgeInsets.only(right: 20),
              child: Container(
                padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
                decoration: BoxDecoration(
                  color: OtlobColors.ink,
                  borderRadius: BorderRadius.circular(OtlobRadius.sheet),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: OtlobColors.brand,
                            borderRadius: BorderRadius.circular(OtlobRadius.pill),
                          ),
                          child: Text(
                            'Your Thursday',
                            style: AppTextStyles.meta.copyWith(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: OtlobColors.ink,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '4 of your last 5 weeks',
                          style: AppTextStyles.meta.copyWith(
                            fontSize: 10.5,
                            color: OtlobColors.cream.withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      latte.name,
                      style: AppTextStyles.display.copyWith(
                        fontSize: 30,
                        color: OtlobColors.cream,
                        height: 1.08,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'From ${latte.brand} · medium, oat milk · 120 EGP',
                      style: AppTextStyles.body.copyWith(
                        color: OtlobColors.cream.withValues(alpha: 0.66),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: <Widget>[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 11,
                          ),
                          decoration: BoxDecoration(
                            color: OtlobColors.brand,
                            borderRadius: BorderRadius.circular(OtlobRadius.pill),
                          ),
                          child: Text(
                            'Order it again',
                            style: AppTextStyles.meta.copyWith(
                              fontWeight: FontWeight.w700,
                              color: OtlobColors.ink,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Text(
                          'Change it',
                          style: AppTextStyles.meta.copyWith(
                            color: OtlobColors.cream.withValues(alpha: 0.8),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 26),
            Padding(
              padding: const EdgeInsets.only(right: 20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Text('What are you after?', style: AppTextStyles.section),
                  const Spacer(),
                  Text(
                    'See all',
                    style: AppTextStyles.meta.copyWith(
                      color: OtlobColors.brandStrong,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            // Categories that are not one box repeated: each carries its own
            // weight, and the one that is his usual is filled.
            SizedBox(
              height: 96,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.only(right: 20),
                children: <Widget>[
                  _Category(category: Catalog.categories[1], filled: true),
                  _Category(category: Catalog.categories[3]),
                  _Category(category: Catalog.categories[0], wide: true),
                  _Category(category: Catalog.categories[5]),
                ],
              ),
            ),
            const SizedBox(height: 26),
            // The grid is not a matrix: one large card, two small ones.
            Padding(
              padding: const EdgeInsets.only(right: 20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    flex: 5,
                    child: _Dish(product: rows.first, tall: true),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 4,
                    child: Column(
                      children: <Widget>[
                        _Dish(product: rows[1]),
                        const SizedBox(height: 12),
                        _Dish(product: rows[2]),
                      ],
                    ),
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

class _Category extends StatelessWidget {
  const _Category({required this.category, this.filled = false, this.wide = false});

  final CategoryItem category;
  final bool filled;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: Container(
        width: wide ? 148 : 106,
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: BoxDecoration(
          color: filled ? OtlobColors.ink : OtlobColors.surface,
          borderRadius: BorderRadius.circular(OtlobRadius.card),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            CategoryGlyph(
              id: category.id,
              size: wide ? 30 : 24,
              color: filled ? OtlobColors.cream : OtlobColors.ink,
            ),
            Text(
              category.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.meta.copyWith(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: filled ? OtlobColors.cream : OtlobColors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Dish extends StatelessWidget {
  const _Dish({required this.product, this.tall = false});

  final Product product;
  final bool tall;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: OtlobColors.surface,
        borderRadius: BorderRadius.circular(OtlobRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          AspectRatio(
            aspectRatio: tall ? 1 : 1.5,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(OtlobRadius.field),
              child: product.imageAsset == null
                  ? const AbsentPhoto()
                  : Image.asset(product.imageAsset!, fit: BoxFit.cover),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            product.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.cardTitle.copyWith(fontSize: tall ? 15 : 12.5),
          ),
          const SizedBox(height: 4),
          Text(
            '${product.price.toStringAsFixed(0)} EGP',
            style: AppTextStyles.price.copyWith(
              fontSize: tall ? 14 : 12,
              color: OtlobColors.brandStrong,
            ),
          ),
        ],
      ),
    );
  }
}
