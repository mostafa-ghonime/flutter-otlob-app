# Animation spec

The plan for the motion pass, written before any of it is built so the pass executes a decision instead of inventing one. Nothing here is code yet. Every row that lands in the parity log from now on carries its animation note, and those notes are the source this spec was drawn from.

## Rules

1. Every duration and curve comes from `lib/motion/app_motion.dart`. A screen never writes its own millisecond number. The tokens are `fast` 130ms, `base` 240ms, `slow` 360ms, `stagger` 55ms, `hero` 380ms; the curves are `enter` (easeOutCubic), `exit` (easeInCubic), `press` (easeOutBack), `emphasised` (0.2, 0, 0, 1).
2. Motion never changes rest-state geometry. A card at rest is the size the frame draws, because that size is what the parity rows measured. Entrances may start displaced and scaled, but they settle to the frame's numbers and stay there.
3. Motion is gated by `AppMotion.of(context, ...)`, which returns zero when the platform asks for reduced motion. Every row below says what reduced motion leaves.
4. Captures for the parity pairs are taken with motion disabled, so a pair never catches a screen mid-entrance.
5. No decorative loops. Nothing pulses, floats or breathes for its own sake.
6. One direction of travel: content enters from below (12px), pages fade through, sheets rise (24px), nothing enters from the side except the page transition the router already does.

## Primitives that already exist

| Primitive | File | What it does |
| --- | --- | --- |
| `PressScale` | `lib/widgets/press_scale.dart` | Scales a child down under the finger and settles back on `AppMotion.press` |
| `FadeSlideIn` | `lib/widgets/fade_slide_in.dart` | Fades and lifts a child by a fixed offset on `AppMotion.enter`, with a stagger index |
| `HeroImage` | `lib/widgets/hero_image.dart` | Carries a photograph between two screens on `AppMotion.hero` |
| `Shimmer` | `lib/widgets/shimmer.dart` | Loading placeholder |
| `QtyStepper` | `lib/widgets/qty_stepper.dart` | Quantity control with its own press feedback |

The pass adds no new duration token. Where a component needs a length the tokens do not cover (a progress line drawing, a check drawing itself), it takes `base` or `slow` and the row records which.

## Per screen

### Onboarding

| Component | Plan | Reduced motion |
| --- | --- | --- |
| Illustration | Crossfades and lifts 12px when the page changes | Instant swap |
| Page indicator | Active dot widens to the pill on `base`, `emphasised` | Width snaps |
| Skip and Next | `PressScale` at 0.94 | No scale |
| First screen only | Content staggers at 55ms apart, capped at four items | All visible at once |

### Login and Signup

| Component | Plan | Reduced motion |
| --- | --- | --- |
| Heading, subtitle, fields | Enter as one stagger, 55ms apart, 12px lift | Instant |
| Field label | Colour moves to the coral on `fast` when the field is focused or filled; no size change | Colour snaps |
| Field border | Focus ring at 1.4 width on `fast`; the field does not grow, which is the row 99 note applied to auth | Instant |
| Password eye | Icon crossfades between the two glyphs on `fast` | Instant |
| Remember me | Tick scales 0 to 1 with the `press` overshoot over 160ms, which is the row 110 note | Tick appears |
| Primary button | `PressScale` at 0.98, flat fill as the frame draws it | No scale |
| Social buttons | `PressScale` at 0.98; the brand mark does not move | No scale |
| Validation error | Error line fades in on `fast` and pushes nothing, because the frame's spacing is fixed | Appears |

### Home

| Component | Plan | Reduced motion |
| --- | --- | --- |
| Header and greeting | Enter first, on `base` | Instant |
| Category chips | Stagger 55ms, capped at eight | Instant |
| Promo banner | Fades and lifts 12px after the chips | Instant |
| Product cards | Stagger 55ms, capped at eight; no scale on the card itself | Instant |
| Add to cart | The button's label crossfades to the stepper in place on `base`; the card does not resize | Swaps |
| Cart badge | The count pops 1 to 1.15 and back on `press` when it changes | Number changes |
| Filter dot | Scales 0 to 1 with overshoot when a filter first applies | Appears |
| Search field | Focus ring on `fast`; the funnel presses to 0.94 | Instant |

### Explore

| Component | Plan | Reduced motion |
| --- | --- | --- |
| Category tiles | Stagger 55ms, capped at eight | Instant |
| Brand chips | Follow the tiles on the same stagger | Instant |
| Tile press | `PressScale` at 0.97, the tile's own surface only | No scale |

### Filter, brand and category

| Component | Plan | Reduced motion |
| --- | --- | --- |
| Screen arrival | The page fades through on `slow`, `emphasised`; it does not slide | Instant |
| Result count | Crossfades on `fast` when the filter changes | Swaps |
| Cards | Stagger 40ms, capped at eight, 12px lift | Instant |
| Filter button | Presses to 0.94; its dot scales in with overshoot when active | No scale, dot appears |
| Brand pill on the photograph | Fades in with its card, no separate move | Instant |

### All restaurants

| Component | Plan | Reduced motion |
| --- | --- | --- |
| Header buttons | Press to 0.94 | No scale |
| List rows | Stagger 55ms, capped at eight | Instant |
| Card photograph | No motion; it is the parity-critical surface | None |

### Restaurant details

| Component | Plan | Reduced motion |
| --- | --- | --- |
| Cover photograph | Opens on `hero` from the card that was tapped | Instant |
| Back, share, heart | Press to 0.94; the heart fills with a short scale on `press` | Fill swaps |
| Tab row | The indicator slides on `base`, `emphasised` | Indicator jumps |
| Header on scroll | Shadow fades in over `fast` as the cover leaves; the bar does not change height | Shadow appears |
| Menu rows | Stagger 55ms | Instant |

### Product details

| Component | Plan | Reduced motion |
| --- | --- | --- |
| Photograph | `HeroImage` from the card | Instant |
| Option rows | Selecting crossfades the radio fill on `fast`; the price delta crossfades with it | Instant |
| Sticky bar | Slides up 12 and fades in on `base` once the sheet has settled, which is the row 103 note applied here | Appears |
| Add to cart | The label swaps to a drawn check over `base`, then back | Label swaps |
| Quantity | The number rolls 0.9 to 1 with a fade on `fast`; the stepper buttons press to 0.94 | Number changes |

### Cart

| Component | Plan | Reduced motion |
| --- | --- | --- |
| Item rows | Stagger 40ms on arrival | Instant |
| Remove | The row slides out and the list closes the gap on `base`, `exit` | Row disappears |
| Stepper | Press at 0.94; the number rolls as on product details | Instant |
| Checkout bar | Slides up 12 and fades in when the cart first has items, the row 103 note | Appears |
| Total | Crossfades on `fast` when a line or the fee changes | Swaps |
| Empty state | Fades in on `base`; nothing loops | Instant |

### Orders and tracking

| Component | Plan | Reduced motion |
| --- | --- | --- |
| Order cards | Stagger 55ms, capped at eight | Instant |
| Status band | The current step's tick scales in on `press` | Tick appears |
| Tracking line | Draws from the first step to the current one over `slow` | Line appears complete |
| Bell badge | Pops on `press` when the feed count changes | Number changes |
| Card tap | Fades through to tracking on `slow` | Instant |

### Profile, addresses, settings, help

| Component | Plan | Reduced motion |
| --- | --- | --- |
| Coral card | Scales 0.98 to 1 and fades in on `base`, once | Instant |
| Menu rows | Stagger 55ms, capped at eight | Instant |
| Icon tiles | No motion of their own; they ride their row | None |
| Edit button | Press at 0.94 | No scale |
| Form rows | As the auth fields | Instant |
| Log out | Press at 0.98; no colour sweep | No scale |

### Bottom navigation

| Component | Plan | Reduced motion |
| --- | --- | --- |
| Selection | The indicator pill slides on `base`, `emphasised`; the icon lifts 1 to 1.08 and settles | Pill jumps, icon stays |
| Tap | Press at 0.94 | No scale |
| Badge | Pops on `press` when a count changes | Number changes |

## Order of execution

The pass follows the parity log's own order, screen by screen, so each screen's motion is written and checked against its frame while that screen is still in hand. Primitives are already in place; the work is per screen, plus these shared pieces:

1. Auth screens: the field focus ring and the tick, since both were already noted on rows 110 and 111.
2. Home and Explore: the stagger caps, which every list screen then reuses.
3. Cart and product details: the sticky bar and the label-to-check swap, which are the two most visible pieces of motion in the app.
4. Restaurant details: the hero and the scroll shadow, the only place motion touches a photograph at scale.
5. Orders and tracking: the drawn progress line, the one place a line animates its own length.
6. Profile, addresses, settings, help, then the bottom nav last, because it is the one component every screen shares.

Each step lands as its own commit with a parity log row that states the component, the tokens used, the trigger and the reduced-motion behaviour, in the same commit as the code.

## What the pass will not do

- No motion on the parity pairs: captures run with animations disabled.
- No scale, parallax or breathing on any surface whose size a parity row measured.
- No infinite loops, no shimmer outside loading, no skeleton screens on content that arrives instantly.
- No motion that carries meaning alone. Every animated state change also changes something readable, so a user with motion off loses nothing.
