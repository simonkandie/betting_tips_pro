import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseTipsPage {
  final List<Map<String, dynamic>> rows;
  final int total;
  final int offset;
  final int limit;

  const SupabaseTipsPage({
    required this.rows,
    required this.total,
    required this.offset,
    required this.limit,
  });

  bool get hasMore => offset + rows.length < total;
}

class SupabaseTipsService {
  SupabaseTipsService._();

  static SupabaseClient get _client => Supabase.instance.client;
  static const Duration cacheDuration = Duration(minutes: 5);
  static final Map<String, _CachedTipsPage> _cache = {};

  static Future<SupabaseTipsPage> fetchCategory(
    String category, {
    int limit = 100,
    int offset = 0,
    bool upcomingOnly = false,
    bool forceRefresh = false,
  }) async {
    if (!const {'gg-ng', 'over-under', '1x2'}.contains(category)) {
      throw ArgumentError.value(category, 'category');
    }
    if (limit < 1 || offset < 0) {
      throw ArgumentError('limit must be positive and offset non-negative');
    }

    final key = '$category:$offset:$limit:$upcomingOnly';
    final cached = _cache[key];
    if (!forceRefresh &&
        cached != null &&
        DateTime.now().difference(cached.createdAt) < cacheDuration) {
      return cached.page;
    }

    try {
      var query = _client.from('tips').select('*').eq('category', category);

      if (upcomingOnly) {
        query = query.gte(
          'match_time',
          DateTime.now().toUtc().toIso8601String(),
        );
      }

      final response = await query
          .order('match_time', ascending: true)
          .range(offset, offset + limit - 1)
          .count(CountOption.exact);

      final rows = List<Map<String, dynamic>>.from(response.data);
      final page = SupabaseTipsPage(
        rows: rows,
        total: response.count,
        offset: offset,
        limit: limit,
      );

      _cache[key] = _CachedTipsPage(page, DateTime.now());
      return page;
    } on PostgrestException catch (error) {
      throw SupabaseTipsException(
        'Unable to load $category predictions: ${error.message}',
      );
    } catch (error) {
      throw SupabaseTipsException(
        'Unable to load $category predictions: $error',
      );
    }
  }

  static Future<List<Map<String, dynamic>>> fetchCategoryRows(
    String category, {
    int limit = 100,
    int offset = 0,
    bool upcomingOnly = false,
    bool forceRefresh = false,
  }) async {
    final page = await fetchCategory(
      category,
      limit: limit,
      offset: offset,
      upcomingOnly: upcomingOnly,
      forceRefresh: forceRefresh,
    );
    return page.rows;
  }

  static void clearCache() => _cache.clear();

  static void clearCategoryCache(String category) {
    _cache.removeWhere((key, _) => key.startsWith('$category:'));
  }
}

class SupabaseTipsException implements Exception {
  final String message;

  const SupabaseTipsException(this.message);

  @override
  String toString() => message;
}

class _CachedTipsPage {
  final SupabaseTipsPage page;
  final DateTime createdAt;

  const _CachedTipsPage(this.page, this.createdAt);
}
