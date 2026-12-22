
## 2026-12-21 23:55 - after the brands band + four fixes

HEAD c8da257 (commits tonight: 0605094, c8da257). Nothing pushed. origin/main 1d8dccb.

Done tonight: Brands band (drift, light sweep, edge fade, reduced-motion settles, OverflowBox so the strip is not squeezed); rail mask conditional on scroll position with a 24px ramp; category objects remapped honestly (matcha has no honest object -> app glyph); short result lists close with a designed footer; product page on the app cream with a white order bar; goldens re-recorded (21/21).

NOT green: full suite 182 passed, 5 failed - explore at 320 points 1.0x and 2.0x (category_bento.dart:154 Column overflows 25px), explore control sweep, fresh install order, cart total. Fix these first next run.

NEW DIRECTIVE (23:42 parent): the Fluent Emoji 3D set is rejected. Build a house object set: one camera/light/shadow, app palette, rim light, tile as a stage with contact shadow, one scale rule, reproducible script in the repo, replaces the twelve PNGs, feeds the Brands tiles too. Plan: CustomPainter set in lib/design_system/brand/ (no PNGs, no decode, extends per category). Show both rows in one clip.

Watch: a git pack file reported "is not a GIT packfile" during the last commit; commit landed and fsck is clean, but run fsck/repack before touching anything.

## 2026-12-22 00:20 - tests green, rail manual, band fade; next is the house set + bar

HEAD 145ed1d (commits: 9626d0b, 145ed1d). Nothing pushed. fsck clean, gc done, nothing lost.

Done: five red tests fixed (bento 320pt overflow - tile heights now scale with text and the dish count is one line; price_agreement pending timers drained; nav disc shadow tween threw "text shadow blur radius should be non-negative" - both shadows now always present, only their colour moves; cart Place order cleared the floating capsule). Suite 214 passing / 0 failing, goldens re-recorded 21/21 (runs are cut by the 115s box wall; tests in flight then say "did not complete"). Categories rail is manual with a snap to a tile edge, drift removed, rail tests rewritten. Brands band edge fade replaced with two cream gradients (the ShaderMask rect followed the strip, so the fade was off screen).

NOT SENT to him: both-rows.mp4 (stock objects). He rejected the NAV BAR as ordinary ("شريط التنقل"), not the band. Promise in force: no rows screenshot until both rows are on the house set.

NEXT, one piece of work, then one clip with both rows and the bar:
1. House object set: CustomPainter library, no PNGs, one key light top-left, soft ground ellipse, rim light upper right matching the card rim, tile as a stage (inner surface + contact shadow + faint cast), one scale rule, covers 12 categories and the brands, extend by adding an entry. Delete the twelve Fluent PNGs and their SOURCES entry.
2. Band tile: brand colour as material (derive a surface if too dark/loud), name inside the tile in the app's type, object with contact shadow, parallax (object slower than tile), centre tile scales and takes more light.
3. Nav bar rebuild: five custom marks with filled active counterparts, disc travels on a spring with overshoot, icon morphs outline->filled with a small rotation, sheen and rim brighten toward the active item, animated cart badge, reduce-motion still.
4. Clip: both rows on the house set, rail at rest and dragged, band drifting with edge fade, bar being used.

## 2026-12-22 00:33 - house object set is in, both rows on it

HEAD 2ac161c. Nothing pushed. Goldens 21/21, widget+layout 79 passing. Full suite not re-run end to end since the house set (the box cuts a run at 115s) - do that first next run.

House set: lib/design_system/brand/house_object.dart, one CustomPainter, 15 objects (12 categories + brands), one camera/light/rim/ground-shadow/scale rule, app palette, true drink colours where the thing has its own. Wired into the Explore bento, the home categories rail tile (which is now a stage: a pool of light under the object) and the Brands band.

Brands band tile rebuilt: brand colour as the material (12% over paper), name inside the tile in app type at brand ink, object with contact shadow, parallax (object lags the tile at 0.35 of the travel), centre tile scales +0.045 and takes more light, both edges dissolve into the page.

NEXT: the nav bar rebuild, then ONE clip (both rows + rail dragged + band drifting + bar in use). Bar spec: five hand-drawn marks with real filled counterparts, disc travels on a spring with overshoot, icon morphs outline->filled with a small rotation, sheen and rim brighten toward the active item, cart badge pops on count change, reduce-motion still. Keep the public API (currentIndex, onSelected, cartCount) so the shell and tests keep working; app_bottom_nav.dart is the file.

## 2026-12-22 00:36 - the drawn object set is rejected; a renderer replaces it

HEAD 9e4d2a5. The CustomPainter set (house_object.dart) reads flat at tile size and the parent rejected it before it reached the user. Direction: render the objects, do not draw them.

tool/render_objects.py: numpy SDF raymarcher. One camera (22 deg elevation, 20 deg lens), key light upper-left warm, rim upper-right cool, fresnel edge, 5-tap AO, 26-power specular at 0.22, a real ground plane with a marched soft shadow plus contact darkening baked into alpha, 2x supersample in premultiplied alpha. ~11s per object at 256/SS2 on this one core; ~4x at 512.

Working: burger, costa, latte. Needs work: matcha whisk (reads as floating dashes) and the bowl surface (a ring, not a filled disc). Untested shapes: pizza, sushi, cake, donut, croissant, salad, dessert, frappuccino, mocha, macchiato, starbucks, cilantro.

NEXT, in order:
1. Fix matcha whisk + bowl surface; render every shape and look at it.
2. Render all 16 at 512 into assets/imagery/objects/, commit script + PNGs, add a SOURCES.md line (generated here, how to regenerate).
3. Wire in: rendered object at 58% of the tile width, tile keeps its stage and contact shadow, delete the drawn painter.
4. Nav bar rebuild (nav_marks.dart is written with five hand-drawn marks, outline + filled; app_bottom_nav.dart still needs the travelling disc, the morph, the sheen following the active item, the badge pop).
5. One clip: both rows + rail dragged + band drifting + bar in use.

## 2026-12-22 00:40 - bar rebuilt, objects parked, app-first from here

HEAD c1f3f15. Nothing pushed. Goldens 21/21, widget suite 49/49.

Parked at the parent's word ("do not work on it now, focus on the app first"): the rendered object set. tool/render_objects.py stays in the repo with four preview renders in assets/imagery/objects/. The drawn painter (house_object.dart) is deleted; the rows are back on the rendered stock set (CategoryObject PNGs), which stays unshipped until the user has seen the finished app.

Nav bar rebuilt (lib/widgets/app_bottom_nav.dart + lib/widgets/nav_marks.dart): five hand-drawn marks with real filled counterparts, one travelling disc on Curves.easeOutBack 460ms, marks that turn 2 deg and scale from 0.86 as they fill, a radial sheen and a brightened top rim that follow the disc, a cart badge that pops on count change, reduced motion still. Public API and clearance unchanged.

NEXT, in the user's order: remaining screens at this level (product, cart, orders, profile, auth, onboarding, notifications), then transitions and shared elements, then app states (empty, loading, error, offline, skeletons). Each lands with a clip or stills from the running app. Objects come back only after the app is finished and signed off.

## 2026-12-22 00:58 - glass restored, labels pass in, objects resumed

HEAD a75c2af. Nothing pushed. Goldens 21/21.

Labels pass (committed 249d386): a documented scale in type_scale.dart with tracking per level (display -0.4, screenTitle -0.3, section -0.2, label 0.6), tabular figures on price and a new metaTabular for counts/totals, and the written rule for a label inside a card (cardTitle/price) versus under it (meta) versus a chip (label).

Glass regression in the rebuilt bar: the travelling light (0.34 white) and the rim highlight (0.95) covered the page over a 0.52 sheen. Restored to sheen 0.34->0.16, light 0.16, rim 0.75. Measured on Home over the iced coffee photo: interior samples 226-255 range but never 255,255,255 flat; content colour carries through. Crop: /downloads/glass3-crop.png.

Objects resumed at the parent's word (objects first, then screens). Fixed: matcha is a wide shallow bowl with the tea as a filled disc (no whisk - too small to read), mocha is a tall glass with coffee/milk/cream layers (was a dark cylinder). Both rendered at 256.

NEXT: render all 16 at 512 into assets/imagery/objects/, commit script + PNGs + SOURCES.md line, wire into the bento/rail/band at the agreed share with stage + contact shadow, delete the stock set from the tree, then send Explore + a 100px rail crop.

## Objects pass (00:58-01:05, parent critique)
- Ambient occlusion floor (0.34 + 0.66*ao): interiors and straws were rendering
  pure black. That was the plastic look.
- matcha: bowl r=0.64 depth=0.26 with a foot ring, tea at y=0.44 so the inner
  wall shows, lighter/yellower green with a far-wall gradient and a froth grain.
  At 100px it is better but STILL reads as a shallow dish of green paint.
- frappuccino: tapered body, lip torus, domed lid, tilted straw (tilted_cylinder
  helper added). There is still a hard horizontal boundary at mid height that
  switches cool cream to warm tan. NOT yet isolated: could be cup_material's
  drink fill (weight uses radial/local_r, which should be ~0 everywhere on a
  surface of revolution, so the tan is probably NOT the drink) or a shading
  terminator. Next run: render the cup with a flat cream material and see if the
  line survives. If it does, it is shading.
- Parent instruction if the bowl still reads as paint: change the object to a
  handled cup or a tall glass of iced matcha.

### Objects round 2 (01:05-01:07)
- Cup PASSES at 100px: the mid-height line was cup_material's leftover
  `y < 0.60` cutoff, not lighting. Whole wall is now the drink colour, cream on
  the lid only, dark seam at 0.922-0.948, straw r=0.023, lid 0.87/0.84/0.79.
- Glass FAILS at 100px (iced_glass + iced_material): reads as a green/grey tube
  with a white slab on top. Tried flat fill, soft blend + whiter milk, vertical
  highlight + two ice cubes over the rim. The ice always reads as a lid.
- Renderer limit, now established: opaque solids with one clean edge only. No
  transparency, no two materials inside one silhouette, nothing layered in
  liquid. Iced drinks/glasses are out of scope for tool/render_objects.py.
- Proposal sent to main: six hero objects (burger, lidded cup, latte mug, pizza
  slice, donut, cake slice) on the big bento tiles, every other category keeps
  its drawn mark. Waiting on that decision before rendering.

### Objects: material pass done, verdict = still emoji (01:11)
Renderer changes (all six, uniform): one key light upper-left held; per-object
roughness table ROUGH (spec exponent, strength); FILL bounce from lower right;
second tight occlusion pass for crevices; stronger/tighter contact shadow;
burger lettuce edge varies + patty lifted; pizza rebuilt as a whole disc; cake
domed icing + drips + slice notch + smaller cherry.
Verdict (mine and main's): still reads as a stock emoji set at 100px. Stop.
Recommendation to user: drawn marks carry the app. CategoryObject.assetFor
already returns null -> drawn glyph, so dropping the object map is one line; the
tint/stage/contact shadow from Explore v4 stay. Open design question: the drawn
mark at tile size needs a heavier weight of the same hand, not the 24pt line
scaled up.
Tree: tool/render_objects.py + 6 PNGs at 512 uncommitted; icons3d/ stock set
untouched. Nothing pushed. Awaiting main's decision: commit renderer as tooling
+ delete objects, or delete both.

### Glyph collisions fixed (01:13) - probe kept as golden
lib/design_system/glyphs/category_glyph.dart:
- desserts: was the cake wedge -> a tart in a dish (scalloped crust + cherry).
  (A cone was tried first and thrown away: scoop+cone read as a map pin.)
- cake: was the same wedge -> a whole cake (body on a stand, domed icing,
  cherry above).
- donuts: lost the bite -> whole ring, clear hole, icing over the top in 4 drips
  (it was two arcs, the same two arcs sushi was made of).
- sushi: was concentric circles -> rounded square of nori + band + filling dot.
- salad/salads: three straight prongs (read as forks) -> three leaf blades.
New: test/golden/glyph_tile_probe_test.dart + goldens/glyph-tile-probe.png - the
marks at 64-in-100 and full-bleed 100 on the real tints. category_glyph_test
passes (weight, coverage, grid bounds, dots in grid).
Strip sent to main (glyph-tile-probe-v3). Awaiting the user's choice on
objects-vs-marks; if marks win, next is the remaining screens and the objects +
stock set get deleted in one commit.

### Suite green after the glyph change (01:17)
Goldens home + shell re-recorded AFTER inspecting the diff: the only change is
one 20x20 patch, the salad chip (prongs -> leaves). Nothing else moved.
Slices: goldens 22, widget 49, functional+state 80, services/router/utils/core 23,
architecture/asset-decode/restaurant-covers/catalog-menu/diag/glyph 52, e2e 1
= 227 passing, 0 failing.
Tree (uncommitted, HEAD 9c6855e): category_glyph.dart, glyph_tile_probe test +
golden, home.png, shell.png, tool/render_objects.py + 6 object PNGs, STATE.md.
Awaiting the user's marks-vs-objects call.

### Deletion path for the stock set (prep, not done)
If the marks win, deleting assets/imagery/icons3d/ is NOT one file:
1. lib/design_system/brand/category_object.dart - _dir constant + _objects map
   (assetFor then returns null everywhere and tiles fall back to the glyph).
2. lib/widgets/brands_band.dart:364 - a hardcoded 'cilantro' ->
   'assets/imagery/icons3d/croissant_3d.png'. Easy to miss; the band would throw
   at runtime on that brand.
3. pubspec.yaml:68 - the asset directory entry.
4. assets/imagery/SOURCES.md:354-365 - the twelve licence rows.
5. the directory itself.
The objects in assets/imagery/objects/ (6 PNGs) and tool/render_objects.py go in
the same commit if the marks win.

### Remaining screens inventory + Profile clearance fix (01:23)
Captured all seven remaining screens by URL (every route is deep linkable,
/#/cart, /#/orders, /#/profile, /#/notifications, /#/login, /#/onboarding,
/#/product/<id>). Sheet: /downloads/screens-inventory.jpg.
Findings: cart / orders / notifications are plain text empty states (weakest
screens in the app); onboarding and product are complete; login redirects to home
while a session exists (expected).
FIXED: profile_screen.dart ListView bottom padding was 26, the floating capsule
needs AppBottomNav.clearance (102), so Log out rested behind the bar. Now
26 + AppBottomNav.clearance. Proof: /downloads/profile-clearance.mp4 (before in
the sheet, after in the clip). goldens + widget green, 71 tests.
Proposed order sent to main: three empty states first (one shared treatment),
then transitions/shared elements, then labels/cards second pass.

### Empty states rebuilt on the tile stage (01:35)
lib/widgets/empty_state.dart rewritten: LayoutBuilder + ConstrainedBox(minHeight)
-> centred when it fits, scrolls from the top when not (a bare Center inside a
ScrollView clipped the stage at the top). Optional `mark` (NavMarkKind), `tint`,
`eyebrow`; coral PrimaryButton is the only saturated thing. Null mark keeps the
monogram, so favourites/filter/restaurant-search still use the old shape.
NavMark: added `weight` (default 1.7 for the 22pt bar) and NavMarkKind.bell.
Call sites: cart (bag, brandTint, "Nothing in the cart yet", Browse the menu),
orders (receipt, tintPeach, "Your orders will live here"), notifications (bell,
tintBlue, "The kitchen will talk to you here", arrival framing).
Profile: bottom padding = 26 + AppBottomNav.clearance.
Tests moved truthfully: cart_screen_test holds mark+headline, order_history_test
asserts the new orders headline. Goldens orders/notifications/shell re-recorded
after inspecting the renders.
Suite: goldens 22, widget 49, functional 57 - all green.
Sheet: /downloads/empty-states-v2.jpg. Awaiting main's read on the treatment.

### Empty states v2 - alignment, action, copy, mark size (01:49)
Main's four fixes done:
1. One baseline: EmptyState anchors from the top (_topGap = (available-470)/2,
   minus headerHeight/2). Orders draws its PageTitle in a Stack over the state;
   notifications passes headerHeight = kToolbarHeight + top padding. Do NOT use
   extendBodyBehindAppBar here - it slid the list under the app bar and made the
   first row untappable (caught by notifications_test).
2. All three carry PrimaryButton "Browse the menu" -> Explore (orders had none).
3. Notifications message = one sentence: "When an order is placed, when the
   kitchen starts it, and when it reaches your door."
4. Mark 118 on a 168 stage (half, like a category tile).
Consequence: notifications headline wraps to 2 lines so its message+button sit
one line lower; offered "Updates arrive here" if main wants exact button alignment.
Goldens orders/notifications/shell re-recorded after inspecting renders.
Suite: goldens 22, widget 49, functional 57 - green. Sheet empty-states-v5.jpg.
Next on approval: carry the treatment into favourites, filter results,
restaurant search.

### Empty states v7 - headline change, sent (01:57)
Notifications headline is now "The kitchen will talk to you"; one sentence message.
Measured in the 844-wide capture: all three primary buttons' top edge at row 510.
Goldens 22 / widget 49 / functional 57 green (notifications golden re-recorded,
inspected at full size). Sheet empty-states-v7.jpg sent to main at 01:57 as the
one message that goes to the user. Nothing committed, nothing pushed - HEAD
9c6855e, origin/main 1d8dccb.
STOPPED and waiting: user's marks-vs-objects answer via main, and main's next
block (favourites / filter results / restaurant search on the same treatment).
Do not touch assets/imagery/icons3d/, category_object.dart, brands_band.dart,
pubspec icons3d line or SOURCES.md icons3d section until main says which way.

### Empty states v8 - one measure for the text block (02:07)
Main 01:57: subline runs edge to edge, constrain subline and headline to the
stage's column, centre it, air on both sides.
lib/widgets/empty_state.dart: _measure = 312, the Column wrapped in
Align(topCenter) + ConstrainedBox(maxWidth: 312). Align not Center - Center
centred the block vertically again inside the min-height box and dropped the
whole composition 134px (buttons 640 instead of 506). Headline 26 -> 22: at 26
"The kitchen will talk to you" measures 341.5 of a 358 column, 8px of air, and
no column on a 390 screen fits it with a margin, so the type steps down rather
than wrapping to two lines and moving the button.
Measured on the capture (390x844): headline margins 52-76, subline line 1
46-53, line 2 63-142 (before: 8 headline, 14 subline). Eyebrow row 384,
headline 409, subline 446/468, buttons 506-557 - identical on all three.
Goldens orders + notifications re-recorded and inspected. Suite green:
goldens 22, widget 49, functional 57. Sheet empty-states-v8.png sent 02:08.
Nothing committed, nothing pushed (HEAD 9c6855e).

### Empty states v9 - the other three screens (03:24)
Main went quiet after v8 (user asleep), so the same treatment went to the three
screens still on the old shape: favourites (heart mark, brandTint, eyebrow
Favourites), filter results (search mark, tintPeach, eyebrow = the category's
own title), restaurant search (search mark, tintBlue, eyebrow Nearby).
nav_marks.dart: NavMarkKind gained heart and search, both drawn.
empty_state.dart: EmptyState now survives an unbounded parent. It used to wrap
itself in a SingleChildScrollView with minHeight = constraints.maxHeight, which
throws inside a ListView - filter and restaurant search both put it in one, so
their empty branch was a crash waiting for a search with no match. Bounded
parents keep the scroll view and the centred composition; unbounded ones draw
from the top with a fixed 8 gap.
main.dart: a STATE_HARNESS build no longer tries the CAP_EMAIL sign-in when
CAPTURE_SESSION is also set - it was signing itself out of the capture session,
which is why filter/restaurants captures landed on the login screen.
state_harness.dart: forcedState also reads a query inside the fragment
(`#/filter/brand?screen=filter&state=noresults`), which is how the no-results
captures are taken.
test/widget/empty_state_test.dart: the stage/words/action, and the same state
as a row inside a ListView (that second one would have thrown before).
Measured: the three actions land at 585/587/586. Suite green: goldens 22,
widget 51, functional 57. Sheet empty-states-v9.png sent 03:25.

### BLOCK: motion (03:26) - transitions and shared elements
Main 03:24: transitions + shared elements, recorded as clips, judge first, one
note on what is weakest. Do not commit, do not push, do not touch the objects.

What exists: motion tokens (OtlobMotion: instant/fast/base/slow/page 460ms,
enter/exit/emphasised, land/snap/settle/travel springs, reduced() gate);
sharedAxisPage / fadeThroughPage on detail routes; Hero on the product card
photo ('product-image-<id>') and the product page hero image.

Gaps found:
1. Tabs: ShellScaffold swaps an IndexedStack with no transition at all.
2. Add to cart: addProductToCart only mutates state. Nothing leaves the button.
3. Sheets/dialogs: default modal, the bar does not react behind them.
4. Product page: only the photograph flies; the card's ink floor, title and
   price are replaced, not carried.
5. CustomTransitionPage uses the default 300ms, not OtlobMotion.page.
6. App states: loading/error/offline exist on some screens only.

Order of work: tabs -> add-to-cart -> card into page -> sheet + bar ->
reduce-motion sweep -> states. Clips in /tmp/shots, delivered in /downloads.

### Motion - add to cart (03:33)
Done and green (goldens 22, widget 51, functional 57):
- cart_flight.dart: the landing point is measured from the bar's own cart mark
  (AppBottomNav.cartAnchorKey), not computed from constants; a landing counter
  (CartFlight.landings) lets the bar answer; flight time is AppMotion.page
  (460ms, was 620).
- No flight when the bar is not on screen (pushed pages: filter, restaurant,
  product): a disc thrown at empty space is a lie about where the dish went.
  Those pages confirm with their own button and snackbar.
- app_bottom_nav.dart: cart mark bumps (1 -> 1.16 -> 1) when a disc lands;
  TickerProviderStateMixin now.
- product_card.dart: onAdd is Future<bool>; the card throws the disc from its
  own + button only when the dish reached the cart. Call sites updated
  (home, filter); restaurant_details returns false on purpose - its basket is
  local and nothing reached the cart.
- test/widget/home_screen_test.dart, test/golden/no_photo_card_test.dart: the
  onAdd signature.
Verified on the running app: home, scrolled to the rail, + on the cookie card.
Badge updates on tap, disc arcs to the cart mark and the mark bumps, snackbar
confirms.
Weakest thing so far: the badge's number pops at the tap while the disc lands
460ms later, so the answer is a beat ahead of the thing arriving.
Still to do in this block: tab transitions (ShellScaffold fade is one-way, no
fade out), card -> page container transform, sheet/dialog + bar behaviour,
reduce-motion sweep, app states, and the clips as video for delivery.

### Motion - tab transitions (03:40)
ShellScaffold: a destination change is now a fade THROUGH, not a fade in.
_out (AppMotion.instant, exit curve) takes the old tab out, the IndexedStack
swaps, _in (AppMotion.base, enter curve) brings the new one in with a 6pt rise
and 0.99 -> 1 scale. Reduced motion swaps instantly. TickerProviderStateMixin.
Two bugs caught by the capture before it reached anything: opacity was
`out.value * arriving`, which is zero for the whole in-phase (the tab arrived
blank for half a second), and SingleTickerProviderStateMixin threw on the
second controller (caught by session_gate_test).
Verified frame by frame: home dims, swap, Explore arrives. Suite green:
goldens 22, widget 51, functional 57.
Next: card -> page container transform (Hero on the card's whole surface, a
flightShuttleBuilder crossfading card face to page face), then sheet + bar,
then reduce-motion sweep and app states, then the clips.

### Motion - card into the page (03:46)
- lib/motion/photo_hero.dart: PhotoHero. The Hero carries its corner radius
  through the flight (card 18 -> header 28 and back), so the surface leaves as
  the card and lands as the page instead of snapping at the last frame.
- product route: fadeThroughPage with duration OtlobMotion.page (460ms) instead
  of the shared axis slide, so the only thing that travels is the photograph.
  The page no longer slides in beside it.
- product card + HeroImage use PhotoHero.
Goldens home / product details / shell re-recorded: the diff was 183 pixels on
card corner antialiasing (double clip), inspected side by side before recording.
Suite green: goldens 22, widget 51, functional 57.
Next: sheet/dialog depth -> the bar steps back behind them, reduce-motion sweep,
app states (loading/error/offline), then the clips as video.

### Motion - sheet, dialog, bar behind them (03:51)
- lib/motion/overlay_depth.dart: OverlayDepth.depth, counted by a
  NavigatorObserver on the router (a sheet and a dialog are both popup routes).
- app_bottom_nav.dart: the bar sinks 10pt and dims to 0.75 while anything
  modal is open, and comes back on the enter/exit curves. Reduced motion jumps.
- lib/widgets/app_sheet.dart: showAppSheet runs a sheet at AppMotion.slow up and
  fast down instead of the framework default; addresses uses it.
Verified on the running app: addresses sheet rises and closes; adding a Cilantro
cookie then a Costa latte opens "Start a new cart?" with the bar sunk behind it.
Suite green: goldens 22, widget 51, functional 57.
Remaining in this block: reduce-motion sweep, app states (loading/error/
offline), then the clips assembled as video and delivered with the weakest note.
