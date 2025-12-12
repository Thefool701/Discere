// lib/screens/search_loading_screen.dart
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../services/local_data_service.dart';
import '../services/matching_service.dart';
import '../services/student_profile_service.dart';
import 'search_results_screen.dart';

class SearchLoadingScreen extends StatefulWidget {
  // New flow: optional interests for content-based recommender
  final List<String>? interests;
  final FilterCriteria? criteria; // kept for backward compatibility
  const SearchLoadingScreen({Key? key, this.interests, this.criteria})
      : super(key: key);

  @override
  State<SearchLoadingScreen> createState() => _SearchLoadingScreenState();
}

class _SearchLoadingScreenState extends State<SearchLoadingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
    _pulseAnim = Tween<double>(begin: 0.8, end: 1.15).animate(
        CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut));
    _pulseController.repeat(reverse: true);

    // simulate async matching work and navigate when done
    _startMatching();
  }

  Future<void> _startMatching() async {
    // small artificial delay for UX
    await Future.delayed(const Duration(milliseconds: 600));

    // run matching (sync, quick)
    // Capture profile tokens in this isolate's context to avoid empty state
    final uid = 'student001';
    final tokens =
        StudentProfileService.getOrCreate(uid).aggregatedTokens().toList();
    final results = await compute(_computeMatchAny, {
      'interests': widget.interests,
      'criteria': widget.criteria,
      'tokens': tokens,
    });

    // add a small delay so animation is visible
    await Future.delayed(const Duration(milliseconds: 500));

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => SearchResultsScreen(results: results)),
    );
  }

  // compute runs in isolate via compute()
  static List<MatchResult> _computeMatchAny(Map<String, dynamic> payload) {
    final List<String>? interests = (payload['interests'] as List<String>?);
    final FilterCriteria? criteria = payload['criteria'] as FilterCriteria?;
    final List<dynamic>? tokenList = payload['tokens'] as List<dynamic>?;
    final Set<String> tokens = tokenList == null
        ? <String>{}
        : tokenList.map((e) => e.toString()).toSet();
    if (tokens.isNotEmpty) {
      return MatchingService.recommendForTokens(tokens);
    }

    if (interests != null && interests.isNotEmpty) {
      return MatchingService.recommendContentBased(
          preferredSubjects: interests);
    }
    // fallback for legacy callers
    if (criteria != null) {
      return MatchingService.matchHybrid(
          LocalDataService.sampleTutors(), criteria);
    }
    // default: generic recommendations using a light preference to common subjects
    return MatchingService.recommendContentBased(
        preferredSubjects: ['Math', 'English']);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const purple = Color(0xFF7B61FF);
    const pink = Color(0xFFEB6FA3);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ScaleTransition(
            scale: _pulseAnim,
            child: Container(
              width: 120,
              height: 120,
              decoration: const BoxDecoration(
                gradient: LinearGradient(colors: [purple, pink]),
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
              ),
              child: const Center(
                  child: Icon(Icons.search, size: 56, color: Colors.white)),
            ),
          ),
          const SizedBox(height: 18),
          const Text("Finding the best tutors...",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          SizedBox(
            width: 200,
            child: LinearProgressIndicator(
              minHeight: 6,
              valueColor: const AlwaysStoppedAnimation<Color>(purple),
              backgroundColor: pink.withAlpha(51),
            ),
          ),
          const SizedBox(height: 14),
          Text("This is a local demo — results are ranked by match score.",
              style: TextStyle(fontSize: 12, color: Colors.grey[600])),
        ]),
      ),
    );
  }
}
