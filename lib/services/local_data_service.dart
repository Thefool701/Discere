// lib/services/local_data_service.dart
import 'package:discere_tutoring_app/models/tutor_model.dart';
import 'dart:math';

class LocalDataService {
  static List<String> csvNames = [
    "Mark Anthony Garcia","Jenny Rose Santos","Michael Reyes","Kristine Joy Cruz",
    "John Paul Bautista","Mary Grace Lopez","David Mendoza","Sarah Flores",
    "Ryan Gonzales","Jessica Hernandez","Kevin Perez","Michelle Castillo",
    "Christian Ramos","Angela Diaz","Patrick Rivera","Kimberly Torres",
    "Eric Villanueva","Bea Lim","Francis Tan","Jasmine Ong","Gabriel Aquino",
    "Hannah Ocampo","Ivan Delos Santos","Lara Pascual","Miguel Evangelista",
    "Nina Soriano","Oliver Fernandez","Paula Valenzuela","Rafael De Leon",
    "Sofia Espinoza","Tristan Morales","Uriel Navarro","Vicky Rosales",
    "William Mercado","Xyla Cordero","Yael Tolentino","Zack Samson",
    "Aaron Aguilar","Bianca Ferrer","Carl Bustamante","Donna Pineda",
    "Edward Salvador","Faye Manalo","Gino Domingo","Hazel Enriquez",
    "Ian Miranda","Julia Zamora","Kyle Arevalo","Liam Beltran","Mia Co",
    "Nathan David","Olivia Gomez","Peter Salas","Quinn Villamor",
    "Rose Ann Ibarra","Sam Imperial","Tina Santiago","Ulysses Fausto",
    "Victor Magno","Wendy Solis","Xavier Noceda","Yvonne Rebadulla",
    "Zeke Palencia","Alex Crisostomo","Bella Narciso","Cesar Baldo",
    "Diana Bragais","Edgar Clutario","Fiona Lotivio","George Marbella",
    "Helen Orobia","Iris Pavercio","Jake Quising","Kathy Rances",
    "Leo Sedrome","Mina Tanda","Nico Ursua","Oscar Vibar","Pia Watiwat",
    "Quincy Yanzon","Renz Ziga","Steve Alcera","Tess Barrameda",
    "Uno Calleja","Vina Daep","Will Espinas","Xena Florin","Yuri Guanzon",
    "Zandro Nunez","Arthur Jaucian","Ben Karingal","Crisanto Llagas",
    "Dina Madrona","Elena Nunez","Fred Olaybal","Greg Padre",
    "Hans Quintano","Ivan Rabulan","Jose Salceda","Karen Villareal",
    "Luis Gomez","Maria Belen","Nestor Dy","Ophelia Cruz","Paolo Luces",
    "Queenie Reyes","Rico Pante","Sheila Tuazon","Tom Vergara",
    "Ursula Go","Vince Solano","Winnie Lat","Xander Bilaos","Yara Moral",
    "Zandro Nunez"
  ];

  static List<String> universities = [
    "Bicol University", "UST-Legazpi", "Divine World College",
    "Tabaco College", "Polangui Community College",
    "Tiwi Community College", "Forbes College", "STI College",
    "Computer Arts and Technological College Inc.", "Tanchuling College"
  ];

  static List<String> subjectPool = [
    "Math","English","Science","Physics","Chemistry","Biology",
    "Filipino","History","Computer Science","Statistics",
    "Accounting","Arts","Economics"
  ];

  static List<String> availabilityPool = [
    'Mon morning','Tue morning','Wed morning','Thu morning','Fri morning',
    'Mon afternoon','Tue afternoon','Wed afternoon','Thu afternoon','Fri afternoon',
    'Sat morning','Sat afternoon','Sun morning','Sun afternoon'
  ];

  static List<String> locations = [
    "Legazpi City", "Tabaco City", "Ligao City", "Sorsogon City", "Naga City", "Iriga City",
    "Daraga", "Polangui", "Libon", "Oas", "Tiwi"
  ];

  static Random rand = Random();

  static List<TutorModel> sampleTutors() {
    List<TutorModel> tutors = [];

    for (int i = 0; i < csvNames.length; i++) {
      final name = csvNames[i];

      // pick random 3–5 subjects
      List<String> subjects = [];
      subjects.add(subjectPool[rand.nextInt(subjectPool.length)]);

      int extraCount = 2 + rand.nextInt(3);
      for (int j = 0; j < extraCount; j++) {
        subjects.add(subjectPool[rand.nextInt(subjectPool.length)]);
      }

      // remove duplicates
      subjects = subjects.toSet().toList();

      // pick 2–4 availability slots
      List<String> availability = [];
      int availCount = 2 + rand.nextInt(3);
      availability = (availabilityPool..shuffle()).take(availCount).toList();

      tutors.add(
        TutorModel(
          id: "t${i+1}",
          name: name,
          profilePictureUrl: "assets/images/tutors/t${i+1}.jpg",
          subjects: subjects,
          availability: availability,
          rating: 4 + rand.nextDouble(),
          pricePerHour: (80 + rand.nextInt(150)).toDouble(),
          volunteer: rand.nextBool(),
          university: universities[rand.nextInt(universities.length)],
          location: locations[rand.nextInt(locations.length)],
        ),
      );
    }

    return tutors;
  }

  static TutorModel getTutorById(String tutorId) {
    return sampleTutors().firstWhere((tutor) => tutor.id == tutorId);
  }
}
