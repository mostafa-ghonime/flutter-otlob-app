# OTLOB: case study

A coffee and food ordering app, rebuilt from a Figma community file as a real Flutter app and then wired to Firebase. The source is public in this repository, so the code below is the code that runs.

[**Live demo**](https://mostafa-ghonime.github.io/flutter-otlob-app/) · [**Figma file**](https://www.figma.com/design/bMsbBO4IuHUvK7tiOjUDnM/OTLOB-App)

![Flutter](https://img.shields.io/badge/Flutter-Dart-FF6B3D?style=flat-square)
![Firebase](https://img.shields.io/badge/Firebase-Auth%20%C2%B7%20Firestore%20%C2%B7%20FCM-FFC24B?style=flat-square)
![Figma](https://img.shields.io/badge/Figma-to%20Flutter-111827?style=flat-square)
![Tests](https://img.shields.io/badge/tests-31%20passing-2E7D32?style=flat-square)

<img src="docs/case-study/hero-3d.jpg" width="100%" alt="OTLOB home screen on a 3D phone">

## Whose work this is

The design is not mine. OTLOB is a public Figma community file, and the link above is the file itself, kept as the source of every frame in the pairs below. What is mine is the build: the Flutter implementation, the theme, the motion, the repository layer, the security rules, the tests, and the parity work that checks each screen against its frame. The demo identity in the app and in every capture is mine too, Mostafa Ghonime on a demo address, so the build is visibly my own work on someone else's design rather than a design taken and re-uploaded.

## What it is

- 12 screens: onboarding, sign in, sign up, home, explore, filter (brand and category), all restaurants, restaurant details, product details, cart, orders, profile. The filter screen serves both brand and category, so the app has 13 routes
- One theme, one cart model, 30 shared widgets, 31 tests
- A bundled catalog: 17 products, 8 categories, 3 brands, 5 restaurants and their menus, so the app opens with content and never shows an empty demo
- Firebase Auth (GitHub), Cloud Firestore behind a repository layer, per-user security rules, and an in-app notification feed
- Hand-built motion: staggered entrances, fade-through page transitions, a hero on the product photo, press feedback, and a reduced-motion gate

## Design, then code

Every pair below is the Figma frame on the left, exported from the file itself, and the running build on the right, captured at 390x844 @2x. Same height, same order, same spacing, so the two sides can be read against each other.

Ten of the twelve screens are paired here. Onboarding, restaurant details and product details get their pairs in the parity pass, next to their audit.

### Login

![](docs/figma-to-flutter/login.png)

Two fields, a remember-me row and three sign-in buttons. The frame shows the resting state; the build validates both fields and keeps the button above the keyboard when it opens.

### Sign up

![](docs/figma-to-flutter/signup.png)

Name, email and two password fields. The frame leaves them empty; the build checks the password rules before it lets the account through.

### Home

![](docs/figma-to-flutter/home.png)

Banner, categories and brands are three strips that scroll sideways on their own, and the dots follow the banner as it moves. The bell counts the signed-in account's unread notifications.

### Explore

![](docs/figma-to-flutter/explore.png)

Eight categories and three brands come from one list, and every category carries its own icon instead of a repeated cup.

### Filter by brand

![](docs/figma-to-flutter/filter-brand.png)

The pills above the grid are real filters, and the count and the grid read from the same product list.

### Filter by category

![](docs/figma-to-flutter/filter-category.png)

The category picked on Explore travels into this screen, so the chip at the top and the results can never disagree.

### All restaurants

![](docs/figma-to-flutter/restaurants.png)

The frame shows three cards and prints "124 curated spots". The build keeps that line and renders the five restaurants in the bundled catalog; the Open now, Fast delivery and Offers pills actually narrow them.

### Cart

![](docs/figma-to-flutter/cart.png)

Every stepper recalculates subtotal, delivery fee and total, and the badge on the tab counts units so it never disagrees with the header.

### Orders

![](docs/figma-to-flutter/orders.png)

Each order carries its own status colour, and the screen has a state for the days you have not ordered yet. When an account is signed in, the list comes from Firestore and the screen says which source it is showing.

### Profile

![](docs/figma-to-flutter/profile.png)

Menu rows, the address card and log out. The header reads the account Firebase signed in, and falls back to the bundled profile when nobody is signed in.

<img src="docs/case-study/ring-3d.jpg" width="100%" alt="OTLOB screens arranged in a 3D ring">

## Motion

Motion is a small system, not decoration sprinkled per screen.

- `lib/motion/app_motion.dart` holds every duration and curve in one place: 180ms for press feedback, 320ms for entrances, 260ms for the fade-through transition
- `AppMotion.staggerAt(index)` spaces the home screen's sections so the header arrives first, then the search, then the banner, then each row
- `fadeThroughRoute` is the one page transition; the product photo carries a hero between the card and the detail screen
- The cart badge and the quantity counters animate to their new value instead of snapping
- Every animation checks the platform's reduced-motion setting and renders the end state without moving

## Firebase

The Firebase layer is real code against a real project. This is exactly what is live and what is not:

| Piece | State |
| --- | --- |
| Firebase project | Live. `otlob-app-eg` (OTLOB App), Spark plan, no billing, Firestore in `eur3` |
| GitHub sign-in | Enabled on the project, with a GitHub OAuth app registered for the auth handler |
| Firestore security rules | Published, and verified with live requests: a foreign user document returns 403, a missing catalog document returns 404, a catalog write returns 403, a foreign profile write returns 403 |
| Catalog documents | Not seeded. `tool/seed_catalog.mjs` is in the repo; until it runs, the app reads the bundled catalog |
| Hosting | Configured in `firebase.json` (web build plus SPA rewrite), not deployed |
| Push sender | `workers/fcm-sender` is a ready-to-deploy Cloudflare Worker, not deployed. In-app notifications work without it |
| In-app notifications | Live code: the bell counts unread documents in `users/{uid}/notifications` |

How it is put together:

- `lib/services/app_services.dart` starts Firebase once at launch. If it cannot start, every service stays null, the screens fall back to the bundled catalog, and the UI says it is running offline instead of pretending
- `auth_service.dart` wraps `FirebaseAuth` and exposes the account as a plain model; screens never import a Firebase package
- `order_repository.dart` maps `users/{uid}/orders` documents to the app's own `Order` model, so Firestore types stop at the repository boundary
- `notification_repository.dart` watches the notification feed and marks a line read
- Checkout writes the order document; the orders screen streams the account's orders and says plainly whether it is showing Firestore, this session, or the design's sample orders

```
firestore.rules
catalog/{docId}                read: anyone    write: nobody
users/{uid}                    read/write: that account only
users/{uid}/orders/{orderId}   read: that account; create: that account, validated
users/{uid}/notifications/{id} read: that account; write: nobody
```

## Architecture

```
lib/
  app.dart          the MaterialApp: theme, routes and the first screen
  main.dart         entry point, and the one place startup waits on Firebase
  routes.dart       every route name, plus the shared page transition
  models/           plain data: product, restaurant, category, cart line, order, app user
  data/             catalog.dart, the single seed source for the bundled menu
  state/            cart_model.dart, the only mutable state in the app
  services/         Firebase behind three small interfaces: auth, orders, notifications
  motion/           durations, curves and the reduced-motion gate
  screens/          one folder per area, 12 screens
  widgets/          30 shared widgets: cards, chips, steppers, shimmer, empty state
  theme/            colours, text styles and the ThemeData every screen inherits
test/               9 files, 31 tests
tool/               seed_catalog.mjs, the catalog upload script
workers/fcm-sender/ the Cloudflare Worker that would send the pushes
docs/               the side-by-side images on this page
```

**State flow.** `Catalog` is read-only data that never changes at runtime. `CartModel`, a `ChangeNotifier` provided above the shell, is the only mutable state: screens add lines to it and listen to it. Totals, the item count and the tab badge are derived getters on that one object, so the header, the badge and the checkout button cannot show different numbers. Server data arrives through the three services and never touches the cart.

## Quality

- `flutter analyze` clean, release web build clean
- 31 tests: cart arithmetic and merging, the cart screen's totals and empty state, the home skeleton and search, the onboarding walk, product options and price changes, login validation, asset decoding, currency and date formatting
- Screens fall back to the bundled data and say so, so no screen can fail into a blank page

## Honest status

- The GitHub sign-in path is configured but has not been exercised end to end in a hosted build yet: the demo on GitHub Pages is the earlier static build, and the Firebase build runs locally
- The catalog is bundled, not seeded: Firestore is empty until `tool/seed_catalog.mjs` runs with a service account
- Hosting and the push worker are configured and ready, not deployed
- Payment is cash on delivery; the card row in the design is a placeholder and stays one
- Everything runs on the Firebase free plan; nothing here needs billing
- The login heading is the one deliberate correction to the design: the frame spells it "Hi, Wecome Back!" and it reads "Hi, Welcome Back!" here, because a public case study is read as its author's own writing

## Deviations

- The Settings screen draws four switches; this build keeps one. Order updates is real, and with it off the app writes no notifications. Offers and new items, Sounds and Email receipts were removed because nothing in the build backs them: there are no offer messages, no tone, and no email. The line above them says what the app actually does.
- The typeface is not the file's. The Figma file could not be read for it: it opens view-only and signed out, and the family and weights sit behind inspection. Rather than substitute a lookalike, the build keeps the family it already uses, and its type is set at the size the design's line breaks land on. This is a deliberate difference, not a match.
- The GitLab button is drawn for design parity only. Firebase Authentication has no GitLab provider, so the button is present, sits where the frame puts it, and does nothing when pressed: no request, no message, no navigation. GitHub is the one provider wired to a real sign-in.

## Design credit

The interface comes from the Figma community file [OTLOB App](https://www.figma.com/design/bMsbBO4IuHUvK7tiOjUDnM/OTLOB-App). The implementation, the Firebase layer and the motion system in this repository are mine. The design is reproduced faithfully, with one deliberate exception: the frame misspells the login heading ("Wecome Back") and it is corrected here. Every other string follows the frame, including where two frames disagree.

## Contact

Mostafa Ghonime · [GitHub](https://github.com/mostafa-ghonime) · [LinkedIn](https://www.linkedin.com/in/mostafaghonime10) · mostafaghonime1@gmail.com
