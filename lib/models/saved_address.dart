/// A delivery address the customer saved for faster checkout,
/// e.g. "Home" or "Work".
class SavedAddress {
  final String id;
  final String label;
  final String name;
  final String phone;
  final String address;
  final String city;
  final bool isDefault;

  const SavedAddress({
    required this.id,
    required this.label,
    required this.name,
    required this.phone,
    required this.address,
    required this.city,
    this.isDefault = false,
  });

  /// One-line summary shown in lists and at checkout.
  String get summary => '$address, $city';

  SavedAddress copyWith({
    String? label,
    String? name,
    String? phone,
    String? address,
    String? city,
    bool? isDefault,
  }) {
    return SavedAddress(
      id: id,
      label: label ?? this.label,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      city: city ?? this.city,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'label': label,
      'name': name,
      'phone': phone,
      'address': address,
      'city': city,
      'isDefault': isDefault,
    };
  }

  factory SavedAddress.fromJson(Map<String, dynamic> json) {
    return SavedAddress(
      id: json['id'] as String? ?? '',
      label: json['label'] as String? ?? 'Home',
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      address: json['address'] as String? ?? '',
      city: json['city'] as String? ?? '',
      isDefault: json['isDefault'] as bool? ?? false,
    );
  }
}
