import 'package:flutter/material.dart';

import '../../app.dart';
import '../../theme/app_colors.dart';
import '../../widgets/app_bottom_nav.dart';
import '../cart/cart_screen.dart';
import '../explore/explore_screen.dart';
import '../home/home_screen.dart';
import '../orders/orders_screen.dart';
import '../profile/profile_screen.dart';

/// The signed in frame: five destinations with a persistent bottom bar.
/// Detail pages are pushed on top of this shell.
class ShellScaffold extends StatefulWidget {
  const ShellScaffold({required this.initialIndex, super.key});

  final int initialIndex;

  @override
  State<ShellScaffold> createState() => _ShellScaffoldState();
}

class _ShellScaffoldState extends State<ShellScaffold> {
  late int _index = widget.initialIndex;

  @override
  Widget build(BuildContext context) {
    final int cartCount = CartScope.of(context).itemCount;

    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      body: IndexedStack(
        index: _index,
        children: const <Widget>[
          HomeScreen(),
          ExploreScreen(),
          CartScreen(),
          OrdersScreen(),
          ProfileScreen(),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: _index,
        cartCount: cartCount,
        onSelected: (int index) => setState(() => _index = index),
      ),
    );
  }
}
