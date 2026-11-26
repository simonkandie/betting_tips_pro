import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:html/parser.dart' as parser;
import 'package:html/dom.dart' as dom;
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../providers/app_providers.dart';
import '../../../analytics_service.dart';
import '../../../models/betting_tip.dart';
import '../../../cache/cache_manager.dart';
import '../../../utils/helpers.dart';
import '../../../utils/time_parser.dart';
import '../../../widgets/league_section.dart';
import '../../../widgets/tip_cards/tip_card.dart';
import '../analysis_bottom_sheet.dart';
import '../../../ads/ad_constants.dart';
import '../../../ads/ad_managers.dart';
import '../../../ads/banner_ad_widget.dart';
import '../../../widgets/error_retry_widget.dart';
import '../../../utils/error_handler.dart';
import '../../../widgets/league_section.dart';
import '../../../services/supabase_tips_service.dart';

class TipsScreen extends ConsumerStatefulWidget {
  const TipsScreen({super.key});

  @override
  ConsumerState<TipsScreen> createState() => _TipsScreenState();
}

class _TipsScreenState extends ConsumerState<TipsScreen> {
  List<BettingTip> _allTips = [];
  List<BettingTip> _displayedTips = [];
  bool _isLoading = true;
  bool _isAnalyzing = false;
  String _errorMessage = '';
  int _currentPage = 0;
  final int _tipsPerPage = 10;
  bool _hasMoreTips = true;
  final ScrollController _scrollController = ScrollController();
  final interstitialAdManager = InterstitialAdManager();
  int _adCounter = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(analyticsServiceProvider).logScreenView('TipsScreen');
    });
    fetchTips();
    _scrollController.addListener(_scrollListener);
    interstitialAdManager.loadAd();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollListener() {
    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent) {
      _loadMoreTips();
    }
  }

  Future<void> fetchTips({bool forceRefresh = false}) async {
    try {
      if (forceRefresh) {
        SupabaseTipsService.clearCategoryCache('1x2');
        ref.invalidate(oneXTwoTipsProvider);
      }
      setState(() {
        _isLoading = true;
        _errorMessage = '';
        _allTips.clear();
        _displayedTips.clear();
        _currentPage = 0;
        _hasMoreTips = true;
      });

      final page = await ref.read(oneXTwoTipsProvider.future);
      final extractedTips = page.rows.map(_bettingTipFromRow).toList();

      if (mounted) {
        setState(() {
          _allTips = extractedTips;
          _loadMoreTips();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = ErrorHandler.getErrorMessage(e);
        });
      }
    }
  }

  BettingTip _bettingTipFromRow(Map<String, dynamic> row) {
    final rawTime = row['match_time'];
    return BettingTip(
      id: row['id']?.toString(),
      category: row['category']?.toString(),
      league: row['league']?.toString() ?? '',
      homeTeam: row['home_team']?.toString() ?? 'Unknown',
      awayTeam: row['away_team']?.toString() ?? 'Unknown',
      time: rawTime is String ? DateTime.tryParse(rawTime) : null,
      valueRating: (row['value_rating'] as num?)?.toInt() ?? 0,
      confidence: (row['confidence'] as num?)?.toInt() ?? 0,
      detailUrl: row['detail_url']?.toString() ?? '',
    );
  }

  List<BettingTip> _parseTips(dom.Document document) {
    final List<BettingTip> tips = [];
    String currentLeague = '';

    final tipItems = document.querySelectorAll('ul#myUL > li');

    for (var item in tipItems) {
      final leagueDiv = item.querySelector('div.divleague');
      if (leagueDiv != null) {
        currentLeague =
            leagueDiv.querySelector('span.leagueslinks')?.text.trim() ?? '';
      }

      final matches = item.querySelectorAll('div.fullgame');
      for (var match in matches) {
        try {
          final homeTeam =
              match.querySelector('.dividehome .teamtip')?.text.trim() ??
              'Unknown';
          final awayTeam =
              match.querySelector('.divideaway .teamtip')?.text.trim() ??
              'Unknown';

          final time = parseMatchTime(match);

          final tipText = match.querySelector('span.gameexplain')?.text ?? '';

          int valueRating = 0;
          final valueRatingMatch = RegExp(
            r'value rating (\d) stars?',
          ).firstMatch(tipText);
          if (valueRatingMatch != null) {
            valueRating = int.tryParse(valueRatingMatch.group(1)!) ?? 0;
          }

          int confidence = 0;
          final confidenceMatch = RegExp(
            r'confidence (?:of )?(\d+)%',
          ).firstMatch(tipText);
          if (confidenceMatch != null) {
            confidence = int.tryParse(confidenceMatch.group(1)!) ?? 0;
          }

          final detailUrl =
              match.querySelector('a[itemprop="url"]')?.attributes['href'] ??
              '';

          tips.add(
            BettingTip(
              league: currentLeague,
              homeTeam: homeTeam,
              awayTeam: awayTeam,
              time: time,
              valueRating: valueRating,
              confidence: confidence,
              detailUrl: detailUrl,
            ),
          );
        } catch (e) {
          debugPrint('Error parsing match: $e');
        }
      }
    }
    return tips;
  }

  void _loadMoreTips() {
    if (!_hasMoreTips) return;

    final startIndex = _currentPage * _tipsPerPage;
    if (startIndex >= _allTips.length) {
      setState(() {
        _hasMoreTips = false;
      });
      return;
    }

    final endIndex = startIndex + _tipsPerPage;
    final newTips = _allTips.sublist(
      startIndex,
      endIndex < _allTips.length ? endIndex : _allTips.length,
    );

    setState(() {
      _displayedTips.addAll(newTips);
      _currentPage++;
      _hasMoreTips = endIndex < _allTips.length;
    });
  }

  Future<void> _fetchAllTipAnalysis() async {
    if (_displayedTips.isEmpty) return;

    setState(() {
      _isAnalyzing = true;
    });

    for (int i = 0; i < _displayedTips.length; i++) {
      try {
        await _fetchSingleTipAnalysis(_displayedTips[i]);
      } catch (e) {
        debugPrint(
          'Error fetching analysis for ${_displayedTips[i].homeTeam} vs ${_displayedTips[i].awayTeam}: $e',
        );
      }
      if (!mounted) return;
      await Future.delayed(const Duration(milliseconds: 300));
    }

    if (mounted) {
      setState(() {
        _isAnalyzing = false;
      });
    }
  }

  Future<void> _fetchSingleTipAnalysis(BettingTip tip) async {
    if (tip.analysis != null) return;

    String url = tip.detailUrl;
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
      final analysis = _parseTipAnalysis(document);
      if (mounted) {
        setState(() {
          tip.analysis = analysis;
        });
      }
    } else {
      if (mounted) {
        setState(() {
          tip.analysis = TipAnalysis.empty();
        });
      }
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
    ref.listen(oneXTwoTipsProvider, (previous, next) {
      next.when(
        data: (page) {
          if (!mounted) return;
          final tips = page.rows.map(_bettingTipFromRow).toList();
          setState(() {
            _allTips = tips;
            _displayedTips.clear();
            _displayedTips.addAll(tips.take(_tipsPerPage));
            _currentPage = 1;
            _hasMoreTips = tips.length > _tipsPerPage;
            _isLoading = false;
            _errorMessage = '';
          });
        },
        loading: () {
          if (mounted) setState(() => _isLoading = true);
        },
        error: (error, _) {
          if (!mounted) return;
          setState(() {
            _isLoading = false;
            _errorMessage = ErrorHandler.getErrorMessage(error);
          });
        },
      );
    });

    return RefreshIndicator(
      onRefresh: () => fetchTips(forceRefresh: true),
      child: Column(
        children: [
          if (_isAnalyzing) _buildAnalysisIndicator(),
          Expanded(
            child: ListView(
              controller: _scrollController,
              physics: const ClampingScrollPhysics(),
              children: [
                _buildTipsList(),
                if (_isLoadingMore) _buildLoadingIndicator(),
                if (_noMoreTips) _buildEndOfListIndicator(),
                const SizedBox(height: 8),
                const BannerAdWidget(adUnitId: bannerAdId),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalysisIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      color: Colors.green.shade50,
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          SizedBox(width: 8),
          Text(
            'Analyzing matches...',
            style: TextStyle(color: Colors.green, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildTipsList() {
    if (_isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 50),
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
              strokeWidth: 5,
            ),
            const SizedBox(height: 20),
            const Text(
              'Analyzing Premium Tips',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              'Fetching the latest betting insights...',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    if (_errorMessage.isNotEmpty) {
      return ErrorRetryWidget(message: _errorMessage, onRetry: fetchTips);
    }

    if (_displayedTips.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.sports_soccer, size: 48, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              'No premium tips available today',
              style: TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: fetchTips,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
              child: const Text('Check Again'),
            ),
          ],
        ),
      );
    }

    final Map<String, List<BettingTip>> leagueGroups = {};
    for (final tip in _displayedTips) {
      final league = tip.league.isNotEmpty ? tip.league : 'Other';
      if (!leagueGroups.containsKey(league)) {
        leagueGroups[league] = [];
      }
      leagueGroups[league]!.add(tip);
    }

    final sortedLeagues = leagueGroups.keys.toList()..sort();

    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: sortedLeagues.length,
      itemBuilder: (context, index) {
        final league = sortedLeagues[index];
        final leagueTips = leagueGroups[league]!;
        return LeagueSection(
          league: league,
          tips: leagueTips,
          onTipTap: (tip) => _showTipAnalysisDialog(
            context,
            '${tip.homeTeam} vs ${tip.awayTeam}',
            tip.detailUrl,
            interstitialAdManager,
            ref,
          ),
        );
      },
    );
  }

  void _showTipAnalysisDialog(
    BuildContext context,
    String title,
    String detailUrl,
    InterstitialAdManager adManager,
    WidgetRef ref,
  ) {
    adManager.showAd(
      ref,
      onAdClosed: () {
        showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (_) =>
              AnalysisBottomSheet(title: title, detailUrl: detailUrl),
        );
      },
    );

    if (adManager.isAdLoaded == false) {
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => AnalysisBottomSheet(title: title, detailUrl: detailUrl),
      );
    }
  }

  bool get _isLoadingMore =>
      _hasMoreTips && !_isLoading && _displayedTips.isNotEmpty;

  bool get _noMoreTips => !_hasMoreTips && _displayedTips.isNotEmpty;

  Widget _buildLoadingIndicator() {
    return const Padding(
      padding: EdgeInsets.all(16),
      child: Center(child: CircularProgressIndicator()),
    );
  }

  Widget _buildEndOfListIndicator() {
    return const Padding(
      padding: EdgeInsets.all(16),
      child: Center(
        child: Text(
          'No more tips available',
          style: TextStyle(color: Colors.grey),
        ),
      ),
    );
  }
}
