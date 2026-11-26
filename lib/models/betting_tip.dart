class BettingTip {
  final String? id;
  final String? category;
  final String league;
  final String homeTeam;
  final String awayTeam;
  final DateTime? time;
  final int valueRating;
  final int confidence;
  final String detailUrl;
  TipAnalysis? analysis;

  BettingTip({
    this.id,
    this.category,
    required this.league,
    required this.homeTeam,
    required this.awayTeam,
    this.time,
    required this.valueRating,
    required this.confidence,
    required this.detailUrl,
    this.analysis,
  });
}

class TipAnalysis {
  final String matchForecast;
  final String homeTeamStats;
  final String awayTeamStats;

  TipAnalysis({
    required this.matchForecast,
    required this.homeTeamStats,
    required this.awayTeamStats,
  });

  factory TipAnalysis.empty() {
    return TipAnalysis(
      matchForecast: 'Analysis could not be loaded.',
      homeTeamStats: '',
      awayTeamStats: '',
    );
  }
}
