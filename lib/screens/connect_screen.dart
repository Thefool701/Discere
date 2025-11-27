import 'package:flutter/material.dart';
import '../services/message_storage_service.dart';
import '../services/local_data_service.dart';
import 'chat_conversation_screen.dart';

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

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadChats(); // refresh after returning
  }

  Future<void> _loadChats() async {
    final loaded = await MessageStorageService.loadAllChats();

    // Add tutor info to each chat
    List<Map<String, dynamic>> fixed = [];
    for (var c in loaded) {
      final tutor = LocalDataService.getTutorById(c["sessionId"]);
      fixed.add({
        "sessionId": c["sessionId"],
        "tutorName": tutor.name,
        "tutorId": tutor.id,
        "tutorImage": tutor.profilePictureUrl,
        "lastMessage": c["lastMessage"],
        "timestamp": c["lastTimestamp"],
      });
    }

    setState(() => chats = fixed);
  }

  Future<void> _deleteChat(String sessionId) async {
    await MessageStorageService.deleteMessages(sessionId);
    _loadChats();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Conversation deleted")),
    );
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
                  ? Center(
                child: Text(
                  "No messages yet",
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              )
                  : ListView.builder(
                padding: EdgeInsets.all(12),
                itemCount: chats.length,
                itemBuilder: (_, index) {
                  final c = chats[index];

                  return ListTile(
                    leading: CircleAvatar(
                      backgroundImage: AssetImage(c["tutorImage"]),
                    ),
                    title: Text(c["tutorName"]),
                    subtitle: Text(
                      c["lastMessage"],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),

                    // OPEN CHAT
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChatConversationScreen(
                            tutorId: c["tutorId"],
                            tutorName: c["tutorName"],
                            tutorImage: c["tutorImage"],
                          ),
                        ),
                      );

                      _loadChats(); // refresh when returning
                    },

                    // DELETE CHAT
                    onLongPress: () {
                      showDialog(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: Text("Delete conversation?"),
                          content: Text(
                              "This will permanently remove this chat."),
                          actions: [
                            TextButton(
                              child: Text("Cancel"),
                              onPressed: () =>
                                  Navigator.pop(context),
                            ),
                            TextButton(
                              child: Text(
                                "Delete",
                                style: TextStyle(color: Colors.red),
                              ),
                              onPressed: () {
                                Navigator.pop(context);
                                _deleteChat(c["sessionId"]);
                              },
                            ),
                          ],
                        ),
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
