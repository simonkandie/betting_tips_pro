import 'package:flutter/material.dart';
import 'dart:io';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy Policy')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Privacy Policy for Betting Tips Pro+',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Text(
              'Effective Date: ${DateFormat.yMMMMd().format(DateTime.now())}',
              style: TextStyle(fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 24),
            _buildSection(
              '1. Introduction',
              'Welcome to Betting Tips Pro+ ("App", "we", "us", or "our"). We are committed to protecting your personal information and your right to privacy. If you have any questions or concerns about this policy, please contact us at programmerkandie@gmail.com.',
            ),
            _buildSection(
              '2. Information We Collect',
              'We collect minimal information necessary to provide our services:\n\n'
                  '- Device information (model, OS version)\n'
                  '- Usage data (feature usage, session duration)\n'
                  '- Advertising ID (for personalized ads)\n'
                  '- Error reports and crash logs',
            ),
            _buildSection(
              '3. How We Use Information',
              'We use collected information to:\n\n'
                  '- Provide and maintain our Service\n'
                  '- Improve and personalize your experience\n'
                  '- Monitor app performance and fix errors\n'
                  '- Show relevant advertisements',
            ),
            _buildSection(
              '4. Analytics Services',
              'We use Firebase Analytics to collect anonymous usage statistics to help us improve the app. This service collects information about how you use the app, including:\n\n'
                  '- Features you use\n'
                  '- Screens you visit\n'
                  '- Actions you take\n'
                  '- Performance metrics\n\n'
                  'All data is aggregated and anonymized. We do not collect personally identifiable information through Firebase Analytics.',
            ),
            TextButton(
              onPressed: () => launchUrl(
                Uri.parse('https://firebase.google.com/policies/analytics'),
              ),
              child: const Text('Firebase Analytics Privacy Policy'),
            ),
            const SizedBox(height: 16),
            _buildSection(
              '5. Third-Party Services',
              'We use Google AdMob for advertisements. AdMob may collect information to provide personalized ads. You can review Google\'s privacy policy at:',
            ),
            TextButton(
              onPressed: () =>
                  launchUrl(Uri.parse('https://policies.google.com/privacy')),
              child: const Text('Google Privacy Policy'),
            ),
            _buildSection(
              '6. Data Security',
              'We implement security measures to protect your information but cannot guarantee absolute security. We recommend using secure networks when accessing the app.',
            ),
            _buildSection(
              '7. Children\'s Privacy',
              'Our Service is not intended for children under 18. We do not knowingly collect personal information from children under 18. If we discover that a child has provided us with personal information, we will delete it immediately.',
            ),
            _buildSection(
              '8. Your Rights',
              'Depending on your location, you may have rights to access, correct, or delete your personal information. Contact us at programmerkandie@gmail.com to exercise these rights.',
            ),
            _buildSection(
              '9. Changes to This Policy',
              'We may update our Privacy Policy periodically. We will notify you of changes by updating the "Effective Date". Continued use after changes constitutes acceptance.',
            ),
            _buildSection(
              '10. Contact Us',
              'For questions about this privacy policy:\n\nprogrammerkandie@gmail.com',
            ),
            const SizedBox(height: 20),
            const Text(
              'Gambling Disclaimer:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const Text(
              'This app provides sports betting predictions for informational purposes only. It does not facilitate real money gambling. Betting involves financial risk and may not be legal in your jurisdiction. We do not guarantee any winnings or outcomes. Please gamble responsibly.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(content),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

// ================= Terms & Conditions Screen =================
