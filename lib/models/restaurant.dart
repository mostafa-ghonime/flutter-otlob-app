import 'package:flutter/widgets.dart';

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
    required this.hours,
    required this.description,
    required this.icon,
    required this.tint,
    required this.distanceKm,
    this.promo,
    this.isOpen = true,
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
  final String hours;
  final String description;
  final IconData icon;
  final int tint;
  final double distanceKm;
  final String? promo;
  final bool isOpen;
  final bool hasFastDelivery;

  /// The design photographs two kitchens; the rest fall back to the tinted icon.
  String? get imageAsset {
    final String key = name.toLowerCase();
    // Cover crops are in assets/images/ but painting them in the card is still
    // unresolved, so the card shows the design's pictogram rather than a blank.
    if (key.contains('__no-cover__')) return 'assets/images/burger_sq.png';
    return null;
  }
}
