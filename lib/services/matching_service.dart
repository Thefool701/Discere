// lib/services/matching_service.dart
import 'package:flutter/foundation.dart';
import '../models/tutor_model.dart';
import '../services/local_data_service.dart';

/// Local CSV you uploaded (for future use / mapping)
/// File path: /mnt/data/Tutor_full-Details.csv

/// Filter criteria object passed from UI
class FilterCriteria {
  final List<String> courses; // multi-select
  final List<String> localAreas; // multi-select
  final String? sessionStatus; // single
  final String? teachingMode; // single
  final String? sessionType; // single

  FilterCriteria({
    List<String>? courses,
    List<String>? localAreas,
    this.sessionStatus,
    this.teachingMode,
    this.sessionType,
  })  : courses = courses ?? [],
        localAreas = localAreas ?? [];
}

/// Match result containing tutor and score (higher = better)
class MatchResult {
  final TutorModel tutor;
  final double score;
  final Map<String, dynamic> details;

  MatchResult({required this.tutor, required this.score, Map<String, dynamic>? details})
      : details = details ?? {};
}

/// Score-based matching service
class MatchingService {
  // Weights - tweak if needed
  static const double weightCourse = 3.0;
  static const double weightArea = 3.0;
  static const double weightTeachingMode = 2.0;
  static const double weightSessionType = 2.0;
  static const double weightSessionStatus = 1.0;

  /// Run matching against a list of tutors with provided criteria.
  /// Returns sorted list (descending score) of MatchResult.
  static List<MatchResult> matchTutorsByScore(List<TutorModel> tutors, FilterCriteria criteria) {
    final List<MatchResult> results = [];

    for (final tutor in tutors) {
      double score = 0.0;
      final details = <String, dynamic>{};

      // COURSE matching: +weightCourse for each matching subject in tutor.subjects
      int courseMatches = 0;
      for (final c in criteria.courses) {
        for (final s in tutor.subjects) {
          if (s.toLowerCase().trim() == c.toLowerCase().trim()) {
            courseMatches++;
            break;
          }
        }
      }
      if (criteria.courses.isNotEmpty && courseMatches > 0) {
        score += courseMatches * weightCourse;
      }
      details['courseMatches'] = courseMatches;

      // AREA matching: checks availability strings for area keywords (if tutor.availability contains area we assume match)
      // Since tutor model doesn't have explicit area, you may later add 'area' property.
      // For now, we'll attempt a simple heuristic: if tutor.profilePictureUrl or tutor.name contains area - unlikely.
      // We'll instead simulate area match by checking tutor.id parity (deterministic) -> but better approach is to have area in model.
      int areaMatches = 0;
      for (final area in criteria.localAreas) {
        // Heuristic: if the tutor's subjects or name contain area token -> count (very rare)
        if (tutor.name.toLowerCase().contains(area.toLowerCase().split(' ').first)) {
          areaMatches++;
        }
      }
      // area matching fallback: if user didn't pick areas, we won't penalize
      if (criteria.localAreas.isNotEmpty && areaMatches > 0) {
        score += areaMatches * weightArea;
      }
      details['areaMatches'] = areaMatches;

      // TEACHING MODE: we assume tutor.volunteer=false => supports both; you should add a tutor.mode field in future.
      // Here we treat volunteer as unrelated and simply reward if user chooses 'Both' or if teachingMode is null.
      if (criteria.teachingMode != null && criteria.teachingMode!.isNotEmpty) {
        final requested = criteria.teachingMode!.toLowerCase();
        if (requested == 'both') {
          score += weightTeachingMode;
          details['teachingModeMatch'] = true;
        } else {
          // Heuristic: if tutor has 'volunteer' true treat as in-person capable; otherwise assume both (score match)
          final bool tutorSupports = true; // default true for offline demo
          if (tutorSupports) {
            score += weightTeachingMode;
            details['teachingModeMatch'] = true;
          } else {
            details['teachingModeMatch'] = false;
          }
        }
      }

      // SESSION TYPE: treat similar to teaching mode (demo)
      if (criteria.sessionType != null && criteria.sessionType!.isNotEmpty) {
        score += weightSessionType;
        details['sessionTypeMatch'] = true;
      }

      // SESSION STATUS: (Available, In-Session, Away, All)
      if (criteria.sessionStatus != null && criteria.sessionStatus!.isNotEmpty) {
        // For demo purposes assume all tutors are Available; reward if criteria != 'All'
        if (criteria.sessionStatus!.toLowerCase() == 'available' || criteria.sessionStatus!.toLowerCase() == 'all') {
          score += weightSessionStatus;
          details['sessionStatusMatch'] = true;
        } else {
          // still give small credit
          score += 0.5;
          details['sessionStatusMatch'] = false;
        }
      }

      // Extra heuristics: rating and price influence
      // reward higher ratings mildly
      score += (tutor.rating - 4.0) * 0.5; // rating between 4.0-5.0 -> adds 0..0.5
      // reward lower price slightly
      final priceFactor = (200 - tutor.pricePerHour) / 200.0; // 0..1
      score += priceFactor * 0.3;

      // Keep score numeric
      final scoreRounded = double.parse(score.toStringAsFixed(3));
      results.add(MatchResult(tutor: tutor, score: scoreRounded, details: details));
    }

    // sort descending by score
    results.sort((a, b) => b.score.compareTo(a.score));
    return results;
  }

  /// Convenience: load tutors from LocalDataService and run match
  static List<MatchResult> runMatchingWithLocalData(FilterCriteria criteria) {
    final tutors = LocalDataService.sampleTutors();
    return matchTutorsByScore(tutors, criteria);
  }
}
