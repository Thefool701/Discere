import 'package:flutter/material.dart';
import '../models/message_model.dart';
import '../services/message_storage_service.dart';

class ChatConversationScreen extends StatefulWidget {
  final String tutorId;
  final String tutorName;
  final String tutorImage;

  ChatConversationScreen({
    required this.tutorId,
    required this.tutorName,
    required this.tutorImage,
  });

  @override
  _ChatConversationScreenState createState() => _ChatConversationScreenState();
}

class _ChatConversationScreenState extends State<ChatConversationScreen> {
  final _controller = TextEditingController();
  List<MessageModel> messages = [];
  late String sessionId;

  @override
  void initState() {
    super.initState();
    sessionId = widget.tutorId; // STUDENT–TUTOR session unique ID
    _loadMessages();
  }

  Future<void> _loadMessages() async {
    final loaded = await MessageStorageService.loadMessages(sessionId);
    setState(() => messages = loaded);
  }

  Future<void> _sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    final msg = MessageModel(
      sender: "student",
      text: text.trim(),
      timestamp: DateTime.now(),
    );

    // Save message
    await MessageStorageService.saveMessage(
      sessionId: sessionId,
      tutorId: widget.tutorId,
      tutorName: widget.tutorName,
      message: msg,
    );

    setState(() {
      messages.add(msg);
      _controller.clear();
    });

    // Auto reply
    Future.delayed(Duration(milliseconds: 700), () async {
      final reply = MessageModel(
        sender: widget.tutorName,
        text: "Thanks, got it!",
        timestamp: DateTime.now(),
      );

      await MessageStorageService.saveMessage(
        sessionId: sessionId,
        tutorId: widget.tutorId,
        tutorName: widget.tutorName,
        message: reply,
      );

      setState(() {
        messages.add(reply);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Chat — ${widget.tutorName}"),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.all(12),
              itemCount: messages.length,
              itemBuilder: (_, index) {
                final m = messages[index];
                final isMe = m.sender == "student";

                return Align(
                  alignment:
                  isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: EdgeInsets.symmetric(vertical: 6),
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color:
                      isMe ? Colors.blue.shade100 : Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (!isMe)
                          Text(
                            m.sender,
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 12),
                          ),
                        Text(m.text),
                        SizedBox(height: 4),
                        Text(
                          "${m.timestamp.hour}:${m.timestamp.minute.toString().padLeft(2, '0')}",
                          style: TextStyle(fontSize: 10, color: Colors.black54),
                        )
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Message input
          SafeArea(
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: TextField(
                      controller: _controller,
                      decoration:
                      InputDecoration(hintText: "Type a message..."),
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.send),
                  onPressed: () => _sendMessage(_controller.text),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}
