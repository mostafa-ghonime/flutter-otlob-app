/// The words the app says about itself, in one place.
///
/// The same offer appears on the home banner and on the login screen, and two
/// copies of a sentence drift: one gets an exclamation mark, one changes a
/// code, and nobody notices until they are side by side. Anything the app says
/// in more than one place lives here.
abstract final class BrandCopy {
  /// What the app says about itself on the login screen and the onboarding.
  ///
  /// This used to be a first-order offer with a code. Nothing in the app
  /// applies a discount or reads a code at checkout, so it was a promise the
  /// app could not keep, said twice to a new account before it had seen a
  /// single dish. What is left is true of every order: the menu is the brands
  /// it already carries, and the app delivers.
  static const String firstOrderOffer = 'The brands you already know';
  static const String firstOrderCodeLine = 'Delivered to your door';
}
