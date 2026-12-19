import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Simple app settings persisted with shared_preferences.
class SettingsService {
  static const String _notificationsKey = 'notifications_enabled';

  /// Whether order/listing notifications are shown. On by default.
  static final ValueNotifier<bool> notificationsEnabled = ValueNotifier<bool>(
    true,
  );

  static Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      notificationsEnabled.value = prefs.getBool(_notificationsKey) ?? true;
    } catch (_) {
      notificationsEnabled.value = true;
    }
  }

  static Future<void> setNotificationsEnabled(bool enabled) async {
    notificationsEnabled.value = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notificationsKey, enabled);
  }
}
