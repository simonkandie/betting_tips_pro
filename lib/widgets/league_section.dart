import 'package:flutter/material.dart';
import '../models/betting_tip.dart';
import '../models/onex_two_tip.dart';
import '../models/over_under_tip.dart';
import '../models/gg_ng_tip.dart';
import '../ads/ad_constants.dart';
import '../ads/native_ad_card.dart';
import 'tip_cards/tip_card.dart';
import 'tip_cards/onex_two_card.dart';
import 'tip_cards/over_under_card.dart';
import 'tip_cards/gg_ng_card.dart';

class LeagueSection extends StatefulWidget {
  final String league;
  final List<BettingTip> tips;
  final Function(BettingTip) onTipTap;

  const LeagueSection({
    super.key,
    required this.league,
    required this.tips,
    required this.onTipTap,
  });

  @override
  State<LeagueSection> createState() => _LeagueSectionState();
}

class _LeagueSectionState extends State<LeagueSection> {
  bool _isExpanded = true;
  int _adCounter = 0;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          ListTile(
            title: Text(
              widget.league,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Colors.green,
              ),
            ),
            trailing: Icon(
              _isExpanded ? Icons.expand_less : Icons.expand_more,
              color: Colors.green,
            ),
            onTap: () => setState(() => _isExpanded = !_isExpanded),
          ),
          if (_isExpanded) ...[
            const Divider(height: 1),
            ...widget.tips.asMap().entries.map((entry) {
              final index = entry.key;
              final tip = entry.value;

              // Show native ad every 10th tip
              if (index > 0 && index % 10 == 0) {
                return Column(
                  children: [
                    const NativeAdCard(adUnitId: nativeAdId),
                    TipCard(tip: tip, onTap: () => widget.onTipTap(tip)),
                  ],
                );
              }

              return TipCard(tip: tip, onTap: () => widget.onTipTap(tip));
            }),
          ],
        ],
      ),
    );
  }
}

class OneXTwoLeagueSection extends StatefulWidget {
  final String league;
  final List<OneXTwoTip> tips;
  final Function(OneXTwoTip) onTipTap;

  const OneXTwoLeagueSection({
    super.key,
    required this.league,
    required this.tips,
    required this.onTipTap,
  });

  @override
  State<OneXTwoLeagueSection> createState() => _OneXTwoLeagueSectionState();
}

class _OneXTwoLeagueSectionState extends State<OneXTwoLeagueSection> {
  bool _isExpanded = true;
  int _adCounter = 0;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      elevation: 1,
      color: Theme.of(context).cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          ListTile(
            title: Text(
              widget.league,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Colors.green,
              ),
            ),
            trailing: Icon(
              _isExpanded ? Icons.expand_less : Icons.expand_more,
              color: Colors.green,
            ),
            onTap: () => setState(() => _isExpanded = !_isExpanded),
          ),
          if (_isExpanded) ...[
            const Divider(height: 1),
            ...widget.tips.asMap().entries.map((entry) {
              final index = entry.key;
              final tip = entry.value;

              // Show native ad every 10th tip
              if (index > 0 && index % 10 == 0) {
                return Column(
                  children: [
                    const NativeAdCard(adUnitId: nativeAdId),
                    OneXTwoTipCard(tip: tip, onTap: () => widget.onTipTap(tip)),
                  ],
                );
              }

              return OneXTwoTipCard(
                tip: tip,
                onTap: () => widget.onTipTap(tip),
              );
            }),
          ],
        ],
      ),
    );
  }
}

class OverUnderLeagueSection extends StatefulWidget {
  final String league;
  final List<OverUnderTip> tips;
  final Function(OverUnderTip) onTipTap;

  const OverUnderLeagueSection({
    super.key,
    required this.league,
    required this.tips,
    required this.onTipTap,
  });

  @override
  State<OverUnderLeagueSection> createState() => _OverUnderLeagueSectionState();
}

class _OverUnderLeagueSectionState extends State<OverUnderLeagueSection> {
  bool _isExpanded = true;
  int _adCounter = 0;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      elevation: 1,
      color: Theme.of(context).cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          ListTile(
            title: Text(
              widget.league,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Colors.green,
              ),
            ),
            trailing: Icon(
              _isExpanded ? Icons.expand_less : Icons.expand_more,
              color: Colors.green,
            ),
            onTap: () => setState(() => _isExpanded = !_isExpanded),
          ),
          if (_isExpanded) ...[
            const Divider(height: 1),
            ...widget.tips.asMap().entries.map((entry) {
              final index = entry.key;
              final tip = entry.value;

              // Show native ad every 10th tip
              if (index > 0 && index % 10 == 0) {
                return Column(
                  children: [
                    const NativeAdCard(adUnitId: nativeAdId),
                    OverUnderTipCard(
                      tip: tip,
                      onTap: () => widget.onTipTap(tip),
                    ),
                  ],
                );
              }

              return OverUnderTipCard(
                tip: tip,
                onTap: () => widget.onTipTap(tip),
              );
            }),
          ],
        ],
      ),
    );
  }
}

class GgNgLeagueSection extends StatefulWidget {
  final String league;
  final List<GgNgTip> tips;
  final Function(GgNgTip) onTipTap;

  const GgNgLeagueSection({
    super.key,
    required this.league,
    required this.tips,
    required this.onTipTap,
  });

  @override
  @override
  State<GgNgLeagueSection> createState() => _GgNgLeagueSectionState();
}

class _GgNgLeagueSectionState extends State<GgNgLeagueSection> {
  bool _isExpanded = true;
  int _adCounter = 0;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      elevation: 1,
      color: Theme.of(context).cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          ListTile(
            title: Text(
              widget.league,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Colors.green,
              ),
            ),
            trailing: Icon(
              _isExpanded ? Icons.expand_less : Icons.expand_more,
              color: Colors.green,
            ),
            onTap: () => setState(() => _isExpanded = !_isExpanded),
          ),
          if (_isExpanded) ...[
            const Divider(height: 1),
            ...widget.tips.asMap().entries.map((entry) {
              final index = entry.key;
              final tip = entry.value;

              // Show native ad every 10th tip
              if (index > 0 && index % 10 == 0) {
                return Column(
                  children: [
                    const NativeAdCard(adUnitId: nativeAdId),
                    GgNgTipCard(tip: tip, onTap: () => widget.onTipTap(tip)),
                  ],
                );
              }

              return GgNgTipCard(tip: tip, onTap: () => widget.onTipTap(tip));
            }),
          ],
        ],
      ),
    );
  }
}
