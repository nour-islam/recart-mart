import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/saved_address.dart';

/// Saved delivery addresses, stored locally with shared_preferences
/// following the same ValueNotifier pattern as the cart/wishlist.
///
/// Invariant: when at least one address exists, exactly one of them
/// is the default (used to prefill checkout).
class AddressesService {
  static const String _key = 'saved_addresses';

  static final ValueNotifier<List<SavedAddress>> addresses =
      ValueNotifier<List<SavedAddress>>(<SavedAddress>[]);

  static int _idCounter = 0;

  static SavedAddress? get defaultAddress {
    for (final address in addresses.value) {
      if (address.isDefault) return address;
    }
    return addresses.value.isEmpty ? null : addresses.value.first;
  }

  static Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_key);
      if (saved == null || saved.isEmpty) return;
      final decoded = jsonDecode(saved) as List<dynamic>;
      addresses.value = _normalize(
        decoded
            .map((item) => SavedAddress.fromJson(item as Map<String, dynamic>))
            .toList(),
      );
    } catch (_) {
      addresses.value = <SavedAddress>[];
    }
  }

  static Future<SavedAddress> add({
    required String label,
    required String name,
    required String phone,
    required String address,
    required String city,
    bool isDefault = false,
  }) async {
    final saved = SavedAddress(
      id: 'addr-${DateTime.now().microsecondsSinceEpoch}-${_idCounter++}',
      label: label.trim().isEmpty ? 'Home' : label.trim(),
      name: name.trim(),
      phone: phone.trim(),
      address: address.trim(),
      city: city.trim(),
      // The first saved address is automatically the default.
      isDefault: isDefault || addresses.value.isEmpty,
    );
    var updated = [...addresses.value, saved];
    if (saved.isDefault) {
      updated = [
        for (final item in updated)
          item.id == saved.id ? item : item.copyWith(isDefault: false),
      ];
    }
    addresses.value = _normalize(updated);
    await _save();
    return saved;
  }

  static Future<void> update(SavedAddress address) async {
    var updated = [
      for (final item in addresses.value)
        if (item.id == address.id) address else item,
    ];
    if (address.isDefault) {
      updated = [
        for (final item in updated)
          item.id == address.id ? item : item.copyWith(isDefault: false),
      ];
    }
    addresses.value = _normalize(updated);
    await _save();
  }

  static Future<void> delete(String id) async {
    addresses.value = _normalize(
      addresses.value.where((item) => item.id != id).toList(),
    );
    await _save();
  }

  static Future<void> setDefault(String id) async {
    addresses.value = _normalize([
      for (final item in addresses.value)
        item.copyWith(isDefault: item.id == id),
    ]);
    await _save();
  }

  /// Saves the address typed at checkout, unless the same
  /// phone + address + city is already saved.
  static Future<void> saveFromCheckout({
    required String label,
    required String name,
    required String phone,
    required String address,
    required String city,
  }) async {
    final alreadySaved = addresses.value.any(
      (item) =>
          item.phone == phone.trim() &&
          item.address.toLowerCase() == address.trim().toLowerCase() &&
          item.city.toLowerCase() == city.trim().toLowerCase(),
    );
    if (alreadySaved) return;
    await add(
      label: label,
      name: name,
      phone: phone,
      address: address,
      city: city,
    );
  }

  /// Keeps exactly one default: the first flagged one wins, and if
  /// none is flagged the first address becomes the default.
  static List<SavedAddress> _normalize(List<SavedAddress> list) {
    if (list.isEmpty) return list;
    final defaultIndex = list.indexWhere((item) => item.isDefault);
    final keep = defaultIndex == -1 ? 0 : defaultIndex;
    return [
      for (var i = 0; i < list.length; i++)
        list[i].copyWith(isDefault: i == keep),
    ];
  }

  static Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(addresses.value.map((item) => item.toJson()).toList()),
    );
  }
}
