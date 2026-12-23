import 'package:flutter/widgets.dart';

import 'package:otlob_app/core/opening_hours.dart';

/// A restaurant shown in the browse list and on its own menu page.
class Restaurant {
  const Restaurant({
    required this.id,
    required this.name,
    required this.rating,
    required this.reviews,
    required this.tags,
    required this.deliveryTime,
    required this.deliveryFee,
    required this.minimumOrder,
    required this.openingHours,
    required this.description,
    required this.icon,
    required this.tint,
    required this.distanceKm,
    this.promo,
    this.imageAsset,
    this.hasFastDelivery = true,
  });

  final String id;
  final String name;
  final double rating;
  final int reviews;
  final List<String> tags;
  final String deliveryTime;
  final num deliveryFee;
  final num minimumOrder;
  /// The kitchen's week. Both the open/closed state and the words on the
  /// badge come from here, so they cannot disagree with each other.
  final OpeningHours openingHours;
  final String description;
  final IconData icon;
  final int tint;
  final double distanceKm;
  final String? promo;

  /// The design's photograph of the kitchen, or null when it has none.
  final String? imageAsset;

  final bool hasFastDelivery;
}
