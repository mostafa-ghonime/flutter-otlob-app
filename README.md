# OTLOB: a coffee chain's ordering app, built to the frame, then put on a real shop

OTLOB is a coffee and food ordering app for a multi-brand chain. Seven brands, eight categories, seventy-four drinks and dishes, a basket, an account, one delivery address, and orders that land on the shop and can be followed afterwards.

The design came first, as a Figma file. The work was to build it screen by screen, measure each screen against its frame instead of guessing, and then connect the whole thing to a real shop: a REST API of my own, with real brands, real prices, real photographs, a real basket and a real order flow.

This repository holds the app. The shop's API is my own backend and its source stays private, so this document is where the work is written down: what the app does, what it is built on, what went wrong on the way, and what I chose not to build.

## The demo, and what it is

[Live demo](https://otlob-app-eg.web.app)

That link is the build from **before** the shop was connected. It runs on the catalogue that used to ship inside the app. It works, and it is not this code.

A browser build of the code in this repository cannot run against the shop yet. The shop does not send CORS headers, so a browser refuses every request the app makes, and every screen would show the app's own sentence about the shop not answering. On a phone there is no browser in the middle, so the same code works. Until the shop answers a browser, I am not going to publish a web demo of this build and call it one.

Every capture in this document was taken at 390 by 844 at 2x, on the build before the shop was connected. They are still an honest record of the Figma conversion and of the motion. They are not a picture of today's data.

## What a person can do

Open the app, pick a brand or a category, search the shop, find a dish, choose the options it requires, watch the price change as the options change, add it to the basket, choose one of the shop's delivery methods, place the order, and follow it afterwards from the order itself.

The catalogue, the basket, the orders and the delivery address are the shop's. The app reads them from the shop and writes them back to it. It does not keep its own copy of the menu, and it does not invent a price, a fee, a rating or a delivery time that the shop did not send.

## What is in it

- **Splash and onboarding**, then the sign-in gate. The onboarding shelf names the shop's own brands and categories, asked for while the splash is on screen, so the first screen is either the door or the door's memory of you.
- **Home**: a banner that turns rather than cuts, the shop's categories, the shop's brands, and search that asks the shop instead of filtering a list it already has.
- **Explore**: the eight categories as their own tiles, each with its own glyph, and a brand strip above them.
- **The filter screen**, which answers both the brand link and the category link, with the shop's sorting.
- **All restaurants**: the shop's brands as cards that draw only the facts the shop sends.
- **A brand's menu**, a **restaurant page**, and a **dish**, on its own and inside the restaurant it belongs to. The dish page keeps both in the address and in the stack, so Back returns to the restaurant and a reload still lands on the dish.
- **The basket**: a stepper on every line, a subtotal, a delivery fee and a total that are recalculated from the lines and the chosen delivery method, and a tab badge that counts units so it can never disagree with the header.
- **Orders**: the shop's list, one order inside that list, and a tracking screen that reads the order's own state.
- **Order confirmation** when the shop takes the order.
- **The account**: profile, favourites, addresses, settings, help and support, notifications.
- **The design system page**, which is a separate page on the same site as the old demo: [otlob-app-eg.web.app/design-system](https://otlob-app-eg.web.app/design-system/). Every control on it plays the value the app actually uses, and the counts on it are counted from the lists it runs on.

The basket is the one piece of state the app owns. Everything else is the shop's answer, or the account Firebase signed in.

## Where the shop ends and Firebase begins

This is the part a client usually cannot see, so it is worth writing down plainly, including where it is not clean.

**The shop is the source of the catalogue, the basket, the orders and the address.** Brands, categories, products, prices, photographs, search, filters, sorting, paging, the basket, the delivery methods, the order and the one address per account all come from it over HTTP. The address of the shop is one constant in `lib/data/api/api_config.dart`, and a build can point somewhere else with `--dart-define=CATALOG_API=...`, which is how the app was tested against the live host without editing a screen.

**Firebase carries the sign-in, and it carries what the shop has no endpoint for.** That split is real and uneven:

- An email and password signs into both. A GitHub sign-in reaches the shop at checkout with one sentence rather than a wall.
- Notifications have no endpoint on the shop at all, so the bell is Firebase in every build, and that is not going to change until the shop grows one.
- Addresses and orders show the shop's when there is a shop session, and the older Firebase list when there is not. The two lists are never stitched together, because a history made of two different sources is worse than one honest source.
- Help and support reads the account name from the Firebase profile.

So the sentence I would not write is "everything is the shop". The shop is the source of what it serves; Firebase still holds the account name, the bell, and the old lists a build without a shop session falls back to.

## How to run it

The repository is a complete Android project.

- Open the folder in Android Studio, let Gradle finish, pick a device or an emulator, press Run. From a terminal it is `flutter run` in the same folder.
- No `google-services.json` is needed: `lib/firebase_options.dart` carries the Firebase options, including the Android ones.
- The shop is live, so the app shows the shop's menu on a phone with a connection. With no connection it says so in a sentence instead of opening on a menu that is no longer the shop's.
- `flutter build web` builds, but read the demo section above before you expect that build to talk to the shop in a browser.
- GitHub sign-in on Android needs the app's SHA-1 added in the Firebase console and on the GitHub OAuth app before that provider will answer. Email and password need nothing.

## What it is built on

Flutter 3.50.3 and Dart, with `go_router` for the routes, `riverpod` for the providers that hold the shop client and the account, `http` for the shop, plain Dart models for the data, and Firebase core, auth and Firestore for the sign-in and the lists the shop does not own. `flutter_animate`, `animations` and `shimmer` carry the motion, `flutter_svg` the vector marks, `shared_preferences` the few things worth remembering between launches. The analyzer runs `very_good_analysis` with `--fatal-infos`, and the suite plus the analyzer run in GitHub Actions on every push to main.

Two typefaces: Poppins for the app, and Noto Sans Arabic, because real place data arrives in Arabic and the Latin face has no Arabic letters. Both are under the SIL Open Font License, and the Noto Sans Arabic licence text sits beside its files.

```
lib/
  app.dart            the MaterialApp: theme, routes, the first screen
  main.dart           entry point: draws the app, then brings the account up behind it
  routes.dart         every route name, plus the shared page transition
  router/             the router itself, the gate, and the deep-link rules
  models/             plain data: brand, category, product, basket line, order, account
  data/api/           the shop: catalog_api.dart, store_api.dart, the mapping, the error sentences
  data/catalog.dart   the catalogue the app used to ship: still in the tree, still read in a few places
  state/              the basket, the account providers, the few pieces of UI state
  services/           Firebase behind small interfaces: auth, orders, notifications, profile
  motion/             durations, curves and the reduced-motion gate
  design_system/      tokens, components and the mark
  screens/            one folder per area
  widgets/            the shared cards, chips, steppers, empty states
  theme/              colours, text styles, the ThemeData every screen inherits
test/                 the suite, and one golden image per screen
tool/                 the measurement script, the imagery pass, the old catalogue seed
docs/                 the parity log, the decisions, the deviations, every capture in this page
```

The catalogue the app used to ship is still in the tree, and a few places still read it: the router when a link opens a restaurant, a dish inside one, a dish that still carries a bundled id, or the tracking screen with no order behind it; the cart's minimum order and delivery fee; the restaurant page's cart bar; the photographs behind the brand and category tiles; and the home row when the shop returns an empty menu. Everything that shows the shop reads the shop: the menu, the search, the filters, the dish pages, the shop's basket, the orders, the favourites list and the onboarding shelf, which names the shop's brands and categories and is asked for while the splash is on screen. What is left is a short list I am going through one at a time, and until each one is moved, this file is what it reads.

**State flow.** The basket is a `ChangeNotifier` provided above the shell, and it is the only mutable state the screens own. Totals, the item count and the tab badge are derived getters on that one object, so the header, the badge and the order bar cannot show different numbers. The shop's answers arrive through its client and are held by providers; they never pass through the basket.

## What went wrong, and what I changed

A case study that only shows finished screens says nothing about what working with me is like. These are faults this app had, how each one was caught, and what changed. Every one of them was found by using the app the way a customer would, or by measuring it.

**A person who had just signed up was sent back to the login screen.** The account was created correctly and the app still put them at the door: it kept its own copy of the session, filled in by Firebase's state stream, and that stream carries a null user for a moment while a sign-up is still finishing. Caught by driving a release build as a customer and then reading the account itself, where the account existed and the app behaved as though it did not. What changed: the session is read from Firebase at the moment a decision is needed, never from a copy, and the app follows the session in both directions.

**Two orders became one.** The order number counted from a fixed starting point every time the app started, and that number was also the document id, so a second order from a second session wrote over the first. Caught by placing orders from two sessions and reading the account, where one document sat where there should have been two. What changed: the app stopped inventing identifiers. The shop now owns the order and its id, and the app never writes one.

**The same order appeared twice.** An order placed in the session was also written to the account, and the screen printed both lists one after the other. What changed: the two lists merge on the order, newest first, and when the shop holds the orders the shop's list is the list.

**The restaurant card invented facts.** It drew a rating, a delivery fee, a distance and a delivery time that the shop had never sent, because the design's card had a place for them. Caught by reading the card against the shop's response. What changed: the card draws only the facts the shop sends, and a fact it does not send is not drawn at all.

**Placing an order left the basket full.** The shop takes the order and leaves the basket as it was, so the app showed a customer their order confirmed and their basket still full behind it. Caught by placing an order and looking at the basket afterwards. What changed: the app empties the basket when the shop has taken the order, because the shop's basket is the shop's.

**A shop that could not be reached said nothing.** The first version of the API work showed empty sections and a search result nobody had asked for when the host did not answer. Caught by pointing the app at a host that was down. What changed: a failure reaches the screen as one plain sentence, and the sentence says which failure it was: slow, offline, gone, or refused.

**The app showed nothing for up to five seconds at start.** The first frame waited for Firebase, capped at five seconds, so a slow connection was a blank screen. Measured before and after; what changed was that the app draws first and connects behind it, with one line above the app that waits before it says anything, so a fast connection never sees it.

**"1 items".** The cart header said it, and so did an order card and a restaurant header. Caught by reading the screen as a customer would. What changed: all three count.

**A header that printed a number it did not know.** The restaurants screen printed "124 curated spots" above whatever the list held, so a filtered result of five read as 124. Caught by emptying the list. What changed: the count is the length of the list.

**The settings rows painted on nothing.** Each row sat inside a coloured box, and a box between a row and the surface above it hides the row's ink and its background. Flutter says so in debug and it is easy to scroll past. Caught the first time that screen was pumped in a test. What changed: the card is a surface with a shape rather than a coloured box.

**The evidence was wrong before the app was.** The first motion recordings opened on a missing-glyph box where a waving hand should be, because the emoji font had not loaded when the first frame was grabbed, and the next ones opened on the page transition with the outgoing screen ghosting behind the incoming one. Caught by watching the recordings frame by frame. What changed: the recorder waits for the fonts to settle and starts after the transition, and every clip opens on the screen at rest.

## The design, beside the build

The interface follows a Figma file by Kemo Tamer. The file opens view-only and signed out, with no inspect panel, so every frame was captured and each screen was compared to its capture element by element: a curve fit for a corner radius, a clean-step edge for a scale, sampled pixels for a colour, a ruler overlay for spacing. The log is in [`docs/parity/parity-log.md`](docs/parity/parity-log.md), one row per difference, each with the fault, the change and how it was closed.

Ten screens are paired with their frames in [`docs/figma-to-flutter/`](docs/figma-to-flutter/): the Figma frame on the left, the running build on the right, same height, same order, so the two can be read against each other.

![](docs/figma-to-flutter/login.png)

Two fields, the remember row, a Log in button and one social button. The frame draws two social buttons, GitHub and GitLab; the build draws the one Firebase can authenticate, GitHub. The capture below was taken before GitLab was removed, so the build on the right still shows both. `Forgot password` sends Firebase's reset mail to the address in the field and says which happened, so the button never looks like it did nothing.

![](docs/figma-to-flutter/cart.png)

Every stepper recalculates the subtotal, the delivery fee and the total, and the badge on the tab counts units so it never disagrees with the header.

Where the build does something other than what a frame draws, the frame's own wording, the app's wording and the reason are in [`docs/deviations.md`](docs/deviations.md). Where the file leaves a choice open, the choice and the reason are in [`docs/decisions.md`](docs/decisions.md). Nothing is changed quietly.

## The motion, in one place

Motion here is a system, not decoration. One file holds every shared duration and curve, and every one of them checks the platform's reduced-motion setting and draws the end state without moving when it is set.

Three of the effects are worth naming, because they are the ones a customer feels without being able to point at them:

- **The banner turn.** The photograph and the words leave together and arrive together, in one direction, and the dots travel across the turn instead of jumping at the end of it.
- **The stagger.** A screen paints its shell on the first frame and its content blocks follow, in the order the list puts them, with a skeleton filling the space the content will take.
- **The photograph that flies.** A product image leaves its card and lands in the product header at the size it will be seen at, so the two screens read as one place.

The clips are in [`docs/motion/`](docs/motion/), one per screen, recorded from the running build at 390 by 844.

## What is deliberately not done

- **A web demo of this build.** The shop does not answer a browser, as the demo section says. The demo link stays on the build that works.
- **A bundled catalogue as an offline fallback.** The shop is the source now. Opening on a menu that is not the shop's would be a lie the first time a price changed, so the app says it cannot reach the shop instead.
- **GitLab sign-in.** The frame draws the button. Firebase has no GitLab provider, and a control that cannot work is not drawn at all.
- **Favourites on the shop.** The design draws a heart on the product and restaurant headers and nowhere else, so there is no list for a saved item to land in. The heart saves on the device, and the list resolves each saved id against the shop, so a dish the shop still sells comes back and one it has dropped does not. The shop keeps no favourites of its own.
- **Card payment.** The app takes no payment: the order goes to the shop, and the card row in the design is a placeholder that stays one.
- **Push notifications.** The sender is in the repository under `workers/`, configured and not deployed. Notifications in the app are Firebase and in-app only.
- **A GitHub sign-in on Android without a fingerprint.** It needs the app's SHA-1 in the Firebase console and on the OAuth app first, as the run section says.

## What is live, and what is not

| Piece | State |
| --- | --- |
| The shop's API | Live, my own backend, a hosted ASP.NET API |
| Catalogue, basket, orders, address | The shop's, for a shop session |
| Sign-in | Firebase: email and password, and GitHub |
| Notifications | Firebase only; the shop has no endpoint for them |
| Addresses and orders without a shop session | The older Firebase lists, shown plainly as the fallback they are |
| The demo | The build from before the shop was connected; see the top of this page |
| Android | Configured and complete: package `com.mostafaghonime.otlob_app`, internet permission in the manifest, Firebase options in code. Run it from Android Studio |
| Payment | None in the app: the order goes to the shop, and the card row in the design is a placeholder |
| Push notifications | The worker is in the repository, not deployed |
| Tests and analyzer | Run in GitHub Actions on every push to main; the run is the record, not a badge in this file |

## Design credit

The interface follows a Figma design by Kemo Tamer. The Flutter app, the API integration, the motion system, the tests and the parity work in this repository are mine. The shop's API is my own backend and its source is not in this repository.

Mostafa Ghonime · [GitHub](https://github.com/mostafa-ghonime) · [LinkedIn](https://www.linkedin.com/in/mostafaghonime10) · mostafaghonime1@gmail.com
