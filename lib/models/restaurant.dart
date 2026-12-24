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
  /// The shop's rating and how many people gave it. Null means the shop has
  /// not said, and the card then shows no badge at all: a 0.0 star is a claim
  /// nobody made.
  final double? rating;
  final int? reviews;
  final List<String> tags;
  final String deliveryTime;
  /// Null when the shop has not said what delivery costs.
  final num? deliveryFee;
  final num minimumOrder;
  /// The kitchen's week. Both the open/closed state and the words on the
  /// badge come from here, so they cannot disagree with each other.
  final OpeningHours openingHours;
  final String description;
  final IconData icon;
  final int tint;
  /// Null when the shop has no distance to give.
  final double? distanceKm;
  final String? promo;

  /// The design's photograph of the kitchen, or null when it has none.
  final String? imageAsset;

  final bool hasFastDelivery;
}
