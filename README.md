# OTLOB: a coffee chain's ordering app, built to the frame

OTLOB is a coffee and food ordering app for a multi-brand chain: five brands under one roof, a menu of seventeen drinks and dishes, a cart, an account, and an order that can be tracked from the kitchen to the door.

The design existed first, as a public Figma community file by Kemo Tamer. The work here was to turn it into a product: every screen built, every flow finished, the order actually written to an account, and each screen checked against its frame with the difference measured rather than guessed.

[**Live demo**](https://mostafa-ghonime.github.io/flutter-otlob-app/) · [**Firebase Hosting**](https://otlob-app-eg.web.app) · [**Figma file**](https://www.figma.com/design/bMsbBO4IuHUvK7tiOjUDnM/OTLOB-App)

![Flutter](https://img.shields.io/badge/Flutter-Dart-FF6B3D?style=flat-square)
![Firebase](https://img.shields.io/badge/Firebase-Auth%20%C2%B7%20Firestore%20%C2%B7%20FCM-FFC24B?style=flat-square)
![Figma](https://img.shields.io/badge/Figma-to%20Flutter-111827?style=flat-square)
![Tests](https://img.shields.io/badge/tests-46%20passing-2E7D32?style=flat-square)

<img src="docs/case-study/hero-3d.jpg" width="100%" alt="OTLOB home screen on a 3D phone">

## What a client is buying

A customer opens the app, picks a brand or a category, finds a drink in three taps, adds it, and places an order that lands on their account and can be followed afterwards. If the connection is not there, the app still opens with the full menu and says so in one line, instead of showing a spinner or an empty screen.

That is the whole commercial case: an ordering funnel that works end to end, on a phone, with the design the business signed off, and without a blank screen or a dead end anywhere in it.

- 12 screens across 13 routes: onboarding, sign in, sign up, home, explore, filters, all restaurants, restaurant detail, product detail, cart, orders, profile
- The order is a real document on the customer's account, written by the app, protected by security rules that allow only the account that owns it
- The menu ships inside the app, so a demo, a pitch or a phone in airplane mode never shows an empty catalogue. Firestore takes over when the catalogue is seeded
- 34 shared widgets, 46 tests, 173 logged checks against the design

## The problems this build surfaced

A case study that only shows finished screens tells a client nothing about what working with me is like. These are the faults this app had, how each one was caught, and what changed. Every one of them was found by using the app the way a customer would, or by measuring it, not by reading the code and hoping.

**1. A person who had just signed up was sent back to the login screen.** The account was created correctly, and the app still put them at the door. It kept its own copy of the session, filled in by Firebase's state stream, and that stream carries a null user for a moment while a sign up is still finishing. The route gate read the copy, decided nobody was signed in, and refused the home screen. Worse, it was not only sign-up: with the app now drawing before Firebase answers, a link that opens on a protected screen was refused and never revisited, because the gate was reading the session value its first build had captured, which was null.

Caught by driving a release build as a customer on a phone-sized viewport, and confirmed against the account itself: the account existed in Firebase while the app behaved as though it did not.

What changed: the session is read from Firebase at the moment a decision is needed, never from a copy, and the app follows the session in both directions. A sign up lands on Home the moment the session exists, even if the screen asked for a route first; a session that ends, by signing out or by expiring, goes to the login screen at once and takes the screen it was on with it. Four tests cover it, and all four fail against the code as it was before, which is the only proof worth having that a bug is gone.

**2. Two orders became one.** The order number counted from 10246 every time the app started, and that number was also the document id. The second order from a second session wrote over the first: a customer would have lost an order without being told. Caught by placing orders from two separate sessions and reading the account in Firestore, where one document sat where there should have been two. What changed: the next number follows the orders already on the account, and Firestore picks the document id, so no order can overwrite another.

**3. The same order appeared twice.** An order placed in the session is also written to the account, and the screen printed both lists one after the other. Caught in the same pass. What changed: the two lists merge on the order number, newest first.

**4. The app showed nothing for up to five seconds at start.** The first frame waited for Firebase, capped at five seconds, so a slow connection was a blank screen. Measured: first contentful paint at 4.87, 4.94 and 5.19 seconds across three runs. What changed: the app draws on the bundled menu immediately and Firebase comes up behind it, with one line above the app that waits two seconds before it says anything, so a fast connection never sees it. Measured again with the same method: 1.53, 1.54 and 1.66 seconds.

**5. The settings rows painted on nothing.** Each row sat inside a coloured box, and a box between a row and the surface above it hides the row's ink and its background. Flutter says so in debug and it is easy to scroll past. Caught the first time that screen was pumped in a test. What changed: the card is a surface with a shape rather than a coloured box.

**6. "1 items".** The cart header said it, and so did an order card and a restaurant header. Caught by reading the screen as a customer would. What changed: all three count.

**7. A header that printed a number it did not know.** The restaurants screen printed "124 curated spots" above whatever the list held, so a filtered result of five read as 124. Caught by emptying the list. What changed: the count is the length of the list.

**8. The home screen overflowed its cards.** The product card's inner column had no bounded height and the grid sized each row to its tallest card, which threw a layout overflow on Home. Caught by building the screen at the design's own size. What changed: the card's column is bounded.

**9. The demo was two people.** The catalogue named one demo address while every capture was taken on a different review account, so the settings and profile screens in the case study showed a name that was not the demo's. Caught by reading the captures against each other. What changed: one demo identity, everywhere.

**10. The evidence was wrong before the app was.** The first motion recordings opened on a missing-glyph box where a waving hand should be, because the emoji font had not loaded when the first frame was grabbed, and the next ones opened on the page transition with the outgoing screen ghosting behind the incoming one. Caught by watching the recordings frame by frame. What changed: the recorder waits for fonts to settle and starts after the transition, and every clip now opens on the screen at rest.

## Measured, not asserted

All of these come from a script driving the release web build at 390x844, 2x, signed in as the demo account. Headless browser on a software renderer, so each figure is a floor: a real phone is faster, never slower.

| What | Before | After |
| --- | --- | --- |
| First contentful paint, three runs | 4.87s / 4.94s / 5.19s | 1.53s / 1.54s / 1.66s |
| Home scroll, settled (median / 95th / worst frame) | 16.7 / 16.8 / 16.8 ms | unchanged |
| Filter grid scroll | 16.7 / 16.7 / 16.8 ms | unchanged |
| Restaurant detail scroll, the heaviest page | 16.7 / 16.7 / 16.8 ms | unchanged |
| Memory, JS heap across screens | 26.6 to 30.0 MB, no climb | unchanged |
| Tests | 31 | 46, green |

The one long frame anywhere is the first scroll after a cold load (95th percentile 133ms, worst 333ms), while images are still decoding. The same screen scrolled again holds 16.8ms, which is why the number is reported twice rather than once.

`flutter analyze` reports 69 notices, every one of them the same Flutter SDK deprecation of `package:flutter/material.dart`. Nothing in this app. They are left alone on purpose, with the reason in `docs/build-notes.md`: a repo-wide import rename is a large diff for a lint, and it belongs in its own commit if the SDK settles.

## Decisions worth knowing about

- **Parity is measured, from the captures.** The file opens view-only, with no inspect panel, so every frame was captured and each screen is compared to its capture element by element. A row closes only after the measurement: a curve fit for a corner radius, a clean-step edge for a scale, sampled pixels for a colour, a ruler overlay for spacing. 176 rows in `docs/parity/parity-log.md`, each with the fault, the change and how it was closed.
- **Motion is a system, not decoration.** One file holds every duration: 130ms for a press answering back, 240ms for a list entering, 360ms for a page arriving, 55ms between two items of a staggered list, 380ms for the product photograph travelling between two screens. Every animation checks the platform's reduced-motion setting and draws the end state without moving.
- **The session decides access, in one place.** Screens do not each decide whether a person may be there. One gate does, in both directions, and the tests hold it to that.
- **The bundled menu is the floor.** The app never shows an empty catalogue because a network is missing.
- **Favourites were deliberately not built.** The design draws a heart on the product and restaurant headers and nowhere else: no list, no empty state, no place a saved item would live. The heart toggles the icon on the screen it sits on and forgets when the screen closes. That is a scope decision, recorded in `docs/decisions.md`, not a gap.

## The screens, beside their frames

Every pair below is the Figma frame on the left, captured from the file at the design's own size, and the running build on the right, captured at 390x844 @2x. Same height, same order, same spacing, so the two sides can be read against each other.

Ten of the thirteen screens are paired here. Onboarding, restaurant details and product details get their pairs in the parity pass, next to their audit. The bottom navigation's pair sits in the same folder as `bottom-nav.png`.

### Login

![](docs/figma-to-flutter/login.png)

Two fields, a remember-me row and three sign-in buttons. The frame shows the resting state; the build validates both fields and keeps the button above the keyboard when it opens. `Forgot password` sends Firebase's reset mail to the address in the field and says which happened, so the button never looks like it did nothing.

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

The frame shows three cards and prints "124 curated spots". The build prints the count it has: five with nothing filtered, and the number follows the Open now, Fast delivery and Offers pills as they narrow the list. A fixed line over a filtered list reads as 124 for five restaurants.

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

## Under the hood

Firebase is not a screenshot in this build. The app talks to a live project through three small services, and the screens never import a Firebase package.

- `app_services.dart` starts Firebase once, behind the first frame. If it cannot start, every service stays null, the screens fall back to the bundled menu and the app says so in one line
- `auth_service.dart` wraps `FirebaseAuth` and exposes the account as a plain model
- `order_repository.dart` maps `users/{uid}/orders` documents to the app's own `Order` model, so Firestore types stop at the repository boundary
- `notification_repository.dart` watches the feed and marks a line read
- Checkout writes the order document; the orders screen streams the account's orders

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
  main.dart         entry point: draws the app, then starts Firebase behind it
  routes.dart       every route name, plus the shared page transition
  models/           plain data: product, restaurant, category, cart line, order, app user
  data/             catalog.dart, the single seed source for the bundled menu
  state/            cart_model.dart, the only mutable state in the app
  services/         Firebase behind three small interfaces: auth, orders, notifications
  motion/           durations, curves and the reduced-motion gate
  screens/          one folder per area, 12 screens
  widgets/          34 shared widgets: cards, chips, steppers, shimmer, empty state
  theme/            colours, text styles and the ThemeData every screen inherits
test/               13 files, 46 tests
tool/               seed_catalog.mjs, the catalog upload script
workers/fcm-sender/ the Cloudflare Worker that would send the pushes
docs/               the side-by-side images on this page
```

**State flow.** `Catalog` is read-only data that never changes at runtime. `CartModel`, a `ChangeNotifier` provided above the shell, is the only mutable state: screens add lines to it and listen to it. Totals, the item count and the tab badge are derived getters on that one object, so the header, the badge and the checkout button cannot show different numbers. Server data arrives through the three services and never touches the cart.

## Where the build differs from the file

The frame is the reference. Where the build does not follow it, the frame's own wording, the app's wording and the reason are here. Nothing is quietly changed.

- **The cart's primary button.** Frame: "Proceed to Checkout". App: "Place order". The design has no checkout screen, so the press commits the order, writes it to the account and names it in a snackbar. A label that promises a step which does not exist is the wrong label.
- **The product photographs.** Frame: one photograph in both slots of the Latte grid, the same cup and saucer for Vanilla Latte and Dark Chocolate Latte. App: every product carries its own image, because two different drinks drawn with one identical picture read as an unfinished catalogue.
- **The two primary buttons.** Frame: "Login" and "Sign Up". App: "Log in" and "Sign up". "Login" is a noun; the action is "log in".
- **The auth links and the remember row.** Frame: "Don't have an account ? Sign Up", "Remember Me", "Forgot Password". App: "Don't have an account? Sign up", "Remember me", "Forgot password". A space before a question mark and a capital mid-sentence are template residue, not a decision.
- **The signup field labels.** Frame: "Email Address", "Phone Number". App: "Email address", "Phone number", so the four labels on the two auth screens read the same way.
- **The sample address in the login field.** Frame: a real-looking address inside the field. App: an empty field with the label above it. An address in a sign-in field reads as an account someone else already owns.
- **"Choose your side".** Frame: the burger option group titled "Choose your side", with Single, Double and Triple patty under it. App: "Choose your size". A side is a side dish; there is none in that group. The options and their prices are the frame's.
- **The login heading.** The frame spells it "Hi, Wecome Back!". It reads "Hi, Welcome Back!" here, because a public case study is read as its author's writing.
- **The typeface.** The file opens view-only and signed out, and the family sits behind inspection. The build keeps the family it already uses, set to the size the design's line breaks land on. A close lookalike would break every line somewhere else and leave no way to tell which differences were mine.
- **The GitLab button.** Drawn for parity and present where the frame puts it, but Firebase Authentication has no GitLab provider, so it does nothing when pressed: no request, no message, no navigation. GitHub is the one provider wired to a real sign-in.
- **The settings switches.** The frame draws four; the build keeps one. Order updates is real. Offers, sounds and email receipts were removed because nothing in the build backs them, and the line above them says what the app actually does.

## What is live, and what is not

| Piece | State |
| --- | --- |
| Firebase project | Live: `otlob-app-eg`, free plan, no billing |
| Sign up, sign in, orders, address book, notifications | Working against the live project, exercised end to end on a release build |
| GitHub sign-in | Working. Configured on the project with an OAuth app, and the handoff completes in a normal browser from the hosted demo |
| Firestore security rules | Published, and checked with live requests: a foreign profile read returns 403, a foreign write 403, a catalog write 403 |
| Catalogue in Firestore | Not seeded. `tool/seed_catalog.mjs` is in the repo; until it runs the app reads the bundled menu |
| Hosting | Deployed: the release web build is live on `otlob-app-eg` at https://otlob-app-eg.web.app and https://otlob-app-eg.firebaseapp.com |
| The push worker | Configured, not deployed |
| Payment | Cash on delivery. The card row in the design is a placeholder and stays one |
| The demo link | The current build, published to GitHub Pages from main, and the same build served by Firebase Hosting at https://otlob-app-eg.web.app |
| Android | The project is complete and configured: package `com.mostafaghonime.otlob_app`, label OTLOB, minSdk 24, internet permission in the main manifest, and the Android app registered in the Firebase project with its values in `lib/firebase_options.dart`. Not run on a device from here yet. Every capture in this README comes from the web build at the same 390x844 logical size |

## Run it on Android

The repository is a complete Android project. Open the folder in Android Studio, let Gradle finish syncing, pick a device or an emulator and press Run. From a terminal it is `flutter run` in the same folder. It was built with Flutter 3.50.3 and targets the SDK that version reports.

The first launch works with no setup: the catalogue ships inside the binary, so the app opens on 17 products, 8 categories, 3 brands and 5 restaurants instead of an empty screen.

Firebase on Android is already wired: the Android app is registered in the same project under the package name `com.mostafaghonime.otlob_app`, and `lib/firebase_options.dart` carries its values, so the app signs in and reads Firestore on a device without a `google-services.json` in the tree. If you would rather use the gradle plugin, download `google-services.json` from the project settings into `android/app/` and add the plugin; the options in the Dart file win either way.

GitHub sign-in on Android is the one piece that still needs a fingerprint: add the app's SHA-1 in the Firebase console and on the GitHub OAuth app before that provider will answer. Email and password sign-in needs no fingerprint.

## Design credit

The interface is designed by Kemo Tamer, published as the public Figma community file [OTLOB App](https://www.figma.com/design/bMsbBO4IuHUvK7tiOjUDnM/OTLOB-App). The implementation, the Firebase layer, the motion system, the security rules, the tests and the parity work in this repository are mine. The demo identity in the app and in every capture is mine, so the build is visibly my own work on someone else's design rather than a design re-uploaded.

Mostafa Ghonime · [GitHub](https://github.com/mostafa-ghonime) · [LinkedIn](https://www.linkedin.com/in/mostafaghonime10) · mostafaghonime1@gmail.com
