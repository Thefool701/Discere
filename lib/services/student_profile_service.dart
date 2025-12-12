// lib/services/student_profile_service.dart
import 'text_feature_service.dart';

class StudentProfile {
  final String uid;
  String name;
  String school;
  List<String> tags; // explicit tags like subjects or preferences
  List<String> posts; // free-form short texts

  StudentProfile({
    required this.uid,
    this.name = 'Juan Dela Cruz',
    this.school = "St. Mary's HS",
    List<String>? tags,
    List<String>? posts,
  })  : tags = tags ?? [],
        posts = posts ?? [];

  Set<String> aggregatedTokens() {
    final tokens = <String>{};
    tokens.addAll(tags.map((e) => e.toLowerCase()));
    for (final p in posts) {
      tokens.addAll(TextFeatureService.extractKeywords(p));
    }
    return tokens;
  }
}

/// In-memory demo storage
class StudentProfileService {
  static final Map<String, StudentProfile> _profiles = {};

  static StudentProfile getOrCreate(String uid) {
    return _profiles.putIfAbsent(uid, () => StudentProfile(uid: uid));
  }

  static void addTag(String uid, String tag) {
    final p = getOrCreate(uid);
    if (!p.tags.contains(tag)) p.tags.add(tag);
  }

  static void addPost(String uid, String post) {
    final p = getOrCreate(uid);
    p.posts.add(post);
  }

  static void updateName(String uid, String name) {
    final p = getOrCreate(uid);
    p.name = name;
  }

  static void updateSchool(String uid, String school) {
    final p = getOrCreate(uid);
    p.school = school;
  }
}
