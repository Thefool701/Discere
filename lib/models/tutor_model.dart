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
  final String? location;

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
    this.location,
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
    );
  }
}