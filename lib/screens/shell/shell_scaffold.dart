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
    with SingleTickerProviderStateMixin {
  late int _index = widget.initialIndex;
  late final AnimationController _settle = AnimationController(
    vsync: this,
    duration: AppMotion.base,
    value: 1,
  );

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
    _settle.dispose();
    super.dispose();
  }

  void _select(int index) {
    if (index == _index) {
      return;
    }
    setState(() => _index = index);
    if (!AppMotion.reduced(context)) {
      _settle.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartCount = ref.watch(cartProvider).itemCount;
    final Animation<double> eased = CurvedAnimation(
      parent: _settle,
      curve: AppMotion.enter,
    );

    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      // The capsule floats: the page runs behind it and under its air, which is
      // what the blur needs in order to show that the page is moving.
      extendBody: true,
      body: AnimatedBuilder(
        animation: eased,
        builder: (context, child) {
          return Opacity(
            opacity: 0.35 + 0.65 * eased.value,
            child: Transform.translate(
              offset: Offset(0, 8 * (1 - eased.value)),
              child: child,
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
