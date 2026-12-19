import 'package:flutter/material.dart';

import 'app_shell.dart';

import '../../services/recently_viewed_service.dart';
import '../../services/settings_service.dart';

/// Basic app settings: notifications on/off, clearing the
/// recently-viewed history, and the app version.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const Color deepNavy = Color(0xFF0B1F44);
  static const Color energyOrange = Color(0xFFF57C00);
  static const Color ecoGreen = Color(0xFF22C55E);

  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: 'Settings',
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            children: [
              _SettingsCard(
                child: ValueListenableBuilder<bool>(
                  valueListenable: SettingsService.notificationsEnabled,
                  builder: (context, enabled, _) {
                    return SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      secondary: const Icon(
                        Icons.notifications_outlined,
                        color: energyOrange,
                      ),
                      title: const Text(
                        'Notifications',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: deepNavy,
                        ),
                      ),
                      subtitle: Text(
                        enabled
                            ? 'Order and listing updates are shown'
                            : 'Order and listing updates are hidden',
                      ),
                      activeColor: ecoGreen,
                      value: enabled,
                      onChanged: (value) async {
                        await SettingsService.setNotificationsEnabled(value);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              value
                                  ? 'Notifications turned on'
                                  : 'Notifications turned off',
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              _SettingsCard(
                child: ValueListenableBuilder<List<String>>(
                  valueListenable: RecentlyViewedService.productIds,
                  builder: (context, ids, _) {
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.history, color: energyOrange),
                      title: const Text(
                        'Clear Recently Viewed',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: deepNavy,
                        ),
                      ),
                      subtitle: Text(
                        ids.isEmpty
                            ? 'Nothing viewed yet'
                            : '${ids.length} product(s) in your history',
                      ),
                      trailing: const Icon(
                        Icons.delete_outline,
                        color: deepNavy,
                      ),
                      onTap: () async {
                        if (ids.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Your recently viewed list is already empty',
                              ),
                            ),
                          );
                          return;
                        }
                        await RecentlyViewedService.clear();
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Recently viewed cleared'),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              const _SettingsCard(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.recycling, color: ecoGreen),
                  title: Text(
                    'ReCart Mart',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: deepNavy,
                    ),
                  ),
                  subtitle: Text('Buy • Sell • Recycle'),
                  trailing: Text(
                    'Version 1.0.0',
                    style: TextStyle(color: Colors.black54),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final Widget child;

  const _SettingsCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: child,
    );
  }
}
