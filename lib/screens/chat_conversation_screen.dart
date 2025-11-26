// lib/screens/chat_conversation_screen.dart
import 'package:flutter/material.dart';
import 'package:discere_tutoring_app/models/tutor_model.dart';
import 'tutor_profile_screen.dart';
import '../services/chat_storage_service.dart';
import 'booking_screen.dart';

class ChatConversationScreen extends StatefulWidget {
  final String tutorId;
  final String tutorName;
  final String? tutorImage;
  final bool freshStart;

  ChatConversationScreen({
    required this.tutorId,
    required this.tutorName,
    this.tutorImage,
    this.freshStart = true,
  });

  @override
  State<ChatConversationScreen> createState() => _ChatConversationScreenState();
}

class _ChatConversationScreenState extends State<ChatConversationScreen> {
  List<Map<String, dynamic>> messages = [];
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    // if freshStart is true we keep messages empty (start new chat)
    // otherwise you could load previous messages from storage (optional)
    if (!widget.freshStart) {
      // load saved messages if you have a message store
      // For now: keep empty to ensure fresh chat in all cases unless you implement past messages
      messages = [];
    } else {
      messages = [];
    }
  }

  void _sendMessage(String text) async {
    if (text.trim().isEmpty) return;
    setState(() {
      messages.add({
        "from": "student",
        "text": text,
        "time": DateTime.now().toIso8601String(),
      });
       _controller.clear();
    });

    // Update last message shown in Connect screen
    await ChatStorageService.updateLastMessage(widget.tutorId, text);

    // scroll to bottom after message sent
    Future.delayed(Duration(milliseconds: 100), () {
      _scrollController.jumpTo(_scrollController.position.maxScrollExtent + 60);
    });

    // Optionally simulate a tutor auto-reply:
    Future.delayed(Duration(milliseconds: 700), () {
      setState(() {
        messages.add({
          "from": "tutor",
          "text": "Auto-reply: Thanks, I saw your message.",
          "time": DateTime.now().toIso8601String(),
        });
      });
      // scroll to bottom after reply
      Future.delayed(Duration(milliseconds: 100), () {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent + 60);
      });
    });
  }


  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Widget _buildBubble(Map<String, dynamic> m) {
    final bool isMine = m['from'] == "student";
    final align = isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    final bg = isMine ? Colors.blue[600] : Colors.grey[200];
    final textColor = isMine ? Colors.white : Colors.black87;
    final radius = isMine
        ? BorderRadius.only(topLeft: Radius.circular(12), topRight: Radius.circular(12), bottomLeft: Radius.circular(12))
        : BorderRadius.only(topLeft: Radius.circular(12), topRight: Radius.circular(12), bottomRight: Radius.circular(12));

    return Column(
      crossAxisAlignment: align,
      children: [
        Container(
          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.7),
          padding: EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          decoration: BoxDecoration(color: bg, borderRadius: radius),
          child: Text(m['text'], style: TextStyle(color: textColor)),
        ),
        SizedBox(height: 6),
        Text(isMine ? 'You' : widget.tutorName.split(' ').first, style: TextStyle(fontSize: 11, color: Colors.grey[600])),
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
            // TODO: Need a way to get a TutorModel from a tutorId
            // For now, let's assume we can construct a dummy one
            final tutor = TutorModel(
                id: widget.tutorId,
                name: widget.tutorName,
                profilePictureUrl: widget.tutorImage ?? '',
                subjects: [],
                availability: [],
                rating: 0,
                pricePerHour: 0,
                volunteer: false,
                university: '',
                bio: '');
            Navigator.push(context, MaterialPageRoute(builder: (_) => TutorProfileScreen(tutor: tutor)));
          },
          child: Row(
            children: [
              CircleAvatar(
                backgroundImage: widget.tutorImage != null ? AssetImage(widget.tutorImage!) : null,
                child: widget.tutorImage == null ? Icon(Icons.person) : null,
                backgroundColor: Colors.grey[200],
              ),
              SizedBox(width: 10),
              Expanded(child: Text(widget.tutorName, style: TextStyle(fontWeight: FontWeight.w600))),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              // open Book Session screen
              // TODO: Need a way to get a TutorModel from a tutorId
              final tutor = TutorModel(
                  id: widget.tutorId,
                  name: widget.tutorName,
                  profilePictureUrl: widget.tutorImage ?? '',
                  subjects: [],
                  availability: [],
                  rating: 0,
                  pricePerHour: 0,
                  volunteer: false,
                  university: '',
                  bio: '');
              Navigator.push(context, MaterialPageRoute(builder: (_) => BookSessionScreen(tutor: tutor)));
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
              itemCount: messages.length,
              itemBuilder: (_, i) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: _buildBubble(messages[i]),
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
                  ElevatedButton(onPressed: () => _sendMessage(_controller.text), child: Icon(Icons.send)),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
