# M1: the layers

What the foundation is, what moved to get there, and what changed on the way.
Written for the approval gate, so the diff can be judged rather than taken on
trust.

## What is in place

| Layer | Where | What it does |
| --- | --- | --- |
| Design tokens | `lib/design_system/` | Six files, one per decision: colour, type, space, radius, elevation, motion. Every value a screen may use lives here. |
| Result | `lib/core/result.dart` | `Result<T>`: a value or a `Failure` with a readable message and a code for the logs. |
| Clock | `lib/core/clock.dart` | The current time as a provider, so a greeting or a "3 days ago" can be tested at any hour. |
| Cart state | `lib/state/cart_providers.dart` | `cartProvider` owns the one cart. |
| Session | `lib/state/auth_providers.dart` | `authProvider` holds the `AuthService`; `servicesReadyProvider` carries the moment Firebase answers. |
| Router | `lib/router/app_router.dart` | The route table, one path per screen, and the session gate as a redirect. |
| Container | `lib/main.dart` | One `ProviderScope` above the app. |

## What moved

| Area | Before | After |
| --- | --- | --- |
| Values | Literals in `theme/app_colors.dart`, `theme/app_text_styles.dart`, `theme/app_theme.dart`, `motion/app_motion.dart` | The same values in `design_system/tokens/`, with the old names kept as an alias layer so no screen changed in that commit |
| Cart | `CartScope`, an `InheritedNotifier` declared in `app.dart`, with the model created by `OtlobApp` | `cartProvider`. Eight readers became `ConsumerWidget` or `ConsumerState`: shell badge, home, filter, product, restaurant, cart, orders, profile |
| Session | `AuthScope`, an `InheritedNotifier` declared in `services/auth_service.dart` | `authProvider`. Sixteen readers moved from `AuthScope.maybeOf(context)` to `ref.watch(authProvider)` |
| Time | `DateTime.now()` called inside home and the notifications screen | `clockProvider`, overridden in tests and goldens |
| Errors | Nulls, throws, and strings that happened to be error messages | `Result<T>` with five tests |
| Navigation | `MaterialApp.onGenerateRoute`, a `NavigatorState` key, a route tracker and 38 imperative `Navigator` calls | `MaterialApp.router`, a typed route table, the gate as a `redirect`, and all 38 calls moved to `context.push`, `context.go` and `popIfPossible`. Every site is in `docs/m1-navigation-ledger.md` |
| Product | The screen fetched from the bundled catalog itself, with its own loading flag and error flag | `ProductRepository` returns `Result<Product>`, `productDetailsProvider` is a family by id, and the screen watches it: loading, product, or a failure it can retry |

Totals for the migration itself (`c63c3ed..HEAD`): 28 files, 218 insertions,
159 deletions, 14 screens and 8 test files. Across the whole branch, 11
commits.

## What changed in behaviour, however small

1. **The clock is injected.** The home greeting and the notifications screen's
   relative times now read `clockProvider`. Same function, same output, one
   different source of "now". Nothing about the greeting logic changed.
2. **The goldens are recorded at a fixed hour.** They were recorded at 15:48 and
   failed at 18:08 for the honest reason that the greeting had moved from
   "Good afternoon" to "Good evening". They are now pinned to 09:30, so they
   cannot drift with the day. This is why the golden images differ from the M0
   recording; the only pixels that moved are the greeting and the ages.
3. **The cart is owned by the container.** The app still creates one for the
   life of the process, so a person sees no difference. A test that pumps the
   app twice now gets a fresh cart unless it overrides the provider.
4. **The Help & Support question tiles are visible.** Reported at M0: the tiles
   sat in a coloured box that hid their ink and their background. They now sit
   in a `Material`.
5. **Navigation, in four places.** Sign-in and sign-up now `go` to Home rather
   than replacing a route, which drops any detail screen pushed above them;
   sign-out is the router's redirect rather than a listener clearing the stack;
   product and restaurant are real paths with the id in the URL (`/product/:id`,
   `/restaurant/:id`), so a cold load draws the thing the link names, and an id
   this build does not have says so instead of showing a stand-in; order
   tracking still carries its object as an argument, because an order is not in
   the bundled catalog; and `maybePop` became `popIfPossible`, which
   keeps the old do-nothing behaviour because go_router's pop throws. The full
   38-line ledger, grouped by whether a person could notice, is in
   `docs/m1-navigation-ledger.md`.
6. **Nothing else.** Same routes, same strings, same durations, same layout. The
   evidence is the golden run during the migration: after the cart and session
   moves, the only failures were `home` and `shell`, and the diff image was the
   greeting line.

## What is not done

- **freezed** is a dependency but no model is generated yet. It is the last
  piece of M1.
- **Order tracking's path.** It still carries its object as a route argument,
  so a cold load of `/orders/track` falls back to the first seeded order. It
  moves when orders come from Firestore rather than the bundled catalog.
- The moves above landed over two runs rather than one, because the two that
  went first each turned up a real defect that had to be fixed to keep the
  suite green: a notifier disposed twice, and goldens that drifted with the
  clock.
