import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/router/app_router.dart';
import 'package:otlob_app/state/favourites_providers.dart';
import 'package:otlob_app/theme/app_theme.dart';
import 'package:otlob_app/widgets/services_banner.dart';
import 'package:otlob_app/widgets/web_phone_frame.dart';

/// Every screen scrolls with the pointer the person is actually using.
///
/// Flutter's default drag devices leave the mouse out, so on the web build -
/// the one people open on a laptop - no page could be dragged at all: Profile
/// held its Log out button below the fold and the menu lists stopped at three
/// cards. Touch already worked, so the phone was fine and the web was not.
class OtlobScrollBehavior extends MaterialScrollBehavior {
  const OtlobScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => <PointerDeviceKind>{
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
        PointerDeviceKind.invertedStylus,
      };
}

/// The app: one theme, one router, and the banner that speaks when Firebase is
/// not there.
///
/// The session gate used to live here as listeners that pushed and cleared
/// routes by hand. It is a redirect in the router now, which is the same rule
/// with one owner: a person without a session can reach the onboarding and the
/// auth screens, and a URL that asks for anything else goes to the login.
class OtlobApp extends ConsumerStatefulWidget {
  const OtlobApp({super.key});

  @override
  ConsumerState<OtlobApp> createState() => _OtlobAppState();
}

class _OtlobAppState extends ConsumerState<OtlobApp> {
  @override
  void initState() {
    super.initState();
    // Read what was saved once, at launch. A heart that fills a moment after
    // the first frame is a heart the person sees change on its own.
    unawaited(ref.read(favouritesProvider).load());
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'OTLOB',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: ref.watch(routerProvider),
      scrollBehavior: const OtlobScrollBehavior(),
      // The frame is the outermost layer: on a laptop it owns the page and the
      // app inside it is a phone, so the banner and the router sit inside the
      // same 430 wide box the screens were drawn for.
      builder: (context, child) => WebPhoneFrame(
        child: ServicesBanner(child: child ?? const SizedBox.shrink()),
      ),
    );
  }
}
