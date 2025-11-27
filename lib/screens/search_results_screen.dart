// lib/screens/search_results_screen.dart
import 'package:flutter/material.dart';
import '../services/matching_service.dart';
import '../services/matching_cache_service.dart';
import 'tutor_profile_screen.dart';

class SearchResultsScreen extends StatefulWidget {
  final List<MatchResult> results;
  final FilterCriteria criteria;

  const SearchResultsScreen({
    Key? key,
    required this.results,
    required this.criteria,
  }) : super(key: key);

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  List<MatchResult> finalResults = [];

  @override
  void initState() {
    super.initState();
    _processResults();
  }

  Future<void> _processResults() async {
    List<MatchResult> filtered = widget.results.where((match) {
      return widget.criteria.localAreas.any(
            (area) =>
        match.tutor.location.toLowerCase().trim() ==
            area.toLowerCase().trim(),
      );
    }).toList();

    if (filtered.isEmpty) filtered = widget.results;

    await MatchingCacheService.saveCache(widget.criteria, filtered);

    setState(() => finalResults = filtered);
  }

  @override
  Widget build(BuildContext context) {
    final purple = Color(0xFF7B61FF);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: purple,
        title: Text("Search Results"),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(40),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Text(
              "Showing results for: ${widget.criteria.courses.join(', ')} • ${widget.criteria.localAreas.join(', ')}",
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ),
        ),
      ),

      body: finalResults.isEmpty
          ? Center(
        child: Text(
          "No tutors found matching your filters.",
          style: TextStyle(fontSize: 16),
        ),
      )
          : ListView.builder(
        padding: EdgeInsets.all(12),
        itemCount: finalResults.length,
        itemBuilder: (context, index) {
          final item = finalResults[index];

          return Card(
            margin: EdgeInsets.symmetric(vertical: 8),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              leading: CircleAvatar(
                radius: 28,
                backgroundImage:
                AssetImage(item.tutor.profilePictureUrl),
                backgroundColor: Colors.grey[200],
              ),
              title: Text(item.tutor.name,
                  style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 6),
                  Text(item.tutor.subjects.join(', ')),
                  SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.star,
                          size: 16, color: Colors.amber),
                      SizedBox(width: 6),
                      Text(item.tutor.rating.toStringAsFixed(1)),
                      SizedBox(width: 12),
                      Text(
                          '₱${item.tutor.pricePerHour.toStringAsFixed(0)}/hr'),
                      SizedBox(width: 12),
                      Text('Score: ${item.score}'),
                    ],
                  ),
                ],
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        TutorProfileScreen(tutor: item.tutor),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
