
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
