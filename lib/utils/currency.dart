/// The design wrote prices three ways ("180 EGP", "EGP 180", "EGP 15
/// delivery"). The app uses one: "EGP 180".
String formatEgp(num amount) {
  final String value = amount == amount.roundToDouble()
      ? amount.toStringAsFixed(0)
      : amount.toStringAsFixed(2);
  return 'EGP $value';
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
