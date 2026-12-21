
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
