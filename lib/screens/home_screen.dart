// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:discere_tutoring_app/services/local_data_service.dart';
import 'package:discere_tutoring_app/services/student_profile_service.dart';
import 'package:discere_tutoring_app/models/tutor_model.dart';
import 'package:discere_tutoring_app/screens/search_loading_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  bool _expanded = false;
  late final AnimationController _arrowController;
  late final Animation<double> _arrowAnim;

  // sample user preview (in real app load from profile)
  String _studentName = "Juan Dela Cruz";
  String _learning = "Physics";
  String _school = "St. Mary's HS";

  @override
  void initState() {
    super.initState();
    _arrowController =
        AnimationController(vsync: this, duration: Duration(milliseconds: 250));
    _arrowAnim = Tween<double>(begin: 0.0, end: 0.5).animate(
        CurvedAnimation(parent: _arrowController, curve: Curves.easeOut));

    // Initialize preview from student profile service (demo uid)
    final p = StudentProfileService.getOrCreate('student001');
    _studentName = p.name;
    _school = p.school;
    if (p.tags.isNotEmpty) {
      _learning = p.tags.first;
    }
  }

  @override
  void dispose() {
    _arrowController.dispose();
    super.dispose();
  }

  void _toggleExpand() {
    setState(() => _expanded = !_expanded);
    if (_expanded)
      _arrowController.forward();
    else
      _arrowController.reverse();
  }

  void _onFindTutor() {
    // New flow: go straight to content-based recommendations
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SearchLoadingScreen(interests: [_learning]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // color palette inspired by your screenshot
    final accentA = Color(0xFF7B61FF); // purple
    final accentB = Color(0xFFEB6FA3); // pink

    // sample recommended tutors (use your LocalDataService)
    final List<TutorModel> recs = LocalDataService.sampleTutors();

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SafeArea(
        child: Column(
          children: [
            // Header area with background gradient and optional image
            Stack(
              children: [
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.fromLTRB(18, 18, 18, 18),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [accentA, accentB],
                    ),
                    borderRadius:
                        BorderRadius.vertical(bottom: Radius.circular(20)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // small brand & title row
                      Row(
                        children: [
                          // mini logo circle
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                                color: Colors.white24, shape: BoxShape.circle),
                            child: Center(
                                child: Text('D',
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold))),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Find the best teacher\nfor your learning needs',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600),
                            ),
                          ),
                          // optional illustration image on header (from assets)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.asset(
                              'assets/images/Home_headerlogo.png',
                              width: 82,
                              height: 82,
                              fit: BoxFit.cover,
                              errorBuilder: (c, e, s) =>
                                  SizedBox(width: 82, height: 82),
                            ),
                          )
                        ],
                      ),
                      SizedBox(height: 12),

                      // dropdown overlay card area (compact)
                      GestureDetector(
                        onTap: _toggleExpand,
                        child: AnimatedContainer(
                          duration: Duration(milliseconds: 300),
                          padding: EdgeInsets.symmetric(
                              horizontal: 12, vertical: _expanded ? 16 : 12),
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(31),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                      child: Text(
                                          'Finding the best teacher for learning needs',
                                          style: TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w600))),
                                  RotationTransition(
                                    turns: _arrowAnim,
                                    child: Icon(Icons.keyboard_arrow_down,
                                        color: Colors.white, size: 26),
                                  )
                                ],
                              ),
                              // expanded content
                              ClipRect(
                                child: AnimatedSize(
                                  duration: Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                  child: ConstrainedBox(
                                    constraints: _expanded
                                        ? BoxConstraints()
                                        : BoxConstraints(maxHeight: 0),
                                    child: Padding(
                                      padding: const EdgeInsets.only(top: 12.0),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "Ready to learn? Tap 'Find a Tutor' to connect with teachers who fit your needs",
                                            style: TextStyle(
                                                color: Colors.white70,
                                                fontSize: 12),
                                          ),
                                          SizedBox(height: 10),
                                          Align(
                                            alignment: Alignment.center,
                                            child: ElevatedButton.icon(
                                              onPressed: _onFindTutor,
                                              icon: Icon(Icons.search),
                                              label: Text('Find a Tutor'),
                                              style: ElevatedButton.styleFrom(
                                                padding: EdgeInsets.symmetric(
                                                    horizontal: 32,
                                                    vertical: 16),
                                                textStyle: TextStyle(
                                                    fontSize: 18,
                                                    fontWeight:
                                                        FontWeight.bold),
                                                backgroundColor:
                                                    Colors.deepPurple,
                                                foregroundColor: Colors.white,
                                                shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            20)),
                                              ),
                                            ),
                                          )
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // small negative overlap so header appears above cards
              ],
            ),

            SizedBox(height: 14),

            // MAIN content (Profile Preview + Recommendations)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14.0),
                child: ListView(
                  children: [
                    // Profile preview card
                    _ProfilePreviewCard(
                      name: _studentName,
                      learning: _learning,
                      school: _school,
                    ),
                    SizedBox(height: 12),

                    // Section title
                    Row(
                      children: [
                        Text('Recommendation',
                            style: TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 16)),
                        SizedBox(width: 8),
                        Icon(Icons.thumb_up, color: accentA, size: 18),
                      ],
                    ),
                    SizedBox(height: 8),

                    // recommendations list (cards)
                    Column(
                      children: List.generate(recs.length, (i) {
                        final t = recs[i];
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6.0),
                          child: _TutorRecommendationCard(tutor: t),
                        );
                      }),
                    ),

                    SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Profile preview card widget
class _ProfilePreviewCard extends StatelessWidget {
  final String name;
  final String learning;
  final String school;

  const _ProfilePreviewCard(
      {required this.name, required this.learning, required this.school});

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 3,
      borderRadius: BorderRadius.circular(14),
      shadowColor: Colors.black12,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: LinearGradient(colors: [Colors.white, Colors.white]),
        ),
        padding: EdgeInsets.all(12),
        child: Row(
          children: [
            // avatar circle
            CircleAvatar(
              radius: 26,
              backgroundColor: Colors.indigo.shade200,
              child: Text(name.isNotEmpty ? name[0] : "?",
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
            ),
            SizedBox(width: 12),
            // info
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: TextStyle(fontWeight: FontWeight.bold)),
                    SizedBox(height: 6),
                    Text('Learning: $learning',
                        style:
                            TextStyle(color: Colors.grey[700], fontSize: 13)),
                    SizedBox(height: 4),
                    Text('School: $school',
                        style:
                            TextStyle(color: Colors.grey[700], fontSize: 13)),
                  ]),
            ),
            Icon(Icons.person, color: Colors.grey[500]),
          ],
        ),
      ),
    );
  }
}

/// Tutor recommendation card
class _TutorRecommendationCard extends StatelessWidget {
  final TutorModel tutor;
  const _TutorRecommendationCard({required this.tutor});

  @override
  Widget build(BuildContext context) {
    // gradient similar to sample
    final g1 = Color(0xFF8FB6FF);
    final g2 = Color(0xFFB583FF);

    return Material(
      elevation: 2,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: LinearGradient(
              colors: [g1.withAlpha(242), g2.withAlpha(242)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight),
        ),
        padding: EdgeInsets.all(12),
        child: Row(
          children: [
            CircleAvatar(
                radius: 24,
                backgroundColor: Colors.white.withAlpha(46),
                child: Text(tutor.name.isNotEmpty ? tutor.name[0] : '?')),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tutor.name,
                        style: TextStyle(
                            fontWeight: FontWeight.bold, color: Colors.white)),
                    SizedBox(height: 6),
                    Text(
                        'Teaching: ${tutor.subjects.isNotEmpty ? tutor.subjects[0] : "General"}',
                        style: TextStyle(color: Colors.white70)),
                    SizedBox(height: 4),
                    Text('School: Community Academy',
                        style: TextStyle(color: Colors.white70)),
                  ]),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(children: [
                  Icon(Icons.star, color: Colors.amber, size: 16),
                  SizedBox(width: 4),
                  Text(tutor.rating.toStringAsFixed(1),
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold)),
                ]),
                SizedBox(height: 8),
                Text('₱${tutor.pricePerHour.toStringAsFixed(0)}/hr',
                    style: TextStyle(color: Colors.white70)),
              ],
            )
          ],
        ),
      ),
    );
  }
}
