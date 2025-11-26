// lib/services/matching_service.dart
import 'dart:math';
import 'package:discere_tutoring_app/models/tutor_model.dart';
import 'package:discere_tutoring_app/services/local_data_service.dart';

class FilterCriteria {
  final List<String> courses; // multi-select
  final List<String> localAreas; // NOT used in demo rule (kept for future)
  final String? sessionStatus; // Available, In-Session, Away, All
  final String? teachingMode; // Online, In-person, Both
  final String? sessionType; // Individual Session, Group Session, Both

  FilterCriteria({
    List<String>? courses,
    List<String>? localAreas,
    this.sessionStatus,
    this.teachingMode,
    this.sessionType,
  })  : courses = courses ?? [],
        localAreas = localAreas ?? [];
}

class MatchResult {
  final TutorModel tutor;
  final double score;
  final Map<String, dynamic> details;
  MatchResult({required this.tutor, required this.score, Map<String, dynamic>? details})
      : details = details ?? {};
}

class MatchingService {
  // Weights (tweakable)
  static const double wSubject = 4.0;
  static const double wUniversity = 1.0;
  static const double wAvailability = 1.5;
  static const double wTeachingMode = 1.5;
  static const double wSessionType = 1.0;
  static const double wRating = 1.2;
  static const double wPrice = 0.6;
  static const double wVolunteer = 0.6;

  /// Hybrid matching: rule-based filter -> content scoring
  static List<MatchResult> matchHybrid(List<TutorModel> tutors, FilterCriteria criteria) {
    // RULE-BASED FILTERING: must satisfy strict requirements (if provided)
    List<TutorModel> filtered = tutors.where((t) {
      // Subject rule: if user specified courses, tutor must teach at least one of them
      if (criteria.courses.isNotEmpty) {
        final match = t.subjects.any((s) => criteria.courses.any((c) => s.toLowerCase().trim() == c.toLowerCase().trim()));
        if (!match) return false;
      }

      // teachingMode and sessionType are demo-only: assume tutors support all modes in offline demo
      // sessionStatus: if user selected 'Available' we keep them; else leave (demo)
      // localAreas: not available in TutorModel (skipped)
      return true;
    }).toList();

    // If filtering removed everything, fallback to original list to avoid zero results
    if (filtered.isEmpty) filtered = List<TutorModel>.from(tutors);

    // CONTENT-BASED SCORING: compute score for each remaining tutor
    List<MatchResult> results = [];
    for (final t in filtered) {
      double score = 0.0;
      final Map<String, dynamic> details = {};

      // SUBJECT similarity: count exact matches (case-insensitive)
      int subjectMatches = 0;
      for (final req in criteria.courses) {
        for (final subj in t.subjects) {
          if (subj.toLowerCase().trim() == req.toLowerCase().trim()) {
            subjectMatches++;
            break;
          }
        }
      }
      score += subjectMatches * wSubject;
      details['subjectMatches'] = subjectMatches;

      // University boost if any (just a small boost)
      if (t.university.isNotEmpty && criteria.localAreas.isNotEmpty) {
        // heuristic: if university contains any area token -> small boost
        final uni = t.university.toLowerCase();
        bool uniMatch = criteria.localAreas.any((a) => uni.contains(a.toLowerCase().split(' ').first));
        if (uniMatch) {
          score += wUniversity;
          details['universityMatch'] = true;
        }
      }

      // Availability: give boost if tutor has many availability slots or Weeknights
      final availScore = min( (t.availability.length / 4.0), 1.0) * wAvailability; // 0..wAvailability
      score += availScore;
      details['availabilityScore'] = availScore;

      // Teaching mode & session type: demo assume tutors satisfy requested mode -> small bonus
      if (criteria.teachingMode != null && criteria.teachingMode!.isNotEmpty) {
        // demo: treat as match
        score += wTeachingMode;
        details['teachingModeMatch'] = true;
      }
      if (criteria.sessionType != null && criteria.sessionType!.isNotEmpty) {
        score += wSessionType;
        details['sessionTypeMatch'] = true;
      }

      // Rating: normalized to 0..1 then multiplied
      final ratingNorm = ((t.rating - 3.5) / 1.5).clamp(0.0, 1.0); // rating 3.5->0, 5->1
      score += ratingNorm * wRating;
      details['ratingNorm'] = ratingNorm;

      // Price: lower price is better -> negative impact if high
      final priceScore = (200 - t.pricePerHour) / 200.0; // 0..1
      score += priceScore * wPrice;
      details['priceScore'] = priceScore;

      // Volunteer bonus
      if (t.volunteer) {
        score += wVolunteer;
        details['volunteerBoost'] = true;
      }

      // small random tie-breaker deterministic based on name hash
      final tie = (_stableHash(t.name) % 100) / 1000.0; // 0..0.099
      score += tie;
      details['tie'] = tie;

      results.add(MatchResult(tutor: t, score: double.parse(score.toStringAsFixed(4)), details: details));
    }

    // sort descending by score
    results.sort((a, b) => b.score.compareTo(a.score));
    return results;
  }

  static int _stableHash(String s) {
    int h = 0;
    for (int i = 0; i < s.length; i++) {
      h = (h * 31 + s.codeUnitAt(i)) & 0x7fffffff;
    }
    return h;
  }

  /// Convenience: run directly with local tutors
  static List<MatchResult> runMatchingWithLocalData(FilterCriteria criteria) {
    final tutors = LocalDataService.sampleTutors();
    return matchHybrid(tutors, criteria);
  }
}
