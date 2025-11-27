import 'package:flutter/material.dart';
import '../models/message_model.dart';
import '../services/message_storage_service.dart';

class ChatScreen extends StatefulWidget {
  final String sessionId;
  final String tutorName;

  ChatScreen({
    required this.sessionId,
    required this.tutorName,
  });

  @override
  createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _ctrl = TextEditingController();
  List<MessageModel> _messages = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadChat();
  }

  Future<void> _loadChat() async {
    final loaded = await MessageStorageService.loadMessages(widget.sessionId);
    setState(() {
      _messages = loaded;
      _loading = false;
    });
  }

  void _saveChat() {
    MessageStorageService.saveMessages(widget.sessionId, _messages);
  }

  void _send(String text) {
    if (text.trim().isEmpty) return;

    final msg = MessageModel(
      sender: 'student',
      text: text.trim(),
      timestamp: DateTime.now(),
    );

    setState(() => _messages.add(msg));
    _ctrl.clear();
    _saveChat();

    // Auto reply for demo
    Future.delayed(Duration(milliseconds: 600), () {
      final reply = MessageModel(
        sender: widget.tutorName,
        text: "Received! 😊",
        timestamp: DateTime.now(),
      );
      setState(() => _messages.add(reply));
      _saveChat();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Chat — ${widget.tutorName}"), backgroundColor: Colors.indigo),
      body: _loading
          ? Center(child: CircularProgressIndicator())
          : Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.all(12),
              itemCount: _messages.length,
              itemBuilder: (_, i) {
                final m = _messages[i];
                final isMe = m.sender == 'student';
                return Align(
                  alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: EdgeInsets.symmetric(vertical: 6),
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isMe ? Colors.indigo[100] : Colors.grey[200],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (!isMe)
                          Text(
                            m.sender,
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                          ),
                        Text(m.text),
                        SizedBox(height: 4),
                        Text(
                          "${m.timestamp.hour.toString().padLeft(2, '0')}:${m.timestamp.minute.toString().padLeft(2, '0')}",
                          style: TextStyle(fontSize: 10, color: Colors.black54),
                        )
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: TextField(
                      controller: _ctrl,
                      decoration: InputDecoration(hintText: 'Type a message'),
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.send),
                  onPressed: () => _send(_ctrl.text),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
