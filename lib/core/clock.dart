import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The clock, as a provider.
///
/// A screen that greets by time of day, or says how long ago something
/// happened, reads the time here instead of calling `DateTime.now()`. A test
/// overrides it, so a golden recorded at nine in the morning does not fail at
/// six in the evening.
final Provider<DateTime Function()> clockProvider =
    Provider<DateTime Function()>((ref) => DateTime.now);
