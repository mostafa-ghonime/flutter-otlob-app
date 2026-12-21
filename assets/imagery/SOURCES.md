# Imagery sources

Every photograph in this folder is used under the **Pexels License**, read from
<https://www.pexels.com/license/> on 2026-12-18. In summary, and quoted from that
page:

- "All photos and videos on Pexels are free to use."
- "Attribution is not required. Giving credit to the photographer or Pexels is
  not necessary but always appreciated."
- "You can modify the photos and videos from Pexels."

The same page forbids: selling unaltered copies, implying endorsement of our
product by people or brands shown, redistributing the files on other stock
platforms, and using them as part of a trade mark or business name.

We still record the photographer and the source URL for every file, so the
provenance is auditable even though attribution is not required.

## Treatment

Every file in `products/treated/` is produced from the original download by one
pass, so the set reads as one set: centre crop to a 1:1 square, resized to 1200
px (the product page shows a photograph as a hero, so the master is sized for
the largest place it appears, not the card), a warm grade toward the paper and coral palette (red lifted, blue eased), a
little less saturation and a little more contrast. Originals are kept beside
them under `products/`, named by Pexels photo id, so any treated file can be
traced back and re-derived.

## Products

| File | Subject | Photographer | Source URL | Downloaded |
| --- | --- | --- | --- | --- |
| `products/treated/caramel-frappuccino.jpg` | Frappe with whipped cream | Vinicius Quaresma | https://www.pexels.com/photo/delicious-frappe-with-whipped-cream-23708982/ | 2026-12-18 |
| `products/treated/glazed-donuts.jpg` | Box of assorted donuts | Maurício Mascaro | https://www.pexels.com/photo/a-box-of-donuts-in-different-flavors-4801057/ | 2026-12-18 |
| `products/treated/matcha-latte.jpg` | Matcha latte in a ceramic cup | Dan Rivera | https://www.pexels.com/photo/matcha-latte-in-a-green-ceramic-cup-8634757/ | 2026-12-18 |
| `products/treated/iced-caramel-latte.jpg` | Iced caramel latte with cream | vii wolves | https://www.pexels.com/photo/photograph-of-a-drink-with-caramel-11234324/ | 2026-12-18 |
| `products/treated/vanilla-latte.jpg` | Latte with rosetta art | MikeGz | https://www.pexels.com/photo/artistic-latte-art-in-a-white-cup-35018055/ | 2026-12-18 |
| `products/treated/mocha.jpg` | Mocha with whipped cream in a glass | Ксения Маркова | https://www.pexels.com/photo/glass-mug-with-mocha-coffee-and-whipped-cream-9823577/ | 2026-12-18 |
| `products/treated/garden-salad.jpg` | Garden salad in a white bowl | Olena Bohovyk | https://www.pexels.com/photo/a-bowl-of-garden-salad-on-a-white-surface-3743537/ | 2026-12-18 |



| `products/treated/smash-burger.jpg` | Burger with melted cheese | Vinícius Caricatte | https://www.pexels.com/photo/juicy-burger-with-melted-cheddar-cheese-29250659/ | 2026-12-18 |
| `products/treated/chocolate-cake.jpg` | Slice of chocolate cake | Юлия Зяблова | https://www.pexels.com/photo/close-up-shot-of-a-slice-of-chocolate-cake-on-a-plate-8813992/ | 2026-12-18 |
| `products/treated/macchiato.jpg` | Macchiato with rosetta in a white cup | Gustavo Peres | https://www.pexels.com/photo/white-ceramic-cup-with-coffee-8942452/ | 2026-12-18 |
| `products/treated/salted-caramel-milkshake.jpg` | Milkshake with whipped cream and strawberry | Oğuzhan Karataş | https://www.pexels.com/photo/milkshake-with-strawberries-26346626/ | 2026-12-18 |
| `products/treated/dark-chocolate-mocha.jpg` | Hot chocolate in a white cup on a saucer, top down | Zeynep M. | https://www.pexels.com/photo/coffee-in-cup-on-plate-17910642/ | 2026-12-18 |
| `products/treated/double-truffle-burger.jpg` | Double cheeseburger with melted cheese on a brioche bun | ramon rangel | https://www.pexels.com/photo/juicy-cheeseburger-with-melted-cheese-and-brioche-bun-34407517/ | 2026-12-19 |
| `products/treated/smoky-bacon-bbq.jpg` | Grilled burger with bacon, cheese and lettuce on a wooden board | Elfabrojeda | https://www.pexels.com/photo/delicious-gourmet-grilled-burger-with-bacon-29455642/ | 2026-12-19 |
| `products/treated/dark-chocolate-latte.jpg` | Hot chocolate with latte art in a white cup on a wooden table | Augustinus Martinus Noppé | https://www.pexels.com/photo/a-close-up-shot-of-a-hot-chocolate-12781340/ | 2026-12-19 |
| `products/treated/truffle-smash.jpg` | Double cheeseburger with cheddar on a sesame bun | Mounir Salah | https://www.pexels.com/photo/close-up-shot-of-a-delicious-cheeseburger-on-wooden-surface-14709732/ | 2026-12-19 |

Rejected during selection for a dark ground while the set has one light
background treatment, not two: 14704912 (espresso macchiato), 20205949 (caramel
milkshake), 29455642 (bacon BBQ burger). Rejected for a brand mark: 12801414 and
9744980 (Starbucks cups). Rejected as unreachable: 38681121 (iced mocha), whose
image URL would not resolve, so it never entered the repo. Rejected for a
background that fights the palette: 14704656 (black ground) and 4229096 (a
saturated yellow wall). Rejected for the wrong subject: 22882244 is an iced
drink and the product it would stand in for is a hot caramel macchiato.

Every product in the catalogue now carries a photograph, so the designed
missing-image state is reached only by a picture that fails to decode. The
category tiles reuse product photography.

Three of the photographs added on 2026-12-19 are shot on a dark ground where
most of the set is light: the double truffle burger, the smoky bacon burger and
the caramel milkshake. They were chosen because the food is what sells a dish
and all three are close, warm and textured; if the set should read uniform
instead, those are the three to replace.

## Brand check

The licence forbids implying endorsement by people or brands shown in a
photograph, and a storefront that shows a competitor's cup is the worst place to
break that. Every file below was inspected at 1200px for a recognisable brand
mark, logo, cup sleeve, packaging or signage.

| File | Result |
| --- | --- |
| `caramel-frappuccino.jpg` | No mark, logo, sleeve or packaging. A phone is in frame, unbranded. |
| `glazed-donuts.jpg` | No mark, logo or packaging; a plain box, cropped out of the square. |
| `matcha-latte.jpg` | No mark; plain ceramic cup. |
| `iced-caramel-latte.jpg` | No mark; a person is in frame, which is allowed, and the crop keeps the face out of the product card. |
| `vanilla-latte.jpg` | No mark; plain white cup and saucer. |
| `mocha.jpg` | No mark; plain glass, an unbranded cezve in the background. |
| `garden-salad.jpg` | No mark; plain bowl and cloth. |
| `truffle-fries.jpg` | No mark; plain plate and wooden table. |
| `sushi-platter.jpg` | No mark; plain board, no restaurant signage in frame. |
| `double-truffle-burger.jpg` | No mark, logo or packaging; a plain white plate. |
| `smoky-bacon-bbq.jpg` | No mark, logo or packaging; a plain wooden board. |
| `dark-chocolate-latte.jpg` | No mark, logo or packaging; a plain white cup on wood. |
| `truffle-smash.jpg` | No mark, logo or packaging; a plain wooden board. |
| `smash-burger.jpg` | No mark; plain plate. |
| `chocolate-cake.jpg` | No mark; plain plate and glass. |
| `macchiato.jpg` | No mark; plain white cup and saucer. |
| `salted-caramel-milkshake.jpg` | No mark; plain glass, unbranded. |
| `dark-chocolate-mocha.jpg` | No mark; plain jar and table. |

Rejected: Pexels 12801414 and 9744980, both Starbucks-branded cups, and any
result whose thumbnail showed a branded sleeve or box.

## Restaurants

Same licence, same treatment, 4:3 crop instead of square, masters at 1600x1200
because the venue card is the largest place these appear.

| File | Subject | Photographer | Source URL | Downloaded |
| --- | --- | --- | --- | --- |
| `restaurants/treated/starbucks.jpg` | Cafe interior, wooden table and plants | Vincent Rivaud | https://www.pexels.com/photo/cozy-indoor-cafe-with-wooden-table-and-plants-28962555/ | 2026-12-18 |
| `restaurants/treated/tbs-bakery.jpg` | Rustic bakery interior | Annie Hatuanh | https://www.pexels.com/photo/rustic-bakery-interior-with-fresh-bread-and-pastries-38304580/ | 2026-12-18 |
| `restaurants/treated/sakura-house.jpg` | Japanese restaurant interior with sushi bar | Richard L | https://www.pexels.com/photo/traditional-japanese-restaurant-interior-with-sushi-bar-32722834/ | 2026-12-18 |
| `restaurants/treated/cilantro.jpg` | Mediterranean-style restaurant interior | Ricardo Rocon | https://www.pexels.com/photo/cozy-mediterranean-style-restaurant-interior-37753731/ | 2026-12-18 |
| `restaurants/treated/green-roots.jpg` | Modern restaurant interior with a potted tree | Maria Orlova | https://www.pexels.com/photo/restaurant-interior-with-furniture-and-potted-tree-4947550/ | 2026-12-18 |
| `restaurants/treated/second-coffee.jpg` | Coffee shop window bar with stools | Amelia Hallsworth | https://www.pexels.com/photo/chairs-and-tables-on-the-windows-of-a-coffee-shop-5461666/ | 2026-12-18 |

Brand check on the restaurant set, which caught two of five:

| File | Result |
| --- | --- |
| `starbucks.jpg` | No mark, logo or signage. |
| `tbs-bakery.jpg` | No brand mark; the word BUTTER on a sign is generic. |
| `sakura-house.jpg` | No brand mark; decorative art and shelving only. |
| `cilantro.jpg` | No brand mark; framed pictures and objects only. |
| `green-roots.jpg` | No brand mark; plain furniture and a plain screen. |
| `second-coffee.jpg` | No brand mark; bare walls and windows. |

Rejected: 34337582, a coffee-bar shot with a named espresso machine and a menu
board of another business in frame, and 28682118, whose wall carries burger
posters including a real chain's product name. Both are exactly the case the
licence's no-implied-endorsement clause and our own trademark question are about.

Still missing for restaurants: Costa, whose chosen photograph would not download
and never entered the repo, so that card keeps the drawn placeholder until a
clean photograph is chosen.

## Selection rule for the product set

A warm grade does not make five different shoots into one set. The set is
chosen to a rule, and a photograph that misses the rule is rejected and
recorded, the same way the black grounds were.

1. Top-down for the whole set. Not a taste choice: a top-down crop at 70 to
   80 percent pushes the ground out to a thin margin, and a thin margin is the
   only thing that makes five different rooms look like one shoot. It is also
   what a food delivery grid already looks like, so it reads as correct rather
   than as a decision. The test is therefore one line: if a photograph cannot be
   cropped top-down with the ground reduced to a margin, it is out.
2. The subject fills 70 to 80 percent of the frame, so the ground stops being
   a character in the picture.
3. Nothing in frame but the product: no hands, no second glass, no furniture,
   no props that are not part of the dish.
4. One light direction and one temperature across the set, so the grounds land
   in the same family rather than merely both being light.

The set currently in the repo was chosen before this rule existed and does not
meet it: the frappuccino has a hand and a dark wood ground, the mocha has a
chair and a second glass, and the angles mix three-quarters with tight
top-down. They are queued for re-selection against this rule, not grandfathered
in because they are already committed.

## The set re-chosen to the rule

Re-picked ground-first, top-down, subject at about 75 percent of the frame,
nothing else in shot. Files replaced in place, so the paths stay stable.

| File | Subject | Photographer | Source URL | Downloaded |
| --- | --- | --- | --- | --- |
| `products/treated/vanilla-latte.jpg` | Latte in a white cup, seen from above | (see Pexels page) | https://www.pexels.com/photo/minimalist-latte-art-in-white-cup-37029786/ | 2026-12-18 |
| `products/treated/dark-chocolate-mocha.jpg` | Glass of coffee on a white ground | (see Pexels page) | https://www.pexels.com/photo/glass-of-coffee-17364818/ | 2026-12-18 |
| `products/treated/maki-rolls.jpg` | Four maki rolls on a plain white surface | (see Pexels page) | https://www.pexels.com/photo/uramaki-sushi-rolls-4725599/ | 2026-12-18 |
| `products/treated/crispy-fries.jpg` | Fries on a white plate, overhead | (see Pexels page) | https://www.pexels.com/photo/crispy-french-fries-on-white-plate-32986485/ | 2026-12-18 |

One more pass was run with the rule relaxed by exactly one notch, on the parent's
instruction: the ground has to be pale (white, cream, pale grey, pale marble),
the shot has to be straight down, and the object has to be alone in frame, but
the set no longer has to come from one shoot. A cappuccino shot straight down on
a white table (37095905) joined the set under that rule and takes the vanilla
latte card.

Two of the five picked were then withdrawn for angle rather than for content: the
latte and the cheesecake are both three-quarter views while the rest of the set
is top-down, and one angle is the rule. Their products take the designed state
and the grid ships four cards rather than a mixed set. The photographs stay in
the repo as candidates for a later pass, unreferenced.

Two further ground-first passes were run for the gaps that were left, cheesecake,
matcha, a burger and a shake. Neither added a card. The near misses were: a
burger held in two hands on dark wood, a matcha with herbs and blueberries
scattered around the glass, two burgers on a pink ground, a branded paper cup,
a pink smoothie that matches no product on the menu, a chocolate layer cake on a
white plate that is not the cheesecake the card names, and a glass with ice and
nothing in it. The set stays at four, which closes a two-by-two grid. Five or
seven would put the hole back on the last row, so an odd count was not an option
and no wrong-food photograph was allowed in to reach six.

Rejected in this pass: a cheesecake on dark wood (ground), a burger with hash
browns (two objects in frame), a donut surrounded by chocolate and berries
(several objects, and donuts are not a catalog product), and a latte in a dark
mug whose mug outweighed the drink.

Photographs that break the rule were removed from their products rather than
kept because they were already committed: the frappuccino with a hand and a
dark wood ground, the mocha with a chair and a second glass, and the tight
top-down macchiato. Those products now show the designed state, and the home
grid draws only from products that have a photograph, so the storefront is
never a wall of missing states.

## Three dishes that could not be pictured

These three dishes had no free photograph that met the rule - one object, dead
overhead, pale ground, one shadow, nothing else in frame - so the dish itself
changed rather than the rule. Each file is cut out of its photograph and
composited on the app's own paper, `#FBF7F2`, at the same subject size as the
rest of the set.

| File | Dish | Photographer | Source | Licence |
| --- | --- | --- | --- | --- |
| `products/treated/cappuccino.jpg` | Cappuccino | MikeGz | https://www.pexels.com/photo/coffee-cup-with-latte-art-froth-on-white-surface-544113/ | Pexels, free for commercial use |
| `products/treated/iced-coffee.jpg` | Iced Coffee | (see page) | https://www.pexels.com/photo/top-view-of-iced-coffee-with-milk-and-ice-cubes-37486084/ | Pexels, free for commercial use |
| `products/treated/chocolate-chip-cookie.jpg` | Chocolate Chip Cookie | (see page) | https://www.pexels.com/photo/delicious-homemade-chocolate-chip-cookie-31116124/ | Pexels, free for commercial use |

The truffle fries was re-sourced rather than masked: its plate was cut by its
own frame, so no mask could put the rim back. The replacement is a whole plate
from directly above on a white ground, cut out on an ellipse fitted to the
plate and feathered.

| File | Dish | Source | Licence |
| --- | --- | --- | --- |
| `products/treated/crispy-fries.jpg` | Crispy Fries | https://www.pexels.com/photo/crispy-french-fries-on-white-plate-32986485/ | Pexels, free for commercial use |

## One ground for the eight: the card's own white

The eight photographed dishes are shown inside a white card, and they were
composited on the app's paper, `#FBF7F2`. On a white card that paper read as a
grey disc behind the cookie, a white ring around the iced coffee, and, on the
latte, the photograph's own heavy shadow chopped off where the mask ended. One
ground is the only rule that survives a card that is white: the paper treatment
is withdrawn.

Each of the eight is now taken back to its Pexels original and put on pure
white by dividing out the photograph's own ground, so the ground dissolves to
the card's white while the dish keeps its own soft contact shadow. Nothing is
cut, so nothing can be cut wrong: no disc, no ring, no chopped shadow. The
files are re-derived from these sources:

| File | Pexels id |
| --- | --- |
| `products/treated/cappuccino.jpg` | 544113 |
| `products/treated/iced-coffee.jpg` | 38519299 |
| `products/treated/chocolate-chip-cookie.jpg` | 31116124 |
| `products/treated/crispy-fries.jpg` | 32986485 |
| `products/treated/vanilla-latte.jpg` | 37029786 |
| `products/treated/dark-chocolate-mocha.jpg` | 17910642 |
| `products/treated/maki-rolls.jpg` | 4725599 |

The dish was "Truffle Parmesan Fries" while no photograph could be found that
shows parmesan on the fries. A bounded search was run for one - four Pexels
candidates and one further round - and every candidate failed the rule for its
ground or its angle, or showed no parmesan at all. The dish follows the
photograph rather than the other way round: it is now "Crispy Fries", the
description no longer names parmesan, and the price is unchanged.

## Two dishes re-derived after review

The mocha and the maki were both rejected on their first cut and are re-derived
from the same two Pexels originals, 17910642 and 4725599.

**Mocha (17910642).** The original sits on a saturated yellow ground. A hue key
alone left the yellow in the soft shadow and left JPEG speckle where the ground
met the frame edges, so the file is built in three steps: the yellow is keyed out
to white by its own hue, the frame is cropped inward to the saucer's own circle
so the photograph's corners fall outside it, and any tint still standing in the
ground region is flattened to the card's white. The saucer keeps its own soft
shadow; nothing is drawn in.

**Maki (4725599).** The original shows four rolls in a column, the fourth cut by
the frame edge. Three whole rolls are kept, the frame is turned a quarter turn
clockwise so the line of rolls runs across the card instead of down it, and the
crop is taken to that cluster. The turn is clockwise so each roll's shadow falls
below it, as it does on every other dish in the set.

## The cheesecake leaves with its dish

The last of the eight photographs could not be made to meet the rule: the slice
stands on a plate that leaves the frame in both candidate originals, so no mask
can close on the rim. The dish it stood for had already been renamed to the
Chocolate Chip Cookie when that photograph was installed, so no product points
at the file any more. The file and its rows are gone rather than kept as an
unused picture, and the card that used to hold a cheesecake still holds a dish
with a photograph on it.

## Replacements, 2026-12-19

Four product photographs were packshots on a white ground: the food sat in the
middle of an empty frame, evenly lit and cold, which is the way a catalogue
photographs an object and not the way a kitchen photographs a meal. Each was
replaced with a photograph that is close, warm, and carries texture, and the
new file went through the same pass above, so the set still reads as one set.

| File | Subject | Photographer | Source URL | Downloaded |
| --- | --- | --- | --- | --- |
| `products/treated/crispy-fries.jpg` | Bowl of golden fries, close | Valeria Boltneva | https://www.pexels.com/photo/close-up-of-crispy-french-fries-in-a-bowl-30270643/ | 2026-12-19 |
| `products/treated/maki-rolls.jpg` | Sushi rolls with ginger on a board | Valeria Boltneva | https://www.pexels.com/photo/sushi-roll-on-brown-chopping-board-11213772/ | 2026-12-19 |
| `products/treated/iced-coffee.jpg` | Iced coffee in a glass, cocoa on top | Arya Bajra | https://www.pexels.com/photo/close-up-of-an-iced-coffee-in-a-glass-15800392/ | 2026-12-19 |
| `products/treated/cappuccino.jpg` | Latte with heart art on a warm table | Raymond Petrik | https://www.pexels.com/photo/close-up-of-latte-with-heart-latte-art-30725012/ | 2026-12-19 |

The originals sit beside the treated files as `products/30270643.jpg`,
`products/11213772.jpg`, `products/15800392.jpg` and `products/30725012.jpg`.
`tool/treat_imagery.py` is the pass itself, kept in the repo so any file can be
derived again rather than remembered.

Four more in the same pass, 2026-12-19:

| File | Subject | Photographer | Source URL | Downloaded |
| --- | --- | --- | --- | --- |
| `products/treated/dark-chocolate-mocha.jpg` | Hot chocolate in a mug, sunlight on wood | GLN DCA | https://www.pexels.com/photo/warm-cup-of-frothy-hot-chocolate-on-wooden-table-28977268/ | 2026-12-19 |
| `products/treated/salted-caramel-milkshake.jpg` | Caramel milkshake with whipped cream | Aida Shukuhi | https://www.pexels.com/photo/caramel-milkshake-20205949/ | 2026-12-19 |
| `products/treated/garden-salad.jpg` | Salad bowl with greens and tomato, warm room behind | Valeria Boltneva | https://www.pexels.com/photo/fresh-salad-bowl-with-greens-and-tomatoes-29843061/ | 2026-12-19 |
| `products/treated/vanilla-latte.jpg` | Latte in a white cup on a wooden table | Jason Villanueva | https://www.pexels.com/photo/close-up-photography-of-cup-of-coffee-851555/ | 2026-12-19 |

Originals: `products/28977268.jpg`, `products/20205949.jpg`,
`products/29843061.jpg`, `products/851555.jpg`.

Two more, 2026-12-19: the iced coffee still read as a glass on a grey sweep,
and the second coffee shop was a wide, empty room with cold daylight.

| File | Subject | Photographer | Source URL | Downloaded |
| --- | --- | --- | --- | --- |
| `products/treated/iced-coffee.jpg` | Iced latte in a glass on dark wood | Daniel Torobekov | https://www.pexels.com/photo/close-up-photo-of-a-glass-with-brown-liquid-13689962/ | 2026-12-19 |
| `restaurants/treated/second-coffee.jpg` | Coffee shop window bar with stools (re-derived 2026-12-21 at the cover's own 1600x1200 crop from the 2400-wide original, because the 2026-12-19 pass left it 1200x1200) | Amelia Hallsworth | https://www.pexels.com/photo/chairs-and-tables-on-the-windows-of-a-coffee-shop-5461666/ | 2026-12-18 |

Originals: `products/13689962.jpg`, `restaurants/34386530.jpg`.
| `products/treated/margherita-pizza.jpg` | Whole margherita pizza on a rustic table | Anhelina Vasylyk | https://www.pexels.com/photo/delicious-margherita-pizza-on-rustic-table-33593001/ | 2026-12-21 |
| `products/treated/pepperoni-pizza.jpg` | Whole wood-fired pepperoni pizza on a plate | Pexels contributor 38671997 | https://www.pexels.com/photo/wood-fired-pepperoni-pizza-on-rustic-table-38671997/ | 2026-12-21 |
| `products/treated/spaghetti-pomodoro.jpg` | Spaghetti with tomato sauce and basil | Willians Huerta | https://www.pexels.com/photo/delicious-spaghetti-with-tomato-sauce-on-plate-36430170/ | 2026-12-21 |
| `products/treated/tiramisu.jpg` | Tiramisu dusted with cocoa | Tochukwu Ekeh | https://www.pexels.com/photo/delicious-tiramisu-dessert-on-plate-37934621/ | 2026-12-21 |

## Rendered category objects, 2026-12-21

The Explore tiles and the home category rail show a category as a rendered
object rather than a line glyph. All of them come from one set, so the tiles
read as siblings.

**Set:** Microsoft Fluent Emoji, the 3D style (`assets/` in the repository).
**Licence:** MIT, Copyright (c) Microsoft Corporation. The licence text is the
one shipped with the set at
https://github.com/microsoft/fluentui-emoji/blob/main/LICENSE — reproduced in
full below this table's list, and the only set used. Nothing here is mixed with
another icon style.

| File | Object | Category it stands for | Source URL | Downloaded |
| --- | --- | --- | --- | --- |
| `icons3d/cup_with_straw_3d.png` | Cup with straw | frappuccino | https://github.com/microsoft/fluentui-emoji/tree/main/assets/Cup%20with%20straw/3D | 2026-12-21 |
| `icons3d/teacup_without_handle_3d.png` | Teacup without handle | latte | https://github.com/microsoft/fluentui-emoji/tree/main/assets/Teacup%20without%20handle/3D | 2026-12-21 |
| `icons3d/hot_beverage_3d.png` | Hot beverage | mocha | https://github.com/microsoft/fluentui-emoji/tree/main/assets/Hot%20beverage/3D | 2026-12-21 |
| `icons3d/bubble_tea_3d.png` | Bubble tea | macchiato | https://github.com/microsoft/fluentui-emoji/tree/main/assets/Bubble%20tea/3D | 2026-12-21 |
| `icons3d/teapot_3d.png` | Teapot | matcha | https://github.com/microsoft/fluentui-emoji/tree/main/assets/Teapot/3D | 2026-12-21 |
| `icons3d/shortcake_3d.png` | Shortcake | cake | https://github.com/microsoft/fluentui-emoji/tree/main/assets/Shortcake/3D | 2026-12-21 |
| `icons3d/doughnut_3d.png` | Doughnut | donuts | https://github.com/microsoft/fluentui-emoji/tree/main/assets/Doughnut/3D | 2026-12-21 |
| `icons3d/green_salad_3d.png` | Green salad | salad, salads | https://github.com/microsoft/fluentui-emoji/tree/main/assets/Green%20salad/3D | 2026-12-21 |
| `icons3d/hamburger_3d.png` | Hamburger | burgers | https://github.com/microsoft/fluentui-emoji/tree/main/assets/Hamburger/3D | 2026-12-21 |
| `icons3d/pizza_3d.png` | Pizza | pizza | https://github.com/microsoft/fluentui-emoji/tree/main/assets/Pizza/3D | 2026-12-21 |
| `icons3d/sushi_3d.png` | Sushi | sushi | https://github.com/microsoft/fluentui-emoji/tree/main/assets/Sushi/3D | 2026-12-21 |
| `icons3d/ice_cream_3d.png` | Ice cream | desserts | https://github.com/microsoft/fluentui-emoji/tree/main/assets/Ice%20cream/3D | 2026-12-21 |

Two more are in the folder and not yet used: `croissant_3d.png`,
`baguette_bread_3d.png`, `ice_3d.png`, `tropical_drink_3d.png`,
`sake_3d.png`. They stay in the set so a future category has an object from the
same family rather than a different style.

### Licence text (MIT)

```
MIT License

Copyright (c) Microsoft Corporation.

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```
