// lib/screens/sessions_screen.dart
import 'dart:math';
import 'package:flutter/material.dart';
import '../services/local_data_service.dart';
import '../models/tutor_model.dart';
import 'chat_conversation_screen.dart';

class SessionsScreen extends StatefulWidget {
  @override
  State<SessionsScreen> createState() => _SessionsScreenState();
}

class _SessionsScreenState extends State<SessionsScreen> {
  final List<_SessionItem> _sessions = [];

  // visual palette matching your screenshots
  final Color _accentA = const Color(0xFF7B61FF); // purple
  final Color _accentB = const Color(0xFFEB6FA3); // pink

  @override
  void initState() {
    super.initState();
    _loadDemoSessions();
  }

  void _loadDemoSessions() {
    final tutors = LocalDataService.sampleTutors();
    final rng = Random(42); // deterministic for demo

    _sessions.clear();
    // create up to 8 demo sessions (or as many tutors exist)
    final count = min(8, tutors.length);
    for (int i = 0; i < count; i++) {
      final t = tutors[i];
      final sessionCount = 1 + rng.nextInt(5); // 1..5 sessions
      final subject = t.subjects.isNotEmpty ? t.subjects[0] : 'General';
      final daysFromNow = 1 + rng.nextInt(15); // within next 2 weeks
      final scheduled = DateTime.now().add(Duration(days: daysFromNow, hours: 14)); // ~2 PM
      _sessions.add(_SessionItem(
        id: 's${i + 1}',
        tutor: t,
        sessionCount: sessionCount,
        subject: subject,
        scheduledAt: scheduled,
      ));
    }
    setState(() {});
  }

  String _formatDateTime(DateTime dt) {
    // Example: Nov 8, 2025 • 2:00 PM
    final months = [
      '',
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    final month = months[dt.month];
    final day = dt.day;
    final year = dt.year;
    final hour = dt.hour;
    final minute = dt.minute.toString().padLeft(2, '0');
    final ampm = hour >= 12 ? 'PM' : 'AM';
    final hour12 = (hour % 12 == 0) ? 12 : (hour % 12);
    return '$month $day, $year • $hour12:$minute $ampm';
  }

  Future<void> _showSessionOverlay(BuildContext ctx, _SessionItem session) async {
    // showDialog used to create centered overlay similar to your reference
    await showDialog(
      context: ctx,
      barrierDismissible: true,
      builder: (context) {
        return Center(
          child: SingleChildScrollView(
            child: _SessionOverlay(
              session: session,
              accentA: _accentA,
              accentB: _accentB,
              onMessage: () {
                Navigator.of(context).pop(); // close overlay
                // go to conversation
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChatConversationScreen(tutor: session.tutor)));
              },
              onTerminate: () async {
                // ask confirmation
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (c) => AlertDialog(
                    title: Text('Terminate session'),
                    content: Text('Are you sure you want to terminate your session with ${session.tutor.name}?'),
                    actions: [
                      TextButton(onPressed: () => Navigator.of(c).pop(false), child: Text('No')),
                      ElevatedButton(onPressed: () => Navigator.of(c).pop(true), child: Text('Yes')),
                    ],
                  ),
                );

                if (confirm == true) {
                  // remove session item
                  setState(() => _sessions.removeWhere((s) => s.id == session.id));
                  Navigator.of(context).pop(); // close overlay
                  // show confirmation snackbar
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Session with ${session.tutor.name} terminated.')));
                }
              },
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // keep AppBar consistent with your other screens
      appBar: AppBar(
        title: Text('Sessions', style: TextStyle(color: Colors.black87)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: Colors.black87),
      ),
      backgroundColor: Colors.grey[50],
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12),
        child: _sessions.isEmpty
            ? Center(child: Text('No active sessions', style: TextStyle(fontSize: 16, color: Colors.grey[700])))
            : ListView.separated(
          itemCount: _sessions.length,
          separatorBuilder: (_, __) => SizedBox(height: 12),
          itemBuilder: (context, index) {
            final s = _sessions[index];
            return GestureDetector(
              onTap: () => _showSessionOverlay(context, s),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [_accentA, _accentB], begin: Alignment.topLeft, end: Alignment.bottomRight),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4))],
                ),
                padding: EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                child: Row(
                  children: [
                    // left: text info (name, sessions & subject)
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // name and (sessions • subject) in one block
                          Text(s.tutor.name, style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                          SizedBox(height: 8),
                          Row(
                            children: [
                              Text('${s.sessionCount} Session${s.sessionCount > 1 ? 's' : ''}',
                                  style: TextStyle(color: Colors.white70, fontSize: 13)),
                              SizedBox(width: 8),
                              Text('•', style: TextStyle(color: Colors.white24)),
                              SizedBox(width: 8),
                              Flexible(
                                child: Text(s.subject, style: TextStyle(color: Colors.white70, fontSize: 13), overflow: TextOverflow.ellipsis),
                              ),
                            ],
                          ),

                          SizedBox(height: 12),

                          // schedule line below
                          Row(
                            children: [
                              Icon(Icons.calendar_today, size: 14, color: Colors.white70),
                              SizedBox(width: 8),
                              Expanded(child: Text('Scheduled first at ${_formatDateTime(s.scheduledAt)}', style: TextStyle(color: Colors.white70, fontSize: 13), overflow: TextOverflow.ellipsis)),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // right: small circular profile pic aligned center-right
                    SizedBox(width: 10),
                    CircleAvatar(
                      radius: 22,
                      backgroundImage: AssetImage(s.tutor.profilePictureUrl),
                      backgroundColor: Colors.white54,
                    )
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Lightweight session container used by the screen (keeps things local & safe)
class _SessionItem {
  final String id;
  final TutorModel tutor;
  final int sessionCount;
  final String subject;
  final DateTime scheduledAt;

  _SessionItem({
    required this.id,
    required this.tutor,
    required this.sessionCount,
    required this.subject,
    required this.scheduledAt,
  });
}

/// Centered overlay widget shown when a session is tapped.
class _SessionOverlay extends StatelessWidget {
  final _SessionItem session;
  final VoidCallback onMessage;
  final VoidCallback onTerminate;
  final Color accentA;
  final Color accentB;

  const _SessionOverlay({
    Key? key,
    required this.session,
    required this.onMessage,
    required this.onTerminate,
    required this.accentA,
    required this.accentB,
  }) : super(key: key);

  String _formatDateTimeSimple(DateTime dt) {
    final months = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final month = months[dt.month];
    final day = dt.day;
    final year = dt.year;
    final hour = dt.hour;
    final minute = dt.minute.toString().padLeft(2, '0');
    final ampm = hour >= 12 ? 'PM' : 'AM';
    final hour12 = (hour % 12 == 0) ? 12 : (hour % 12);
    return '$month $day, $year\n$hour12:$minute $ampm';
  }

  @override
  Widget build(BuildContext context) {
    // overlay card sizing
    final width = MediaQuery.of(context).size.width * 0.86;
    return Material(
      color: Colors.transparent,
      child: Center(
        child: Container(
          width: width,
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [accentA, accentB], begin: Alignment.topLeft, end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(14),
            boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 14, offset: Offset(0, 6))],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Title row (name + small circle to top-right)
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(session.tutor.name, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                        SizedBox(height: 6),
                        Text('${session.sessionCount} Session${session.sessionCount > 1 ? 's' : ''} • ${session.subject}', style: TextStyle(color: Colors.white70)),
                      ],
                    ),
                  ),
                  CircleAvatar(radius: 20, backgroundImage: AssetImage(session.tutor.profilePictureUrl), backgroundColor: Colors.white54),
                ],
              ),

              SizedBox(height: 12),

              // Scheduled info
              Row(
                children: [
                  Icon(Icons.calendar_today, color: Colors.white70, size: 18),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text('Scheduled first at', style: TextStyle(color: Colors.white70)),
                  ),
                ],
              ),
              SizedBox(height: 6),
              Text(_formatDateTimeSimple(session.scheduledAt), style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600), textAlign: TextAlign.center),

              SizedBox(height: 16),

              // Buttons row
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: onMessage,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: accentA,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: Text('Message', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: onTerminate,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: Text('Terminate Session', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
