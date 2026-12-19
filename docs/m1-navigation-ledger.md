# M1: the navigation ledger

go_router replaced `MaterialApp.onGenerateRoute` and the 38 imperative
navigations in the screens. Every one of them had to move: `Navigator.pushNamed`
does not exist inside the router's Navigator, so each was a tap that would have
thrown.

The list below is all 38, grouped by whether a person could notice the
difference. The first two groups are the ones to read.

## 1. Back behaviour that changed

These are the entries where the mechanism changed, not only the call.

**Sign-in and sign-up success: `pushReplacementNamed(home)` became `go(home)`.**
`5 sites. The destination is the same and the auth screen is gone
either way, but `go` sets the app's location rather than replacing one route,
so any detail screen that had been pushed on top is dropped as well. On the
sign-in path there is nothing on top, so nothing changes in practice; on a
sign-up that arrived from a deep link it means the stack behind Home is the
router's, not the pushed one.

**Sign-out: `pushNamedAndRemoveUntil(login)` became the router's `redirect`.**
The property is the one the gate tests defend: a session that ends takes the
screen it was on with it, and nothing stale is left behind. It is now enforced
in one place for every route, including a URL typed into the address bar, which
the old listener could not see.

**Leaving the cart, the profile's orders shortcut, and onboarding's skip:
`pushReplacementNamed` became `go`.**
- `cart_screen.dart:76` -> `/explore`
- `profile_screen.dart:83` -> `/orders`
- `onboarding_screen.dart:51` -> `/login`

Same destinations. `go` replaces the location, so the screen that was replaced
is not in the back stack, exactly as before; the difference is that a pushed
detail screen above it is dropped too.

**Detail screens are addressable now.** These four destinations used to exist
only in the stack, built from a runtime object; they are routes with a path and
a typed `extra`:
- `/product` (4 sites), `/restaurant` (1), `/filter/category` (3),
  `/orders/track` (1, a new path)
The id is in the path now: `/product/:id` and `/restaurant/:id`. A cold load or
a reload draws the product or restaurant the URL names, because the route reads
the id and the catalog answers by id. A URL naming something this build does
not have draws a "not on the menu" screen with a way home, instead of quietly
showing a stand-in. `test/router/deep_link_test.dart` holds all three of those:
the cold load draws the named product, an unknown id says so, and a cold load
without a session still goes to the login. Order tracking still carries its
object as an argument, because an order is not in the bundled catalog; it moves
when orders come from Firestore.

On mobile nothing changes either way: back pops as it did.

**`maybePop` became `popIfPossible`, 14 sites.** `Navigator.maybePop` did nothing when
there was nothing behind the screen; go_router's `pop` throws. The extension
keeps the old behaviour exactly, which is why this row is long and boring.

## 2. Destination and back behaviour identical

| Site | Call | Destination |
| --- | --- | --- |
| `explore/explore_screen.dart:88` | `context.push` | `/restaurants` |
| `home/home_screen.dart:293` | `context.push` | `/login` |
| `home/home_screen.dart:307` | `context.push` | `/notifications` |
| `home/home_screen.dart:563` | `context.push` | `/restaurants` |
| `profile/profile_screen.dart:95` | `context.push` | `/addresses` |
| `profile/profile_screen.dart:107` | `context.push` | `/settings` |
| `profile/profile_screen.dart:119` | `context.push` | `/support` |
| `profile/profile_screen.dart:196` | `context.push` | `/login` |
| `restaurant/restaurant_details_screen.dart:137` | `context.push` | `/cart` |

## 3. The pushes that now carry their screen as an argument

| Site | Call | Destination |
| --- | --- | --- |
| `explore/explore_screen.dart:48` | `context.push` | `/filterCategory` |
| `explore/explore_screen.dart:73` | `context.push` | `/filterCategory` |
| `filter/filter_screen.dart:193` | `context.push` | `/product` |
| `home/home_screen.dart:197` | `context.push` | `/product` |
| `home/home_screen.dart:219` | `context.push` | `/filterCategory` |
| `orders/orders_screen.dart:166` | `context.push` | `/orderTracking` |
| `restaurants/restaurants_screen.dart:242` | `context.push` | `/restaurant` |

## 4. The go() calls

| Site | Call | Destination |
| --- | --- | --- |
| `auth/login_screen.dart:40` | `context.go` | `/home` |
| `auth/login_screen.dart:51` | `context.go` | `/home` |
| `auth/login_screen.dart:75` | `context.go` | `/home` |
| `auth/signup_screen.dart:43` | `context.go` | `/home` |
| `auth/signup_screen.dart:56` | `context.go` | `/home` |
| `cart/cart_screen.dart:76` | `context.go` | `/explore` |
| `onboarding/onboarding_screen.dart:51` | `context.go` | `/login` |
| `profile/profile_screen.dart:83` | `context.go` | `/orders` |

## 5. Pops

| Site | Call | Destination |
| --- | --- | --- |
| `filter/filter_screen.dart:108` | `context.popIfPossible` | `back` |
| `notifications/notifications_screen.dart:115` | `context.popIfPossible` | `back` |
| `orders/order_tracking_screen.dart:74` | `context.popIfPossible` | `back` |
| `product/product_details_screen.dart:88` | `context.popIfPossible` | `back` |
| `product/product_details_screen.dart:110` | `context.popIfPossible` | `back` |
| `product/product_details_screen.dart:133` | `context.popIfPossible` | `back` |
| `profile/addresses_screen.dart:119` | `context.popIfPossible` | `back` |
| `profile/addresses_screen.dart:276` | `context.pop` | `with result` |
| `profile/help_support_screen.dart:97` | `context.popIfPossible` | `back` |
| `profile/settings_screen.dart:79` | `context.popIfPossible` | `back` |
| `restaurant/restaurant_details_screen.dart:179` | `context.popIfPossible` | `back` |
| `restaurant/restaurant_details_screen.dart:203` | `context.popIfPossible` | `back` |
| `restaurant/restaurant_details_screen.dart:387` | `context.popIfPossible` | `back` |
| `restaurants/restaurants_screen.dart:98` | `context.popIfPossible` | `back` |
