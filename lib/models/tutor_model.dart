// lib/models/tutor_model.dart
class TutorModel {
  final String id;
  final String name;
  final String profilePictureUrl;
  final List<String> subjects;
  final List<String> availability;
  final double rating;
  final double pricePerHour;
  final bool volunteer;
  final String? bio;


  // NEW:
  final String university;
  final String location;
  final String? sessionStatus; // Available, In-Session, Away
  final String? teachingMode; // Online, In-person
  final String? sessionType; // Individual Session, Group Session

  TutorModel({
    required this.id,
    required this.name,
    required this.profilePictureUrl,
    required this.subjects,
    required this.availability,
    required this.rating,
    required this.pricePerHour,
    required this.volunteer,
    required this.university,
    this.bio,
    required this.location,
    this.sessionStatus,
    this.teachingMode,
    this.sessionType,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'profilePictureUrl': profilePictureUrl,
    'subjects': subjects,
    'availability': availability,
    'rating': rating,
    'pricePerHour': pricePerHour,
    'volunteer': volunteer,
    'university': university,
    'bio': bio,
    'location': location,
    'sessionStatus': sessionStatus,
    'teachingMode': teachingMode,
    'sessionType': sessionType,
  };

  factory TutorModel.fromMap(Map<String, dynamic>? map) {
    if (map == null) {
      throw ArgumentError("map cannot be null");
    }
    return TutorModel(
      id: map['id'],
      name: map['name'],
      profilePictureUrl: map['profilePictureUrl'],
      subjects: List<String>.from(map['subjects']),
      availability: List<String>.from(map['availability']),
      rating: map['rating'],
      pricePerHour: map['pricePerHour'],
      volunteer: map['volunteer'],
      university: map['university'],
      bio: map['bio'],
      location: map['location'],
      sessionStatus: map['sessionStatus'],
      teachingMode: map['teachingMode'],
      sessionType: map['sessionType'],
    );
  }
}