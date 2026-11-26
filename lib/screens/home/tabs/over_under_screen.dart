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
import '../../../models/over_under_tip.dart';
import '../../../widgets/tip_cards/over_under_card.dart';
import '../../../cache/cache_manager.dart';
import '../../../utils/time_parser.dart';
import '../analysis_bottom_sheet.dart';
import '../../../ads/ad_constants.dart';
import '../../../ads/ad_managers.dart';
import '../../../ads/banner_ad_widget.dart';
import '../../../widgets/error_retry_widget.dart';
import '../../../utils/error_handler.dart';
import '../../../widgets/league_section.dart';
import '../../../services/supabase_tips_service.dart';

class OverUnderTipsScreen extends ConsumerStatefulWidget {
  const OverUnderTipsScreen({super.key});

  @override
  ConsumerState<OverUnderTipsScreen> createState() =>
      _OverUnderTipsScreenState();
}

class _OverUnderTipsScreenState extends ConsumerState<OverUnderTipsScreen> {
  List<OverUnderTip> _allTips = [];
  List<OverUnderTip> _displayedTips = [];
  bool _isLoading = true;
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
      ref.read(analyticsServiceProvider).logScreenView('OverUnderTipsScreen');
    });
    fetchOverUnderTips();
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

  Future<void> fetchOverUnderTips({bool forceRefresh = false}) async {
    try {
      if (forceRefresh) {
        SupabaseTipsService.clearCategoryCache('over-under');
        ref.invalidate(overUnderTipsProvider);
      }
      setState(() {
        _isLoading = true;
        _errorMessage = '';
        _allTips.clear();
        _displayedTips.clear();
        _currentPage = 0;
        _hasMoreTips = true;
      });

      final page = await ref.read(overUnderTipsProvider.future);
      final extractedTips = page.rows.map(_overUnderTipFromRow).toList();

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

  OverUnderTip _overUnderTipFromRow(Map<String, dynamic> row) {
    final rawTime = row['match_time'];
    return OverUnderTip(
      id: row['id']?.toString(),
      category: row['category']?.toString(),
      league: row['league']?.toString() ?? '',
      homeTeam: row['home_team']?.toString() ?? 'Unknown',
      awayTeam: row['away_team']?.toString() ?? 'Unknown',
      time: rawTime is String ? DateTime.tryParse(rawTime) : null,
      prediction: row['prediction']?.toString() ?? '?',
      valueRating: (row['value_rating'] as num?)?.toInt() ?? 0,
      confidence: (row['confidence'] as num?)?.toInt() ?? 0,
      detailUrl: row['detail_url']?.toString() ?? '',
    );
  }

  List<OverUnderTip> _parseOverUnderTips(dom.Document document) {
    final List<OverUnderTip> tips = [];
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

          final prediction =
              match.querySelector('.icontip .spantipresult')?.text.trim() ??
              '?';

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
            OverUnderTip(
              league: currentLeague,
              homeTeam: homeTeam,
              awayTeam: awayTeam,
              time: time,
              prediction: prediction,
              valueRating: valueRating,
              confidence: confidence,
              detailUrl: detailUrl,
            ),
          );
        } catch (e) {
          debugPrint('Error parsing Over/Under match: $e');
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

  @override
  Widget build(BuildContext context) {
    ref.listen(overUnderTipsProvider, (previous, next) {
      next.when(
        data: (page) {
          if (!mounted) return;
          final tips = page.rows.map(_overUnderTipFromRow).toList();
          setState(() {
            _allTips = tips;
            _displayedTips.clear();
            _currentPage = 0;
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

    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => fetchOverUnderTips(forceRefresh: true),
            child: ListView(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                _buildOverUnderTipsList(),
                if (_isLoadingMore) _buildLoadingIndicator(),
                if (_noMoreTips) _buildEndOfListIndicator(),
              ],
            ),
          ),
        ),
        const BannerAdWidget(adUnitId: bannerAdId),
      ],
    );
  }

  Widget _buildOverUnderTipsList() {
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
              'Loading Over/Under Tips',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              'Analyzing goal probabilities...',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    if (_errorMessage.isNotEmpty) {
      return ErrorRetryWidget(
        message: _errorMessage,
        onRetry: fetchOverUnderTips,
      );
    }

    if (_displayedTips.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.rule, size: 48, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              'No Over/Under tips available.',
              style: TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: fetchOverUnderTips,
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

    final Map<String, List<OverUnderTip>> leagueGroups = {};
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
        return OverUnderLeagueSection(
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
