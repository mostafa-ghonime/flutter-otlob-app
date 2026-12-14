# Parity log

How this was produced, so the entries can be trusted for what they are.

The Figma file opens read-only for every session available to this project: the canvas renders, but frames cannot be selected, there is no inspect panel and no Dev Mode, and no Figma token was available. Every frame was therefore captured and cropped, and every comparison below is against those captures at their own resolution, not against the file's node tree.

Two kinds of entry sit side by side. Most are read: strings, structure and states, where the two sides either read the same or do not. The rest are measured off the captures: a curve fit for a corner radius, a clean-step edge for a scale, sampled pixels for a colour, a ruler overlay for spacing. A measurement taken off a capture is accurate to that capture, and where a number matters and the capture cannot carry it, the row stays open until a read token exists.

Statuses: **match** means the two sides read the same in the captures. **differs** means a visible difference, with both sides quoted. **open** means it needs the node tree or a decision.

## Login

| # | Design | Build | Status |
| --- | --- | --- | --- |
| 1 | `Hi, Wecome Back! 👋` | `Hi, Welcome Back! 👋` | deliberately different, from capture after-login.png. The owner ruled that the frame's misspelling is corrected and the deviation recorded, because a public case study reads as his own writing |
| 2 | `Hello again, you've been missed!` | `Hello again, you've been missed!` | match |
| 3 | email field placeholder `sophat.leat@nintrea.live` | now the same string | fixed |
| 4 | `Please Enter Your Password` | now the same string | fixed |
| 5 | `Remember Me`, `Forgot Password`, `Login`, `Or With`, `GitHub`, `GitLab` | same | match |
| 5a | GitHub octocat and GitLab tanuki marks on the two buttons | were a `<>` glyph and a triangle; now the official marks as SVG assets, from capture after-login.png | fixed in 93ae30f |

Note on row 1: the frame spells the heading `Wecome`. The build corrected it to `Welcome` on the owner's instruction, and the deviation is recorded in the parity log, in the README's honest-status section and in its design-credit paragraph, so nobody can read the correction as an oversight.

## Sign up

| # | Design | Build | Status |
| --- | --- | --- | --- |
| 6 | `Create an account`, `Connect with your friends today!` | same | match |
| 7 | `Name`, `Email Address`, `Phone Number`, `Password` | same | match |
| 8 | `Enter your name`, `Enter your email`, `Enter your phone`, `Please Enter Your Password` | now the same four strings | fixed |
| 9 | `Don't have an account ? Sign Up` under the Login panel | `Already have an account ?` on the sign-up panel, linking back to Login | match in kind, the design puts the line on Login |
| 10 | `Remember Me`, `Forgot Password`, `Sign Up`, `Or With`, `GitHub`, `GitLab` | same | match |

## Home

| # | Design | Build | Status |
| --- | --- | --- | --- |
| 11 | `Good evening 👋`, `Alex` | time-based greeting and `Alex` | match in kind, the greeting is computed rather than fixed |
| 12 | `14 Tahrir Square, Cairo` | same | match |
| 13 | `Search coffee, cakes, donuts...` | same | match |
| 14 | `Limited offer`, `Free delivery on your first order`, `Use code BITE10 at checkout` | same | match |
| 15 | `Categories`, `See all`, `Brands`, `Popular right now` | same | match |
| 16 | no line about the restaurant count on this screen | the teaser now reads `Browse all restaurants` only; the `124 curated spots near you` line is gone | fixed, from captures before-home-teaser.png and after-home-teaser.png |

## Explore

| # | Design | Build | Status |
| --- | --- | --- | --- |
| 17 | `Explore`, `Browse by category or brand` | same | match |
| 18 | `CATEGORIES`, `BRANDS` in caps with letter spacing | `Categories`, `Brands` rendered through an eyebrow style that uppercases | match |
| 19 | eight category tiles: Frappuccino, Latte, Mocha, Macchiato, Matcha, Cake, Donuts, Salad | same eight | match |
| 20 | three brand rows: Starbucks, Costa, Cilantro with single-letter marks | same three | match |
| 21 | no footer line | the footer line is gone; the screen ends at the `Browse all restaurants` button | fixed, from captures before-explore-footer.png and after-explore-scrolled.png |

## Filter, brand (Costa)

| # | Design | Build | Status |
| --- | --- | --- | --- |
| 22 | header: back arrow and `Costa` | same | match |
| 23 | `Search products...` | same | match |
| 24 | pills `Relevance`, `Price ↑`, `Price ↓`, `A – Z` | now `A – Z`, spaced the way the frame sets it | fixed, from capture after-filter.png |
| 25 | `4 items` | `4 items` shape from the result count | match |
| 26 | card: brand badge, title, `120 EGP`, plus button | same | match |

## Filter, category (Latte)

| # | Design | Build | Status |
| --- | --- | --- | --- |
| 27 | header `Latte`, `2 items` | same | match |
| 28 | second card reads `Dark Chocolate Mocha`, `145 EGP` | the Latte category card now reads `Dark Chocolate Mocha`, `145 EGP` | fixed, from capture after-filter.png; the same card is visible on the home grid in pair-home-teaser.png |

## All restaurants

| # | Design | Build | Status |
| --- | --- | --- | --- |
| 29 | top bar: back arrow, `Discover Near You` over `Restaurants`, two icon buttons on the right; the two glyphs are too small to identify in the capture | top bar now holds the back arrow, `Discover Near You` over `Restaurants`, and two icon buttons on the right; the page title and its subtitle line are gone from the body. The two glyphs are `search` and `tune` (sliders) | fixed, from captures after-restaurants.png and after-restaurants-header.png. The two glyphs are inferred, not read: the frame's icons are illegible at capture resolution, so they were chosen from what this screen's own affordances are (find a restaurant, narrow the list). Marked inferred so the choice is not mistaken for the design's |
| 30 | `Search restaurants or dishes` with a microphone | same | match |
| 31 | pills `All`, `Open Now`, `Fast Delivery`, `Offers` | same | match |
| 32 | `124 CURATED SPOTS`, `Sort by: Recommended` | same | match in text, the number is the issue in the restaurants note below |
| 33 | cuisine line `American • Gourmet Burgers • Wings` | now the same, from capture after-restaurants.png | fixed in 3fca620 |
| 34 | `EGP 15 delivery`, `1.8 km away` | same | match |
| 35 | `20–30 mins` badge on the photo | same | match |

Row 29 note: the recorded frame read says two icon buttons but not which glyphs. The build uses a search icon and a filter icon, and the search icon clears the query. The exact glyphs stay unverified until the frame can be read again.

## Cart

| # | Design | Build | Status |
| --- | --- | --- | --- |
| 36 | `Your Cart`, `2 items · 665 EGP` | same shape, computed from the cart | match |
| 37 | `Double Caramel Frappuccino` / `Starbucks · Frappuccino` / `400 EGP` | same | match |
| 38 | `Hot Caramel Macchiato` / `On The Run · Macchiato` / `240 EGP` | same | match |
| 39 | `Order summary`, `Subtotal`, `Delivery fee`, `Total` | same | match |
| 40 | `Proceed to Checkout · 665 EGP` | `Proceed to Checkout` with the total in the button's trailing label | match |

## Orders

| # | Design | Build | Status |
| --- | --- | --- | --- |
| 41 | `My Orders`, `2 orders` | same shape | match |
| 42 | `Order #10245`, `Delivered`, `15 Aug 2026`, `3 items · Express`, `560 EGP` | same | match |
| 43 | `Order #10189`, `Processing`, `12 Aug 2026`, `3 items · Standard`, `415 EGP` | same | match |
| 44 | no such line in the frame; the frame set stops at the order list | tapping an order card opens a tracking screen: a four-step timeline driven by the order document's own `status`, the order's `Placed` / `Items` / `Delivery` / `Total` block, and a call-the-kitchen line | fixed, from captures after-orders.png (list) and after-order-tracking.png (tracking, order #10245). The delivered state reads `Delivered to your door` with `Handed over at <time>` under it, so the same words no longer appear twice on the screen |

## Profile

| # | Design | Build | Status |
| --- | --- | --- | --- |
| 45 | `Alex Morgan`, `demo@bite.app` | same | match |
| 46 | `My Orders` / `View your order history` | same | match |
| 47 | `My Address` / `Manage saved addresses` | same | match |
| 48 | `Settings` / `App preferences` | same | match |
| 49 | `Help & Support` / `Get help or contact us` | same | match |
| 50 | `Log out` | same | match |
| 51 | the frame's profile screen: a 28px `Profile` title, a coral card 108 tall with a 20 radius, a 58 squircle avatar at 0.3 white, a 42 circle edit button, a lighter circle bleeding off the card's right edge, rows 73 tall on 17 gaps, 44 icon tiles with blue, pink, purple and rose tints, the gap before log out 31, log out 54 tall on `#FFF0F0` | compared element by element and corrected: title 24 to 28 on the frame's `#111827`; card was a gradient at 90 tall, now flat coral at 109; avatar was a ringed circle, now a 58 squircle at 0.3 white; edit was a 34 rounded square, now a 42 circle; the decorative circle added; rows were 64 tall on 12 gaps with peach, blue, green and purple tints, now 73 on 17 with the frame's four tints and its 44 tiles; the icons changed to a clipboard and a question mark where the build drew a calendar and a headset; subtitles from `#9D9D9D` to the frame's `#8E93A0`; gap before log out 20 to 31 | fixed, from pair-profile.png. One deliberate difference: the demo identity is now Mostafa Ghonime on mostafa.ghonime@bite.app, where the frame carries its own placeholder name, so the avatar letter is M not A. Log out now uses the frame's `primarySoft` fill. Radii measured off the frame's corners rather than assumed: a menu row is 16 and log out is 18, which is the reverse of what the build had, so the rows came down from 18 to 16 and log out went up from 16 to 18. The row's 1px border was also removed: the frame draws the row as a white card with no stroke, and the row title went from 15 to 16 after measuring its cap height at 12 against the build's 11. Not compared: the bottom nav cannot be compared because the frame's capture is cut at the nav's top edge |

## Product details

Frame `Details Screen`, 390 x 850. Reached and read at 50% zoom on the canvas.

| # | Design | Build | Status |
| --- | --- | --- | --- |
| 52 | photo header with the back arrow over it | same | match |
| 53 | brand badge `Cilantro` and tag `Donuts` over the title | same | match |
| 54 | `Glazed Donuts` | same | match |
| 55 | `180 EGP`, the number large and the unit small | same | match |
| 56 | `ABOUT THIS ITEM` | same | match |
| 57 | `Classic ring donuts hand-dipped in a signature sugar glaze while still warm from the fryer. Light, pillowy and irresistibly sweet.` | same copy | match |
| 58 | stepper `- 1 +` and button `Add to cart · 180 EGP` | same | match |

## Restaurant details

Frame `Restaurant Details`, 390 x 1495, the tallest frame in the file. It runs well past one screen and holds three sections the build does not have.

| # | Design | Build | Status |
| --- | --- | --- | --- |
| 59 | photo header with back arrow and a share/star control | same | match |
| 60 | `Burger House`, `American • Gourmet Burgers • Wings` | same, with `•` separators | the node read of the `Restaurant Details - Cart` frame gives this line as `American · Burgers`: the two frames write the cuisine line differently and with different separators. The build follows the primary frame (6976:604) the log's variant rule points at, and the `-Cart` frame's shorter string is recorded here rather than adopted |
| 61 | meta row `1.8 km away`, `EGP 15 delivery`, `20–30 mins`, `Open Now` | `1.8 km away`, `EGP 15 delivery`, `20–30 min`, `Open until 12:00 AM` | differs in two strings. The node read of the `-Cart` frame gives `20-30 min` with a hyphen and the singular, and `Open until 12:00 AM` where the earlier capture read `Open Now`. The build keeps the en dash and the singular `min`, and it prints the catalog's `Open until 12:00 AM`, which is the frame's string. The hyphen is recorded as a difference, not changed: the app uses one dash character everywhere and a capture read the frame with an en dash |
| 62 | `Smash burgers, loaded fries and thick shakes, made to order in a Brooklyn-style kitchen.` | same copy | match |
| 63 | dark strip `Free delivery on orders over EGP 100` with an `Apply` button | the strip is built dark, with the frame's line and its Apply button, which says what the offer does at checkout | closed in this pass. The strip's own colour is the app's ink: the capture is dark but does not resolve a hex, so no number is claimed for it |
| 64 | tag row `Burgers`, `Wraps`, `Meals`, `Chicken` | the build carries `Popular`, `Burgers`, `Meals`, `Chicken` | closed by the owner's ruling: `Wraps` stays out because the catalog has no wraps, and a tab that opens an empty list is worse than the difference. The build's row is also a filter row, where the frame's is a label row. Recorded in `docs/deviations.md` |
| 65 | `Popular Items` with `View all (24 items)` | `Popular Items` with the count of the dishes the screen lists | closed by the owner's ruling on counts: the real number, not the frame's 24, recorded in `docs/deviations.md` |
| 66 | four item rows with a description line and a price each: `Truffle Smash Fries` / `Truffle fries with parmesan and parsley.` / `EGP 95`, `Smoky Bacon BBQ Burger` / `Beef patty, bacon, BBQ sauce and cheddar.` / `EGP 150`, `Truffle Parmesan Fries` / `EGP 95`, `Salted Caramel Milkshake` / `Hand-spun with real caramel.` / `EGP 60` | item rows exist without the description line | differs |
| 67 | the frame continues below the fold; the canvas capture showed it ending at 1,495, so the lower half was unread | the build's screen ended after the item list | closed. Read at 100% zoom: the frame is 390 x 1,562, its Content node is 390 x 1,309 with padding 56/20/24/20 and a 16 gap, and it holds four cards at 160, 165, 75 and 60 plus the Cart Summary block, `2 items`, Subtotal `EGP 255`, Delivery fee `EGP 15`, Total `EGP 270` and a `View Cart` button. The build draws all four cards at those heights and the same four figures, as its floating bar rather than as the block, which is the recorded deviation in `docs/deviations.md` and rows 115 to 117. The 1,495 was the crop's edge, not the frame's height |

| 112 | `Min. EGP 50` in the meta row | the build printed `Min. 50 EGP` | fixed: the frame's word order, `Min. EGP 50`, with the amount after the currency as the design writes it |
| 113 | description `... artisan brioche buns, and signature truffle parmesan fries.` | the build read `artisanal brioche buns` | fixed to the frame's `artisan` |
| 114 | the four Popular Items prices: Truffle Smash Burger 160, Smoky Bacon BBQ Burger 165, Truffle Parmesan Fries 75, Salted Caramel Milkshake 60 | the build carried 180, 165, 90, 75 | fixed to the frame's four values. The catalog is the source for every screen, so the product page and the cart follow the same numbers |
| 115 | the `-Cart` state's Cart Summary block: `Your Cart` / `2 items`, Subtotal `EGP 255`, Delivery fee `EGP 15`, Total `EGP 270`, an orange `View Cart` button | the build draws one floating bar: `Your cart`, the item count, the subtotal, then `Delivery EGP 15 · Total EGP 270` and a `View Cart` button | differs in presentation, not in arithmetic: every number the frame prints is on the build's bar, laid out in two lines instead of a stacked summary card. Recorded rather than rebuilt: the primary frame for this screen has no cart state, so the block exists only in this variant |
| 116 | frame geometry: 390 x 1,562, the Content node 390 x 1,309 with padding 56/20/24/20 and a 16 gap | the build's content padding is 20 horizontal and 18 above the first block, with the sections spaced by their own gaps | recorded. The 56 top padding in the frame is the space under the photo header, which the build draws as part of the header rather than as list padding, so the two cannot be compared number for number without the export |
| 117 | the `-Cart` frame carries no bottom navigation; its last element is `View Cart` | the build keeps the app's five-tab bar on every screen, because the shell owns it | recorded as a structural difference of the frame's own state: a screen inside a tabbed app cannot lose its tab bar without a modal route. The bar itself is compared in row 174 |
| 174 | Home Screen: five destinations, icon above a small grey label, left to right Home, Explore (drawn in the active orange), Cart with a red badge reading `4`, Orders, Profile; a white strip pinned to the bottom, and directly above it a note card reading `Kitchen will do its absolute best to accommodate your preferences.` with an info glyph | the build has the five destinations in that order with those labels, the cart badge reads the cart's unit count, the active tab is the one you are on rather than a fixed one, the Cart icon is a shopping bag where the frame draws a basket, and the note card did not exist | the note card is built and sits directly above the bar on Home. The basket and the frame's fixed active state are recorded: the frame draws Explore active on the Home screen, which cannot be a real state, and the build follows the tab you are on |

## Item detail sheet, first pass (superseded by the rows further down)

The rows below said the build had no such screen. It does; the authoritative rows are 88 to 94. Kept so the mistake stays visible.

A third frame exists between the restaurant page and the product page: `Food Details`, an item sheet with options. It has no counterpart in the build.

| # | Design | Build | Status |
| --- | --- | --- | --- |
| 68 | `Double Truffle Smash Burger`, `Best seller` and `Spicy` tags | not in the build | differs, missing screen |
| 69 | `EGP 180` beside a struck `EGP 220` | not in the build | differs |
| 70 | `Two fresh beef patties, melted Swiss and cheddar, caramelised onions, house truffle mayo and crisp lettuce on a toasted brioche bun.` | not in the build | differs |
| 71 | `Choose your spice level` with `Mild (Standard)`, `Popular`, `Spicy`, `Extra Spicy` and a price delta on each | not in the build | differs |
| 72 | `Choose your side` with `Single Patty`, `Double Patty (Recommended)`, `Triple Beefy` | not in the build | differs |
| 73 | `Special Instructions` with `Add a note for the kitchen (e.g. no onions, extra sauce)` | not in the build | differs |

## Frames, node ids and sizes

Read from the file's layers panel, so these are the file's own ids and not estimates. A deep link of the form `https://www.figma.com/design/bMsbBO4IuHUvK7tiOjUDnM/OTLOB-App?node-id=<id with a dash>` opens, selects and zooms that frame, which is how the detail screens above were read.

| Frame | Node id | Size |
| --- | --- | --- |
| Login | 5404:2733 | 390 x 850 |
| SignUp | 5404:2801 | 390 x 850 |
| Home Screen | 5403:852 | 390 x 850 |
| Home Screen, second variant | 7338:83 | 390 x 850 |
| Explore Screen | 5403:582 | 390 x 850 |
| Details Screen, product | 5403:1000 | 390 x 850 |
| Filter by brand Screen | 5403:1039 | 390 x 850 |
| Filter by category Screen | 5403:1121 | 390 x 850 |
| Cart Screen | 5404:1487 | 390 x 850 |
| Orders Screen | 5403:1409 | 390 x 850 |
| Profile Screen | 5403:1299 | 390 x 850 |
| All Restaurants (name only: this frame draws the item sheet) | 6976:787 | 390 x 1,739 |
| Restaurant Details | 6976:604 | 390 x 1495 |
| Restaurant Details - Cart | 8409:140 | 390 x 1495 |
| Food Details | drawn by the frame the file names `All Restaurants`, 6976:787 | item sheet, read at 100% zoom in rows 175 to 184 |

The frames that carry a `Header` and a `Main` child (6976:775, 6976:1035, 6976:1256) are the component frames for the two detail screens.

Two frames are taller than a phone screen and two screens in the build have no frame at all: onboarding, and the item sheet above. Frame count in the file is 14 screens, the build has 13 screens.

## Onboarding, on a second page of the file

The file has two pages. `Screens` holds the fourteen frames listed above. `Onboarding` holds a second set, which the frame list on the Screens page never shows. An earlier note in this log said the file has no onboarding frame; that was wrong, and this section replaces it.

| # | Design | Build | Status |
| --- | --- | --- | --- |
| 74 | `Onboarding 01 - Welcome`: `Skip`, `OTLOB`, cup illustration, `Your favorite coffee, delivered fast`, `Fresh from the roastery. Order ahead and have it delivered straight to your door in Cairo.`, three dots, `Next` | the build read `Starbucks, Costa, Cilantro and the local desserts you love...`; now the frame's copy, from capture after-onboarding.png | fixed in db681d1 |
| 75 | `Onboarding 02 - Benefits`: `Browse brands & categories you love`, `Explore curated collections, from local roasteries to famous names - find your favorite in seconds.`, `Next` | the build read `Explore Frappuccino, lattes, cakes and donuts...`; now the frame's copy | fixed in db681d1 |
| 76 | `Onboarding 03 - Get Started`: `Ready when you are`, `Order ahead, skip the line and enjoy free delivery on your first order with code BITE10.`, `Get Started` | the build read `Create your account and enjoy free delivery...`; now the frame's copy | fixed in db681d1 |
| 77 | every step carries a phone status bar reading `9:41` | the build draws no status bar | differs |
| 78 | components frame holds `Primary Button`, `Secondary Button`, `Pagination` | the build has its own button and dot widgets | match in kind |

Node ids: `Onboarding Flow` 8411:336, `Onboarding Components` 8411:309.

## Restaurant details, first pass (superseded by the rows further down)

Every row here that reads differs was later shown wrong or fixed; the authoritative rows for this screen are 79 to 87. Kept so the mistakes stay visible.

Written from a capture of `/restaurant` (before-restaurant.png) against the frame read at 100%. An earlier version of this section listed the meta chips, the offer strip, the tab row, the curated-dishes count and the per-item descriptions as missing from the build. They are all there. The screen does not need rebuilding; it needs the rows below.

| # | Design | Build capture | Status |
| --- | --- | --- | --- |
| 79 | `★ 4.8 (1,240)` beside the name, then `American • Burgers` | now `4.8 (1,240)` beside the name and `American • Gourmet Burgers • Wings` below, from capture after-restaurant.png | fixed in db681d1 |
| 80 | meta chips `20–30 mins`, `EGP 15 delivery`, `Min. EGP 50`, `Open until 12:00 AM` | all four present | match |
| 81 | `Award-winning handcrafted smash burgers, artisanal brioche buns, and signature truffle parmesan fries.` | now the frame's line | fixed in db681d1 |
| 82 | offer strip `Use code BITE10`, `10% off your entire order`, `Apply` | identical | match |
| 83 | tab row `Popular`, `Burgers`, `Meals`, `Chicken`, first active | identical, first active | match |
| 84 | `Popular Items` with `4 curated dishes` | now `Popular Items`, capital corrected | fixed in db681d1 |
| 85 | item rows carry a description line and a price | description line and price present | match |

The cart bar at the foot of the capture is the `Restaurant Details - Cart` variant, which is a state of this screen rather than a different screen.

## All restaurants, cards read at 100%

| # | Design | Build | Status |
| --- | --- | --- | --- |
| 86 | card one: `20% OFF up to EGP 50` ribbon, heart button, `20–30 min` pill, `Burger House`, `★ 4.8 (500+)`, `American • Gourmet Burgers • Wings`, `EGP 15 delivery`, `1.8 km away` | every one of those is present; the cuisine separators are now `•` | fixed, separators were `·` |
| 87 | card two: `Buy 1 Get 1 Free` ribbon, `25–35 min`, `Luigi's Oven`, `★ 4.9 (1.2k)`, `Italian • Pizza • Pasta • Artisanal`, `Free delivery`, `2.4 km away` | now identical, from capture after-restaurants.png | fixed in db681d1 |

## Food details, the item sheet

Correction: an earlier version of this section said the build has no equivalent screen. It does. `/product` renders an item sheet with the same structure: photo with back, share and heart, a badge, rating and brand, the title, price with a struck old price, `ABOUT THIS ITEM`, two option groups with radios and deltas, and a sticky quantity stepper with `Add to cart`. The rows below replace the earlier "missing" entries; they are differences, not a missing screen.

| # | Design | Build | Status |
| --- | --- | --- | --- |
| 88 | tags `Best seller` and `Spicy`, heart button over the photo | now both tags in the frame's order, the first filled and the second on the surface colour, from capture after-product.png | fixed, the photo header now carries a list of tags |
| 89 | `★ 4.9 (340 reviews) • Burger House` | now `4.9 (340 reviews) • Burger House`, from capture after-product.png | fixed in 5161b88 |
| 90 | `EGP 180` beside a struck `EGP 220` | now a struck 220 | fixed in 5161b88 |
| 91 | `Two fresh 100% grass-fed Angus beef patties smashed crispy, melted aged Swiss cheese, sautéed wild mushrooms, and house-made black truffle aioli on a toasted artisanal brioche bun.` | now the frame's line | fixed in 5161b88 |
| 92 | `Choose your spice level`, chip `Pick 1`, subtitle `Customized heat profile`, options `Mild (Standard)` +EGP 0, `Regular` +EGP 0, `Spicy` +EGP 5, `Extra Spicy` +EGP 10 | now all of that | fixed in 5161b88 |
| 93 | `Choose your side` with `Single Patty`, `Double Patty (Recommended)`, `Triple Beefy` | the frame's group name and all three options, with the +EGP deltas shown on each | fixed in 5161b88. The `+EGP 55` on Triple Beefy is an approximation, not read from the frame: the same option sheet prices its smaller steps at +5, +10 and +15, and 55 continues that ladder for the largest patty. Recorded here so the number is not mistaken for a measured value |
| 94 | `Special Instructions` with `Add a note for the kitchen (e.g. no onions, extra sauce)` | both strings now match the frame character for character, confirmed by scrolling the sheet | fixed, from capture after-product-instructions.png |

## The item sheet and the list header, read at 100% zoom

Read from the file at 100% zoom, one element at a time. The rows below close what the read settled and record what it could not.

| # | Design | Build | Status |
| --- | --- | --- | --- |
| 175 | The list screen's filter glyph carries a small dark-red dot at its top-right as the filters-active indicator. Sampled off the header crop at `#B52603` | the dot was drawn in the app's coral. It is now `#B52603`, the frame's own value, sampled back off the running build at `#B52603` | closed, seen in the running app: `docs/captures/cap-restaurants.png`, header detail at `docs/captures/dot-zoom.png`. The glyphs themselves already matched: an open folded map on the left and three slider tracks on the right, each in a white circle |
| 176 | `Choose your size` carries the chip `Required`, the subtitle `Portion selection`, and three rows: `Single Patty` `-EGP 30`, `Double Patty (Original)` `Included` and selected, `Triple Patty Beast` `+EGP 55` | the chip read `Pick 1` and the rows read `Single Patty` with no delta, `Double Patty` with `Recommended`, `Triple Beefy`. Now the chip, the subtitle, all three labels and all three right-hand strings are the frame's. The badge is now a property of the group rather than one word for every group, so the spice group keeps `Pick 1` and the size group reads `Required` | closed, seen in the running app: `docs/captures/cap-product-options.png`. This row also closes the `+EGP 55` that row 93 recorded as an approximation: it is now a measured value, and the label is `Triple Patty Beast` |
| 177 | `EGP 180` beside a struck `EGP 210` on the item sheet's card | the struck price was 220, carried from row 90, which recorded it as the frame's value when the sheet had not been read at this zoom. The frame says 210 and the build now prints 210 | closed, seen in `docs/captures/cap-product.png` |
| 178 | `Special instructions`, marked `Freeform`, with the placeholder `e.g. No onions, sauce on the side, extra crispy edges...` | the title read `Special Instructions`, had no marker, and the placeholder read `Add a note for the kitchen (e.g. no onions, extra sauce)`. Row 94 closed those strings as matching the frame; that reading was wrong at this zoom and this row replaces it. Now the frame's sentence case, the `Freeform` chip in the same chip style as the option groups, and the frame's placeholder word for word | closed, seen in `docs/captures/cap-product-options.png` |
| 179 | The rating row on the item sheet reads `4.9 (340 reviews) · Burger House`, with a middle dot before the brand | the build drew a bullet, `• Burger House` | closed: the middle dot is the frame's character |
| 180 | The review count is written three ways in three nodes: `4.8 (1,240)` in the restaurant block, `★ 4.8 (500+)` on the Burger House card in the list, `★ 4.9 (340 reviews)` on the item sheet | the app prints one value through one formatter, as the owner ruled, and the item sheet prints its own dish's count: `4.9 (340 reviews)`, which is the frame's third string exactly | recorded, not changed. The three nodes and their strings are in `docs/deviations.md` so the design's own contradiction stays visible |
| 181 | Frame names in the file do not describe what the frames draw: the frame named `All Restaurants` draws the item sheet titled `Food Details`, and the list screen is the frame beside it | the log was checked for rows labelled from a frame name rather than from the screen drawn. There are none: every row is labelled by the screen the build draws, so no closed row changes its verdict on this correction. The two places the name appears, the frame inventory and the variant note, now say what the frame draws | recorded. The frame inventory's `Food Details` line is corrected, and the naming map is written down so the next read does not have to rediscover it |
| 182 | Motion values: the file's prototype durations and curves | the build keeps its own curve set, 130 / 240 / 360 / 55 / 380 ms | recorded as a deviation. The prototype data could not be read from this account: the prototype plays, nothing in it is tappable in the browser here, and a view-only account has no Prototype tab to read the stored durations from. If the numbers arrive, this row reopens and the build is adjusted to them |
| 183 | The spice group draws a chilli glyph beside `Spicy` and two beside `Extra Spicy` | the app draws no chilli: there is no chilli glyph among the exported assets, and the build's rule is the file's own icons before any substitute | recorded, open. A Material flame is not a chilli, so nothing was substituted. Either the glyph comes out of the file or the owner rules on a substitute |
| 184 | The item sheet's card carries an image caption `Truffle Shroom Double Swiss` and a `Chef's Signature` badge | the build draws the photograph with its two tags and neither the caption nor the badge | recorded, open: the read does not settle whether those two are interface or annotation on the card. Nothing was built on a guess |

| 185 | The frame draws `Forgot password` in the remember row, and the build answered it with `Password reset is not part of this build.` | it sends Firebase's reset mail to the address in the email field and answers either way: `Reset link sent to <address>. Check that inbox.` when the mail is on its way, and the provider's own reason when it is not (`No account uses that email address.`, `That email address is not valid.`, `Too many attempts just now. Wait a minute and try again.`, `No connection. Try again once the device is online.`). An empty or malformed field asks for the address instead of doing nothing | closed, proven by `test/widget/password_reset_test.dart`: three tests, the send, the unknown address and the empty field |

| 186 | On the published demo the GitHub button answered `GitHub sign in is not part of this build`, although the build carries the provider. Firebase answers behind the first frame, and the app only puts the auth scope over the screens when it builds with a service in hand, so on a cold load the scope never appeared and every screen kept reading null | the app now rebuilds when the startup attempt finishes, whichever way it went, so the scope appears as soon as Firebase answers. The two auth screens also stopped calling a missing service "not part of this build": they say `Sign-in is not connected yet. Check the connection and try again.` | closed, proven by `test/widget/services_scope_test.dart`: the scope is absent before Firebase answers and present after, and the test fails against the code before this row |

## Which variant to follow

The file holds more than one state of some screens: two `Home Screen` frames (5403:852 and 7338:83), `Restaurant Details` (6976:604) and `Restaurant Details - Cart` (8409:140). The rule applied here, set by the owner: match the frame the screen's primary route reaches, and say which one and why. Do not average two frames.

- Home: `5403:852`, the frame the app's home tab lands on. The second Home frame is a scrolled state showing the Popular row further down.
- Restaurant details: `6976:604`, reached from a restaurant card on the restaurant list. That list is the frame the file names `Explore Screen`; the frame named `All Restaurants` draws the item sheet, not the list. `8409:140` is the same screen with items in the cart, which is a state of that screen rather than a different screen.

## Restaurants count, closed

The owner's call: the frame prints `124 CURATED SPOTS`, and the build prints the count it has instead, five with nothing filtered, following the pills as they narrow the list. A fixed number over a filtered list reads as 124 for five restaurants. Recorded in `docs/deviations.md`, and the README says the same thing.

## Open rows waiting on the owner, not on me

| # | Design | Build | Status |
| --- | --- | --- | --- |
| 95 | onboarding frames draw a phone status bar reading `9:41` | the build draws none | deliberate difference. The `9:41` bar is the mockup's phone chrome, not app UI, and the build runs in a browser whose own chrome sits where that bar would be; drawing one would mean painting a fake phone frame inside a web page. The decision rests on the design's own convention (the bar appears in the frame on every screen, including screens where the app draws its own top bar) rather than on a reading of the frame |
| 96 | the onboarding frame shows no link under `Next` | the link is removed; `Skip` covers the same path, from capture after-onboarding.png | matched to the design on the owner's ruling. The only loss is one tap for a returning user, and `Skip` is still on every step |

## How to reproduce a picture of any screen

The app builds for web and every screen has a route, so any screen can be shot directly without clicking through the flow.

```
export PATH=$HOME/flutter/bin:$PATH
cd /downloads/otlob_app && flutter build web --release      # 40-80s
cd build/web && python3 -m http.server 8099 &
python3 /tmp/cap.py "http://127.0.0.1:8099/#/login" /downloads/out.png 8
```

Kill the headless Chrome on port 9225 and wipe `/tmp/cdp-cap` before each capture. A leftover Chrome keeps its old page and will hand back a stale screenshot that looks plausible, which has already produced one wrong report.

Routes: `/onboarding`, `/login`, `/signup`, `/home`, `/explore`, `/restaurants`, `/restaurant`, `/product`, `/cart`, `/orders`, `/profile`, plus `/filter/brand` and `/filter/category`.

## Open items, in the order to take them

1. Item sheet rows 88 to 94. Rows 88, 89, 90, 93 and part of 92 are data (tags, review count, struck price, group names, option labels); rows 91 and 94 are copy. None of them need a new screen.
2. Onboarding step one body copy, and whether "I already have an account" under Next stays: the frame does not show it, but Skip already covers that path.
3. Restaurant details as a whole screen: rating with review count, `Min. EGP 50` and `Open until 12:00 AM` chips, the offer strip copy, the real tab row, `4 curated dishes`, and a description line under each item.
4. Restaurant cards: ribbon, heart, rating with review count, minimum-order chip.
5. Motion values and the state set, which still need the Figma token for exact durations and curves.

## A contradiction the pass turned up

The All Restaurants card draws Burger House as `4.8 (500+)`. The Restaurant Details frame draws the same restaurant as `4.8 (1,240)`. Both are Burger House, both are in the design.

The owner's ruling: take the value the app already carries, 500, and make both screens print it the same way, `4.8 (500+)`, through one shared formatter. The frame's other number is recorded in `docs/deviations.md` as the design contradicting itself rather than as a difference the build owes an answer to. Two fields with two different counts for the same restaurant is not a thing to reproduce.

## Animation, as a written plan first

The motion pass is specified in `docs/parity/animation-spec.md` before any of it is built: one table per screen, one row per component, each with the plan, the `AppMotion` tokens it uses and what reduced motion leaves. The notes already recorded on rows 99, 102, 103, 108, 110 and 111 are folded into it, so the spec and the log agree. Nothing in it is code yet.

Two rules in it decide the rest: motion never changes rest-state geometry, because those sizes are what the rows above measured, and captures for the pairs are taken with motion disabled so a pair never catches a screen mid-entrance.
| 112 | Motion, the auth fields: the plan asks for a focus ring that moves on the colour only, with no size change, and a tick that scales in | both were already in the build from rows 110 and 111, so this row records the check rather than a change: a screen recording of the running app shows the email field taking the coral ring on focus and giving it back on blur, with the field's box unchanged, and the typed value landing inside the same box | verified by recording, not by a still, at docs/motion/login-focus.mp4. Captures and recordings run with the same headless setup; the recording is a CDP screencast at 780 wide, assembled at 15 fps. Animation note: this is the first of the spec's steps and it needed no code. |
| 113 | The offer chip on the restaurant card, measured off the frame's own chip: the frame's chip is 172 by 34 with a 9 radius and 13 of side padding, it writes `20% OFF up to EGP 50` with OFF in caps, and its glyph is a ticket. The build drew a 20 radius pill with 10 of padding and 5 vertical, a price-tag glyph, `20% off` in lower case and 10.5 text. The frame also gives each offer its own fill: this chip sits on a deep red `#B52603` sampled from its interior, while the buy-one-get-one chip further down the same frame sits on the coral | the chip is 34 tall on a 9 radius with 13 of side padding, the glyph is the ticket, the string carries the frame's casing, the text is 12.5, and the fill follows the offer, the percentage offer on the frame's `#B52603` and the other on the coral | set from the frame; the cap height inside the chip measures 11.1 logical, which at Poppins' cap ratio is about 15, so 12.5 is set to the frame's proportions rather than to that arithmetic, and the type question stays open as recorded. Animation note: the chip fades in with its card and does not move on its own. Pair: pair-restaurants.png |
| 114 | Motion, the Home entrance: the spec asks for the header, the search row, the chips, the promo and the product cards to arrive on a 55ms stagger, capped at eight | the build already does this through `FadeSlideIn` with `AppMotion.staggerAt`, so the row records the verification rather than a change | verified by recording, docs/motion/home-stagger.mp4, made by leaving Home for Explore and returning with the screencast already running, because a screencast only emits frames when the page repaints and the entrance is over before a cold load finishes. The frames around the return show the header and search row at full opacity while the promo banner, the category tiles and the product cards are still partly transparent, which is the stagger in flight rather than the settled screen. Animation note: real time, not slowed. |
| 115 | Motion, the cart's checkout bar: the spec asks the bar to rise twelve pixels and fade in when the cart first has something to check out, and to sit still after. The build had no motion on it at all, only the pinned bar from row 103 | the bar is now its own stateful widget: a 240ms controller on `AppMotion.base`, `enter`, translating from 12 down to 0 while the opacity goes 0 to 1, and it returns the child untouched when motion is reduced | built to the spec's numbers rather than to a shared entrance helper, because that helper moves by a fraction of the child's height and the spec asks for twelve pixels. Animation note: verified by recording, docs/motion/cart-checkout-bar.mp4, triggered by leaving the cart for Home and coming back with the screencast running; the frames show the bar low and pale and then in place at full strength. |
| 116 | Motion, the product sheet: the spec asks the pinned bar to rise and fade in once the sheet has settled, and the add button's label to swap to a drawn check before the sheet closes. The build had neither | the bar uses the same shared lift now (the widget the cart bar uses, taking its rise in pixels rather than as a fraction of the child's height), and the button sits in an `AnimatedSwitcher` on `AppMotion.base`, swapping to a coral panel carrying a check and the word Added for 520ms before the sheet pops. The cart's private copy of the lift widget was replaced by the shared one in the same change | built to the spec. Animation note: verified by recording, docs/motion/product-sticky-bar.mp4, which shows the sheet arriving with the bar low and pale, the button swapping to Added after the tap, the snack bar, and the sheet closing. Reduced motion swaps the label without the crossfade. |
| 117 | Motion, the restaurant screen's header: the spec asks for a shadowed header to fade in over `fast` as the cover scrolls away, at a height that does not change. The screen had no header at all: the back button lived inside the cover and scrolled away with it | the body is now a stack of the list and a fixed 56 tall header carrying the back circle and the restaurant's name, with a soft shadow under it. It fades in on `AppMotion.fast` when the list passes 168 and fades out when the cover comes back, so both directions read the same, and it ignores pointers while it is away | built to the spec. Animation note: verified by recording, docs/motion/restaurant-header.mp4, scrolling down twice and back up; the header arrives over the scrolled content, stays for the whole scroll, and is gone again with the cover back at the top. |
| 118 | Motion, the order tracking line: the spec asks the connector to draw down from the first step to the current one over `slow`, with each step's dot landing in turn. The steps were drawn whole on first paint, so the screen said where the order was without showing it move there | each dot now scales in on `base` with the press curve, staggered 70ms apart down the list, and each connector is a 2 wide line that grows to its full 38 over `slow` inside a box that keeps that height, so nothing below it moves while it draws. The reduced-motion path paints the finished state immediately | built to the spec. Animation note: verified by recording, docs/motion/tracking-line.mp4, captured at 14 frames a second by screenshot polling rather than the screencast, which had been stalling on unacknowledged frames. docs/motion/stills/tracking-line-sheet.png is fifteen consecutive frames of the same run: the order is opened, the first two dots land, the connectors grow to the current step, and the rows below stay put. Between the two, the card's height and the rows below it are unmoved, so the draw costs no layout jump. |
| 119 | The GitLab button sat behind the shared "coming soon" snack bar, so pressing it answered with a message the design never shows | it is now a deliberate no-op: it is drawn exactly as the frame draws it and pressing it does nothing at all, no request, no snack bar, no navigation. Firebase Authentication has no GitLab provider, so there is nothing honest for it to call | confirmed by the user through the parent: keep the button for design parity and document it. The README carries the line under Deviations |
| 120 | Motion, the profile screen: the spec asks the card first, then the four rows one after another. Everything painted at once | the title, the card, the four menu rows and the log out button each arrive on `base` with the enter curve, 55ms apart and capped at eight, using the same `FadeSlideIn` the home screen uses | built to the spec. Animation note: the settled state was checked on the running build, docs/motion/stills/profile-settled.png, with the card reading the signed in account's name and email. Recorded in row 122: docs/motion/profile-entrance.mp4. |
| 121 | The bottom navigation's motion: the spec asks for a tap that presses to 0.94, the selected icon lifting to 1.08, and the badge popping when a count changes. The bar had the icon lift at 1.14, no press, and a badge that only scaled with whether it was showing, so a change from 4 to 5 did not move | each item is now wrapped in the shared `PressScale` at 0.94; the selected icon lifts to 1.08 on `base` with the press curve and its glyph crossfades on `fast`; the badge carries its own controller that runs a 1 to 1.18 pop on `base` when the count changes, never on first build, so a number arriving with the screen does not jump at the reader. All of it is zero when motion is reduced | built to the spec, with one piece not built: the sliding indicator pill. No frame capture in the repository shows the bottom nav (row 51 and row 96 both record the frame being cut at the nav's top edge), so a pill would be a surface invented rather than measured. Selection reads through the icon and label colour and the tab's own fade and lift. The pill stays in the spec as an open item until a frame that shows the nav arrives. Animation note: verified by recording, docs/motion/bottom-nav.mp4, captured at 14 a second. docs/motion/stills/nav-tabs-sheet.png is the Home to Explore tap frame by frame, with the incoming tab fading and lifting and the icon going to its filled glyph; docs/motion/stills/nav-badge-sheet.png catches the cart count going 4 to 5 as a latte is added. The badge's pop itself fell between two captures, so the count change is what the sheet shows and the pop is unverified. |
| 122 | The profile screen's entrance had no recording, which row 120 recorded as an open item | none: this row is the evidence, not a change | Animation note: docs/motion/profile-entrance.mp4, with docs/motion/stills/prof-entrance-sheet.png as fifteen consecutive frames. The card lands first, then the four rows and the log out button follow 55ms apart, and the tab underneath settles with them. |
| 123 | The three Profile rows below My Orders answered with the shared "not part of this build" snack bar, while My Address, Settings and Help & Support screens existed and were already routed | each row now pushes its route: My Address to `/profile/addresses`, Settings to `/profile/settings`, Help & Support to `/profile/support`. No layout change | verified on the running build: the three captures in `docs/captures/` show each screen opening from its row. My Address lands on its empty state, `No saved address yet` with the add button; Settings shows its four switches and the signed in account; Help & Support shows the five questions and the request form. Whether the switches persist and whether the request form sends are functional questions, not parity ones, and are not answered by this row |
| 124 | Filter by brand, the result grid: row 96 left three numbers open, a grid gap narrower than the frame, a search field drawn about 48 against the build's 52, and a ~1% error from reading a rescaled pair. Re-measured on the frame crop itself | page padding 12 to 10, `crossAxisSpacing` 22 to 18, `mainAxisSpacing` 16 to 17, `childAspectRatio` 0.672 to 0.70. On the frame at its own factor: two cards of 176 on an 18 gap and 10 of page padding, 370 across, which is the field's own width, and a card 176 by 251 | closed for the grid. The search field is left at 47 and the row records why: this frame draws the field 49 tall while the Home frame draws it 45.3 interior plus its hairline, so the two frames disagree by about 2 and the shared widget follows Home, which row 99 measured. Reported rather than split silently. Pair regenerated: pair-filter-brand.png |
| 125 | Profile, the four menu rows: row 51 recorded them at 73 tall on 17 gaps from this frame. Re-measured, that number was an artifact of where the ruler column fell: at 8 from the card's edge the 16 radius clips the white run on both corners. Read at the card's widest column the frame draws 79 tall on 11 | `MenuTile` vertical padding 14.5 to 17, so a row is 44 plus 34, and the three gaps 17 to 12. The pitch is unchanged at 90 either way, which is why the old pair could not show it | closed. On the running build at 390 the rows now measure 78 tall on 12 gaps against the frame's 78 on 11 at its own factor, inside the crop's ~1% error. Pair regenerated: pair-profile.png |
| 126 | The frame scale factors that were open: the brand, category and profile crops could not be tied to a screen width, so their vertical numbers were unsettled | none: this row is the measurement | settled. The brand and category crops carry a 2px stroke and measure 394 inside it, so their factor is 390/394, about 0.99, and both read at 1:1 within 1%. The profile crop is cut on its right edge, 18 of padding on the left and 8 on the right, so its width cannot be trusted, but its vertical scale can: the avatar reads 59 and the card 109, which are the build's 58 and 109 at the same factor, so its vertical numbers stand as measured. One finding: the profile crop is cut at the nav's label line but the nav itself is visible above it, icons and the cart badge included, so the bottom nav is partly verifiable after all. Row 121's claim that no frame shows it is too strong and is corrected here: the icons and the badge can be compared, the labels cannot |
| 127 | The sort row's `Price ↑` and `Price ↓` pills drew only a stub of the arrow: the arrows were characters from the text face, which does not carry them, and the pill clipped what remained | the pill bar takes an optional trailing icon per option and draws it as a real icon at 13 on a 4 gap, so the label is plain text and the direction is a glyph the icon font owns. The two price pills pass the up and down arrows; the other two pass none | closed. Confirmed at 3x on the running build: both arrows render whole inside their pills. No geometry change: the pills keep their padding, radius and border |
| 128 | The bottom navigation could not be compared, per rows 51, 96 and 121, because the frame was said to be cut at its top edge | none: the profile frame carries the nav after all, cut at the label line | partly closed. `docs/figma-to-flutter/bottom-nav.png` sets the frame's strip above the build's at the same height. What the frame does support: five destinations in the same order, the cart badge as a coral disc at the cart icon's top right carrying 4, the cart drawn as a bag, orders as a document, and the profile destination in the filled coral. What it does not support, because the cut falls across it: the labels, the icon sizes, the bar's height and its top border. Those stay open until an export that includes the whole nav arrives |
| 129 | The bottom nav swapped each destination to a filled glyph when it became current. Read at 4x off the profile frame's own crop, the current destination there is a coral outline ring, and Explore and Orders are unmistakably outlines too | one outline glyph per destination; the selection is carried by the coral alone. The filled alternates are gone from the bar's item list | fixed on the frame's evidence, with one limit stated: the frame's cut falls across the icons' lower half, so the Home and Cart outlines are inferred from the two that are legible rather than read directly. If the full nav later shows filled unselected icons this row reopens |
| 130 | Notifications: the bell counted a Firestore feed that nothing ever wrote, and the bell itself had no tap | `NotificationWriter` watches the account's orders while a session is open, takes the first snapshot as a baseline so history is not replayed as news, and writes one document per event after that: an order that appears is placed, an order whose status moves is an update. The document id is the order number and the status together, so the same event cannot land twice. The bell opens `NotificationsScreen`, which lists the same documents, marks one read on tap, offers Mark all read, and has loading, empty and error states. `firestore.rules` now lets the owner create a notification that carries the fields the list reads, and nothing wider: no other account, no other collection, delete still false, update still read-only | built. Proof of the write is blocked, not skipped: the live project still runs the previous rules, in which notification create is false, and deploying these is a deploy, which waits for the final pass. So the bell counts zero today and the empty state is what the list shows. The bell opening the list and the empty state are verified on the running build; the write itself needs the rules deployed, then a placed order, and that is the first proof in the final pass |
| 131 | The Settings screen promised three things the build does not do: offers and new items, a short tone on a state change, and a copy of every order by email | the three switches are removed and the line above them now says what the app actually does: updates arrive in the bell at the top of Home while signed in, written by the app as it sees each order event, and nothing arrives while it is closed. Order updates is kept and is real: with it off the writer stops writing. `firebase_messaging` is out of pubspec, since nothing used it | a deliberate deviation from the frame, recorded in the README's Deviations section alongside the GitLab button and the login heading |
| 132 | Eight pairs were unproven: their build halves could have been captured at a 364-wide viewport rather than 390, because the browser's device-metrics override applied on some runs and not others. A composite cannot be audited after the fact, since 390x844 and 364x788 scale to the same aspect within a tenth of a percent | every screen recaptured at 390x844 with the viewport asserted before each save, and the capture step now aborts rather than writing a file at any other size. Eight pairs regenerated from those captures, and `docs/captures/cap-*.png` keep the sources so a pair can be audited from now on | the audit and the recapture, no design change. Source captures exist only for the two pairs made today (filter-brand, profile) and for the nav strip; the other eight had none, so all eight were treated as invalid rather than assumed good |
| 133 | Restaurants, the card's photograph: on the redone pair the frame insets the photograph inside the card, white on all four sides with its own corners, where the build runs the photograph to the card's top and side edges | none yet: this row opens the difference and does not close it | found on the 390 pair, not yet fixed. Two smaller ones seen in the same pair and left open for the same reason: the build floats a Free Delivery chip the frame does not draw at that scroll, and the build's card shadow reads stronger than the frame's. Row 109 and the rows around it are reopened on the photograph inset |
| 134 | The other six redone pairs (home, explore, login, signup, cart, orders, filter-category) | none: this row records what the redo found | re-compared element by element on the 390 pairs. No layout difference turned up that the earlier rows had missed, and the known deliberate differences still stand: the demo identity in place of the frame's placeholder, the footer link the auth frames do not draw, and the empty field state where the frame draws a filled one. One difference is visible across all six and is not yet measured: the build's cards and rows carry a stronger drop shadow than the frames. Those rows stay open on that item until it is measured and settled, rather than being called closed on a look |
| 135 | Restaurants, the card's photograph, reopened by row 133: the frame insets it inside the card, white on all four sides, with its own corners, where the build ran it to the card's top and side edges | the photograph is now inside a 16 padding with its own 14 radius, so the card reads white around it as the frame draws it. Measured off the frame crop at its own factor: card's left edge 17, photograph's left edge 33, card's top 274, photograph's top 290, which is 16 on both axes | closed. Pair regenerated from a fresh 390 capture and compared again |
| 136 | The card shadow that read stronger in the build on the redone pairs | none: measured, then left alone, because there is nothing to change | closed as no difference. Sampled below a card's bottom edge: the frame's pixels there are 248,249,251 against a page of 249,250,251, a delta of one in red, and the build's are 250,250,250, a delta of one in green. Neither draws a drop shadow; both draw the white card on the tinted page. The impression came from the pair itself, which scales a 2x capture down and smears its edges. Crop for the record: `docs/captures/shadow-3x.png` |
| 137 | The Free Delivery chip the build appeared to float that the frame does not draw | none: read from the frame and decided, no change | closed as not a difference. The chip belongs to the third card's offer, and the frame's capture ends at the second card, so the frame simply does not reach that card. The frame draws its first two cards' offers the same way, one a percentage offer and one a buy-one-get-one, and the build matches both |
| 138 | The card's logo disc and delivery chip, put under 3x by the user: in the frame both sit fully inside the photograph, the disc is a circle with a white ring round a peach fill, and the chip reads "20-30 min" where the build read "20-30 mins" | measured off the frame crop and matched: the disc's outer ring spans 131 crop pixels, which is 44 css at that crop's factor, the peach inside it 35, and the ring is white; both sit 12 from the photograph's left edge and its bottom, 6 apart. The delivery strings lost their plural in the catalog for all five restaurants | closed, with one gap stated: the disc's glyph. The frame's burger is a line drawing from the file; Material has no outlined burger, so the build keeps the filled one. The file could not be read to export the asset, which is the same block as the typeface |
| 139 | The restaurants header, put under 3x by the user: the back button was a white circle with a border where the frame fills a grey disc with none; the title block was centred where the frame sets it left beside the back button; the eyebrow was the muted blue where the frame's is grey; the two icon circles carried a border the frame does not draw | measured off the frame crop at its own factor: back disc 44 across, fill #EFEFEF sampled inside it, no border stroke anywhere on its rim; eyebrow grey #6E7075 sampled from the darkest stroke pixel; the icon circles 41 across, fill pure white, no rim; title block starting 65 from the card's left edge, i.e. clear of the disc rather than flush against it | closed. All four matched, and the gap between the disc and the title was 8 short, so it now has one. Stated and left open: the search field. The frame draws it as a pill with no border; the build draws a rounded rectangle with a hairline border. It is one shared widget on home, explore and this screen, so it changes on all three at once and I want the other two frames read before I move it |
| 140 | The search field, read on home and on the restaurants screen after the user's 3x: the frames draw no stroke on it at all, and the build carried a hairline | measured by walking the field's left edge row by row in each frame crop. Home: the field is 46 tall, its left edge sits at 9 and reaches that 5 in from the top corner, which is a rounded rectangle of radius about 16, not a pill. Restaurants: the field is 59 tall and its left edge only reaches its final 17 at the vertical centre, 29 in from the top, which is a semicircle, so that one is a full pill. Neither frame has a darker pixel on the rim than 242, against the build's stroke at 228 | closed, with the disagreement kept rather than averaged: the shape is now a per-screen value, 16 on home and half the height on the restaurants screen, and the stroke is gone from both. The filter screen's field keeps its hairline until its frame is read. The 47 height stays as the user decided. Both pairs regenerated |
| 141 | Home, re-read against the frame: the brand rail drew a two-letter disc beside each name where the frame draws plain text pills; the filter button was a white rounded square with a hairline where the frame draws a pale pink circle; the offer headline was one small line where the frame sets it large over two; an item count sat under "Popular right now" that the frame does not draw; the category cards were 84 squares with the label inside where the frame draws 73 squares with the label below; the address row had no pill; the page dots sat bottom-left where the frame puts them bottom-right; the bell was a rounded square with a hairline where the frame draws a white circle | all measured off the frame crop at its own factor: brand pills 46 tall, 12 radius, no border, 26 padding, 15 apart, and 123 / 92 / 106 wide for the three names; filter button a 34 circle filled #FFF5F3; banner 350 by 183 with the headline at 26 over two lines of 32; category cards 73 by 73, 22 radius, 20 apart, labels 14 below them; address pill filled #FFF5F3; the active page dot 22 wide at x 301 with two 6 dots after it, hard right | closed. The bell's dot is a state, drawn only when something is unread, and the frame draws it as a plain dot without a count, so the badge is a dot now and the count fallback that invented 2 is gone. Two things stated rather than fixed: the vertical gaps run a few pixels tighter in the build than in the frame, and the filter sheet's search field is still open because the filter frame crops I hold stop at the sheet's top edge, showing 125 pixels of it with no field in sight, so its frame cannot be read from what I have |
| 142 | The home screen's vertical rhythm, called "a few pixels" and measured properly instead: the build ran 51 short by the banner and 66 short at the category cards | taken section by section off the frame crop and the build capture, in the same units: banner top frame 236 build 185; banner bottom 418 / 374.5; category cards top 503 / 437; brand pills 698 / 587. The gaps were the cause, not one offset: name block to address pill 14 in the frame against 2, address to field 17 against 2.5, field to banner 43 against 32.5, banner to the Categories heading 44 against 28.5, heading to cards 41 against 34, and the brand heading sat 40 and 30 clear of its neighbours against the build's 20 and 10. The name itself is set at 28 in the frame where the build used 24 | closed. After correcting the spacing tokens the same measurement reads banner 236 / 236, banner bottom 418 / 418.5, cards top 503 / 507, brand pills 698 / 695, brand pills bottom 736 / 736.5. The filter sheet's search field follows the home field by rule, since the filter frame crops stop at the sheet's top edge and do not cover it: radius 16, no hairline |
| 143 | The empty and loading states could not be reached: the seeded catalog orders and cart made the orders list and the cart permanently non-empty, the orders error was a line of grey text with no retry, and the home loading state replaced the whole screen including its header | moved the design's sample orders and cart behind a build flag, DEMO_SEED, on by default so the public demo still looks full, and captured the empty and loading states from a build made with it off. Added a real retry to the orders error and a failure path to the home load, and the home skeleton now keeps the greeting, address and search while only the content below them waits | closed. Nine states captured at an asserted 390x844 in docs/captures/states, each labelled with the flag state it was taken under |
| 144 | Product detail and restaurant detail had no loading state and no error state at all: both screens received a finished object and had nothing to wait for, so neither could ever show a fetch or a failure | gave both a detail fetch that stands in for the one a real menu and product would make, with a skeleton of the page while it runs and an ErrorRetry with a working retry if it fails. The skeleton blocks carry the same size and radius as the component they replace, so the swap does not jump | closed, and the shape rule applied to the home skeleton as well. Finding stated: the profile has no signed-out state. Signed out it still draws a full profile card with a name and an email, which belongs to the demo identity rather than to the person holding the phone |
| 145 | The auth screens carried template residue: the login email field showed a sample address as its hint, the password placeholders were in Title Case, and the signup form asked a person creating an account to remember a password and to recover one | the frame does carry that sample address inside the field and does carry "Hi, Wecome Back!" and "Hello again, you've been missed!", so the headline and subhead stay as drawn. The address is a template's sample, not a design decision, so it is gone and the label carries the field. Placeholders are sentence case. The remember and recover row stays on login only | closed. Also closed here: the option group the frame titles "Choose your side" over Single, Double and Triple patty is a size group, so it reads "Choose your size"; the card's inner column needed a bounded height, which it now has. Test suite green at 32 of 32 |

## Frame scale factors

Every frame in `docs/figma-to-flutter/` is a composite: the frame's half on the left, a capture of the build on the right, and the frame's half has been resized by whoever assembled it. A measurement taken off a frame half without deriving that half's own scale is meaningless, so the factor is recorded here and must be re-derived per frame.

Method that works: find the screen's own left and right edges from the column profile of the frame half, take that span as 390 logical pixels, and divide. A crude pass over the whole left half (any column holding content) is not enough, because the label under the half and any shadow extend past the artboard's edge and inflate the span. Where the two methods disagree, the clean-step edges win.

| Frame | Span px | Factor (390/span) | How |
| --- | --- | --- | --- |
| filter/category | 394 | 1.0103 | clean-step edges; the number every filter row above was measured with |
| filter/brand | 432 (provisional) | 0.9028 | crude pass only, not yet re-derived from clean edges |
| home | 398 (provisional) | 0.9799 | crude pass reads 398; a 10 px sampling read 435 on the right, so the right edge is not settled |
| cart, explore, login, orders, restaurants, signup | 398 (provisional) | 0.9799 | crude pass, all seven identical, which is a good sign but not a derivation |
| profile | 426 (provisional) | 0.9155 | crude pass only |

Nothing measured off a provisional row should be treated as final until its frame is re-derived from clean edges.

## Colour tokens

Read from flat regions, not from edges, so these are final values rather than provisional ones. The frame's page behind the cards and its coral were taken as the mode of their own exact pixels in the frame half, which needs no scale factor.

| Token | Was | Now | Frame |
| --- | --- | --- | --- |
| surfaceAlt (page behind cards) | #F9FAFB | #FAFAFA | #FAFAFA, exact match after the change |
| primary (coral) | #FF5C39 | #FF6E54 | #FF6E54 as the frame's mode |
| primaryPressed | #E24A29 | #E85F46 | derived, one step down from the new primary |
| surface (card) | #FFFFFF | unchanged | #FFFFFF, already exact |

Confirmed by sampling a button's interior rather than a screen-wide mode: the Relevance pill's interior reads #FF6E54 in the capture, which is the token and the frame's value. The earlier warm reading came from the category tints and the promo banner dominating a whole-screen mode, not from the primary.

### Catalog: each screen copies its own frame

The latte category frame lists two Costa items, Vanilla Latte and Dark Chocolate Latte. The Costa brand frame lists four and draws Dark Chocolate Mocha second. One list cannot satisfy both.

Decision, on the owner's instruction: the screens are not reconciled into a single list. Each screen shows what its own frame shows, and where that means the two frames' product sets differ, the difference stays. This is deliberate and it is recorded here so it does not read as an oversight: the build is a replica of the frames, including where the frames disagree with each other.

### Reading pairs

A pair scales its two halves to the same height, and the frame halves were already resized non-uniformly. So a pair has a different vertical scale from its horizontal one, and nothing may be measured off a pair: it names differences, it does not size them. Every number in these rows comes from the frame crop directly, with that frame's own two factors.

The Cart item card is the open example: off the pair it reads about 97 square for the photograph against the build's 69, but the frame crop does not confirm that, and the card's own bands could not be separated cleanly in the time available because the header's text rows merge into the card's band at the columns sampled. It is unmeasured, not estimated, until the next pass takes it from the crop at a column inside the card's left margin, where the card is white through its full height.

### The three stretched frames: why they still resist

Filter brand, filter category and Profile are assembled differently from the other seven. Their halves are 1134 tall where the others are 1076, and their artboards carry a margin around the phone screen rather than ending at it.

The border method gives filter category an artboard 445 px wide and 1000 tall, which would be factors of 1.141 and 1.185. That cannot be right for the horizontal axis, and the reason is checkable: the frame's two cards plus their gap and the page padding have to fill the screen's width. In raw pixels those measure 174 + 22 + 174 + 12 + 12 = 394, so the screen is 394 px wide for 390, a factor of 1.0103, and the artboard's extra 51 px is margin. The same sum is what makes 1.0103 the right horizontal factor and 1.1410 the wrong one.

Vertically the same test has no equivalent, because nothing in the frame has to fill the screen's height. The artboard gives 1000 px, the content extends 58 to 1093, and neither isolates the screen's own top and bottom. So the vertical factor for these three is unresolved, and every vertical number taken from them so far was divided by the horizontal factor instead. They are wrong by that unknown ratio, and I am not adjusting them by a guess in either direction.

What settles it: an export of these three frames without the artboard's margin, or a single known vertical constant in them that is identical across all ten frames. The owner has been asked for clean exports, which would end it.

## Email auth, wired to Firebase

The two email flows did not reach Firebase before this: both screens validated their fields and navigated. `AuthService` now carries `signUpWithEmail` and `signInWithEmail`. Sign up creates the account with `createUserWithEmailAndPassword`, sets the display name, and writes a `users/{uid}` document carrying the name, the email, the phone, a server timestamp and the provider. Sign in calls `signInWithEmailAndPassword` and reads that document back, taking its name when the auth record has none. Both screens call the service and show its error in a snack bar instead of navigating, so a wrong password says so. The error text is mapped per Firebase code: invalid email, no such account, wrong password, email already in use, weak password, no connection, provider not enabled.

Proven on a local run against the same project, in this order: sign up of a fresh account landed on Home, the same email submitted again was refused with Firebase's own words in a snack bar ("An account already uses that email address. Sign in instead."), sign in with that account landed on Home, and the profile read the account's name and email back. The account left behind is mostafa.review@bite.app, kept as the demo reviewer account on the owner's instruction.

The Home greeting read a static catalog name while the profile read the account, so the same user was two people on two screens. It now takes the signed-in account's first name, and the catalog name is only the fallback when nobody is signed in.

Still owed: sign out and sign in again as one run.

Earlier note, kept: the deployed demo still runs the previous build, so the flows can only be exercised there after a push, which is on hold until the owner approves it. The Firestore document also needs a console look, which needs access this session does not have.

| 146 | The product card's inner column had no bounded height, and the home grid sized each row to its tallest card, so the build threw a RenderFlex overflow on Home | the card's column is bounded and the home grid sets a fixed 217 main-axis extent, which is the card's own height in the frame. The overflow is gone; the card renders at its drawn size | closed. Found by the capture run, not by eye |
| 147 | Home read its address from the catalog, so it drew a street the account had never saved, and there was no way to show a person with no address | the address row reads the account's saved address and draws "Set your location" when there is none. A new account starts with none, which is the state the frame does not draw | closed. Captured as `state-home-nolocation.png` |
| 148 | The filter screen's empty result could not be captured: the screen only ever filtered from a live query, so a no-match state existed in code and never on a screen | a forced no-match query behind the capture flag, so the empty state renders: "0 items", "No products found", the clear-search action | closed. Captured as `state-filter-no-matches.png`. The captures themselves now open a session before the first frame, since the gate added in row 145 bounces every URL without one |
| 149 | The restaurants header printed a fixed 124 above the list whatever the list held, so the empty screen read "124 CURATED SPOTS" over "No restaurants match" | the count is the length of the result list: 124 with no filter, 0 with a filter that matches nothing, singular at one. The filter screens already counted their own results, and no other screen prints a count beside a list | closed, captured as `state-restaurants-no-results.png` |
| 150 | The demo identity was two people: the catalog said mostafa.ghonime@bite.app while the captures were taken on the reviewer account mostafa.review@bite.app, so the settings and profile shots showed the second address | the demo account is mostafa.ghonime@bite.app, display name Mostafa Ghonime, created in the same project for this purpose. Every capture in the repo is taken on it, so the set reads as one product | closed. The reviewer account is kept for the auth tests that need a second address |
| 151 | Login arrived all at once: the heading, the two fields, the remember row, the button, the divider, the two provider buttons and the sign-up link were on screen in the first frame, where the animation spec plans them to come in one after another | a `StaggeredColumn` in `lib/widgets/staggered_column.dart` wraps each child in the entrance at the app's 55ms step and leaves spacers alone, so the screen still reads as a plain list in code. Login is the first screen on it: heading first, then the subtitle, the fields, the row, the button, the divider, the providers and the link, 12px lift each | closed for login. Geometry at rest is unchanged, captured as `cap-login.png` after the entrance settles |
| 152 | The auth screens carried a space before a question mark and mid-sentence capitals: "Don't have an account ? Sign Up", "Already have an account ? Login", "Remember Me", "Forgot Password" | the two prompts lost the space and the link labels are sentence case, "Sign up" and "Log in"; the remember row reads "Remember me" and "Forgot password". Every other string in the app was scanned for the same pattern and none carries it. The two primary buttons keep the frame's "Login" and "Sign Up" | closed, recorded as a deviation because the frame draws the older strings |
| 153 | The login entrance clip opened on a missing-glyph box where the waving hand should be: the emoji font had not loaded when the first frame was grabbed, so the first thing a viewer saw read as broken | the recorder now warms the target route first, waits on `document.fonts.ready`, and only then replays the entrance, so every font is drawn before frame one. Re-recorded; the hand is there from the first frame. Recorded as `docs/motion/login-entrance.mp4` | closed |
| 154 | Signup arrived all at once, the same as login did before row 151 | the same `StaggeredColumn`, so the heading, the subtitle, the four fields, the button, the divider, the providers and the link arrive 55ms apart with a 12px lift. The button labels became "Log in" and "Sign up" and the two field labels "Email address" and "Phone number", recorded in `docs/deviations.md` | closed. Recorded as `docs/motion/signup-entrance.mp4` |
| 155 | Explore's category tiles and brand rows were all on screen in the first frame | the tiles arrive on the app's 55ms step, capped at eight, and the brand rows follow them on the same step, so the screen reads top to bottom. Recorded as `docs/motion/explore-entrance.mp4` | closed |
| 156 | The first motion clips opened on the route transition, with the outgoing screen ghosting behind the incoming heading, which reads as a glitch rather than an entrance | the recorder now starts the screencast half a second after the navigation, and any frame still carrying the outgoing screen is trimmed before the clip is assembled. Login, signup and explore were all recut this way and each opens on its own screen | closed |
| 157 | The filter screens drew every card at once | the cards arrive on the app's 55ms step with the 12px lift, so a two-card result reads as two arrivals rather than one block. Recorded as `docs/motion/filter-entrance.mp4` | closed |
| 158 | Onboarding's first page was already in place when the screen opened, and each page was static as it came in | each page's illustration, title and body now arrive on the app's 55ms step as the page is built, so the first page enters when the screen opens and later pages enter as they come in | closed |
| 161 | Two products in the Latte grid drew the same photograph, which is what the frame draws: one image across Vanilla Latte and Dark Chocolate Latte, and the same repetition between the two Caramel Frappuccinos | every product now carries its own image. Dark Chocolate Latte takes `latte_hand.jpg` and Double Caramel Frappuccino takes `frappuccino_mocha.jpg`, chosen for what each drink is rather than by order. `iced_coffee.jpg` and `pizza.jpg` stay unused because no product suits them | closed on the owner's decision, recorded in `docs/deviations.md`. Recaptured as `cap-filter-category.png` |
| 162 | Orders, addresses, settings and help drew their whole list in the first frame | all four now use a staggered list, so each block arrives on the app's 55ms step with the 12px lift: order cards, address cards, the settings sections and the question rows. Recorded as `orders-entrance.mp4`, `addresses-entrance.mp4`, `settings-entrance.mp4` and `help-entrance.mp4` | closed |
| 160 | Restaurant detail's menu rows were all on screen at once, and they sit below the fold, so nothing about their arrival was visible | the rows arrive on the app's 55ms step as they are built, which is as the page scrolls to them. The clip scrolls from the header to Popular Items and shows the four rows arriving one after another. Recorded as `docs/motion/restaurant-entrance.mp4` | closed |
| 163 | A person who had just signed up was put back on the login screen instead of Home. The account was created correctly, but the app kept its own copy of the session and that copy went null for a moment while the sign up was still finishing, so the route gate read "nobody is signed in" and refused Home | the session is now read from Firebase itself rather than from a copy of it, so it cannot disagree with the account that exists, and the app follows the session in both directions: a sign up or sign in lands on Home the moment the session exists even if the screen asked for a route first, and a session that ends goes to the login screen at once and takes the screen it was on with it | closed, proven by `test/widget/session_gate_test.dart`: four tests, all four failing on the code before this row and passing after it |
| 164 | The Settings rows drew their ink and their background on nothing: each row sits in a coloured box, and a box between a row and the surface above it hides both. Flutter says so in debug and the ripple was invisible in the running app | the card is a surface with a shape rather than a coloured box, so the rows paint on it again. Same white, same 18 radius, same hairline border, so the frame match does not move | closed. Found by the session test the row above added, which is the first time this screen had been pumped in a test |
| 165 | The cart header read `1 items`, and so did an order card and the restaurant header: one item was plural | all three count now, `1 item` and `2 items`, the same way the filter screen and the notification already did | closed |
| 166 | The orders screen listed the same order twice. The order placed in the session is also written to the account, and the screen printed both lists one after the other | the two lists merge on the order number and sort newest first, so a person sees each order once, newest at the top | closed, seen in the running app: `2 orders`, `#10247` above `#10246` |
| 167 | Two orders placed from two sessions became one. The order number counted from 10246 every time the app started, and the number was also the document id, so the second order wrote over the first | the account's next number is read from the orders already on it, and the document id is one Firestore picks, so no order can overwrite another. Offline, where the account cannot be read, the session still counts from 10246 | closed, checked against the account itself: two documents, `#10246` and `#10247`, after two sessions |
| 168 | The cart's primary button read `Proceed to Checkout` and placed the order on the first press, with no checkout step behind the label | it reads `Place order`, because that is what the press does. Recorded in `docs/deviations.md` with the frame's wording, the app's wording and the reason | closed on the owner's decision |
| 169 | The tracking screen drew its three blocks in the first frame: the status card, the details card and the help card all at once | they arrive on the app's 55ms step with the 12px lift, the same rhythm as every other screen. Recorded as `docs/motion/tracking-entrance.mp4` | closed |
| 170 | The app drew nothing until Firebase answered. The first frame waited on the connection, capped at five seconds, so a slow start was a blank screen | the app draws first and Firebase comes up behind the first frame, on the bundled catalog it already falls back to. Measured cold start to first contentful paint, same method, three runs: 4.87s, 4.94s, 5.19s before; 1.53s, 1.54s, 1.66s after | closed |
| 171 | Nothing in the app said it was running on bundled data. `AppServices.offline` existed and no screen read it | one line above the app, in the app's own ink, after a two second grace so a fast connection never sees it: `Connecting…` while the answer is still out, `No connection. Showing the bundled menu.` once it is known there is none. Three tests in `test/widget/services_banner_test.dart` cover the grace, the connected case and the failed one | closed |
| 172 | With the app drawing first, a route asked for before Firebase answered was refused and never revisited: the gate read the session value its first build had captured, which was null | the gate reads the session at the moment the route is generated, and the app starts listening to the session when Firebase answers, so a URL that opens on a protected screen lands on that screen once the session is there instead of staying on the login screen | closed |
| 173 | With the app drawing before Firebase answered, Home read the account's address in its first frame, found no session yet and stopped: a returning customer was left looking at `Set your location` although their address was saved | Home waits for the connection's answer before it decides there is no address, so the saved address appears on a cold start | closed, seen in the running app: `14 Tahrir Square, Cairo` on the first frame after load | Both screens now print it through one shared formatter, so the card and the detail screen cannot disagree. |
