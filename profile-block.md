## Featured: OTLOB

<img src="https://raw.githubusercontent.com/mostafa-ghonime/flutter-otlob-app/main/docs/case-study/hero-3d.jpg" width="100%" alt="OTLOB home screen">

<details>
<summary>What I built and why it matters (click to expand)</summary>

- A Flutter app rebuilt from a Figma community file, screen by screen: 12 screens, one theme, one cart model, 30 shared widgets, and ten of the twelve screens paired with their Figma frame in the repo
- Firebase: GitHub sign-in, Firestore behind a repository layer so no screen imports a Firebase package, and per-user security rules verified with live requests that must fail (a foreign user document returns 403, a missing catalog document returns 404)
- An in-app notification feed that the home bell counts, and an order history that streams from the account's own documents and says plainly when it is showing bundled data instead
- A small motion system: durations and curves in one file, staggered entrances, fade-through page transitions, a hero on the product photo, and a reduced-motion gate
- 31 tests, `flutter analyze` clean, release web build clean
- Source is public: [flutter-otlob-app](https://github.com/mostafa-ghonime/flutter-otlob-app) · [case study](https://github.com/mostafa-ghonime/flutter-otlob-app#readme)

</details>
