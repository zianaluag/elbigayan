import 'package:cloud_firestore/cloud_firestore.dart';

class Message {
  String? id;
  final String senderId;
  final String receiverId;
  final String text;
  final DateTime timestamp;

  Message({
    this.id,
    required this.senderId,
    required this.receiverId,
    required this.text,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
        'senderId': senderId,
        'receiverId': receiverId,
        'text': text,
        'timestamp': Timestamp.fromDate(timestamp),
      };

  static Message fromJson(Map<String, dynamic> json, String id) => Message(
        id: id,
        senderId: json['senderId'],
        receiverId: json['receiverId'],
        text: json['text'],
        timestamp: (json['timestamp'] as Timestamp).toDate(),
      );
}
