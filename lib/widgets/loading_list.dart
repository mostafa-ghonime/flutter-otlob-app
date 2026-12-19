import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/widgets/shimmer.dart';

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
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        return ShimmerBox(height: index == 0 ? 120 : 78, radius: 16);
      },
    );
  }
}
