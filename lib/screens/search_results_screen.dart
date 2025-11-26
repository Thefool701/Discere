// lib/screens/search_results_screen.dart
import 'package:flutter/material.dart';
import '../services/matching_service.dart';
import 'tutor_profile_screen.dart';

class SearchResultsScreen extends StatefulWidget {
  final List<MatchResult> results;
  final FilterCriteria criteria;

  const SearchResultsScreen({Key? key, required this.results, required this.criteria}) : super(key: key);

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  @override
  Widget build(BuildContext context) {
    final purple = Color(0xFF7B61FF);

    return Scaffold(
      appBar: AppBar(
        title: Text("Search Results"),
        backgroundColor: purple,
      ),
      body: widget.results.isEmpty
          ? Center(child: Text("No tutors found matching your filters. Try broadening the search."))
          : ListView.builder(
        padding: EdgeInsets.all(12),
        itemCount: widget.results.length,
        itemBuilder: (context, index) {
          final item = widget.results[index];
          return Card(
            margin: EdgeInsets.symmetric(vertical: 8),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              leading: CircleAvatar(
                radius: 28,
                backgroundImage: AssetImage(item.tutor.profilePictureUrl),
                backgroundColor: Colors.grey[200],
                child: item.tutor.profilePictureUrl.isEmpty ? Text(item.tutor.name[0]) : null,
              ),
              title: Text(item.tutor.name, style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 6),
                  Text(item.tutor.subjects.join(', '), overflow: TextOverflow.ellipsis),
                  SizedBox(height: 6),
                  Row(children: [
                    Icon(Icons.star, size: 16, color: Colors.amber),
                    SizedBox(width: 6),
                    Text(item.tutor.rating.toStringAsFixed(1)),
                    SizedBox(width: 12),
                    Text('₱${item.tutor.pricePerHour.toStringAsFixed(0)}/hr'),
                    SizedBox(width: 12),
                    Text('Score: ${item.score.toStringAsFixed(2)}'),
                  ]),
                ],
              ),
              isThreeLine: true,
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => TutorProfileScreen(tutor: item.tutor)));
              },
            ),
          );
        },
      ),
    );
  }
}
