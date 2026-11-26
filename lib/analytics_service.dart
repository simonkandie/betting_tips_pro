import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'providers/app_providers.dart';

final firebaseAnalyticsProvider = Provider<FirebaseAnalytics>(
  (ref) => FirebaseAnalytics.instance,
);

final analyticsServiceProvider = Provider<AnalyticsService>((ref) {
  final analytics = ref.watch(firebaseAnalyticsProvider);
  return AnalyticsService(analytics, ref.watch(consentProvider));
});

class AnalyticsService {
  final FirebaseAnalytics _analytics;
  final bool _consentGiven;

  AnalyticsService(this._analytics, this._consentGiven);

  Future<void> _logEvent(String name, [Map<String, Object>? params]) async {
    if (!_consentGiven) return;
    await _analytics.logEvent(name: name, parameters: params);
    debugPrint('🔥 Analytics Event: $name - ${params?.toString()}');
  }

  Future<void> logScreenView(String screenName) async {
    await _logEvent('screen_view', {'screen_name': screenName});
  }

  Future<void> logButtonTap(String buttonName) async {
    await _logEvent('button_tap', {'button_name': buttonName});
  }

  Future<void> logAdEvent(String adType, String eventType) async {
    await _logEvent('ad_event', {
      'ad_type': adType,
      'event_type': eventType,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  Future<void> logTipCategoryView(String category) async {
    await _logEvent('tip_category_view', {'category': category});
  }

  Future<void> logTipDetailView(String homeTeam, String awayTeam) async {
    await _logEvent('tip_detail_view', {
      'home_team': homeTeam,
      'away_team': awayTeam,
    });
  }

  Future<void> logConsentUpdate(bool status) async {
    await _logEvent('consent_update', {'status': status.toString()});
  }

  Future<void> logAgeVerification() async {
    await _logEvent('age_verified');
  }

  Future<void> logThemeChange(bool darkMode) async {
    await _logEvent('theme_change', {'dark_mode': darkMode.toString()});
  }

  Future<void> logAppStart() async {
    await _logEvent('app_start');
  }
}
