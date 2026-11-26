import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Terms & Conditions')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Terms of Use for Betting Tips Pro+',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Text(
              'Effective Date: ${DateFormat.yMMMMd().format(DateTime.now())}',
              style: const TextStyle(fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 24),
            _buildSection(
              '1. Acceptance of Terms',
              'By accessing or using Betting Tips Pro+ ("App"), you agree to be bound by these Terms. If you do not agree, immediately uninstall the App and discontinue use.',
            ),
            _buildSection(
              '2. Service Description',
              'The App provides sports betting predictions and analysis for informational and entertainment purposes only. We do not accept bets or facilitate gambling activities.',
            ),
            _buildSection(
              '3. No Guarantees',
              'All tips, predictions, and analysis are provided "as is" without warranties of any kind. We make no guarantees about accuracy, completeness, or potential outcomes. Betting involves financial risk and may result in loss of funds.',
            ),
            _buildSection(
              '4. User Responsibilities',
              'You acknowledge and agree that:\n\n'
                  '- You are at least 18 years old\n'
                  '- You comply with all applicable laws and regulations\n'
                  '- Betting decisions are made at your own risk\n'
                  '- We are not responsible for any financial losses\n'
                  '- You use the App responsibly and legally',
            ),
            _buildSection(
              '5. Intellectual Property',
              'All content in this App (predictions, analysis, design, etc.) is our exclusive property. You may not reproduce, distribute, modify, or create derivative works without express permission.',
            ),
            _buildSection(
              '6. Prohibited Activities',
              'You agree not to:\n\n'
                  '- Use the App for illegal purposes\n'
                  '- Attempt to reverse engineer or hack the App\n'
                  '- Use automated systems to access the App\n'
                  '- Misrepresent the App\'s predictions as guaranteed outcomes\n'
                  '- Resell or commercially exploit any App content',
            ),
            _buildSection(
              '7. Limitation of Liability',
              'To the maximum extent permitted by law, we shall not be liable for any direct, indirect, incidental, special, or consequential damages arising from your use of this App.',
            ),
            _buildSection(
              '8. Modifications',
              'We reserve the right to modify or discontinue the App at any time without notice. We may also update these Terms periodically. Continued use after changes constitutes acceptance.',
            ),
            _buildSection(
              '9. Governing Law',
              'These Terms shall be governed by and construed in accordance with the laws of the country from which you access the App, without regard to its conflict of law provisions.',
            ),
            _buildSection(
              '10. Contact Information',
              'For questions about these Terms:\n\nprogrammerkandie@gmail.com',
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

// ================= Responsible Gambling Screen =================
