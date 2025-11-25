class MessageModel {
  final String sender; // "student" or "tutor" or name
  final String text;
  final DateTime timestamp;

  MessageModel({
    required this.sender,
    required this.text,
    required this.timestamp,
  });
}
