// lib/services/matching_service.dart
import 'dart:math';
import 'package:discere_tutoring_app/models/tutor_model.dart';
import 'package:discere_tutoring_app/services/local_data_service.dart';
import 'package:discere_tutoring_app/services/text_feature_service.dart';
import 'package:discere_tutoring_app/services/student_profile_service.dart';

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
        bool ok = t.subjects.any((s) => criteria.courses
            .any((c) => s.toLowerCase().trim() == c.toLowerCase().trim()));
        if (!ok) return false;
      }

      // STRICT LOCATION
      if (criteria.localAreas.isNotEmpty) {
        bool ok = criteria.localAreas.any(
            (a) => a.toLowerCase().trim() == t.location.toLowerCase().trim());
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
          .where((subj) => criteria.courses.any(
              (req) => req.toLowerCase().trim() == subj.toLowerCase().trim()))
          .length;
      score += subjectMatches * wSubject;
      details["subjectMatches"] = subjectMatches;

      // university boost
      bool uniMatch = criteria.localAreas.any((a) => t.university
          .toLowerCase()
          .contains(a.split(" ").first.toLowerCase()));
      if (uniMatch) score += wUniversity;

      // availability
      final availScore = min(t.availability.length / 4.0, 1.0) * wAvailability;
      score += availScore;

      // rating
      final ratingNorm = ((t.rating - 3.5) / 1.5).clamp(0.0, 1.0) * wRating;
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

  static List<MatchResult> runMatchingWithLocalData(FilterCriteria criteria) {
    final tutors = LocalDataService.sampleTutors();
    return matchHybrid(tutors, criteria);
  }

  /// CONTENT-BASED RECOMMENDER (no filters)
  /// Scores tutors by similarity to the learner's interests/preferences
  /// plus quality/availability signals.
  static List<MatchResult> recommendContentBased({
    required List<String> preferredSubjects,
  }) {
    final tutors = LocalDataService.sampleTutors();
    final prefs = preferredSubjects.map((s) => s.toLowerCase().trim()).toSet();

    List<MatchResult> results = [];
    for (final t in tutors) {
      double score = 0.0;
      final details = <String, dynamic>{};

      // Subject similarity: count overlap
      final tutorSubjects =
          t.subjects.map((s) => s.toLowerCase().trim()).toSet();
      final overlap = prefs.intersection(tutorSubjects).length;
      score += overlap * wSubject; // reuse subject weight as primary signal
      details['subjectOverlap'] = overlap;

      // Availability breadth
      final availScore = min(t.availability.length / 4.0, 1.0) * wAvailability;
      score += availScore;
      details['availabilityScore'] = availScore;

      // Rating boost
      final ratingNorm = ((t.rating - 3.5) / 1.5).clamp(0.0, 1.0) * wRating;
      score += ratingNorm;
      details['ratingScore'] = ratingNorm;

      // Price friendliness (lower is better)
      final priceScore =
          ((200 - t.pricePerHour) / 200.0).clamp(0.0, 1.0) * wPrice;
      score += priceScore;
      details['priceScore'] = priceScore;

      // Volunteer flag
      if (t.volunteer) {
        score += wVolunteer;
        details['volunteer'] = true;
      }

      results.add(MatchResult(
        tutor: t,
        score: double.parse(score.toStringAsFixed(4)),
        details: details,
      ));
    }

    results.sort((a, b) {
      int s = b.score.compareTo(a.score);
      if (s != 0) return s;
      return a.tutor.name.compareTo(b.tutor.name);
    });

    return results;
  }

  /// Content-based using student profile tokens (tags + posts -> features)
  static List<MatchResult> recommendForStudentProfile(StudentProfile profile) {
    final tutors = LocalDataService.sampleTutors();
    final tokens = profile.aggregatedTokens();
    final subjVec = TextFeatureService.oneHotSubjects(tokens);
    final mode = TextFeatureService.modeFeatures(tokens);

    double cosine(List<double> a, List<double> b) {
      double dot = 0, na = 0, nb = 0;
      for (int i = 0; i < a.length; i++) {
        dot += a[i] * b[i];
        na += a[i] * a[i];
        nb += b[i] * b[i];
      }
      if (na == 0 || nb == 0) return 0.0;
      return dot / (sqrt(na) * sqrt(nb));
    }

    List<MatchResult> results = [];
    for (final t in tutors) {
      // tutor subject vector
      final tTokens = t.subjects.map((s) => s.toLowerCase());
      final tSubjVec = TextFeatureService.oneHotSubjects(tTokens);
      final subjSim = cosine(subjVec, tSubjVec);

      double modeScore = 0.0;
      // simple mode match boost
      if (mode['both'] == 1.0) modeScore += 0.3;
      // assume tutor teaching mode unknown -> skip, or infer from availability length
      modeScore += (t.availability.length >= 2) ? 0.2 : 0.0;
      if (mode['online'] == 1.0) modeScore += 0.2;
      if (mode['in-person'] == 1.0) modeScore += 0.2;

      // overall score combining previous weights
      double score = 0.0;
      score += subjSim * (wSubject * 2.0);
      score += modeScore * wTeachingMode;
      score += ((t.rating - 3.5) / 1.5).clamp(0.0, 1.0) * wRating;
      score += ((200 - t.pricePerHour) / 200.0).clamp(0.0, 1.0) * wPrice;
      if (t.volunteer) score += wVolunteer;

      results.add(MatchResult(
        tutor: t,
        score: double.parse(score.toStringAsFixed(4)),
        details: {
          'subjSim': subjSim,
          'modeScore': modeScore,
        },
      ));
    }

    results.sort((a, b) {
      int s = b.score.compareTo(a.score);
      if (s != 0) return s;
      return a.tutor.name.compareTo(b.tutor.name);
    });

    return results;
  }

  /// Content-based using a provided token set (tags + extracted posts)
  static List<MatchResult> recommendForTokens(Set<String> tokens) {
    final tutors = LocalDataService.sampleTutors();
    final subjVec = TextFeatureService.oneHotSubjects(tokens);
    final mode = TextFeatureService.modeFeatures(tokens);

    double cosine(List<double> a, List<double> b) {
      double dot = 0, na = 0, nb = 0;
      for (int i = 0; i < a.length; i++) {
        dot += a[i] * b[i];
        na += a[i] * a[i];
        nb += b[i] * b[i];
      }
      if (na == 0 || nb == 0) return 0.0;
      return dot / (sqrt(na) * sqrt(nb));
    }

    List<MatchResult> results = [];
    for (final t in tutors) {
      final tTokens = t.subjects.map((s) => s.toLowerCase());
      final tSubjVec = TextFeatureService.oneHotSubjects(tTokens);
      final subjSim = cosine(subjVec, tSubjVec);

      double modeScore = 0.0;
      if (mode['both'] == 1.0) modeScore += 0.3;
      modeScore += (t.availability.length >= 2) ? 0.2 : 0.0;
      if (mode['online'] == 1.0) modeScore += 0.2;
      if (mode['in-person'] == 1.0) modeScore += 0.2;

      double score = 0.0;
      score += subjSim * (wSubject * 2.0);
      score += modeScore * wTeachingMode;
      score += ((t.rating - 3.5) / 1.5).clamp(0.0, 1.0) * wRating;
      score += ((200 - t.pricePerHour) / 200.0).clamp(0.0, 1.0) * wPrice;
      if (t.volunteer) score += wVolunteer;

      results.add(MatchResult(
        tutor: t,
        score: double.parse(score.toStringAsFixed(4)),
        details: {
          'subjSim': subjSim,
          'modeScore': modeScore,
        },
      ));
    }

    results.sort((a, b) {
      int s = b.score.compareTo(a.score);
      if (s != 0) return s;
      return a.tutor.name.compareTo(b.tutor.name);
    });

    return results;
  }
}
