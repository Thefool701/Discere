// lib/services/evaluation_service.dart
import 'dart:math';
import 'local_data_service.dart';
import 'matching_service.dart';
import 'student_profile_service.dart';

class EvaluationService {
  /// Compute Top-k metrics for a set of student profiles against tutors
  static Map<String, dynamic> evaluate(List<StudentProfile> students,
      {int k = 5}) {
    final tutors = LocalDataService.sampleTutors();
    final results = <String, dynamic>{};

    double precision(List<String> relevant, List<String> recommended) {
      if (recommended.isEmpty) return 0.0;
      final relSet = relevant.toSet();
      final recSet = recommended.toSet();
      final inter = relSet.intersection(recSet).length;
      return inter / recommended.length;
    }

    double recall(List<String> relevant, List<String> recommended) {
      if (relevant.isEmpty) return 0.0;
      final relSet = relevant.toSet();
      final recSet = recommended.toSet();
      final inter = relSet.intersection(recSet).length;
      return inter / relevant.length;
    }

    double f1(double p, double r) {
      if (p + r == 0) return 0.0;
      return 2 * p * r / (p + r);
    }

    double ndcg(List<String> relevantOrdered, List<String> recommended) {
      // simple DCG with binary relevance
      double dcg = 0.0;
      for (int i = 0; i < recommended.length; i++) {
        final isRel = relevantOrdered.contains(recommended[i]) ? 1.0 : 0.0;
        dcg += isRel / (log(i + 2) / log(2));
      }
      // ideal DCG assumes top-k are all relevant
      double idcg = 0.0;
      final idealLen = recommended.length;
      for (int i = 0; i < idealLen; i++) {
        idcg += 1.0 / (log(i + 2) / log(2));
      }
      if (idcg == 0) return 0.0;
      return dcg / idcg;
    }

    final report = <String, dynamic>{};

    for (final s in students) {
      final recs =
          MatchingService.recommendForStudentProfile(s).take(k).toList();
      final recommendedIds = recs.map((m) => m.tutor.id).toList();
      // define relevance: tutors teaching any of the student's tokens subjects
      final subjTokens = s.aggregatedTokens();
      final relevantIds = tutors
          .where((t) => t.subjects
              .map((e) => e.toLowerCase())
              .toSet()
              .intersection(subjTokens)
              .isNotEmpty)
          .map((t) => t.id)
          .toList();

      final p = precision(relevantIds, recommendedIds);
      final r = recall(relevantIds, recommendedIds);
      final f = f1(p, r);
      final n = ndcg(relevantIds, recommendedIds);

      report[s.uid] = {
        'precision@k': p,
        'recall@k': r,
        'f1@k': f,
        'ndcg@k': n,
        'top_k': recommendedIds,
      };
    }

    results['report'] = report;
    return results;
  }
}
