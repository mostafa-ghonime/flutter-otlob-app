/// Build flags that decide how much of the design's sample content the app
/// ships with.
///
/// The public demo keeps the seeded cart and orders so the screens look full,
/// which is the default. A build made with `--dart-define=DEMO_SEED=false`
/// starts genuinely empty, which is how the empty and loading states are
/// captured and proved reachable.
library;

const bool kDemoSeed = bool.fromEnvironment('DEMO_SEED', defaultValue: true);
