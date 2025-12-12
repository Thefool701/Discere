// lib/services/text_feature_service.dart
import 'local_data_service.dart';

class TextFeatureService {
  /// Extract keywords from free-form text based on known subject pool and modes.
  /// Returns a set of normalized tokens present in the text.
  static Set<String> extractKeywords(String text) {
    final t = text.toLowerCase();
    final subjects =
        LocalDataService.subjectPool.map((s) => s.toLowerCase()).toList();
    final modes = [
      'online',
      'in-person',
      'inperson',
      'both',
      'visual',
      'auditory',
      'hands-on'
    ];

    final found = <String>{};

    for (final s in subjects) {
      if (t.contains(s)) found.add(s);
    }
    for (final m in modes) {
      if (t.contains(m)) found.add(m);
    }
    return found;
  }

  /// One-hot encode subjects based on LocalDataService.subjectPool
  static List<double> oneHotSubjects(Iterable<String> tokens) {
    final pool =
        LocalDataService.subjectPool.map((s) => s.toLowerCase()).toList();
    final set = tokens.map((e) => e.toLowerCase()).toSet();
    return List<double>.generate(
        pool.length, (i) => set.contains(pool[i]) ? 1.0 : 0.0);
  }

  /// Teaching mode feature: [online, in-person, both, visual]
  static Map<String, double> modeFeatures(Iterable<String> tokens) {
    final set = tokens.map((e) => e.toLowerCase()).toSet();
    return {
      'online': set.contains('online') ? 1.0 : 0.0,
      'in-person':
          (set.contains('in-person') || set.contains('inperson')) ? 1.0 : 0.0,
      'both': set.contains('both') ? 1.0 : 0.0,
      'visual': set.contains('visual') ? 1.0 : 0.0,
    };
  }
}
