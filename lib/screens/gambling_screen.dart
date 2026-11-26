import 'package:flutter/material.dart';
import 'dart:io';
import 'package:url_launcher/url_launcher.dart';

class ResponsibleGamblingScreen extends StatelessWidget {
  const ResponsibleGamblingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Responsible Gambling')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Play Responsibly',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text(
              'Gambling should be entertaining, not a way to make money. Please gamble responsibly by following these guidelines:',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 20),
            _buildTip(
              Icons.timer,
              'Set Time Limits',
              'Decide in advance how much time you\'re going to spend gambling and stick to it',
            ),
            _buildTip(
              Icons.attach_money,
              'Set Money Limits',
              'Only gamble with money you can afford to lose. Never chase losses.',
            ),
            _buildTip(
              Icons.emoji_events,
              "Don't Chase Losses",
              'Accept that losing is part of gambling. Don\'t try to win back losses with bigger bets.',
            ),
            _buildTip(
              Icons.group,
              'Balance Gambling',
              'Make gambling just one of several leisure activities. Don\'t let it dominate your life.',
            ),
            _buildTip(
              Icons.sentiment_very_dissatisfied,
              'Avoid Gambling When Upset',
              'Never gamble as a way to cope with emotional stress or problems.',
            ),
            const SizedBox(height: 30),
            const Text(
              'Warning Signs of Problem Gambling:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text('• Gambling more than you can afford to lose'),
            const Text('• Gambling to escape problems or feelings'),
            const Text('• Borrowing money to gamble'),
            const Text('• Neglecting work or family for gambling'),
            const Text('• Trying to win back losses'),
            const SizedBox(height: 30),
            const Text(
              'Get Help:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () =>
                  launchUrl(Uri.parse('https://www.gamblersanonymous.org/ga/')),
              child: const Text('Gamblers Anonymous'),
            ),
            TextButton(
              onPressed: () =>
                  launchUrl(Uri.parse('https://www.ncpgambling.org/')),
              child: const Text('National Council on Problem Gambling'),
            ),
            TextButton(
              onPressed: () =>
                  launchUrl(Uri.parse('https://www.begambleaware.org/')),
              child: const Text('BeGambleAware'),
            ),
            const SizedBox(height: 20),
            const Text(
              'Remember:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const Text(
              'Gambling should be fun, not a way to make money. If it stops being fun, stop gambling.',
              style: TextStyle(fontStyle: FontStyle.italic),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTip(IconData icon, String title, String description) {
    return ListTile(
      leading: Icon(icon, color: Colors.green),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(description),
    );
  }
}

// ================= Age Verification Screen =================
