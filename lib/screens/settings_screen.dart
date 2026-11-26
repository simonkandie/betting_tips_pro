import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/app_providers.dart';
import '../analytics_service.dart';
import '../services/settings_service.dart';
import 'privacy_screen.dart';
import 'terms_screen.dart';
import 'gambling_screen.dart';
import 'consent_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final darkMode = ref.watch(themeProvider);
    final settingsService = SettingsService();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Appearance',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          SwitchListTile(
            title: const Text('Dark Mode'),
            value: darkMode,
            onChanged: (value) {
              ref.read(analyticsServiceProvider).logThemeChange(value);
              ref.read(themeProvider.notifier).state = value;
              settingsService.saveDarkMode(value);
            },
          ),
          const SizedBox(height: 30),
          const Text(
            'Privacy',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          ListTile(
            title: const Text('Privacy Settings'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              ref
                  .read(analyticsServiceProvider)
                  .logButtonTap('privacy_settings');
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ConsentScreen()),
              );
            },
          ),
          // const SizedBox(height: 30),
          // const Text(
          //   'Other Settings',
          //   style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          // ),
          // const SizedBox(height: 16),
          // SwitchListTile(
          //   title: const Text('Enable Notifications'),
          //   value: true,
          //   onChanged: (value) {},
          // ),
        ],
      ),
    );
  }
}

// ================= VIP Screen =================
