import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/app_providers.dart';
import '../analytics_service.dart';
import 'privacy_screen.dart';
import 'terms_screen.dart';
import 'gambling_screen.dart';
import 'dart:io';
import 'package:url_launcher/url_launcher.dart';
import '../services/settings_service.dart';

class ConsentScreen extends ConsumerWidget {
  const ConsentScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy Settings')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Privacy Consent',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            const Text(
              'We value your privacy and want to be transparent about how we handle your data:',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 15),
            _buildConsentItem(
              icon: Icons.ads_click,
              title: 'Personalized Ads',
              description:
                  'We use ad identifiers to show personalized ads based on your interests.',
            ),
            const SizedBox(height: 15),
            _buildConsentItem(
              icon: Icons.analytics,
              title: 'Analytics',
              description:
                  'We collect analytics data to improve our app and understand usage patterns.',
            ),
            const SizedBox(height: 15),
            _buildConsentItem(
              icon: Icons.security,
              title: 'Data Security',
              description:
                  'We implement security measures to protect your personal information.',
            ),
            const SizedBox(height: 30),
            const Text(
              'Your Choices:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            Row(
              children: [
                Checkbox(
                  value: ref.watch(consentProvider),
                  onChanged: (value) {
                    final newValue = value ?? false;
                    ref.read(consentProvider.notifier).state = newValue;
                    ref
                        .read(analyticsServiceProvider)
                        .logConsentUpdate(newValue);
                  },
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'I consent to the collection and use of my data as described above',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),
            // Responsible Gambling Section
            const Text(
              'Responsible Gambling',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              'Gambling can be addictive. Please play responsibly and seek help if needed:',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () {
                ref
                    .read(analyticsServiceProvider)
                    .logButtonTap('gamblers_anonymous');
                launchUrl(Uri.parse('https://www.gamblersanonymous.org/ga/'));
              },
              child: const Text('Gamblers Anonymous'),
            ),
            TextButton(
              onPressed: () {
                ref
                    .read(analyticsServiceProvider)
                    .logButtonTap('problem_gambling');
                launchUrl(Uri.parse('https://www.ncpgambling.org/'));
              },
              child: const Text('National Council on Problem Gambling'),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () async {
                ref
                    .read(analyticsServiceProvider)
                    .logButtonTap('save_preferences');
                final settings = SettingsService();
                await settings.saveConsentStatus(ref.read(consentProvider));
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text('Save Preferences'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConsentItem({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 40, color: Colors.green),
        const SizedBox(width: 15),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              Text(description),
            ],
          ),
        ),
      ],
    );
  }
}

// ================= Privacy Policy Screen =================
