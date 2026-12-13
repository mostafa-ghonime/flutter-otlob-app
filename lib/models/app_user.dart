/// The account the app is signed in as, in the app's own words.
class AppUser {
  const AppUser({
    required this.uid,
    this.displayName,
    this.email,
    this.photoUrl,
    this.provider,
  });

  final String uid;
  final String? displayName;
  final String? email;
  final String? photoUrl;

  /// Firebase's provider id, e.g. `github.com`.
  final String? provider;

  String get firstName {
    final String? name = displayName?.trim();
    if (name != null && name.isNotEmpty) {
      return name.split(RegExp(r'\s+')).first;
    }
    final String? mail = email;
    if (mail != null && mail.contains('@')) {
      return mail.split('@').first;
    }
    return 'there';
  }

  bool get signedInWithGitHub => provider == 'github.com';
}
