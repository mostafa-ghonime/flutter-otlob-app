import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/motion/app_motion.dart';
import 'package:otlob_app/screens/cart/cart_screen.dart';
import 'package:otlob_app/screens/explore/explore_screen.dart';
import 'package:otlob_app/screens/home/home_screen.dart';
import 'package:otlob_app/screens/orders/orders_screen.dart';
import 'package:otlob_app/screens/profile/profile_screen.dart';
import 'package:otlob_app/services/notification_writer.dart';
import 'package:otlob_app/state/auth_providers.dart';
import 'package:otlob_app/state/cart_providers.dart';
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
  late final AnimationController _out = AnimationController(
    vsync: this,
    duration: AppMotion.instant,
    value: 1,
  );
  late final AnimationController _in = AnimationController(
    vsync: this,
    duration: AppMotion.base,
    value: 1,
  );
  int? _pendingIndex;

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
    _out.dispose();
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
    _pendingIndex = index;
    await _out.reverse();
    if (!mounted) {
      return;
    }
    setState(() {
      _index = _pendingIndex!;
      _pendingIndex = null;
    });
    _in.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final cartCount = ref.watch(cartProvider).itemCount;
    final Animation<double> out = CurvedAnimation(
      parent: _out,
      curve: AppMotion.exit,
    );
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
        animation: Listenable.merge(<Listenable>[_out, _in]),
        builder: (context, child) {
          // Out first, in second: while the old page is leaving it fades and
          // settles back a touch; the new one rises the last few points as it
          // arrives. Never both at once, which is what makes it a change of
          // place instead of a crossfade between two pages.
          // While the old tab is going out it is the one on screen, so it
          // carries the fade; once the swap has happened the new one fades in
          // from nothing. Multiplying the two would leave the arriving page
          // invisible, because the outgoing value is zero by then.
          final bool leavingNow = _pendingIndex != null;
          final double arriving = arrive.value;
          final double opacity = leavingNow ? out.value : arriving;
          return Opacity(
            opacity: opacity,
            child: Transform.translate(
              offset: Offset(0, 6 * (1 - arriving)),
              child: Transform.scale(
                scale: 0.99 + 0.01 * arriving,
                child: child,
              ),
            ),
          );
        },
        child: IndexedStack(
          index: _index,
          // Every tab is exactly the viewport. Left loose, the stack takes the
          // height of its tallest child, and a long screen pushes the cart's
          // pinned action bar below the fold on a phone that never scrolled.
          sizing: StackFit.expand,
          children: const <Widget>[
            HomeScreen(),
            ExploreScreen(),
            CartScreen(),
            OrdersScreen(),
            ProfileScreen(),
          ],
        ),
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
