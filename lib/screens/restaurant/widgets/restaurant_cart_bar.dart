import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/theme/app_colors.dart';

/// The bar at the foot of the restaurant page: what is in the cart, what it
/// costs, and the way to it.
class RestaurantCartBar extends StatelessWidget {
  const RestaurantCartBar({super.key, 
    required this.width,
    required this.height,
    this.radius = 10,
  });

  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
