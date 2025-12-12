import 'package:flutter/material.dart';
import 'dart:async';
import '../services/matching_service.dart';
import '../services/realtime_update_service.dart';
import '../services/local_data_service.dart';
import 'tutor_profile_screen.dart';

class SearchResultsScreen extends StatefulWidget {
  final List<MatchResult> results;
  final Set<String>? tokens;
  const SearchResultsScreen({Key? key, required this.results, this.tokens})
      : super(key: key);

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  late List<MatchResult> _finalResults;
  int _topIndex = 0;
  StreamSubscription<DateTime>? _sub;

  @override
  void initState() {
    super.initState();
    _finalResults = widget.results.take(5).toList();
    _topIndex = _finalResults.isEmpty ? 0 : _finalResults.length - 1;
    // start realtime updates and subscribe
    RealtimeUpdateService().start();
    _sub = RealtimeUpdateService().onTick.listen((_) {
      _refreshRecommendations();
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<void> _refreshRecommendations() async {
    if (widget.tokens == null || widget.tokens!.isEmpty) {
      final tutors = LocalDataService.getLiveTutors();
      final ids = _finalResults.map((r) => r.tutor.id).toSet();
      final updated = tutors
          .where((t) => ids.contains(t.id))
          .map((t) => MatchResult(
                tutor: t,
                score:
                    _finalResults.firstWhere((r) => r.tutor.id == t.id).score,
              ))
          .toList();
      setState(() {
        _finalResults = updated;
        _topIndex = _finalResults.isEmpty ? 0 : _finalResults.length - 1;
      });
      return;
    }

    final recs = MatchingService.recommendForTokens(widget.tokens!);
    setState(() {
      _finalResults = recs.take(5).toList();
      _topIndex = _finalResults.isEmpty ? 0 : _finalResults.length - 1;
    });
  }

  void _onSwipeLeft() {
    if (_finalResults.isEmpty) return;
    setState(() {
      _finalResults.removeAt(_topIndex);
      _topIndex = _finalResults.isEmpty ? 0 : _finalResults.length - 1;
    });
  }

  void _onSwipeRight() {
    if (_finalResults.isEmpty) return;
    final item = _finalResults[_topIndex];
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TutorProfileScreen(tutor: item.tutor),
      ),
    ).then((_) {
      // remove after viewing
      if (!mounted) return;
      setState(() {
        if (_finalResults.isNotEmpty) {
          _finalResults.remove(item);
          _topIndex = _finalResults.isEmpty ? 0 : _finalResults.length - 1;
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    const purple = Color(0xFF7B61FF);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: purple,
        title: const Text('Recommended Tutors'),
      ),
      body: _finalResults.isEmpty
          ? const Center(
              child: Text(
                'No tutor recommendations available.',
                style: TextStyle(fontSize: 16),
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Expanded(
                    child: Stack(
                      children: [
                        for (int idx = _finalResults.length - 1;
                            idx >= _topIndex;
                            idx--)
                          Positioned.fill(
                            child: Builder(
                              builder: (context) {
                                final item = _finalResults[idx];
                                final isTop = idx == _topIndex;
                                return AnimatedOpacity(
                                  duration: const Duration(milliseconds: 200),
                                  opacity: isTop ? 1.0 : 0.9,
                                  child: isTop
                                      ? Dismissible(
                                          key: ValueKey(
                                              'tutor_${item.tutor.id}_$idx'),
                                          direction:
                                              DismissDirection.horizontal,
                                          onDismissed: (dir) {
                                            if (dir ==
                                                DismissDirection.endToStart) {
                                              _onSwipeLeft();
                                            } else {
                                              _onSwipeRight();
                                            }
                                          },
                                          background: _swipeBG(
                                            align: Alignment.centerLeft,
                                            icon: Icons.favorite,
                                            color: Colors.greenAccent.shade200,
                                            text: 'Like',
                                          ),
                                          secondaryBackground: _swipeBG(
                                            align: Alignment.centerRight,
                                            icon: Icons.close,
                                            color: Colors.redAccent.shade200,
                                            text: 'Pass',
                                          ),
                                          child: _TutorSwipeCard(item: item),
                                        )
                                      : _TutorSwipeCard(item: item),
                                );
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _roundIconButton(
                        icon: Icons.close,
                        color: Colors.redAccent,
                        onTap: _onSwipeLeft,
                      ),
                      const SizedBox(width: 24),
                      _roundIconButton(
                        icon: Icons.favorite,
                        color: Colors.green,
                        onTap: _onSwipeRight,
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}

Widget _swipeBG({
  required Alignment align,
  required IconData icon,
  required Color color,
  required String text,
}) {
  return Container(
    alignment: align,
    padding: const EdgeInsets.symmetric(horizontal: 24),
    decoration: BoxDecoration(
      color: color.withOpacity(0.25),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(width: 8),
        Text(text, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
      ],
    ),
  );
}

class _TutorSwipeCard extends StatelessWidget {
  final MatchResult item;
  const _TutorSwipeCard({required this.item});

  @override
  Widget build(BuildContext context) {
    const g1 = Color(0xFF7B61FF);
    const g2 = Color(0xFFEB6FA3);

    return Material(
      elevation: 4,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => TutorProfileScreen(tutor: item.tutor),
            ),
          );
        },
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              colors: [g1.withOpacity(0.92), g2.withOpacity(0.92)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundImage: AssetImage(item.tutor.profilePictureUrl),
                    backgroundColor: Colors.white,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.tutor.name,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                                color: Colors.white)),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(Icons.star,
                                size: 16, color: Colors.amber),
                            const SizedBox(width: 6),
                            Text(item.tutor.rating.toStringAsFixed(1),
                                style: const TextStyle(color: Colors.white)),
                            const SizedBox(width: 12),
                            Text(
                                '₱${item.tutor.pricePerHour.toStringAsFixed(0)}/hr',
                                style: const TextStyle(color: Colors.white70)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(item.tutor.subjects.join(', '),
                  style: const TextStyle(color: Colors.white)),
              const SizedBox(height: 8),
              Text('Location: ${item.tutor.location}',
                  style: const TextStyle(color: Colors.white70)),
              const SizedBox(height: 8),
              Text('University: ${item.tutor.university}',
                  style: const TextStyle(color: Colors.white70)),
              const Spacer(),
              Align(
                alignment: Alignment.bottomRight,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text('Match Score: ${item.score}',
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget _roundIconButton({
  required IconData icon,
  required Color color,
  required VoidCallback onTap,
}) {
  return Material(
    color: Colors.transparent,
    child: InkWell(
      borderRadius: BorderRadius.circular(28),
      onTap: onTap,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color),
      ),
    ),
  );
}
