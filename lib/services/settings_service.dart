import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  static const _darkModeKey = 'darkModeEnabled';
  static const _consentKey = 'gdprConsent';
  static const _ageVerifiedKey = 'ageVerified';

  Future<bool> getDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_darkModeKey) ?? false;
  }

  Future<void> saveDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkModeKey, value);
  }

  Future<bool> getConsentStatus() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_consentKey) ?? false;
  }

  Future<void> saveConsentStatus(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_consentKey, value);
  }

  Future<bool> getAgeVerified() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_ageVerifiedKey) ?? false;
  }

  Future<void> saveAgeVerified(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_ageVerifiedKey, value);
  }
}

// ================= GDPR Consent Screen (Updated) =================
