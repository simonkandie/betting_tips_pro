import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../analytics_service.dart';
import 'ad_constants.dart';

class AppOpenAdManager {
  AppOpenAd? _appOpenAd;
  bool _isShowingAd = false;
  bool _isAdLoaded = false;
  DateTime? _lastShownTime;
  DateTime? _lastInterstitialTime;

  void loadAd() {
    AppOpenAd.load(
      adUnitId: appOpenAdId,
      request: const AdRequest(),
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) {
          _appOpenAd = ad;
          _isAdLoaded = true;
        },
        onAdFailedToLoad: (error) {
          debugPrint('App Open ad failed to load: $error');
          _isAdLoaded = false;
          Timer(const Duration(minutes: 1), loadAd);
        },
      ),
    );
  }

  void showAdIfAvailable(WidgetRef ref) {
    if (!_isAdLoaded || _appOpenAd == null || _isShowingAd) return;
    final now = DateTime.now();
    if (_lastShownTime != null &&
        now.difference(_lastShownTime!) < const Duration(minutes: 2)) {
      return;
    }
    if (_lastInterstitialTime != null &&
        now.difference(_lastInterstitialTime!) < const Duration(minutes: 1)) {
      return;
    }

    ref.read(analyticsServiceProvider).logAdEvent('app_open', 'shown');

    _appOpenAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (ad) {
        _isShowingAd = true;
        _lastShownTime = DateTime.now();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _appOpenAd = null;
        _isShowingAd = false;
        loadAd();
      },
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _appOpenAd = null;
        _isShowingAd = false;
        loadAd();
      },
    );

    _appOpenAd!.show();
  }

  void notifyInterstitialShown() {
    _lastInterstitialTime = DateTime.now();
  }
}

class InterstitialAdManager {
  InterstitialAd? _interstitialAd;
  bool _isAdLoaded = false;

  bool get isAdLoaded => _isAdLoaded;

  Future<void> loadAd() async {
    await InterstitialAd.load(
      adUnitId: interstitialAdId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _isAdLoaded = true;
        },
        onAdFailedToLoad: (error) {
          debugPrint('Interstitial ad failed to load: $error');
          _isAdLoaded = false;
          Timer(const Duration(minutes: 1), loadAd);
        },
      ),
    );
  }

  void showAd(WidgetRef ref, {VoidCallback? onAdClosed}) {
    if (!_isAdLoaded || _interstitialAd == null) return;

    ref.read(analyticsServiceProvider).logAdEvent('interstitial', 'shown');

    _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _interstitialAd = null;
        _isAdLoaded = false;
        loadAd();
        onAdClosed?.call();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _interstitialAd = null;
        _isAdLoaded = false;
        loadAd();
      },
    );

    _interstitialAd!.show();
  }

  void dispose() {
    _interstitialAd?.dispose();
  }
}

// ================= Native Ad Card Widget =================

final interstitialAdManagerProvider = Provider<InterstitialAdManager>(
  (ref) => InterstitialAdManager(),
);
