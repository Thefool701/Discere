// lib/models/message_model.dart
class MessageModel {
  final String sender;
  final String text;
  final DateTime timestamp;

  MessageModel({
    required this.sender,
    required this.text,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
    "sender": sender,
    "text": text,
    "timestamp": timestamp.toIso8601String(),
  };

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      sender: json["sender"],
      text: json["text"],
      timestamp: DateTime.parse(json["timestamp"]),
    );
  }
}
