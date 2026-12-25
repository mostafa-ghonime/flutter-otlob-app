import 'package:otlob_app/core/day_part.dart';

/// The frames write every amount number first: "180 EGP", "665 EGP",
/// "EGP 15 delivery" is the one exception the design itself never repeats, so
/// the app uses "180 EGP" everywhere.
String formatEgp(num amount) {
  final value = amount == amount.roundToDouble()
      ? amount.toStringAsFixed(0)
      : amount.toStringAsFixed(2);
  return '$value EGP';
}

/// Review counts print the way the frames write them: 1240 shortens to 1.2k,
/// 500 becomes 500+, anything under 500 stays as it is. Both screens that show
/// a count use this one function, so they cannot disagree.
String formatReviews(int count) {
  if (count >= 1000) {
    final k = count / 1000;
    return '${k.toStringAsFixed(k >= 10 ? 0 : 1)}k';
  }
  if (count >= 500) {
    return '$count+';
  }
  return '$count';
}

String formatDate(DateTime date) {
  // The reader's calendar, not the sender's: a date that arrived from the shop
  // is stamped in UTC, and a timestamp near midnight would otherwise print the
  // day before or after the one the person lived through.
  final local = date.toLocal();
  const months = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${local.day} ${months[local.month - 1]} ${local.year}';
}

/// What the header says to somebody opening the app at [time].
///
/// The greeting is the day part's own word, not a second opinion about what
/// time it is: lib/core/day_part.dart decides the part and this reads it.
String greetingFor(DateTime time) => greetingAt(time);
