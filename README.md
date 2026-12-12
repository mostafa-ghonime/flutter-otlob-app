# OTLOB

A food ordering app built in Flutter from a Figma design: browse brands and categories, open a restaurant, pick options, and check out.

The design was analysed screen by screen, drawn as a widget tree, and then built. Every screen in the file exists in the app, including the states the design left out (empty cart, no orders, no search results, loading, error).

## Screens

| | | |
|---|---|---|
| Onboarding (3 pages) | Login | Sign up |
| Home | Explore | Filter by brand / category |
| All restaurants | Product details | Restaurant menu |
| Cart | Orders | Profile |

Screenshots of the running app are in [`docs/screenshots`](docs/screenshots).

## What is inside

- **One cart model** (`lib/state/cart_model.dart`) that every screen reads, so the bottom nav badge, the cart header and the totals can never disagree.
- **One coral token** for the whole app. The design used three near-identical corals (#FF5C39, #F95738, #FF5A36); they are collapsed into `AppColors.primary`.
- **One filter screen** behind both "filter by brand" and "filter by category", and one product page that handles products with and without option groups. The design drew each twice.
- **Static catalog** (`lib/data/catalog.dart`). There is no backend in scope, so products, restaurants and orders live in code.
- **Emoji artwork** instead of photography: the build ships without image assets, so each item is drawn as its pastel tint plus its emoji.

## Structure

```
lib/
  app.dart            MaterialApp, routes, CartScope
  routes.dart         named routes, one per screen
  theme/              colours, type scale, Material theme
  models/             product, option group, restaurant, cart line, order
  data/catalog.dart   the catalog the app draws
  state/              cart model (ChangeNotifier)
  widgets/            the shared pieces: cards, chips, steppers, states
  screens/            one folder per screen
test/
  state/              cart maths
  utils/              currency and greeting formatting
  widget/             onboarding, login, home, cart, product options
```

## Run it

```bash
flutter pub get
flutter run              # phone or emulator
flutter run -d chrome    # browser
```

## Test it

```bash
flutter analyze   # No issues found
flutter test      # 24 tests
```

## Built with

Flutter 3.35 · Dart 3.9 · no third party packages · Poppins (SIL Open Font License, bundled from the Google Fonts repository)

---

## بالعربي

تطبيق توصيل أكل مبني بـ Flutter من تصميم فيجما: تصفح البراندات والأقسام، افتح مطعم، اختار الحجم ومستوى الحرقة، وأضف للسلة واطلب.

- كل الشاشات اللي في التصميم اتبنت، ومعاها الحالات اللي التصميم سايبها: سلة فاضية، مفيش أوردرات، مفيش نتائج بحث، تحميل، وخطأ.
- السلة واحدة لكل الشاشات، فالكاونتر اللي على الشريط تحت بيقرأ من نفس الموديل.
- التصميم كان فيه تلات درجات كورال متقاربين، اتوحدوا في لون واحد.
- الصور مستبدلة بإيموجي وخلفية ملونة، لأن المشروع مافيهوش أصول صور.
