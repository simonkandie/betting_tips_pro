import 'betting_tip.dart';

class OneXTwoTip {
  final String? id;
  final String? category;
  final String league;
  final String homeTeam;
  final String awayTeam;
  final DateTime? time;
  final String prediction;
  final int valueRating;
  final int confidence;
  final String detailUrl;
  TipAnalysis? analysis;

  OneXTwoTip({
    this.id,
    this.category,
    required this.league,
    required this.homeTeam,
    required this.awayTeam,
    this.time,
    required this.prediction,
    required this.valueRating,
    required this.confidence,
    required this.detailUrl,
    this.analysis,
  });
}
