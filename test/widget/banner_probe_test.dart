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
    // Home wears the card, not the strip: the full banner with its kicker,
    // its headline and the illustration inside it, above the categories rail.
    expect(find.textContaining('The brands you already know'), findsOneWidget);
    expect(tester.getSize(find.byType(PromoBanner)).height, greaterThan(150));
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

  // The defect this widget shipped with: one transition tween for both
  // children sent the outgoing slide to the right, which is where the incoming
  // one came from, so for the whole turn both headlines were printed on top of
  // each other with both pills and both dishes behind them. These two tests
  // measure the turn itself, at the instant it used to be broken, rather than
  // the slides either side of it.
  testWidgets('a turn never puts two headlines in the same place', (
    tester,
  ) async {
    // A full second between turns, so the measurement below lands inside one
    // turn instead of inside the next one.
    final controller = BannerController(
      count: 3,
      interval: const Duration(seconds: 1),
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
    await tester.pump(const Duration(milliseconds: 1020));
    // Half way through the six hundred milliseconds the card takes to turn.
    await tester.pump(const Duration(milliseconds: 300));
    final leaving = tester.getRect(
      find.text('The brands you already know, delivered'),
    );
    final arriving = tester.getRect(
      find.text('Coffee, cake and donuts, from the counter'),
    );
    expect(leaving.overlaps(arriving), isFalse);
    // And they are apart because they travel in opposite directions, not
    // because one of them has already gone: both are on screen, side by side.
    expect(leaving.left, lessThan(arriving.left));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('The brands you already know, delivered'), findsNothing);
  });

  testWidgets('the dots move with the turn instead of snapping', (
    tester,
  ) async {
    final controller = BannerController(
      count: 3,
      interval: const Duration(seconds: 1),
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
    // The dots carry a margin, the focus rings around them do not: this is the
    // dot itself, not its tap target.
    final dots = find.descendant(
      of: find.byType(PromoBanner),
      matching: find.byWidgetPredicate(
        (w) => w is AnimatedContainer && w.margin != null,
      ),
    );
    List<double> widths() => <double>[
      for (var i = 0; i < dots.evaluate().length; i++)
        tester.getSize(dots.at(i)).width,
    ];
    await tester.pump(const Duration(milliseconds: 20));
    final resting = widths().toSet();
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pump(const Duration(milliseconds: 300));
    final midTurn = widths().toSet();
    // Mid-turn neither indicator is at a resting size: they are travelling with
    // the card rather than jumping to their new size before it arrives. The
    // version this replaced animated in 180ms, so by half way through the turn
    // the pair was already sitting at its final widths, swapped.
    expect(midTurn, isNot(resting), reason: '$resting -> $midTurn');
  });

  testWidgets('the clock stops while the app is out of sight', (tester) async {
    addTearDown(
      () => tester.binding.handleAppLifecycleStateChanged(
        AppLifecycleState.resumed,
      ),
    );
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
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    // A timer left running behind a hidden tab brings the reader back to a
    // banner several slides on, or caught mid-turn.
    expect(find.text('The brands you already know, delivered'), findsOneWidget);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 320));
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text("Coffee o'clock"), findsOneWidget);
  });

  testWidgets('the card decodes its photograph at the size it draws it', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844) * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _app(const HomeScreen(), DateTime(2026, 12, 18, 7, 20)),
    );
    await tester.pump(const Duration(milliseconds: 1200));
    final cardWidth = tester.getSize(find.byType(PromoBanner)).width;
    final images = tester.widgetList<Image>(
      find.descendant(
        of: find.byType(PromoBanner),
        matching: find.byType(Image),
      ),
    );
    expect(images, isNotEmpty);
    for (final image in images) {
      expect(image.image, isA<ResizeImage>());
      expect(
        (image.image as ResizeImage).width,
        (cardWidth * 2).round(),
        reason:
            'decoded wider than the card is drawn, which is the memory the '
            'resize was there to save',
      );
    }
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
