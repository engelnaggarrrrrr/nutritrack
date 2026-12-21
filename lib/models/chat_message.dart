import 'package:cloud_firestore/cloud_firestore.dart';

class ChatMessage {
  final String id;
  final String senderId;
  final String senderName;
  final String text;
  final DateTime timestamp;
  final List<String> seenBy;

  ChatMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.text,
    required this.timestamp,
    required this.seenBy,
  });

  factory ChatMessage.fromMap(Map<String, dynamic> map, String id) {
    final rawTime = map['timestamp'];
    DateTime parsedTime = DateTime.now();
    if (rawTime is Timestamp) {
      parsedTime = rawTime.toDate();
    }

    final rawSeen = map['seenBy'];
    final seenList = rawSeen is List
        ? rawSeen.map((e) => e.toString()).toList()
        : <String>[];

    return ChatMessage(
      id: id,
      senderId: (map['senderId'] ?? '').toString(),
      senderName: (map['senderName'] ?? 'User').toString(),
      text: (map['text'] ?? '').toString(),
      timestamp: parsedTime,
      seenBy: seenList,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'senderId': senderId,
      'senderName': senderName,
      'text': text,
      'timestamp': Timestamp.fromDate(timestamp),
      'seenBy': seenBy,
    };
  }
}
