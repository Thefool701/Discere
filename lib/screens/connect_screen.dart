import 'package:flutter/material.dart';
import '../services/chat_storage_service.dart';
import 'chat_conversation_screen.dart';
import '../services/local_data_service.dart';

class ConnectScreen extends StatefulWidget {
  @override
  State<ConnectScreen> createState() => _ConnectScreenState();
}

class _ConnectScreenState extends State<ConnectScreen> {
  List<Map<String, dynamic>> chats = [];

  @override
  void initState() {
    super.initState();
    _loadChats();
  }

  Future<void> _loadChats() async {
    final loaded = await ChatStorageService.loadChats();
    setState(() => chats = loaded);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // HEADER
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              child: Row(
                children: [
                  Text(
                    "Messages",
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  Spacer(),
                  Icon(Icons.chat_bubble_outline, size: 26),
                ],
              ),
            ),
            Expanded(
              child: chats.isEmpty
                  ? Center(child: Text("No messages yet", style: TextStyle(fontSize: 16, color: Colors.grey)))
                  : ListView.builder(
                      padding: EdgeInsets.all(12),
                      itemCount: chats.length,
                      itemBuilder: (_, i) {
                        final c = chats[i];
                        final tutor = LocalDataService.getTutorById(c['tutorId']);

                        return ListTile(
                          leading: CircleAvatar(
                              backgroundImage: AssetImage(tutor.profilePictureUrl)),
                          title: Text(c['tutorName']),
                          subtitle: Text(c['lastMessage'].isEmpty
                              ? "Tap to start conversation"
                              : c['lastMessage']),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => ChatConversationScreen(
                                      tutorId: tutor.id,
                                      tutorName: tutor.name,
                                      tutorImage: tutor.profilePictureUrl)),
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
