import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../analytics_service.dart';
import '../../providers/app_providers.dart';
import 'package:http/http.dart' as http;
import 'package:html/parser.dart' as parser;
import 'package:html/dom.dart' as dom;
import '../../models/betting_tip.dart';
import '../../widgets/error_retry_widget.dart';

class AnalysisBottomSheet extends StatefulWidget {
  final String title;
  final String detailUrl;

  const AnalysisBottomSheet({
    super.key,
    required this.title,
    required this.detailUrl,
  });

  @override
  State<AnalysisBottomSheet> createState() => _AnalysisBottomSheetState();
}

class _AnalysisBottomSheetState extends State<AnalysisBottomSheet> {
  Future<TipAnalysis>? _analysisFuture;

  @override
  void initState() {
    super.initState();
    _analysisFuture = _fetchAnalysis();
  }

  Future<TipAnalysis> _fetchAnalysis() async {
    try {
      String url = widget.detailUrl;
      if (!url.startsWith('http')) {
        url = 'https://www.bettingtips.today$url';
      }

      final response = await http
          .get(Uri.parse(url))
          .timeout(
            const Duration(seconds: 15),
            onTimeout: () => http.Response('Timeout', 408),
          );

      if (response.statusCode == 200) {
        final document = parser.parse(response.body);
        return _parseTipAnalysis(document);
      } else {
        return TipAnalysis.empty();
      }
    } catch (e) {
      return TipAnalysis.empty();
    }
  }

  TipAnalysis _parseTipAnalysis(dom.Document document) {
    String matchForecast = '';
    String homeTeamStats = '';
    String awayTeamStats = '';

    final forecastElements = document.querySelectorAll('h2.predictionh2');
    for (var header in forecastElements) {
      if (header.text.contains("Match Forecast")) {
        var nextNode = header.nextElementSibling;
        while (nextNode != null && !nextNode.text.contains("Key Information")) {
          if (nextNode.localName == 'p') {
            matchForecast += '${nextNode.text}\n\n';
          }
          nextNode = nextNode.nextElementSibling;
        }
        break;
      }
    }

    final keyInfoElements = document.querySelectorAll('h2.predictionh2');
    for (var header in keyInfoElements) {
      if (header.text.contains("Key Information")) {
        var node = header.nextElementSibling;
        int imageCount = 0;
        String? currentSection;

        while (node != null) {
          if (node.localName == 'img') {
            imageCount++;
            if (imageCount == 1) {
              currentSection = 'home';
            } else if (imageCount == 2) {
              currentSection = 'away';
            }
          } else if (node.localName == 'p' && currentSection != null) {
            if (currentSection == 'home') {
              homeTeamStats += '• ${node.text}\n';
            } else if (currentSection == 'away') {
              awayTeamStats += '• ${node.text}\n';
            }
          } else if (node.localName == 'h2') {
            break;
          }
          node = node.nextElementSibling;
        }
        break;
      }
    }

    return TipAnalysis(
      matchForecast: matchForecast.trim(),
      homeTeamStats: homeTeamStats.trim(),
      awayTeamStats: awayTeamStats.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      builder: (_, controller) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Container(
                width: 40,
                height: 5,
                margin: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Text(
                  widget.title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const Divider(indent: 20, endIndent: 20, height: 20),
              Expanded(
                child: FutureBuilder<TipAnalysis>(
                  future: _analysisFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError || !snapshot.hasData) {
                      return Center(
                        child: ErrorRetryWidget(
                          message: 'Could not load analysis',
                          onRetry: () {
                            setState(() {
                              _analysisFuture = _fetchAnalysis();
                            });
                          },
                          icon: Icons.analytics,
                          title: 'Analysis Failed',
                        ),
                      );
                    }

                    final analysis = snapshot.data!;

                    return ListView(
                      controller: controller,
                      padding: const EdgeInsets.all(16),
                      children: [
                        if (analysis.matchForecast.isNotEmpty)
                          _buildSection(
                            context,
                            'Match Forecast',
                            analysis.matchForecast,
                            Icons.analytics,
                            Colors.blue,
                          ),
                        if (analysis.homeTeamStats.isNotEmpty)
                          _buildSection(
                            context,
                            'Home Team: Key Stats',
                            analysis.homeTeamStats,
                            Icons.shield,
                            Colors.green,
                          ),
                        if (analysis.awayTeamStats.isNotEmpty)
                          _buildSection(
                            context,
                            'Away Team: Key Stats',
                            analysis.awayTeamStats,
                            Icons.shield_outlined,
                            Colors.red,
                          ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSection(
    BuildContext context,
    String title,
    String content,
    IconData icon,
    Color color,
  ) {
    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: color,
                  ),
                ),
              ],
            ),
            const Divider(height: 15),
            Text(
              content,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[700],
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
