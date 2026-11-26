import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:html/parser.dart' as parser;
import 'package:html/dom.dart' as dom;
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../providers/app_providers.dart';
import '../../services/supabase_tips_service.dart';
import '../../analytics_service.dart';
import '../../ads/ad_managers.dart';
import '../../ads/banner_ad_widget.dart';
import '../../ads/native_ad_card.dart';
import '../../widgets/league_section.dart';
import '../../widgets/tip_cards/tip_card.dart';
import '../settings_screen.dart';
import 'tabs/tips_screen.dart';
import 'tabs/onex_two_screen.dart';
import 'tabs/over_under_screen.dart';
import 'tabs/gg_ng_screen.dart';
import '../consent_screen.dart';
import '../privacy_screen.dart';
import '../terms_screen.dart';
import '../gambling_screen.dart';
import '../../services/settings_service.dart';

class HomeScreen extends ConsumerStatefulWidget {
  final AppOpenAdManager appOpenAdManager;

  const HomeScreen({super.key, required this.appOpenAdManager});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late TabController _tabController;
  final interstitialAdManager = InterstitialAdManager();
  int _lastAdIndex = -1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(_handleTabChange);
    interstitialAdManager.loadAd();
    _loadInitialTheme();
  }

  Future<void> _loadInitialTheme() async {
    final settings = SettingsService();
    final darkMode = await settings.getDarkMode();
    ref.read(themeProvider.notifier).state = darkMode;
  }

  void _handleTabChange() {
    if (!_tabController.indexIsChanging) {
      final currentIndex = _tabController.index;
      ref.read(currentTabProvider.notifier).state = currentIndex;

      // Log tab change event
      ref
          .read(analyticsServiceProvider)
          .logTipCategoryView(_getTabName(currentIndex));

      _maybeShowInterstitialAd();
    }
  }

  void _maybeShowInterstitialAd() {
    final currentIndex = _tabController.index;
    if (currentIndex != _lastAdIndex) {
      _lastAdIndex = currentIndex;
      interstitialAdManager.showAd(ref);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    ref.read(analyticsServiceProvider).logAppStart();

    if (state == AppLifecycleState.resumed) {
      widget.appOpenAdManager.showAdIfAvailable(ref);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _tabController.dispose();
    interstitialAdManager.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: _buildDrawer(context),
      appBar: AppBar(
        title: const Text('Premium Betting Tips'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.read(analyticsServiceProvider).logButtonTap('refresh_tips');
              _refreshCurrentTab(context);
            },
            tooltip: 'Refresh tips',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          labelStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
          unselectedLabelStyle: const TextStyle(fontSize: 15),
          indicatorWeight: 3,
          indicatorSize: TabBarIndicatorSize.tab,
          tabs: const [
            Tab(text: 'Tips'),
            Tab(text: '1X2'),
            Tab(text: 'Over/Under'),
            Tab(text: 'GG/NG'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        physics: const ClampingScrollPhysics(),
        children: const [
          TipsScreen(),
          OneXTwoTipsScreen(),
          OverUnderTipsScreen(),
          GgNgTipsScreen(),
        ],
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final consentGiven = ref.watch(consentProvider);

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [Colors.green[900]!, Colors.green[700]!]
                    : [Colors.green[700]!, Colors.green[500]!],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Betting Tips Pro+',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Premium Predictions & Analysis',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.tips_and_updates, color: Colors.green),
            title: const Text('Premium Tips'),
            onTap: () {
              ref.read(analyticsServiceProvider).logButtonTap('premium_tips');
              Navigator.pop(context);
              _tabController.animateTo(0);
            },
          ),
          // ListTile(
          //   leading: const Icon(Icons.star, color: Colors.amber),
          //   title: const Text('Special VIP'),
          //   onTap: () {
          //     ref.read(analyticsServiceProvider).logButtonTap('vip_section');
          //     Navigator.pop(context);
          //     Navigator.push(
          //       context,
          //       MaterialPageRoute(builder: (context) => const VipScreen()),
          //     );
          //   },
          // ),
          ListTile(
            leading: const Icon(Icons.settings, color: Colors.blueGrey),
            title: const Text('Settings'),
            onTap: () {
              ref.read(analyticsServiceProvider).logButtonTap('settings');
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip, color: Colors.blue),
            title: const Text('Privacy Settings'),
            onTap: () {
              ref
                  .read(analyticsServiceProvider)
                  .logButtonTap('privacy_settings');
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ConsentScreen()),
              );
            },
          ),
          ListTile(
            leading: Icon(
              consentGiven ? Icons.privacy_tip : Icons.privacy_tip_outlined,
              color: consentGiven ? Colors.green : Colors.grey,
            ),
            title: Text(
              'Consent Status',
              style: TextStyle(
                color: consentGiven ? Colors.green : Colors.grey,
              ),
            ),
            subtitle: Text(
              consentGiven ? 'Consent Given' : 'No Consent',
              style: TextStyle(
                color: consentGiven ? Colors.green : Colors.grey,
              ),
            ),
            onTap: () {
              ref.read(analyticsServiceProvider).logButtonTap('consent_status');
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ConsentScreen()),
              );
            },
          ),
          // Legal sections
          ListTile(
            leading: const Icon(Icons.policy),
            title: const Text('Privacy Policy'),
            onTap: () {
              ref.read(analyticsServiceProvider).logButtonTap('privacy_policy');
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const PrivacyPolicyScreen(),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.description),
            title: const Text('Terms & Conditions'),
            onTap: () {
              ref
                  .read(analyticsServiceProvider)
                  .logButtonTap('terms_conditions');
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const TermsScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.warning, color: Colors.orange),
            title: const Text('Responsible Gambling'),
            onTap: () {
              ref
                  .read(analyticsServiceProvider)
                  .logButtonTap('responsible_gambling');
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ResponsibleGamblingScreen(),
                ),
              );
            },
          ),
          // const Divider(),
          // ListTile(
          //   leading: const Icon(Icons.share, color: Colors.blue),
          //   title: const Text('Share App'),
          //   onTap: () {
          //     ref.read(analyticsServiceProvider).logButtonTap('share_app');
          //     _shareApp(context);
          //   },
          // ),
          ListTile(
            leading: const Icon(Icons.star_rate, color: Colors.amber),
            title: const Text('Rate Us'),
            onTap: () {
              ref.read(analyticsServiceProvider).logButtonTap('rate_app');
              _rateApp(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.support_agent, color: Colors.blue),
            title: const Text('Support'),
            onTap: () {
              ref.read(analyticsServiceProvider).logButtonTap('support');
              _showSupportDialog(context);
            },
          ),
        ],
      ),
    );
  }

  void _showSupportDialog(BuildContext context) {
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
                  .logButtonTap('contact_support');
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

  void _refreshCurrentTab(BuildContext context) {
    final currentIndex = ref.read(currentTabProvider);
    final category = switch (currentIndex) {
      1 => '1x2',
      2 => 'over-under',
      3 => 'gg-ng',
      _ => '1x2',
    };
    SupabaseTipsService.clearCategoryCache(category);
    switch (category) {
      case 'gg-ng':
        ref.invalidate(ggNgTipsProvider);
        break;
      case 'over-under':
        ref.invalidate(overUnderTipsProvider);
        break;
      default:
        ref.invalidate(oneXTwoTipsProvider);
        break;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Refreshing ${_getTabName(currentIndex)} tips...'),
      ),
    );
  }

  String _getTabName(int index) {
    switch (index) {
      case 0:
        return 'Premium';
      case 1:
        return '1X2';
      case 2:
        return 'Over/Under';
      case 3:
        return 'GG/NG';
      default:
        return '';
    }
  }

  // void _shareApp(BuildContext context) {
  //   Share.share(
  //     'Check out Betting Tips Pro+ - the best app for premium betting predictions! '
  //     'Download now: https://bettingtips.today/app',
  //   );
  // }

  void _rateApp(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rate Us'),
        content: const Text(
          'We appreciate your feedback! Please rate our app on the store.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Later'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              launchUrl(
                Uri.parse(
                  'https://play.google.com/store/apps/details?id=com.samkanltd.bettingtips_pro',
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text(
              'Rate Now',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

// ================= Settings Screen =================
