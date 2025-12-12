// lib/services/local_data_service.dart
import 'package:discere_tutoring_app/models/tutor_model.dart';

class LocalDataService {
  static List<String> csvNames = [
    "Mark Anthony Garcia",
    "Jenny Rose Santos",
    "Michael Reyes",
    "Kristine Joy Cruz",
    "John Paul Bautista",
    "Mary Grace Lopez",
    "David Mendoza",
    "Sarah Flores",
    "Ryan Gonzales",
    "Jessica Hernandez",
    "Kevin Perez",
    "Michelle Castillo",
    "Christian Ramos",
    "Angela Diaz",
    "Patrick Rivera",
    "Kimberly Torres",
    "Eric Villanueva",
    "Bea Lim",
    "Francis Tan",
    "Jasmine Ong",
    "Gabriel Aquino",
    "Hannah Ocampo",
    "Ivan Delos Santos",
    "Lara Pascual",
    "Miguel Evangelista",
    "Nina Soriano",
    "Oliver Fernandez",
    "Paula Valenzuela",
    "Rafael De Leon",
    "Sofia Espinoza",
    "Tristan Morales",
    "Uriel Navarro",
    "Vicky Rosales",
    "William Mercado",
    "Xyla Cordero",
    "Yael Tolentino",
    "Zack Samson",
    "Aaron Aguilar",
    "Bianca Ferrer",
    "Carl Bustamante",
    "Donna Pineda",
    "Edward Salvador",
    "Faye Manalo",
    "Gino Domingo",
    "Hazel Enriquez",
    "Ian Miranda",
    "Julia Zamora",
    "Kyle Arevalo",
    "Liam Beltran",
    "Mia Co",
    "Nathan David",
    "Olivia Gomez",
    "Peter Salas",
    "Quinn Villamor",
    "Rose Ann Ibarra",
    "Sam Imperial",
    "Tina Santiago",
    "Ulysses Fausto",
    "Victor Magno",
    "Wendy Solis",
    "Xavier Noceda",
    "Yvonne Rebadulla",
    "Zeke Palencia",
    "Alex Crisostomo",
    "Bella Narciso",
    "Cesar Baldo",
    "Diana Bragais",
    "Edgar Clutario",
    "Fiona Lotivio",
    "George Marbella",
    "Helen Orobia",
    "Iris Pavercio",
    "Jake Quising",
    "Kathy Rances",
    "Leo Sedrome",
    "Mina Tanda",
    "Nico Ursua",
    "Oscar Vibar",
    "Pia Watiwat",
    "Quincy Yanzon",
    "Renz Ziga",
    "Steve Alcera",
    "Tess Barrameda",
    "Uno Calleja",
    "Vina Daep",
    "Will Espinas",
    "Xena Florin",
    "Yuri Guanzon",
    "Zandro Nunez",
    "Arthur Jaucian",
    "Ben Karingal",
    "Crisanto Llagas",
    "Dina Madrona",
    "Elena Nunez",
    "Fred Olaybal",
    "Greg Padre",
    "Hans Quintano",
    "Ivan Rabulan",
    "Jose Salceda",
    "Karen Villareal",
    "Luis Gomez",
    "Maria Belen",
    "Nestor Dy",
    "Ophelia Cruz",
    "Paolo Luces",
    "Queenie Reyes",
    "Rico Pante",
    "Sheila Tuazon",
    "Tom Vergara",
    "Ursula Go",
    "Vince Solano",
    "Winnie Lat",
    "Xander Bilaos",
    "Yara Moral",
    "Zandro Nunez"
  ];

  static List<String> universities = [
    "Bicol University",
    "UST-Legazpi",
    "Divine World College",
    "Tabaco College",
    "Polangui Community College",
    "Tiwi Community College",
    "Forbes College",
    "STI College",
    "Computer Arts and Technological College Inc.",
    "Tanchuling College"
  ];

  static List<String> subjectPool = [
    "Math",
    "English",
    "Science",
    "Physics",
    "Chemistry",
    "Biology",
    "Filipino",
    "History",
    "Computer Science",
    "Statistics",
    "Accounting",
    "Arts",
    "Economics"
  ];

  static List<String> availabilityPool = [
    'Mon morning',
    'Tue morning',
    'Wed morning',
    'Thu morning',
    'Fri morning',
    'Mon afternoon',
    'Tue afternoon',
    'Wed afternoon',
    'Thu afternoon',
    'Fri afternoon',
    'Sat morning',
    'Sat afternoon',
    'Sun morning',
    'Sun afternoon'
  ];

  static List<String> locations = [
    "Legazpi City",
    "Tabaco City",
    "Ligao City",
    "Sorsogon City",
    "Naga City",
    "Iriga City",
    "Daraga",
    "Polangui",
    "Libon",
    "Oas",
    "Tiwi"
  ];

  /// Stable hash generator
  static int _stableHash(String s) {
    int h = 0;
    for (int i = 0; i < s.length; i++) {
      h = (h * 37 + s.codeUnitAt(i)) & 0x7fffffff;
    }
    return h;
  }

  /// Generate completely deterministic tutors
  static List<TutorModel> sampleTutors() {
    List<TutorModel> tutors = [];

    for (int i = 0; i < csvNames.length; i++) {
      final name = csvNames[i];

      // Deterministic subject selection
      List<String> subjects = [];
      subjects.add(subjectPool[i % subjectPool.length]);
      subjects.add(subjectPool[(i + 3) % subjectPool.length]);
      subjects.add(subjectPool[(i + 5) % subjectPool.length]);

      // Deterministic availability
      List<String> availability = [
        availabilityPool[i % availabilityPool.length],
        availabilityPool[(i + 7) % availabilityPool.length],
      ];

      // Deterministic location
      final loc = locations[_stableHash(name) % locations.length];

      tutors.add(
        TutorModel(
          id: "t${i + 1}",
          name: name,
          // Use a bundled placeholder teacher image instead of missing tutor files
          profilePictureUrl: "assets/images/Teacher.png",
          subjects: subjects.toSet().toList(),
          availability: availability,
          rating: 4.0 + ((i % 10) * 0.1),
          pricePerHour: 100 + (i % 40),
          volunteer: (i % 2 == 0),
          university: universities[i % universities.length],
          location: loc,
        ),
      );
    }

    return tutors;
  }

  static TutorModel getTutorById(String tutorId) {
    return sampleTutors().firstWhere((t) => t.id == tutorId);
  }

  // Live dataset (mutable) used for realtime updates
  static List<TutorModel>? _liveTutors;
  static final Map<String, double> popularity = {};

  static List<TutorModel> getLiveTutors() {
    _liveTutors ??= sampleTutors();
    // initialize popularity if empty
    if (popularity.isEmpty) {
      for (final t in _liveTutors!) {
        popularity[t.id] = 50.0; // mid popularity
      }
    }
    return List<TutorModel>.from(_liveTutors!);
  }

  static void setLiveTutors(List<TutorModel> tutors) {
    _liveTutors = List<TutorModel>.from(tutors);
  }

  static TutorModel updateTutorRating(TutorModel t, double newRating) {
    return TutorModel(
      id: t.id,
      name: t.name,
      profilePictureUrl: t.profilePictureUrl,
      subjects: t.subjects,
      availability: t.availability,
      rating: newRating,
      pricePerHour: t.pricePerHour,
      volunteer: t.volunteer,
      university: t.university,
      bio: t.bio,
      location: t.location,
      sessionStatus: t.sessionStatus,
      teachingMode: t.teachingMode,
      sessionType: t.sessionType,
    );
  }
}
