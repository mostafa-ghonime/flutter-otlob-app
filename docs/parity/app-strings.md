# App copy, extracted from the build

Every user-facing string the build can print, grouped by the file that holds it. Generated from the source, not retyped, so it can be compared against the design frame by frame.

## lib/screens/auth/login_screen.dart

- `$label is not part of this build.`
- `Hi, Welcome Back! 👋`
- `Hello again, you`
- `Remember Me`
- `Forgot Password`
- `Email`
- `Password`
- `Login`
- `GitHub`
- `GitLab`
- `password123`

## lib/screens/auth/signup_screen.dart

- `$label is not part of this build.`
- `Create an account`
- `Connect with your friends today!`
- `Remember Me`
- `Forgot Password`
- `Name`
- `Email Address`
- `Phone Number`
- `Password`
- `Sign Up`
- `GitHub`
- `GitLab`

## lib/screens/cart/cart_screen.dart

- `Order kept on this device: it could not be saved to your account.`
- `Order ${order.number} placed. Track it in Orders.`
- `Place order` (the frame draws `Proceed to Checkout`; the app places the order on that press, so the label says so. `docs/deviations.md`)
- `Your cart is empty`
- `Your Cart`
- `${cart.lineCount} items · ${formatEgp(cart.total)}`
- `Add something from a brand or a restaurant and it will show up here.`

## lib/screens/explore/explore_screen.dart

- `Prices include VAT. Delivery is calculated at checkout.`
- `Browse all restaurants`
- `Explore`
- `Browse by category or brand`
- `Categories`
- `Brands`

## lib/screens/filter/filter_screen.dart

- `${product.name} added to cart`
- `${results.length} ${results.length == 1 ?`
- `No products found`
- `Nothing in ${widget.title} matches your search. Try a different word.`
- `Back`

## lib/screens/home/home_screen.dart

- `${product.name} added to cart`
- `Nothing matches`
- `Try a brand name, or browse the categories above.`
- `$count`
- `Browse all restaurants`
- `124 curated spots near you`
- `Categories`
- `Brands`
- `Popular right now`
- `${products.length} items`

## lib/screens/onboarding/onboarding_screen.dart

- `OTLOB`
- `Skip`
- `I already have an account`
- `Your favorite coffee,\ndelivered fast`
- `Browse brands &\ncategories you love`
- `Ready when\nyou are`

## lib/screens/orders/orders_screen.dart

- `Order tracking is not part of this build.`
- `No orders yet`
- `My Orders`
- `${orders.length} ${orders.length == 1 ?`
- `:`

## lib/screens/product/product_details_screen.dart

- `${widget.product.name} added to cart`
- `Sharing is not part of this build.`
- `ABOUT THIS ITEM`
- `Special instructions`
- `Allergies? Call the kitchen after you place the order.`
- `Add to cart`
- `Add a note for the kitchen (optional)`

## lib/screens/profile/profile_screen.dart

- `$label is not part of this build.`
- `Log out`
- `Profile`
- `My Orders`
- `View your order history`
- `My Address`
- `Manage saved addresses`
- `Settings`
- `App preferences`
- `Help & Support`
- `Get help or contact us`

## lib/screens/restaurant/restaurant_details_screen.dart

- `${product.name} added to your order`
- `Sharing is not part of this build.`
- `${restaurant.tags.join(`
- `Use code BITE10`
- `10% off your entire order`
- `BITE10 applied at checkout.`
- `Apply`
- `Your cart`
- `$_itemCount items`
- `Delivery ${formatEgp(restaurant.deliveryFee)} · Total`
- `View Cart`
- `Add ${product.name}`
- `Popular items`
- `4 curated dishes`
- `Min. ${formatEgp(restaurant.minimumOrder)}`

## lib/screens/restaurants/restaurants_screen.dart

- `Restaurants`
- `${Catalog.curatedSpots} CURATED SPOTS`
- `Sort by: Recommended`
- `Discover near you`
- `Explore the best spots around Cairo`
- `No restaurants match`
- `We could not load the restaurants near you.`
- `Try another filter, or search for a different kitchen.`
- `Back`

## lib/widgets/app_bottom_nav.dart

- `$badgeCount`
- `Home`
- `Explore`
- `Cart`
- `Orders`
- `Profile`

## lib/widgets/category_tile.dart

- `$productCount items`

## lib/widgets/error_retry.dart

- `Something went wrong`
- `Try again`

## lib/widgets/hero_image.dart

- `Back`
- `Share`

## lib/widgets/option_group_view.dart

- `Required`

## lib/widgets/order_card.dart

- `Order ${order.number}`
- `${order.itemCount} items · ${order.deliveryType}`

## lib/widgets/order_summary_card.dart

- `Subtotal`
- `Delivery fee`
- `Total`

## lib/widgets/primary_button.dart

- `· $trailingLabel`

## lib/widgets/product_card.dart

- `${product.price}`
- `EGP`
- `Add ${product.name} to cart`

## lib/widgets/profile_header_card.dart

- `Edit profile`

## lib/widgets/promo_banner.dart

- `Use code ${slide.code} at checkout`
- `Limited offer`
- `Free delivery on your first order`
- `Coffee o\`
- `20% off every Frappuccino before 11 AM`
- `Sweet weekend`
- `Buy one donut box, get one free`

## lib/widgets/qty_stepper.dart

- `$quantity`
- `Decrease quantity`
- `Increase quantity`

## lib/widgets/restaurant_card.dart

- `(${_reviews(restaurant.reviews)})`
- `·`
- `${restaurant.distanceKm.toStringAsFixed(1)} km away`

## lib/widgets/search_field.dart

- `$badgeCount`
- `Filters`

## lib/data/catalog.dart

- `Mild`
- `Regular`
- `Spicy`
- `Extra Spicy`
- `Single Patty`
- `Double Patty`
- `Triple Patty Beast`
- `Small`
- `Medium`
- `Large`
- `Choose your spice level`
- `Choose your size`

## Catalog data (names and prices as the app ships them)

- `Frappuccino`
- `Latte`
- `Mocha`
- `Macchiato`
- `Matcha`
- `Cake`
- `Donuts`
- `Salad`
- `Starbucks`
- `Costa`
- `Cilantro`
- `Caramel Frappuccino`
- `Blueberry Cheesecake`
- `Vanilla Latte`
- `Dark Chocolate Latte`
- `Dark Chocolate Mocha`
- `Caramel Macchiato`
- `Hot Caramel Macchiato`
- `Matcha Latte`
- `Glazed Donuts`
- `Garden Salad Bowl`
- `Double Truffle Smash Burger`
- `Sushi Platter`
- `Double Caramel Frappuccino`
- `Burger House`
- `Sakura House`
- `Green Roots`
- `TBS Bakery`
- `Truffle Smash Burger`
- `Smoky Bacon BBQ Burger`
- `Truffle Parmesan Fries`
- `Salted Caramel Milkshake`

Prices in EGP, in source order: 240, 180, 120, 145, 145, 155, 120, 130, 180, 110, 180, 220, 200, 180, 165, 90, 75

---

Counts: 153 interface strings, 32 catalog names, 17 prices.
