// lib/screens/search_results_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import '../services/matching_service.dart';
import '../models/tutor_model.dart';
import 'tutor_detail_screen.dart';

class SearchResultsScreen extends StatefulWidget {
  final List<MatchResult> results;
  final FilterCriteria criteria;

  const SearchResultsScreen({Key? key, required this.results, required this.criteria}) : super(key: key);

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> with TickerProviderStateMixin {
  int _visibleCount = 0;

  @override
  void initState() {
    super.initState();
    _startReveal();
  }

  void _startReveal() {
    int i = 0;
    Timer.periodic(Duration(milliseconds: 90), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() => _visibleCount = i + 1);
      i++;
      if (i >= widget.results.length) t.cancel();
    });
  }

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
          final visible = index < _visibleCount;
          return AnimatedOpacity(
            duration: Duration(milliseconds: 350),
            opacity: visible ? 1 : 0,
            child: AnimatedContainer(
              duration: Duration(milliseconds: 350),
              margin: EdgeInsets.symmetric(vertical: 8),
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6)],
              ),
              child: ListTile(
                leading: CircleAvatar(
                  radius: 28,
                  backgroundImage: AssetImage(item.tutor.profilePictureUrl),
                  backgroundColor: Colors.grey[200],
                  child: item.tutor.profilePictureUrl.isEmpty ? Text(item.tutor.name[0]) : null,
                ),
                title: Row(children: [
                  Expanded(child: Text(item.tutor.name, style: TextStyle(fontWeight: FontWeight.bold))),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: Colors.green[50], borderRadius: BorderRadius.circular(8)),
                    child: Text("Score: ${item.score.toStringAsFixed(2)}", style: TextStyle(fontWeight: FontWeight.w600)),
                  )
                ]),
                subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SizedBox(height: 6),
                  Text(item.tutor.subjects.join(', ')),
                  SizedBox(height: 6),
                  Row(children: [
                    Icon(Icons.star, size: 16, color: Colors.amber),
                    SizedBox(width: 6),
                    Text(item.tutor.rating.toStringAsFixed(1)),
                    SizedBox(width: 12),
                    Text('₱${item.tutor.pricePerHour.toStringAsFixed(0)}/hr'),
                  ]),
                ]),
                isThreeLine: true,
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => TutorDetailScreen(tutor: item.tutor)));
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
