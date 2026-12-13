import 'package:flutter/material.dart';

import '../../app.dart';
import '../../motion/app_motion.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../services/app_services.dart';
import '../../services/notification_repository.dart';
import '../../services/order_repository.dart';
import '../../services/profile_repository.dart';
import '../../services/auth_service.dart';
import '../../services/notification_writer.dart';
import '../../widgets/app_bottom_nav.dart';
import '../cart/cart_screen.dart';
import '../explore/explore_screen.dart';
import '../home/home_screen.dart';
import '../orders/orders_screen.dart';
import '../profile/profile_screen.dart';

/// The signed in frame: five destinations with a persistent bottom bar.
/// Detail pages are pushed on top of this shell.
///
/// Switching destination keeps every tab's state (the stack stays mounted) and
/// settles the new one in with a short fade and lift, so the tap has an answer
/// even when the tab was already built.
class ShellScaffold extends StatefulWidget {
  const ShellScaffold({required this.initialIndex, super.key});

  final int initialIndex;

  @override
  State<ShellScaffold> createState() => _ShellScaffoldState();
}

class _ShellScaffoldState extends State<ShellScaffold> with SingleTickerProviderStateMixin {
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
    final String? uid = AuthScope.maybeOf(context)?.user?.uid;
    if (uid == null) {
      _writer?.stop();
      return;
    }
    final OrderRepository? orders = AppServices.orders;
    final NotificationRepository? notes = AppServices.notifications;
    final ProfileRepository? profile = AppServices.profile;
    if (orders == null || notes == null || profile == null) {
      return;
    }
    _writer ??= NotificationWriter(orders: orders, notifications: notes, profile: profile);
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
    final int cartCount = CartScope.of(context).itemCount;
    final Animation<double> eased = CurvedAnimation(parent: _settle, curve: AppMotion.enter);

    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      body: AnimatedBuilder(
        animation: eased,
        builder: (BuildContext context, Widget? child) {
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
          // The design puts a note directly above the bar on Home. Row 174.
          if (_index == 0) const _KitchenNote(),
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

/// The line the design draws just above the bottom bar on Home.
class _KitchenNote extends StatelessWidget {
  const _KitchenNote();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      color: AppColors.surface,
      child: Row(
        children: <Widget>[
          const Icon(Icons.info_outline_rounded, size: 16, color: AppColors.mutedBlue),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Kitchen will do its absolute best to accommodate your preferences.',
              style: AppTextStyles.meta.copyWith(fontSize: 11.5, color: AppColors.mutedBlue),
            ),
          ),
        ],
      ),
    );
  }
}
