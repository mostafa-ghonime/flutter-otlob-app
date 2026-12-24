import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/motion/app_motion.dart';
import 'package:otlob_app/motion/page_arrival.dart';
import 'package:otlob_app/screens/cart/cart_screen.dart';
import 'package:otlob_app/screens/explore/explore_screen.dart';
import 'package:otlob_app/screens/home/home_screen.dart';
import 'package:otlob_app/screens/orders/orders_screen.dart';
import 'package:otlob_app/screens/profile/profile_screen.dart';
import 'package:otlob_app/services/notification_writer.dart';
import 'package:otlob_app/state/auth_providers.dart';
import 'package:otlob_app/state/cart_providers.dart';
import 'package:otlob_app/state/store_providers.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/widgets/app_bottom_nav.dart';

/// The signed in frame: five destinations with a persistent bottom bar.
/// Detail pages are pushed on top of this shell.
///
/// Switching destination keeps every tab's state (the stack stays mounted) and
/// settles the new one in with a short fade and lift, so the tap has an answer
/// even when the tab was already built.
class ShellScaffold extends ConsumerStatefulWidget {
  const ShellScaffold({required this.initialIndex, super.key});

  final int initialIndex;

  @override
  ConsumerState<ShellScaffold> createState() => _ShellScaffoldState();
}

class _ShellScaffoldState extends ConsumerState<ShellScaffold>
    with TickerProviderStateMixin {
  late int _index = widget.initialIndex;

  /// The tab that is leaving. A destination change is a fade through: the old
  /// page goes out first and the new one arrives into an empty frame, which is
  /// what tells the eye the place changed rather than the content.
  late final AnimationController _in = AnimationController(
    vsync: this,
    // The crossfade slows with the rest of the motion in a recording build, so
    // the overlap between the two pages can be seen frame by frame.
    duration: AppMotion.base * kMotionCaptureScale,
    value: 1,
  );
  int? _pendingIndex;

  /// The tab being left. It keeps painting under the arriving one until the
  /// crossfade is done, so there is never a frame with neither page in it.
  int? _outgoing;

  static const List<Widget> _pages = <Widget>[
    HomeScreen(),
    ExploreScreen(),
    CartScreen(),
    OrdersScreen(),
    ProfileScreen(),
  ];

  NotificationWriter? _writer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The app is the sender in this build: while a session is open, it watches
    // the account's orders and writes one notification per event it sees.
    final uid = ref.watch(authProvider)?.user?.uid;
    if (uid == null) {
      _writer?.stop();
      return;
    }
    final orders = ref.watch(ordersProvider);
    final notes = ref.watch(notificationsProvider);
    final profile = ref.watch(profileProvider);
    if (orders == null || notes == null || profile == null) {
      return;
    }
    _writer ??= NotificationWriter(
      orders: orders,
      notifications: notes,
      profile: profile,
    );
    _writer!.start(uid);
  }

  @override
  void dispose() {
    _writer?.stop();
    _in.dispose();
    super.dispose();
  }

  Future<void> _select(int index) async {
    if (index == _index || _pendingIndex != null) {
      return;
    }
    if (AppMotion.reduced(context)) {
      setState(() => _index = index);
      return;
    }
    // The tab swaps at once and the new page arrives over the old one, from a
    // third of the way in rather than from nothing. Fading the old page all
    // the way out first left a cream rectangle with only the nav bar on it for
    // about three hundred milliseconds, which reads as the app blinking rather
    // than as a page arriving.
    setState(() {
      _outgoing = _index;
      _index = index;
      _pendingIndex = null;
    });
    await _in.forward(from: 0);
    if (mounted && _outgoing != null) {
      setState(() => _outgoing = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    // The badge counts what the shop holds when the shop holds the cart, and
    // what the local cart holds before that: one number for one person, never
    // two carts counted at once.
    final shopBasket = ref.watch(basketProvider).asData?.value;
    final cartCount = shopBasket != null ? shopBasket.itemCount : ref.watch(cartProvider).itemCount;
    final Animation<double> arrive = CurvedAnimation(
      parent: _in,
      curve: AppMotion.enter,
    );

    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      // The capsule floats: the page runs behind it and under its air, which is
      // what the blur needs in order to show that the page is moving.
      extendBody: true,
      body: AnimatedBuilder(
        animation: _in,
        builder: (context, child) {
          // A real crossfade: the tab being left stays painted at full opacity
          // underneath while the arriving one fades in on top of it. Fading the
          // old page out first, or starting the new one below full, leaves a
          // frame with neither page in it, which is the app blinking.
          final arriving = arrive.value;
          return Stack(
            fit: StackFit.expand,
            children: <Widget>[
              for (final (int i, Widget page) in _pages.indexed)
                IgnorePointer(
                  ignoring: i != _index,
                  child: Opacity(
                    opacity: i == _index
                        ? arriving
                        : (i == _outgoing ? 1 : 0),
                    child: Transform.translate(
                      offset: Offset(0, 6 * (1 - (i == _index ? arriving : 1))),
                      child: PageArrivalScope(
                        // The page being left stays "visible" for as long as it
                        // is painting under the arrival. Without this its
                        // sections reset to nothing the moment it stops being
                        // current, and the held page is an empty sheet: the
                        // blank frame comes back with the page still mounted.
                        visible: i == _index || i == _outgoing,
                        child: page,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          AppBottomNav(
            currentIndex: _index,
            cartCount: cartCount,
            onSelected: _select,
          ),
        ],
      ),
    );
  }
}
