import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:html/parser.dart' as parser;
import 'package:html/dom.dart' as dom;
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/app_providers.dart';
import '../analytics_service.dart';
import '../../ads/ad_managers.dart';
import 'home/analysis_bottom_sheet.dart';
import 'home/analysis_bottom_sheet.dart';

class VipScreen extends ConsumerStatefulWidget {
  const VipScreen({super.key});

  @override
  ConsumerState<VipScreen> createState() => _VipScreenState();
}

class _VipScreenState extends ConsumerState<VipScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(analyticsServiceProvider).logScreenView('VipScreen');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('VIP Section')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.star, size: 80, color: Colors.amber.shade700),
            const SizedBox(height: 20),
            Text(
              'Premium VIP Features',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.amber.shade700,
              ),
            ),
            const SizedBox(height: 20),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                'Exclusive high-value tips and advanced analytics are coming soon!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, height: 1.5),
              ),
            ),
            const SizedBox(height: 40),
            const CircularProgressIndicator(),
            const SizedBox(height: 20),
            const Text('Under development'),
          ],
        ),
      ),
    );
  }
}

// ================= Utility Functions =================
Color _getConfidenceColor(int confidence) {
  if (confidence >= 85) return Colors.green.shade700;
  if (confidence >= 70) return Colors.amber.shade800;
  return Colors.grey.shade600;
}

Widget _buildStars(int count) {
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: List.generate(5, (index) {
      return Icon(
        index < count ? Icons.star : Icons.star_border,
        color: Colors.amber,
        size: 16,
      );
    }),
  );
}

void _showTipAnalysisDialog(
  BuildContext context,
  String title,
  String detailUrl,
  InterstitialAdManager interstitialAdManager,
  WidgetRef ref,
) {
  final analytics = ref.read(analyticsServiceProvider);
  final teams = title.split(' vs ');
  if (teams.length == 2) {
    analytics.logTipDetailView(teams[0], teams[1]);
  }

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) =>
        AnalysisBottomSheet(title: title, detailUrl: detailUrl),
  ).whenComplete(() {
    interstitialAdManager.showAd(ref);
  });
}

// ================= Tips Screen =================
