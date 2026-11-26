import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../utils/error_handler.dart';
import '../analytics_service.dart';
import 'package:intl/intl.dart';
import 'package:html/dom.dart' as dom;
import 'package:url_launcher/url_launcher.dart';

class ErrorRetryWidget extends ConsumerWidget {
  final String message;
  final VoidCallback onRetry;
  final IconData icon;
  final String title;

  const ErrorRetryWidget({
    super.key,
    required this.message,
    required this.onRetry,
    this.icon = Icons.error_outline,
    this.title = 'Oops! Something Went Wrong',
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(20),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.red.shade50,
              ),
              child: Icon(icon, size: 48, color: Colors.red.shade600),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.error,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () {
                ref.read(analyticsServiceProvider).logButtonTap('retry_error');
                onRetry();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () {
                ref
                    .read(analyticsServiceProvider)
                    .logButtonTap('contact_support');
                _showSupportDialog(context, ref);
              },
              child: const Text(
                'Contact Support',
                style: TextStyle(
                  color: Colors.blue,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSupportDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.support_agent, color: Colors.blue),
            SizedBox(width: 12),
            Text('Need Help?'),
          ],
        ),
        content: const Text(
          'Our support team is ready to help with any issues you encounter. '
          'Please contact us at programmerkandie@gmail.com',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              ref
                  .read(analyticsServiceProvider)
                  .logButtonTap('contact_support_email');
              Navigator.pop(context);
              launchUrl(Uri.parse('mailto:programmerkandie@gmail.com'));
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
            child: const Text('Contact Support'),
          ),
        ],
      ),
    );
  }
}

// ================= Time Parsing Helper =================
DateTime? _parseMatchTime(dom.Element match) {
  final timeElement = match.querySelector('time');
  if (timeElement == null) return null;
  final dateString = timeElement.attributes['datetime'];
  final timeString = timeElement.text.trim();
  if (dateString == null || dateString.isEmpty || timeString.isEmpty) {
    return null;
  }
  try {
    final combined = '$dateString $timeString';
    return DateFormat('yyyy-MM-dd HH:mm').parse(combined);
  } catch (e) {
    debugPrint('Error parsing time: $e');
    return null;
  }
}

// ================= Data Models =================
