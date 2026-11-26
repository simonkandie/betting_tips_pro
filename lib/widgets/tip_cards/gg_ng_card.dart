import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/gg_ng_tip.dart';
import '../../analytics_service.dart';
import '../../providers/app_providers.dart';
import '../../screens/home/analysis_bottom_sheet.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';

class GgNgTipCard extends StatelessWidget {
  final GgNgTip tip;
  final VoidCallback onTap;

  const GgNgTipCard({super.key, required this.tip, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final bool isGg = tip.prediction.toLowerCase() == 'yes';
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Card(
        elevation: 1,
        color: Theme.of(context).cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Text(
                        tip.homeTeam,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.left,
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        'vs',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(
                        tip.awayTeam,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: isGg
                            ? Colors.lightGreen.shade100
                            : Colors.orange.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        isGg ? 'GG' : 'NG',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: isGg
                              ? Colors.lightGreen.shade800
                              : Colors.orange.shade800,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        _buildStars(tip.valueRating),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _getConfidenceColor(tip.confidence),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${tip.confidence}%',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Widget _buildStars(int count) {
  final safeCount = count.clamp(0, 5);
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: List.generate(5, (index) {
      return Icon(
        index < safeCount ? Icons.star : Icons.star_border,
        size: 14,
        color: Colors.amber,
      );
    }),
  );
}

Color _getConfidenceColor(int confidence) {
  if (confidence >= 75) return Colors.green;
  if (confidence >= 55) return Colors.orange;
  return Colors.red;
}

// ================= Analysis Bottom Sheet =================
