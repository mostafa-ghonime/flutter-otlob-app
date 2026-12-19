# Category glyphs

The eight category icons are the last borrowed artwork in the app. They are
Figma crops of an icon set, they carry that set's weight and its corners, and
they are why `assets/icons/` cannot be deleted yet. This is how they are
replaced, and the numbers that make them belong to the mark rather than to a
taste.

## The weight

The mark draws its letters with a stroke of 76 on its own 1000 box. That is the
one number the whole identity inherits from, so a glyph's stroke is the mark's
stroke at the glyph's size:

    stroke = 76 / 1000 * size = 0.076 * size

At the 24pt a category tile uses, that is 1.82. At the 40pt the category header
uses, 3.04. (An earlier version of this note said 512 and 0.1484, from reading
the letters' coordinate extent as the box; the code's own constant is the box,
so the code wins and this note now matches it.) Round caps and round joins, as the
letters use, so nothing in the app has a square end where the logo has a round
one.

## The grid

Every glyph is drawn on the mark's own 1000 box and scaled, not redrawn per
size, so the geometry is identical at every size and a glyph cannot drift
between the tile and the header. Strokes stay centred on their path, so the
visual bounds are the path bounds plus half a stroke on each side.

## Draw for the tile, not for the page

Each glyph is drawn for 24pt first and checked at 1x on the category row, then
scaled up for the header. Not the other way round: a detailed drawing shrunk to
24pt with a 3.5 stroke turns into a blob, and the fix for that is a simpler
drawing, never a thinner stroke, because a thinner stroke stops being the mark's
weight. If a subject cannot be told apart at 24pt it is the wrong subject for a
category icon.

## The eight

Each glyph is one closed or open path with no fill, in the mark's ink, except
where a filled dot is the mark's own device (the route terminates in a dot, so a
filled circle is in the language; a filled shape of any other kind is not).

| Category | The drawing |
| --- | --- |
| Frappuccino | A cup in profile with a domed lid and a straw, one stroke, straw as a single diagonal line crossing the lid. |
| Latte | A cup in profile with a handle as an open arc, and a three-petal rosetta inside the rim as one continuous line. |
| Mocha | The latte cup with a bar of chocolate standing behind the rim, drawn as a rounded rectangle at a slight angle. |
| Macchiato | The latte cup with a filled dot of crema on the surface, using the mark's dot. |
| Matcha | The latte cup with a wide leaf above it, leaf as two arcs meeting at a point. |
| Cake | A slice in three-quarter elevation, one straight cut face and one scalloped back, with a cherry as the mark's dot on top. |
| Donuts | A ring with a bite taken out, the bite as a single arc cut through the outer edge. |
| Salad | A bowl in profile with three leaves rising from it, each leaf one arc. |

## How they are built

One `CustomPainter` per glyph in `lib/design_system/glyphs/`, a `CategoryGlyph`
widget that maps a category id to its painter, and a test that renders every
category at 24 and 40 and fails if a path falls outside the grid or a stroke
width differs from `0.1484 * size`. The PNGs are deleted in the same commit that
switches `CategoryItem.imageAsset` over, so there is never a commit where a
category has neither.

## Why this is not a font

An icon font would be one file and less code, but it would also be a second
weight to keep in sync with the mark and a licence to check. Eight paths are
cheaper than that, and they cannot drift.
