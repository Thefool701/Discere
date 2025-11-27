// lib/services/matching_service.dart
import 'dart:math';
import 'package:discere_tutoring_app/models/tutor_model.dart';
import 'package:discere_tutoring_app/services/local_data_service.dart';

class FilterCriteria {
  final List<String> courses;
  final List<String> localAreas;
  final String? sessionStatus;
  final String? teachingMode;
  final String? sessionType;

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

  MatchResult({
    required this.tutor,
    required this.score,
    Map<String, dynamic>? details,
  }) : details = details ?? {};
}

class MatchingService {
  static const double wSubject = 4.0;
  static const double wUniversity = 1.0;
  static const double wAvailability = 1.5;
  static const double wTeachingMode = 1.5;
  static const double wSessionType = 1.0;
  static const double wRating = 1.2;
  static const double wPrice = 0.6;
  static const double wVolunteer = 0.6;

  /// MAIN HYBRID MATCHER
  static List<MatchResult> matchHybrid(
      List<TutorModel> tutors, FilterCriteria criteria) {

    // STRICT RULE FILTER
    List<TutorModel> filtered = tutors.where((t) {
      // STRICT SUBJECT
      if (criteria.courses.isNotEmpty) {
        bool ok = t.subjects.any((s) =>
            criteria.courses.any((c) =>
            s.toLowerCase().trim() == c.toLowerCase().trim()));
        if (!ok) return false;
      }

      // STRICT LOCATION
      if (criteria.localAreas.isNotEmpty) {
        bool ok = criteria.localAreas.any((a) =>
        a.toLowerCase().trim() == t.location.toLowerCase().trim());
        if (!ok) return false;
      }

      return true;
    }).toList();

    if (filtered.isEmpty) filtered = tutors;

    // CONTENT SCORING
    List<MatchResult> results = [];
    for (final t in filtered) {
      double score = 0;
      final details = <String, dynamic>{};

      // subjects
      int subjectMatches = t.subjects
          .where((subj) =>
          criteria.courses.any((req) =>
          req.toLowerCase().trim() ==
              subj.toLowerCase().trim()))
          .length;
      score += subjectMatches * wSubject;
      details["subjectMatches"] = subjectMatches;

      // university boost
      bool uniMatch = criteria.localAreas.any((a) =>
          t.university.toLowerCase().contains(a.split(" ").first.toLowerCase()));
      if (uniMatch) score += wUniversity;

      // availability
      final availScore = min(t.availability.length / 4.0, 1.0) * wAvailability;
      score += availScore;

      // rating
      final ratingNorm =
          ((t.rating - 3.5) / 1.5).clamp(0.0, 1.0) * wRating;
      score += ratingNorm;

      // price
      final priceScore = ((200 - t.pricePerHour) / 200.0) * wPrice;
      score += priceScore;

      // volunteer
      if (t.volunteer) score += wVolunteer;

      results.add(MatchResult(
        tutor: t,
        score: double.parse(score.toStringAsFixed(4)),
        details: details,
      ));
    }

    // DETERMINISTIC SORTING
    results.sort((a, b) {
      int s = b.score.compareTo(a.score);
      if (s != 0) return s;
      return a.tutor.name.compareTo(b.tutor.name); // stable tie-breaker
    });

    return results;
  }

  static List<MatchResult> runMatchingWithLocalData(
      FilterCriteria criteria) {
    final tutors = LocalDataService.sampleTutors();
    return matchHybrid(tutors, criteria);
  }
}
