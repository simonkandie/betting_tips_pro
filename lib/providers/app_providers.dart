import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/supabase_tips_service.dart';

final themeProvider = StateProvider<bool>((ref) => false);
final currentTabProvider = StateProvider<int>((ref) => 0);
final consentProvider = StateProvider<bool>((ref) => false);
final ageVerifiedProvider = StateProvider<bool>((ref) => false);

final tipsCategoryProvider = FutureProvider.family<SupabaseTipsPage, String>((
  ref,
  category,
) {
  return SupabaseTipsService.fetchCategory(category, limit: 100);
});

final ggNgTipsProvider = FutureProvider<SupabaseTipsPage>((ref) {
  return SupabaseTipsService.fetchCategory('gg-ng', limit: 100);
});

final overUnderTipsProvider = FutureProvider<SupabaseTipsPage>((ref) {
  return SupabaseTipsService.fetchCategory('over-under', limit: 100);
});

final oneXTwoTipsProvider = FutureProvider<SupabaseTipsPage>((ref) {
  return SupabaseTipsService.fetchCategory('1x2', limit: 100);
});
