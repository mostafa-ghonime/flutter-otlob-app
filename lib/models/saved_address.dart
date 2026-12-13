/// One address the account can order to.
///
/// Stored as a plain map inside the account document, because that is the one
/// place the security rules let the signed-in owner write.
class SavedAddress {
  const SavedAddress({
    required this.id,
    required this.label,
    required this.line,
    required this.phone,
    this.isDefault = false,
  });

  final String id;
  final String label;
  final String line;
  final String phone;
  final bool isDefault;

  factory SavedAddress.fromMap(Map<String, dynamic> data) {
    return SavedAddress(
      id: (data['id'] as String?) ?? '',
      label: (data['label'] as String?) ?? 'Address',
      line: (data['line'] as String?) ?? '',
      phone: (data['phone'] as String?) ?? '',
      isDefault: data['isDefault'] == true,
    );
  }

  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'label': label,
        'line': line,
        'phone': phone,
        'isDefault': isDefault,
      };

  SavedAddress copyWith({String? label, String? line, String? phone, bool? isDefault}) {
    return SavedAddress(
      id: id,
      label: label ?? this.label,
      line: line ?? this.line,
      phone: phone ?? this.phone,
      isDefault: isDefault ?? this.isDefault,
    );
  }
}
