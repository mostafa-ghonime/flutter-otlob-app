/// The frames write every amount number first: "180 EGP", "665 EGP",
/// "EGP 15 delivery" is the one exception the design itself never repeats, so
/// the app uses "180 EGP" everywhere.
String formatEgp(num amount) {
  final String value = amount == amount.roundToDouble()
      ? amount.toStringAsFixed(0)
      : amount.toStringAsFixed(2);
  return '$value EGP';
}

/// Review counts print the way the frames write them: 1240 shortens to 1.2k,
/// 500 becomes 500+, anything under 500 stays as it is. Both screens that show
/// a count use this one function, so they cannot disagree.
String formatReviews(int count) {
  if (count >= 1000) {
    final double k = count / 1000;
    return '${k.toStringAsFixed(k >= 10 ? 0 : 1)}k';
  }
  if (count >= 500) {
    return '$count+';
  }
  return '$count';
}

String formatDate(DateTime date) {
  const List<String> months = <String>[
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}

String greetingFor(DateTime time) {
  if (time.hour < 12) {
    return 'Good morning';
  }
  if (time.hour < 17) {
    return 'Good afternoon';
  }
  return 'Good evening';
}
