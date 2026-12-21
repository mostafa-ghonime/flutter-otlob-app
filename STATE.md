
## 2026-12-21 23:55 - after the brands band + four fixes

HEAD c8da257 (commits tonight: 0605094, c8da257). Nothing pushed. origin/main 1d8dccb.

Done tonight: Brands band (drift, light sweep, edge fade, reduced-motion settles, OverflowBox so the strip is not squeezed); rail mask conditional on scroll position with a 24px ramp; category objects remapped honestly (matcha has no honest object -> app glyph); short result lists close with a designed footer; product page on the app cream with a white order bar; goldens re-recorded (21/21).

NOT green: full suite 182 passed, 5 failed - explore at 320 points 1.0x and 2.0x (category_bento.dart:154 Column overflows 25px), explore control sweep, fresh install order, cart total. Fix these first next run.

NEW DIRECTIVE (23:42 parent): the Fluent Emoji 3D set is rejected. Build a house object set: one camera/light/shadow, app palette, rim light, tile as a stage with contact shadow, one scale rule, reproducible script in the repo, replaces the twelve PNGs, feeds the Brands tiles too. Plan: CustomPainter set in lib/design_system/brand/ (no PNGs, no decode, extends per category). Show both rows in one clip.

Watch: a git pack file reported "is not a GIT packfile" during the last commit; commit landed and fsck is clean, but run fsck/repack before touching anything.
