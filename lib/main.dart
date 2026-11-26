import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'analytics_service.dart';
import 'config/supabase_config.dart';
import 'providers/app_providers.dart';
import 'ads/ad_managers.dart';
import 'ads/ad_constants.dart';
import 'screens/age_verification_screen.dart';
import 'screens/consent_screen.dart';
import 'screens/gambling_screen.dart';
import 'screens/privacy_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/terms_screen.dart';
import 'screens/home/home_screen.dart';
import 'services/settings_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SupabaseConfig.validate();
  await Supabase.initialize(
    url: SupabaseConfig.projectUrl,
    publishableKey: SupabaseConfig.publishableKey,
  );

  // Initialize Firebase
  await Firebase.initializeApp();

  // Initialize shared preferences
  final prefs = await SharedPreferences.getInstance();
  final consent = prefs.getBool('gdprConsent') ?? false;
  final ageVerified = prefs.getBool('ageVerified') ?? false;

  // Initialize Mobile Ads
  MobileAds.instance.initialize();

  // Create app open ad manager and load ad
  final appOpenAdManager = AppOpenAdManager();
  appOpenAdManager.loadAd();

  runApp(
    ProviderScope(
      overrides: [
        // Initialize providers with shared preferences values
        consentProvider.overrideWithProvider(
          StateProvider<bool>((ref) => consent),
        ),
        ageVerifiedProvider.overrideWithProvider(
          StateProvider<bool>((ref) => ageVerified),
        ),
      ],
      child: MyApp(appOpenAdManager: appOpenAdManager),
    ),
  );
}

class MyApp extends ConsumerWidget {
  final AppOpenAdManager appOpenAdManager;

  const MyApp({super.key, required this.appOpenAdManager});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final darkMode = ref.watch(themeProvider);
    final ageVerified = ref.watch(ageVerifiedProvider);
    // ignore: unused_local_variable
    final settings = SettingsService();

    // Log app start event
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(analyticsServiceProvider).logAppStart();
    });

    // Show age verification if not verified
    if (!ageVerified) {
      return MaterialApp(
        title: 'Betting Tips Pro+',
        theme: _buildLightTheme(),
        darkTheme: _buildDarkTheme(),
        themeMode: darkMode ? ThemeMode.dark : ThemeMode.light,
        home: const AgeVerificationScreen(),
        debugShowCheckedModeBanner: false,
      );
    }

    return MaterialApp(
      title: 'Betting Tips Pro+',
      theme: _buildLightTheme(),
      darkTheme: _buildDarkTheme(),
      themeMode: darkMode ? ThemeMode.dark : ThemeMode.light,
      home: HomeScreen(appOpenAdManager: appOpenAdManager),
      debugShowCheckedModeBanner: false,
    );
  }

  ThemeData _buildLightTheme() {
    return ThemeData(
      primarySwatch: Colors.green,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      useMaterial3: true,
      brightness: Brightness.light,
    );
  }

  ThemeData _buildDarkTheme() {
    return ThemeData.dark().copyWith(
      primaryColor: Colors.green[800],
      colorScheme: ColorScheme.dark(
        primary: Colors.green[800]!,
        secondary: Colors.green[700]!,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.green[900],
        foregroundColor: Colors.white,
      ),
      scaffoldBackgroundColor: Colors.grey[900],
      cardColor: Colors.grey[850],
    );
  }
}

// ================= Home Screen =================
