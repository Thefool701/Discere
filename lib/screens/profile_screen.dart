// lib/screens/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:discere_tutoring_app/models/user_model.dart';
import 'package:discere_tutoring_app/services/student_profile_service.dart';

class ProfileScreen extends StatefulWidget {
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  UserModel? _user;
  late StudentProfile _profile;
  final _tagController = TextEditingController();
  final _postController = TextEditingController();
  final _nameController = TextEditingController();
  final _schoolController = TextEditingController();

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
          photoUrl: "assets/images/UserProfile.png",
          bio:
              "Dedicated learner who enjoys studying and improving every day. Passionate about academic growth and personal development.",
        ));
    // Initialize profile first, then set controller texts to avoid LateInitializationError
    _profile = StudentProfileService.getOrCreate(_user!.uid);
    _nameController.text = _profile.name;
    _schoolController.text = _profile.school;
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

          /// Tags
          Text("Tags",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _profile.tags.map((t) => Chip(label: Text(t))).toList(),
          ),
          SizedBox(height: 8),
          Row(children: [
            Expanded(
              child: TextField(
                controller: _tagController,
                decoration: InputDecoration(
                    hintText: 'Add tag (e.g., Physics, Online)'),
              ),
            ),
            SizedBox(width: 8),
            ElevatedButton(
                onPressed: () {
                  final tag = _tagController.text.trim();
                  if (tag.isEmpty) return;
                  StudentProfileService.addTag(_user!.uid, tag);
                  setState(() {
                    _profile = StudentProfileService.getOrCreate(_user!.uid);
                    _tagController.clear();
                  });
                },
                child: Text('Add')),
          ]),

          SizedBox(height: 16),

          /// Posts
          Text("Posts",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          ..._profile.posts
              .map((p) => Card(child: ListTile(title: Text(p))))
              .toList(),
          SizedBox(height: 8),
          Row(children: [
            Expanded(
              child: TextField(
                controller: _postController,
                decoration: InputDecoration(hintText: 'Write a short post...'),
              ),
            ),
            SizedBox(width: 8),
            ElevatedButton(
                onPressed: () {
                  final post = _postController.text.trim();
                  if (post.isEmpty) return;
                  StudentProfileService.addPost(_user!.uid, post);
                  setState(() {
                    _profile = StudentProfileService.getOrCreate(_user!.uid);
                    _postController.clear();
                  });
                },
                child: Text('Post')),
          ]),

          SizedBox(height: 16),
          Text("Extracted Tokens",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _profile
                .aggregatedTokens()
                .map((t) => Chip(label: Text(t)))
                .toList(),
          ),

          SizedBox(height: 24),

          /// Edit Name
          Text("Edit Name",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Row(children: [
            Expanded(
              child: TextField(
                controller: _nameController,
                decoration: InputDecoration(hintText: 'Enter name'),
              ),
            ),
            SizedBox(width: 8),
            ElevatedButton(
                onPressed: () {
                  final name = _nameController.text.trim();
                  if (name.isEmpty) return;
                  StudentProfileService.updateName(_user!.uid, name);
                  setState(() {
                    _profile = StudentProfileService.getOrCreate(_user!.uid);
                  });
                },
                child: Text('Save')),
          ]),

          SizedBox(height: 16),

          /// Edit School
          Text("Edit School",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Row(children: [
            Expanded(
              child: TextField(
                controller: _schoolController,
                decoration: InputDecoration(hintText: 'Enter school'),
              ),
            ),
            SizedBox(width: 8),
            ElevatedButton(
                onPressed: () {
                  final school = _schoolController.text.trim();
                  if (school.isEmpty) return;
                  StudentProfileService.updateSchool(_user!.uid, school);
                  setState(() {
                    _profile = StudentProfileService.getOrCreate(_user!.uid);
                  });
                },
                child: Text('Save')),
          ]),
        ],
      ),
    );
  }
}
