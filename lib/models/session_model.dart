class SessionModel {
  final String sessionId;
  final String tutorId;
  final String studentName;
  final String slot;
  final String status; // pending, confirmed, completed

  SessionModel({
    required this.sessionId,
    required this.tutorId,
    required this.studentName,
    required this.slot,
    this.status = 'pending',
  });
}
