// lib/services/local_data_service.dart
import '../models/tutor_model.dart';

class LocalDataService {
  // This returns 100 sample tutors.
  // Profile pictures are expected at: assets/images/tutors/t1.jpg ... t100.jpg
  static List<TutorModel> sampleTutors() {
    final names = <String>[
      "Ana Reyes","Mark Santos","Liza Cruz","John Doe","Maria Lopez","Jose Hernandez",
      "Carmela Garcia","Ramon Bautista","Grace Ramos","Miguel Alcantara","Patricia Navarro",
      "Daniel Flores","Isabella Reyes","Francis Dela Cruz","Kristina Uy","Edgar Mendoza",
      "Nina Villanueva","Victor Perez","Jocelyn Tan","Carlos Gutierrez","Rowena Aquino",
      "Raul Santos","Angelica Serrano","Paolo Velasco","Monica dela Rosa","Erik Samson",
      "Diane Ocampo","Brandon Lim","Rosa Castillo","Hector Gonzales","Clara Morales",
      "Samuel Navarro","Leah Fernandez","Noel Santiago","Shiela Magno","Ivan Torres",
      "Maya Fernandez","Julian Reyes","Rico Bautista","Karen Salazar","Lorenzo Matias",
      "Sofia Rivera","Toby Arce","Elena Soriano","Gary dela Cruz","Mabel Ordonez",
      "Ethan Delos Santos","Bianca Vergara","Ruben Padilla","Tina Mercado","Adrian Flores",
      "Olivia Santos","Benjie Ramos","Cecilia Manalo","Daryl Pineda","Marlon Alejandrino",
      "Fiona Lim","Hannah Javier","Ian Castro","Joanna Sy","Kelvin Ong",
      "Lourdes Pascual","Mikael Gonzales","Nora Buenaventura","Oscar Caballero","Paula Esteban",
      "Quinn dela Vega","Rhea Almeda","Stefan Magsaysay","Trisha Ramos","Ulysses Navarro",
      "Vera Morales","Wesley Capili","Xander Aquino","Yasmin Cortez","Zaldy Alcantara",
      "Abigail Tan","Bryan Velasco","Carina Galvez","Dexter Romualdez","Eileen Santos",
      "Fabian Cruz","Gina Rivera","Hugo Santiago","Ivy Soriano","Jared Montoya",
      "Kara del Rosario","Liam Morales","Megan Pacheco","Nestor Cordero","Ophelia Diaz",
      "Pierre Navarro","Queenie Llamas","Rex Bautista","Selena Ortiz","Tony Lozano",
      "Una Ramos","Vince De Guzman","Winnie Chavez","Ximena Ramos","Yuri Santos","Zara Mallari"
    ];

    // A small pool of subjects to assign intelligently
    final subjectsPool = [
      ['Math'],
      ['Physics'],
      ['Chemistry'],
      ['Biology'],
      ['English'],
      ['Filipino'],
      ['Computer Science'],
      ['History'],
      ['Economics'],
      ['Accounting'],
      ['Communication'],
      ['Statistics']
    ];

    // Common availability slots
    final availPool = [
      'Mon morning','Mon afternoon','Tue morning','Tue afternoon',
      'Wed morning','Wed afternoon','Thu morning','Thu afternoon',
      'Fri morning','Fri afternoon','Sat morning','Sat afternoon',
      'Sun morning','Sun afternoon','Weeknights'
    ];

    // Helper deterministic generator based on string hash to keep values stable
    int stableHash(String s) {
      // simple deterministic hash
      int h = 0;
      for (int i = 0; i < s.length; i++) {
        h = (h * 31 + s.codeUnitAt(i)) & 0x7fffffff;
      }
      return h;
    }

    List<TutorModel> tutors = [];
    for (var i = 0; i < names.length; i++) {
      final idx = i + 1;
      final name = names[i];
      final h = stableHash(name + idx.toString());

      // subjects: pick 1 or 2 subjects deterministically
      final sIdx = h % subjectsPool.length;
      final second = ((h ~/ 7) % 2) == 0 ? null : ( (h ~/ 11) % subjectsPool.length );
      List<String> subjects = List.from(subjectsPool[sIdx]);
      if (second != null && second != sIdx) {
        subjects.addAll(subjectsPool[second]);
      }

      // availability: pick 2-4 slots
      final availCount = 2 + (h % 3); // 2-4
      final availability = <String>{};
      int pickBase = (h ~/ 3);
      for (int a = 0; a < availCount; a++) {
        availability.add(availPool[(pickBase + a) % availPool.length]);
      }

      // rating: 4.0 - 5.0
      final rating = 4.0 + ((h % 101) / 100.0); // 4.00 to 5.01 -> clamp to 5.0
      final ratingClamped = rating > 5.0 ? 5.0 : double.parse(rating.toStringAsFixed(2));

      // price: 50 - 200 (in local currency)
      final price = 50 + (h % 151); // 50..200

      // volunteer: roughly 1 in 6
      final volunteer = (h % 6) == 0;

      tutors.add(TutorModel(
        id: 't$idx',
        name: name,
        profilePictureUrl: 'assets/images/tutors/t$idx.jpg',
        subjects: subjects,
        availability: availability.toList(),
        rating: ratingClamped,
        pricePerHour: price.toDouble(),
        volunteer: volunteer,
      ));
    }

    return tutors;
  }
}
