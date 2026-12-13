import 'package:flutter/material.dart';

import '../../app.dart';
import '../../motion/app_motion.dart';
import '../../theme/app_colors.dart';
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

  @override
  void dispose() {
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
      bottomNavigationBar: AppBottomNav(
        currentIndex: _index,
        cartCount: cartCount,
        onSelected: _select,
      ),
    );
  }
}
