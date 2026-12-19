# Tools

## `seed_catalog.mjs`

Writes the menu to Firestore once, as documents under `catalog/`.

The app can read the catalog but never write it (see `firestore.rules`), so the
menu is seeded by an administrator and then read-only for everyone.

```bash
npm i firebase-admin
GOOGLE_APPLICATION_CREDENTIALS=service-account.json node tool/seed_catalog.mjs catalog.json
```

`catalog.json` is the menu in the shape the app reads: `products`, `categories`,
`brands`, `restaurants`. It is generated from the bundled catalog in
`lib/data/catalog.dart` (a small Flutter test that writes the JSON is the
easiest way, because the models import Flutter types and cannot run on the bare
Dart VM).

Until the seed is run, the app reads the bundled catalog, which is why the demo
works with no backend at all.

## `measure.sh`

Prints the numbers the README quotes (test count, analyzer notices) from the
code itself, so a claim in the README can be checked rather than trusted.

## `treat_imagery.py`

The pass that turns the licensed photographs into the files under
`assets/imagery/`: one crop and grade per dish, sized for the card it lands in.

## `make_clip.sh`

Turns a folder of captured frames into an mp4 for the motion notes in
`docs/m2-video.md`.
