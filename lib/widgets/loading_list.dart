import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Simple skeleton used while the home catalog is loading.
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
        return Container(
          height: index == 0 ? 120 : 78,
          decoration: BoxDecoration(
            color: AppColors.surfaceSoft,
            borderRadius: BorderRadius.circular(16),
          ),
        );
      },
    );
  }
}
