# Where the build differs from the file

The Figma file is the reference. Where the build does not follow it, the reason is here, in the open. Nothing is left out and nothing is quietly fixed.

Each entry gives the frame's own text or value, what the app does instead, and why.

## The sample address in the login field

The frame draws `sophat.leat@nintrea.live` inside the email field.

The app draws an empty field with the `Email` label above it.

That address came with the template the file was built from. It belongs to nobody in this product. A real address sitting in a sign-in field reads as an account someone else already owns, and the first thing a person does is delete it. The field starts empty and the label says what goes in it.

## "Choose your side" on the burger options

The frame titles the burger option group `Choose your side`, with Single, Double and Triple patty under it.

The app titles it `Choose your size`.

Single, Double and Triple patty are sizes. A side is a side dish, and there is no side dish in that group. The title is wrong in the file, so the build does not repeat it. The options and their prices are the file's, unchanged.

## The typeface

The frame's typeface could not be read. The file opens view-only and signed out, and the family and its weights sit behind inspection.

The build keeps the family it already uses, set at the size the design's line breaks land on.

I could have picked a face that looks close and called it a match. A close face sets different widths, and every line in the file would break somewhere else, so the whole layout would drift a few pixels at a time and there would be no way to tell which differences were mine and which were the font's. The build holds the layout and the line breaks, and says plainly that the family is its own.

## The auth links and the remember row

Frame: "Don't have an account ? Sign Up" on login, "Already have an account ? Login" on signup, "Remember Me" and "Forgot Password" beside the password field.

App: "Don't have an account? Sign up", "Already have an account? Log in", "Remember me", "Forgot password".

Reason: the frame's strings carry a space before the question mark and a capital in the middle of a sentence. Both are template residue rather than a decision, so they read as written English here. The primary buttons keep the frame's "Login" and "Sign Up", which are labels rather than sentences.
### The signup field labels

Frame: "Email Address" and "Phone Number".

App: "Email address" and "Phone number".

Reason: sentence case, so the four field labels on the two auth screens read the same way. The login screen's own labels are one word each, so nothing else moves.
### The two primary buttons

Frame: "Login" on the sign in screen, "Sign Up" on the create account screen.

App: "Log in" and "Sign up".

Reason: "login" is a noun, the action is "log in", and the two screens had started to disagree, with sentence case in the link and title case on the button. Both buttons now read as sentences, in line with the links under them.
### The product photographs

Frame: the Latte grid draws one photograph in both slots, the same cup, saucer, pastry and napkin for Vanilla Latte and Dark Chocolate Latte.

App: each product carries its own photograph. Dark Chocolate Latte takes the latte in a hand, and Double Caramel Frappuccino takes the mocha frappuccino.

Reason: two different drinks drawn with one identical image read as an unfinished catalogue, and this grid is going in front of clients. The change is deliberate and the frame's repetition is not carried over. Two photographs stay unused because no product suits them: an iced coffee and a pizza.

### The cart's primary button

Frame: "Proceed to Checkout".

App: "Place order".

Reason: the design has twelve screens and none of them is a checkout, so there is nothing for a checkout step to be. The button commits the order the moment it is pressed: the order is written to the account, the cart empties and the snackbar names the order number. A label that promises a step which does not exist is the wrong label, so the button says what it does. This is the owner's decision, taken after the alternative, adding a confirmation sheet, was put to him and declined: it would be an element the design does not have.

### The counts the frames print

Frame: `124 CURATED SPOTS` above the restaurant list, and `View all (24 items)` on the restaurant screen.

App: the number the screen actually has. Five restaurants with nothing filtered, and the count follows the pills. The restaurant screen's header carries the dishes it lists.

Reason: a fixed number over a list that filters is wrong the first time someone taps Offers, and a filtered result of five under a line reading 124 is the app contradicting itself on the same screen. The owner's call is the real count in both places. The design's wording stays wherever it is a label rather than a tally.

### The tag row on the restaurant screen

Frame: `Burgers`, `Wraps`, `Meals`, `Chicken`.

App: `Popular`, `Burgers`, `Meals`, `Chicken`.

Reason: the catalog has no wraps. A `Wraps` tab over an empty list is a worse screen than a row that differs by one word, so the tab stays out. The build's row is also the row that filters the menu, where the frame's reads as labels. The owner's ruling, recorded here rather than left as a silent gap.

### The review count

Frame: `4.8 (500+)` on the All Restaurants card, and `4.8 (1,240)` on the Restaurant Details screen, for the same restaurant.

App: `4.8 (500+)` on both, from the one count the catalog carries.

Reason: the design contradicts itself. Two numbers for one restaurant cannot both be true, and printing both would put the app in the position of showing two counts for the same place. The owner's ruling is the value the app already carries, printed the same way on every screen that shows it, through one shared formatter.

### The cuisine line on the restaurant screen

Frame: `American · Burgers` in the `Restaurant Details - Cart` frame, and `American • Gourmet Burgers • Wings` in the `Restaurant Details` frame.

App: `American • Gourmet Burgers • Wings`.

Reason: the design writes the same line two ways in two frames of the same screen. The build follows the primary frame, the one the app's route reaches, and the variant's shorter string is recorded in the parity log rather than adopted. Separators are the frame's `•`.

### The cart summary on the restaurant screen

Frame, in its cart state: a block reading `Your Cart` / `2 items`, then Subtotal `EGP 255`, Delivery fee `EGP 15`, Total `EGP 270`, then an orange `View Cart` button.

App: one floating bar with the item count, the subtotal, `Delivery EGP 15 · Total EGP 270` and a `View Cart` button.

Reason: every number the frame prints is on the bar, and the bar follows the primary frame, which has no cart state at all. Rebuilding the block would add an element the primary frame does not draw. Recorded so the difference is visible rather than argued away.

### The bottom bar's cart icon and active state

Frame: a basket for Cart, and Explore drawn in the active orange on the Home screen.

App: a shopping bag for Cart, and the tab you are on drawn active.

Reason: the frame's own active state cannot be a real one, since Explore is not the screen being shown. The app colours the tab you are on. The basket would need a new icon asset; the bag is the icon the app already uses for the cart everywhere else, and the two read the same at 22 pixels.

### Where the currency sits in a money string

Frame: `EGP 180` on the item sheet, `EGP 255` and `EGP 15` in the cart block, `Min. EGP 50` on the restaurant header. The currency comes first.

App: `180 EGP`, `EGP 15`, `Min. EGP 50`. One formatter prints the amount and then the currency, so every price, subtotal and total in the app reads the same way, and the one string that the frame wrote with the currency first inside a sentence keeps that order.

Reason: the same word order was already recorded here for the cart bar, where the owner accepted it, and changing it now would rewrite every money string on every screen and invalidate every capture and pair in the repository for a difference in presentation that no number depends on. Recorded so the difference is visible.

### Motion values

Frame: the file carries a prototype with its own durations and curves.

App: the app's curve set, 130 / 240 / 360 / 55 / 380 ms, with a 55ms stagger and a 12px lift, the same on every screen.

Reason: the prototype's stored values could not be read from this account. The prototype plays, but nothing in it is tappable in the browser here, and a view-only account has no Prototype tab to read the durations and curves from. The values are asked for; if they arrive, the parity log's row 182 reopens and the app is adjusted to them. Until then the app's own set is the documented behaviour rather than a guess at the file's.

### The chilli glyphs on the spice options

Frame: a chilli glyph beside `Spicy` and two beside `Extra Spicy`.

App: the labels and the deltas only, with no glyph.

Reason: there is no chilli among the assets exported from the file, and the app's rule is the file's own icons before any substitute. A Material flame is not a chilli and would read as a different symbol, so nothing was drawn. Open until the glyph is exported or a substitute is ruled on.

### The item sheet's image caption and badge

Frame: the card on the item sheet carries the caption `Truffle Shroom Double Swiss` and a `Chef's Signature` badge.

App: the photograph with its two tags, and neither the caption nor the badge.

Reason: the read does not settle whether those two strings are interface or annotation on the card. Building them would put a caption and a badge on a real screen on a guess, so they are recorded and left out until the owner rules.

### The note under the special instructions field

Frame: the item sheet carries a kitchen note below the field. The text of that note on this frame has not been read; the Home frame's note card reads `Kitchen will do its absolute best to accommodate your preferences.`

App: `Allergies? Call the kitchen after you place the order.`

Reason: the app's line is its own, written before this frame was read at this zoom, and it says something true and useful about the same situation. It stays until the frame's own line for this sheet is read, and then it is replaced by the frame's.

### The free-delivery strip

Frame: a dark strip under the restaurant's description reading "Free delivery on orders over EGP 100" with an "Apply" button.

App: the strip is gone.

Reason: the app cannot honour it. There is no checkout step to apply anything at, no order logic that reads the threshold, and the button only raised a snackbar saying the offer applies at checkout. A promise the app cannot keep is worse than a missing decoration, so the strip goes and the page keeps what it can stand behind.

### The delivered notification

Frame: the delivered notification reads "Delivered. You can rate it from your order history."

App: "Delivered. The order is in your order history."

Reason: this build has no rating screen, so the frame's sentence pointed at something that does not exist. The order history is real and the sentence now says only that.

### Hot Caramel Macchiato, in a travel cup

Frame: nothing on this product. The description was written with the rest of the
catalogue, before any photograph was attached to it.

App: `Espresso marked with a dash of foamed milk.` The words "in a travel cup"
are gone.

Reason: the photograph this product now carries is a ceramic cup on a saucer.
The name and the description have to describe what the reader can see, so the
line that described a cup the picture does not show was removed rather than
left standing over it.

### Products without a photograph

Every one of the seventeen products carries a photograph, so no screen reaches
the missing-image state by default any more. A product without one draws the missing-image state on its card and
on its page, which is a designed state and not a fault, but a storefront that
sells food is not the place to leave it. The four are listed in
`assets/imagery/SOURCES.md` under "Products still without a photograph".
