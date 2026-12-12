# OTLOB — a Flutter app built from a Figma design

A coffee and food ordering app, rebuilt from a Figma community file as a real Flutter app: 13 screens, one theme, one cart model, widget tests, and a web build you can open.

**Live demo:** https://mostafa-ghonime.github.io/flutter-otlob-app/
**Figma file:** https://www.figma.com/design/bMsbBO4IuHUvK7tiOjUDnM/OTLOB-App

13 screens · 25 widget tests · `flutter analyze` clean · release build clean

## Figma to Flutter, screen by screen

Every pair below is the Figma frame on the left, exported from the file itself, and the running build on the right, captured at 390x844 @2x. Same height, same order, same spacing, so the two sides can be read against each other.

### Login

![](docs/figma-to-flutter/login.png)

Two fields, a remember-me row and three sign-in buttons. The frame shows the resting state; the build validates both fields and keeps the button above the keyboard when it opens.

### Sign up

![](docs/figma-to-flutter/signup.png)

Name, email and two password fields. The frame leaves them empty; the build checks the password rules before it lets the account through.

### Home

![](docs/figma-to-flutter/home.png)

Banner, categories and brands are three strips that scroll sideways on their own, and the dots follow the banner as it moves.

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

The frame shows three cards. The build renders 124 curated spots, and the Open now, Fast delivery and Offers pills actually narrow them.

### Cart

![](docs/figma-to-flutter/cart.png)

Every stepper recalculates subtotal, delivery fee and total, and the badge on the tab counts units so it never disagrees with the header.

### Orders

![](docs/figma-to-flutter/orders.png)

Each order carries its own status colour, and the screen has a state for the days you have not ordered yet.

### Profile

![](docs/figma-to-flutter/profile.png)

Menu rows, the address card and log out. The header reads the same name the login screen signed in with.

## How it is put together

```
lib/
  app.dart          the MaterialApp: theme, routes and the first screen
  main.dart         entry point, nothing else
  routes.dart       every route name in one place
  models/           plain data: product, restaurant, category, cart line, order, option group
  data/             catalog.dart, the single seed source for restaurants, products, categories, brands
  state/            cart_model.dart, the only mutable state in the app
  screens/          one folder per area: auth, onboarding, home, explore, filter, restaurants,
                    product, restaurant, cart, orders, profile, shell
  widgets/          27 shared widgets: cards, chips, steppers, empty state, loading list
  theme/            colours, text styles and the ThemeData every screen inherits
  utils/            currency formatting
test/               8 files, 25 widget tests
assets/             Poppins font files and images
docs/figma-to-flutter/   the side-by-side images in this README
```

**State flow.** `Catalog` is read-only data that never changes at runtime. `CartModel`, a `ChangeNotifier` provided above the shell, is the only mutable state: screens add lines to it and listen to it. Totals, the item count and the tab badge are derived getters on that one object, so the header, the badge and the checkout button cannot show different numbers.

13 screens · 25 widget tests · `flutter analyze` clean · release build clean
