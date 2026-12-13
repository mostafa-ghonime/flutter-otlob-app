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
