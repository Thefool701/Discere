class TutorModel {
  final String id;
  final String name;
  final String profilePictureUrl;
  final List<String> subjects; // e.g. ["Math","Physics"]
  final List<String> availability; // e.g. ["Mon morning","Tue afternoon"]
  final double rating; // 0.0 - 5.0
  final double pricePerHour; // in local currency
  final bool volunteer; // true if offers free sessions

  TutorModel({
    required this.id,
    required this.name,
    required this.profilePictureUrl,
    required this.subjects,
    required this.availability,
    required this.rating,
    required this.pricePerHour,
    this.volunteer = false,
  });
}
