import 'package:flutter/material.dart';

import 'shimmer.dart';

/// The skeleton the home catalog shows while it loads: one wide block for the
/// banner, then card-sized blocks, all sweeping together.
class LoadingList extends StatelessWidget {
  const LoadingList({this.itemCount = 4, super.key});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: itemCount,
      separatorBuilder: (BuildContext context, int index) => const SizedBox(height: 12),
      itemBuilder: (BuildContext context, int index) {
        return ShimmerBox(
          height: index == 0 ? 120 : 78,
          radius: 16,
        );
      },
    );
  }
}
