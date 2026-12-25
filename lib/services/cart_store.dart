import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/data/catalog.dart';
import 'package:otlob_app/models/cart_line.dart';
import 'package:otlob_app/models/option_group.dart';
import 'package:otlob_app/models/product.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// What is in the cart, kept on the device.
///
/// The cart used to live only in memory, so a reload emptied it: a person who
/// put three things in the basket, went to answer a message and came back found
/// an empty basket with no sentence explaining it. The cart is theirs until
/// they empty it or place it, so it is written to the device on every change
/// and read back at launch.
///
/// The shop does not learn about any of this here. Until the person is signed
/// into the shop, this cart is only on their device; the shop hears about it
/// once, at that sign-in, when the lines are replayed into the shop's basket.
abstract final class CartStore {
  static const String _key = 'mg.cart.lines.v1';

  /// The lines as they were left, or an empty list when there are none or the
  /// device cannot answer.
  static Future<List<CartLine>> read() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null || raw.isEmpty) {
        return <CartLine>[];
      }
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return <CartLine>[];
      }
      final lines = <CartLine>[];
      for (final entry in decoded) {
        if (entry is! Map) {
          continue;
        }
        final line = _line(entry.cast<String, Object?>());
        if (line != null) {
          lines.add(line);
        }
      }
      return lines;
    } on Object {
      // A device that cannot read is not a reason to lose the screen: the cart
      // starts empty and the first change writes again.
      return <CartLine>[];
    }
  }

  static Future<void> write(List<CartLine> lines) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (lines.isEmpty) {
        await prefs.remove(_key);
        return;
      }
      await prefs.setString(
        _key,
        jsonEncode(<Map<String, Object?>>[
          for (final line in lines) _json(line),
        ]),
      );
    } on Object {
      // The cart still works for this session; the next change tries again.
    }
  }

  static Map<String, Object?> _json(CartLine line) => <String, Object?>{
    'id': line.product.id,
    'name': line.product.name,
    'brand': line.product.brand,
    'category': line.product.category,
    'price': line.product.price,
    'description': line.product.description,
    'pictureUrl': line.product.pictureUrl,
    'imageAsset': line.product.imageAsset,
    'tint': line.product.tint,
    'quantity': line.quantity,
    'options': <Map<String, Object?>>[
      for (final option in line.options)
        <String, Object?>{
          'id': option.id,
          'label': option.label,
          'extraPrice': option.extraPrice,
        },
    ],
  };

  /// A line from what was written, or null when the entry does not carry enough
  /// to draw it. The bundled catalogue is asked first, so a product it knows
  /// comes back whole; anything else is rebuilt from the fields written down.
  static CartLine? _line(Map<String, Object?> entry) {
    final id = entry['id'];
    final quantity = entry['quantity'];
    if (id is! String || quantity is! int || quantity < 1) {
      return null;
    }
    final known = Catalog.maybeProductById(id);
    final product = known ?? _product(entry, id);
    if (product == null) {
      return null;
    }
    return CartLine(
      product: product,
      quantity: quantity,
      options: _options(entry, product),
    );
  }

  static Product? _product(Map<String, Object?> entry, String id) {
    final name = entry['name'];
    final price = entry['price'];
    final brand = entry['brand'];
    final category = entry['category'];
    if (name is! String || price is! num || brand is! String || category is! String) {
      return null;
    }
    final picture = entry['pictureUrl'];
    final asset = entry['imageAsset'];
    final tint = entry['tint'];
    final description = entry['description'];
    return Product(
      id: id,
      name: name,
      brand: brand,
      category: category,
      price: price,
      description: description is String ? description : '',
      // The fallback the catalogue draws when it has no photograph of its own.
      // A restored line is drawn by its name and its price; its picture comes
      // back the next time the item is opened from the shop.
      icon: Icons.set_meal_rounded,
      tint: tint is int ? tint : 0,
      pictureUrl: picture is String ? picture : null,
      imageAsset: asset is String ? asset : null,
    );
  }

  static List<ProductOption> _options(Map<String, Object?> entry, Product product) {
    final written = entry['options'];
    if (written is! List) {
      return const <ProductOption>[];
    }
    final byId = <String, ProductOption>{
      for (final group in product.optionGroups)
        for (final option in group.options) option.id: option,
    };
    final options = <ProductOption>[];
    for (final raw in written) {
      if (raw is! Map) {
        continue;
      }
      final option = raw.cast<String, Object?>();
      final id = option['id'];
      if (id is! String) {
        continue;
      }
      // A choice the product still offers comes back with the product's own
      // copy of it. One it no longer offers is not invented back: the line is
      // restored without it rather than with a price nobody is charging.
      final known = byId[id];
      if (known != null) {
        options.add(known);
        continue;
      }
      // A product the bundled catalogue does not hold has no groups to ask,
      // so the choice is rebuilt from what was written: the label and the price
      // the person saw when they picked it.
      final label = option['label'];
      final extra = option['extraPrice'];
      if (label is String && extra is num) {
        options.add(ProductOption(id: id, label: label, extraPrice: extra));
      }
    }
    return options;
  }
}
