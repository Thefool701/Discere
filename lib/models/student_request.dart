class StudentRequest {
  final String subject;
  final String desiredSlot; // e.g. "Mon morning"
  final double maxBudget; // max price willing to pay per hour
  final bool needsFree; // true if student needs free tutoring

  StudentRequest({
    required this.subject,
    required this.desiredSlot,
    required this.maxBudget,
    this.needsFree = false,
  });
}
