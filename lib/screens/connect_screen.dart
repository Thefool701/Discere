// lib/screens/connect_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import '../services/local_data_service.dart';
import '../models/student_request.dart';
import '../services/matching_service.dart';
import '../widgets/tutor_item.dart';
import 'tutor_detail_screen.dart';
import 'booking_screen.dart';

class ConnectScreen extends StatefulWidget {
  @override
  State<ConnectScreen> createState() => _ConnectScreenState();
}

class _ConnectScreenState extends State<ConnectScreen> with TickerProviderStateMixin {
  final _subjectCtrl = TextEditingController();
  final _slotCtrl = TextEditingController();
  final _budgetCtrl = TextEditingController(text: '100');
  bool _needsFree = false;

  bool _loading = false;            // shows the buffer spinner
  List<MatchResult> _results = [];  // full results
  int _visibleCount = 0;            // how many items are currently visible (for staggered animation)

  Timer? _staggerTimer;

  @override
  void dispose() {
    _subjectCtrl.dispose();
    _slotCtrl.dispose();
    _budgetCtrl.dispose();
    _staggerTimer?.cancel();
    super.dispose();
  }

  Future<void> _search() async {
    final subject = _subjectCtrl.text.trim();
    final slot = _slotCtrl.text.trim();
    final budget = double.tryParse(_budgetCtrl.text.trim()) ?? 0.0;
    if (subject.isEmpty || slot.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter subject and desired slot')));
      return;
    }

    // 1) show loading buffer
    setState(() {
      _loading = true;
      _results = [];
      _visibleCount = 0;
      _staggerTimer?.cancel();
    });

    // small artificial delay to simulate network / processing time
    await Future.delayed(const Duration(milliseconds: 700));

    // 2) compute matches (fast, local)
    final req = StudentRequest(subject: subject, desiredSlot: slot, maxBudget: budget, needsFree: _needsFree);
    final tutors = LocalDataService.sampleTutors();
    final res = MatchingService.matchTutors(tutors, req);

    // 3) set results and hide spinner
    setState(() {
      _results = res;
      _loading = false;
      _visibleCount = 0;
    });

    // 4) reveal items with a staggered animation
    const step = Duration(milliseconds: 120);
    int index = 0;
    _staggerTimer = Timer.periodic(step, (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() => _visibleCount = index + 1);
      index++;
      if (index >= _results.length) t.cancel();
    });
  }

  Widget _buildResultItem(MatchResult r, int index) {
    final visible = index < _visibleCount;
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 350),
      opacity: visible ? 1.0 : 0.0,
      curve: Curves.easeOut,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 350),
        transform: Matrix4.translationValues(0, visible ? 0 : 18, 0),
        child: TutorItem(
          tutor: r.tutor,
          score: r.score,
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TutorDetailScreen(tutor: r.tutor))),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // No AppBar here — main navigation appBar shows title
      body: SafeArea(
        child: Column(
          children: [
            // Search / filter area
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(children: [
                Row(children: [
                  Expanded(child: TextField(controller: _subjectCtrl, decoration: const InputDecoration(labelText: 'Subject (e.g. Math)'))),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.clear),
                    tooltip: 'Clear subject',
                    onPressed: () => _subjectCtrl.clear(),
                  )
                ]),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(child: TextField(controller: _slotCtrl, decoration: const InputDecoration(labelText: 'Desired slot (e.g. Mon morning)'))),
                  const SizedBox(width: 8),
                  Expanded(child: TextField(controller: _budgetCtrl, decoration: const InputDecoration(labelText: 'Max budget'), keyboardType: TextInputType.number)),
                ]),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Switch(value: _needsFree, onChanged: (v) => setState(() => _needsFree = v)),
                    const SizedBox(width: 6),
                    const Text('Need free?'),
                    const Spacer(),
                    ElevatedButton.icon(onPressed: _search, icon: const Icon(Icons.search), label: const Text('Find Tutors')),
                  ],
                ),
              ]),
            ),

            const Divider(height: 1),

            // Results area
            Expanded(
              child: Stack(
                children: [
                  // Results list
                  _results.isEmpty && !_loading
                      ? const Center(child: Text('No results yet — search above.'))
                      : ListView.builder(
                    padding: const EdgeInsets.only(top: 8, bottom: 100),
                    itemCount: _results.length,
                    itemBuilder: (context, i) => _buildResultItem(_results[i], i),
                  ),

                  // Loading overlay
                  if (_loading)
                    Container(
                      color: Colors.black26,
                      alignment: Alignment.center,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          SizedBox(
                            width: 72,
                            height: 72,
                            child: CircularProgressIndicator(strokeWidth: 6),
                          ),
                          SizedBox(height: 12),
                          Text('Finding best tutors...', style: TextStyle(color: Colors.white)),
                        ],
                      ),
                    ),

                  // small floating legend card top-right (optional)
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Card(
                      elevation: 3,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                        child: Row(children: const [
                          Icon(Icons.star, size: 16, color: Colors.amber),
                          SizedBox(width: 6),
                          Text('Ranked results')
                        ]),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
