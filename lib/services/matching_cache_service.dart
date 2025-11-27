// lib/services/matching_cache_service.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:discere_tutoring_app/services/matching_service.dart';

class MatchingCacheService {
  static const String _cacheCriteriaKey = "cached_filter_criteria";
  static const String _cacheResultsKey = "cached_search_results";

  /// Save criteria + results
  static Future<void> saveCache(
      FilterCriteria criteria, List<MatchResult> results) async {
    final prefs = await SharedPreferences.getInstance();

    // Convert criteria to JSON
    final criteriaJson = jsonEncode({
      "courses": criteria.courses,
      "localAreas": criteria.localAreas,
      "sessionStatus": criteria.sessionStatus,
      "teachingMode": criteria.teachingMode,
      "sessionType": criteria.sessionType,
    });

    // Convert results to JSON
    final resultsJson = jsonEncode(results.map((r) {
      return {
        "tutorId": r.tutor.id,
        "score": r.score,
      };
    }).toList());

    await prefs.setString(_cacheCriteriaKey, criteriaJson);
    await prefs.setString(_cacheResultsKey, resultsJson);
  }

  /// Load cached criteria + results
  static Future<Map<String, dynamic>?> loadCache() async {
    final prefs = await SharedPreferences.getInstance();

    final criteriaJson = prefs.getString(_cacheCriteriaKey);
    final resultsJson = prefs.getString(_cacheResultsKey);

    if (criteriaJson == null || resultsJson == null) return null;

    return {
      "criteria": jsonDecode(criteriaJson),
      "results": jsonDecode(resultsJson),
    };
  }

  /// Clear cache
  static Future<void> clearCache() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cacheCriteriaKey);
    await prefs.remove(_cacheResultsKey);
  }
}
