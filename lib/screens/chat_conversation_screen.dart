// lib/screens/chat_conversation_screen.dart
import 'package:flutter/material.dart';
import '../models/tutor_model.dart';
import 'tutor_profile_screen.dart';
import 'book_session_screen.dart';

class ChatConversationScreen extends StatefulWidget {
  final TutorModel tutor;
  ChatConversationScreen({required this.tutor});

  @override
  State<ChatConversationScreen> createState() => _ChatConversationScreenState();
}

class _ChatConversationScreenState extends State<ChatConversationScreen> {
  final List<_Message> _messages = [];
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // seed demo messages
    _messages.addAll([
      _Message(text: "Hello! Are you available this week?", mine: false),
      _Message(text: "Hi! I am available Tue and Thu evening.", mine: true),
      _Message(text: "Great — can we do Math on Tue 5pm?", mine: false),
    ]);
  }

  void _send() {
    final t = _controller.text.trim();
    if (t.isEmpty) return;
    setState(() {
      _messages.add(_Message(text: t, mine: true));
      _controller.clear();
    });
    // scroll to bottom
    Future.delayed(Duration(milliseconds: 100), () {
      _scrollController.jumpTo(_scrollController.position.maxScrollExtent + 60);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Widget _buildBubble(_Message m) {
    final align = m.mine ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    final bg = m.mine ? Colors.blue[600] : Colors.grey[200];
    final textColor = m.mine ? Colors.white : Colors.black87;
    final radius = m.mine
        ? BorderRadius.only(topLeft: Radius.circular(12), topRight: Radius.circular(12), bottomLeft: Radius.circular(12))
        : BorderRadius.only(topLeft: Radius.circular(12), topRight: Radius.circular(12), bottomRight: Radius.circular(12));

    return Column(
      crossAxisAlignment: align,
      children: [
        Container(
          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.7),
          padding: EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          decoration: BoxDecoration(color: bg, borderRadius: radius),
          child: Text(m.text, style: TextStyle(color: textColor)),
        ),
        SizedBox(height: 6),
        Text(m.mine ? 'You' : widget.tutor.name.split(' ').first, style: TextStyle(fontSize: 11, color: Colors.grey[600])),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // show tutor name and session button in appBar
      appBar: AppBar(
        title: GestureDetector(
          onTap: () {
            // open tutor profile
            Navigator.push(context, MaterialPageRoute(builder: (_) => TutorProfileScreen(tutor: widget.tutor)));
          },
          child: Row(
            children: [
              CircleAvatar(
                backgroundImage: AssetImage(widget.tutor.profilePictureUrl),
                backgroundColor: Colors.grey[200],
              ),
              SizedBox(width: 10),
              Expanded(child: Text(widget.tutor.name, style: TextStyle(fontWeight: FontWeight.w600))),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              // open Book Session screen
              Navigator.push(context, MaterialPageRoute(builder: (_) => BookSessionScreen(tutor: widget.tutor)));
            },
            child: Text('Session', style: TextStyle(color: Colors.black)),
          ),
        ],
      ),
      body: Column(
        children: [
          // messages
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: EdgeInsets.all(14),
              itemCount: _messages.length,
              itemBuilder: (_, i) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: _buildBubble(_messages[i]),
                );
              },
            ),
          ),

          // input bar
          SafeArea(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              color: Colors.white,
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: InputDecoration(hintText: 'Type a message', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                    ),
                  ),
                  SizedBox(width: 8),
                  ElevatedButton(onPressed: _send, child: Icon(Icons.send)),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}

class _Message {
  final String text;
  final bool mine;
  _Message({required this.text, this.mine = false});
}
