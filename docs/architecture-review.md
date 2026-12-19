# The review, as the person who inherits this

Written by reading the code rather than by running it. Three questions per
screen: can I change what this shows without touching anything else, can I reuse
this piece somewhere it has never been used, and does the thing that decides
anything sit in the widget or in a layer below it.

## What is right, and worth keeping

**The domain is separate from the screens.** `lib/models` holds `Product`,
`Order`, `CartModel`, `Restaurant`, `AppUser` and the option groups; the screens
read them and never define them. `CartModel.placeOrder` is where an order comes
from, so the cart screen, the restaurant page and the confirmation cannot
disagree about a total.

**The data is separate from the screens.** Every product, brand, category,
restaurant and address lives in `lib/data/catalog.dart`. A price change is one
line in one file. The words the app says about itself now live in
`lib/data/brand_copy.dart` for the same reason.

**Money is formatted in one place.** `lib/utils/currency.dart` writes every
amount. It was not always so: the option groups and the restaurant card wrote
their own, and an option's `+EGP 10` and a line total `10 EGP` disagreed about
where the currency goes. They go through `formatEgp` now.

**The outside world sits behind gateways.** `AuthGateway`, `OrderGateway` and
`NotificationGateway` are what the app asks of a session, an order store and a
feed. Firestore and Firebase Auth are implementations of them, and no widget
knows a test double exists. That is why a person's whole path from splash to a
placed order can be walked in a test.

**The design system is one door.** Screens import `design_system.dart` and get
colours, radii, type, motion and focus from it, so one change moves the app.

## What is wrong, plainly

**1. Two ways to reach a service.** Auth, orders and notifications go through
gateways; everything else reaches `AppServices` statically from a screen — 29
references across 10 screens. A reviewer will ask why three of the four are
injectable and the rest are a global. It is the single biggest inconsistency in
the codebase. The fix is to move the rest behind the same kind of gateway, and
it is mechanical rather than clever.

**2. `restaurant_details_screen.dart` is 766 lines.** It holds the page, the
menu, the cart bar, the chips and several private widgets. The next person
cannot change the cart bar without scrolling past the menu. It should be four
files: the screen, the header, the menu row, the cart bar.

**3. Radii are still literals.** 65 `BorderRadius.circular(n)` calls bypass
`OtlobRadius`. The tokens exist and most of the app uses them; the stragglers
mean a radius change is a search rather than an edit.

**4. Nothing enforces the layering.** The gateways are a convention, not a rule:
a new screen can import `cloud_firestore` tomorrow and nothing will say no. A
single lint in `analysis_options.yaml` banning that import outside `lib/services`
would make the convention real.

## What I would do next, in order

1. Move the remaining services behind gateways, one screen at a time, with the
   existing tests as the guard.
2. Split the restaurant screen into its parts.
3. Replace the radius literals with the tokens.
4. Add the import rule, so the layering survives the next person.
