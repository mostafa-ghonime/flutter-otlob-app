import 'package:flutter_riverpod/legacy.dart';

/// The last thing the shop said about this person's shop account.
///
/// A shop sign-in that could not be completed is not a refusal of the app's
/// sign-in, so it is kept here instead of being shown at the door. The checkout
/// reads it and asks for the one thing the shop still needs, as a next step.
final StateProvider<String?> shopNoticeProvider = StateProvider<String?>((ref) => null);
