/// The preferences the Settings screen owns.
///
/// Every field is a switch the user can flip, and every one is stored on the
/// account document under `users/{uid}`, so the choices survive a reinstall
/// and follow the account to another device.
class AppSettings {
  const AppSettings({
    this.orderUpdates = true,
    this.offers = false,
    this.sounds = true,
    this.receipts = true,
  });
  factory AppSettings.fromMap(Map<String, dynamic>? data) {
    if (data == null) {
      return const AppSettings();
    }
    bool read(String key, bool fallback) =>
        data[key] is bool ? data[key] as bool : fallback;
    return AppSettings(
      orderUpdates: read('orderUpdates', true),
      offers: read('offers', false),
      sounds: read('sounds', true),
      receipts: read('receipts', true),
    );
  }

  final bool orderUpdates;
  final bool offers;
  final bool sounds;
  final bool receipts;

  AppSettings copyWith({
    bool? orderUpdates,
    bool? offers,
    bool? sounds,
    bool? receipts,
  }) {
    return AppSettings(
      orderUpdates: orderUpdates ?? this.orderUpdates,
      offers: offers ?? this.offers,
      sounds: sounds ?? this.sounds,
      receipts: receipts ?? this.receipts,
    );
  }

  Map<String, dynamic> toMap() => <String, dynamic>{
    'orderUpdates': orderUpdates,
    'offers': offers,
    'sounds': sounds,
    'receipts': receipts,
  };
}
