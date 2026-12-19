// The banner turns on its own, keeps turning inside home, and only ever says
// what the app can keep.
//
// The first version kept its clock inside the banner's State, so any remount
// restarted the five seconds and the banner never moved. The index now lives in
// a controller above the widget tree, so a remount cannot lose it.
//
// The words are the other half. The banner used to promise a percentage, a free
// delivery and a code that nothing in the app applies, and it said "before 11
// AM" at nine at night. These tests hold both lines: no slide promises a
// discount or names a code, and a slide is only in the carousel during the part
// of the day it is true of.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/core/clock.dart';
import 'package:otlob_app/core/day_part.dart';
import 'package:otlob_app/screens/home/home_screen.dart';
import 'package:otlob_app/state/banner_provider.dart';
import 'package:otlob_app/theme/app_theme.dart';
import 'package:otlob_app/widgets/promo_banner.dart';

import '../support/harness.dart';

Widget _app(Widget child, DateTime now) => ProviderScope(
  overrides: [clockProvider.overrideWithValue(() => now)],
  child: MaterialApp(
    theme: AppTheme.light,
    home: Scaffold(body: child),
  ),
);

void main() {
  testWidgets('the banner turns on its own', (tester) async {
    final controller = BannerController(
      count: 3,
      interval: const Duration(milliseconds: 300),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          bannerProvider.overrideWith((ref) => controller),
          clockProvider.overrideWithValue(() => DateTime(2026, 12, 18, 7, 20)),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: PromoBanner()),
        ),
      ),
    );
    expect(find.text('The brands you already know, delivered'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 320));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text("Coffee o'clock"), findsOneWidget);
  });

  testWidgets('the banner still turns inside home', (tester) async {
    tester.view.physicalSize = const Size(390, 844) * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _app(const HomeScreen(), DateTime(2026, 12, 18, 7, 20)),
    );
    // The banner is built once the menu resolves and its slot has arrived, so
    // the clock starts later than the screen does.
    await tester.pump(const Duration(milliseconds: 1200));
    // Home wears the strip rather than the card, so the slide is matched by the
    // words inside that one line.
    expect(find.textContaining('The brands you already know'), findsOneWidget);
    // A strip, not a card: one line of words, and the whole banner stays inside
    // the height of a single row.
    expect(tester.getSize(find.byType(PromoBanner)).height, lessThan(60));
    await tester.pump(const Duration(seconds: 5, milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.textContaining('Coffee, cake and donuts'), findsOneWidget);
  });

  testWidgets('the evening carousel never shows the morning slide', (
    tester,
  ) async {
    final controller = BannerController(
      count: 3,
      interval: const Duration(milliseconds: 300),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          bannerProvider.overrideWith((ref) => controller),
          clockProvider.overrideWithValue(() => DateTime(2026, 12, 18, 21, 20)),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: PromoBanner()),
        ),
      ),
    );
    final seen = <String>{};
    for (var turn = 0; turn < 6; turn++) {
      for (final text in tester.widgetList<Text>(find.byType(Text))) {
        if (text.data != null) seen.add(text.data!);
      }
      await tester.pump(const Duration(milliseconds: 320));
      await tester.pump(const Duration(milliseconds: 500));
    }
    // Coffee is a morning claim; at nine at night the banner must not make it.
    expect(seen.where((s) => s.contains('Coffee')), isEmpty);
    expect(seen.contains('Dinner time'), isTrue);
    expect(seen.contains('Order ahead'), isTrue);
  });

  test('no slide promises a discount or names a code', () {
    for (final part in DayPart.values) {
      for (final slide in PromoBanner.slidesFor(part)) {
        final words = '${slide.title} ${slide.subtitle} ${slide.short}';
        expect(words.contains('%'), isFalse, reason: words);
        expect(words.toLowerCase().contains('code'), isFalse, reason: words);
        expect(words.contains('BITE10'), isFalse, reason: words);
        expect(words.toLowerCase().contains('free'), isFalse, reason: words);
        expect(words.toLowerCase().contains('off '), isFalse, reason: words);
      }
    }
  });

  test('every part of the day has something true to show', () {
    for (final part in DayPart.values) {
      expect(PromoBanner.slidesFor(part), isNotEmpty, reason: part.label);
    }
  });
}
