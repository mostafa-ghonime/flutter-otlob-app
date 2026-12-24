/// The account as the API knows it.
///
/// It is not the Firebase user: this one carries the token every authenticated
/// call needs, and its display name is what the API was told at registration.
class AccountUser {
  const AccountUser({
    required this.displayName,
    required this.email,
    required this.token,
  });

  final String displayName;
  final String email;
  final String token;

  static AccountUser? fromJson(Object? json) {
    if (json is! Map) return null;
    final name = json['displayName'];
    final email = json['email'];
    final token = json['token'];
    if (email is! String || token is! String || token.isEmpty) return null;
    return AccountUser(
      displayName: name is String ? name : '',
      email: email,
      token: token,
    );
  }
}

/// The one address the API keeps per account.
class PostalAddress {
  const PostalAddress({
    required this.firstName,
    required this.lastName,
    required this.street,
    required this.city,
    required this.country,
  });

  final String firstName;
  final String lastName;
  final String street;
  final String city;
  final String country;

  bool get isEmpty =>
      firstName.isEmpty &&
      lastName.isEmpty &&
      street.isEmpty &&
      city.isEmpty &&
      country.isEmpty;

  Map<String, Object?> toJson() => <String, Object?>{
    'firstName': firstName,
    'lastName': lastName,
    'street': street,
    'city': city,
    'country': country,
  };

  static PostalAddress? fromJson(Object? json) {
    if (json is! Map) return null;
    String read(String key) => json[key] is String ? json[key]! as String : '';
    return PostalAddress(
      firstName: read('firstName'),
      lastName: read('lastName'),
      street: read('street'),
      city: read('city'),
      country: read('country'),
    );
  }
}
