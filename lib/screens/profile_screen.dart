// lib/screens/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:discere_tutoring_app/models/user_model.dart';

class ProfileScreen extends StatefulWidget {
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  UserModel? _user;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    setState(() => _user = UserModel(
          uid: "student001",
          name: "Demo Student",
          email: "student@example.com",
          role: "student",
          subject: "Mathematics",
          // Use an included logo/placeholder image for the demo student avatar
          photoUrl: "assets/images/DiscereLogo.png",
          bio:
              "Dedicated learner who enjoys studying and improving every day. Passionate about academic growth and personal development.",
        ));
  }

  @override
  Widget build(BuildContext context) {
    if (_user == null) {
      return Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final student = _user!;
    return Scaffold(
      appBar: AppBar(
        title: Text("Profile"),
        centerTitle: true,
      ),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          Center(
            child: CircleAvatar(
              radius: 55,
              backgroundImage: AssetImage(student.photoUrl),
              backgroundColor: Colors.grey[300],
            ),
          ),

          SizedBox(height: 20),

          /// Student Name
          Center(
            child: Text(
              student.name,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),

          SizedBox(height: 8),

          /// Learning + School
          Center(
            child: Column(
              children: [
                Text("Subject: ${student.subject}",
                    style: TextStyle(fontSize: 16)),
              ],
            ),
          ),

          SizedBox(height: 20),

          Divider(),

          SizedBox(height: 16),

          /// Bio Section
          Text(
            "Bio",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),

          SizedBox(height: 8),

          Text(
            student.bio.isNotEmpty ? student.bio : "No bio added yet.",
            style: TextStyle(fontSize: 15, height: 1.4),
          ),

          SizedBox(height: 40),
        ],
      ),
    );
  }
}
