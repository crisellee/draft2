import 'package:cloud_firestore/cloud_firestore.dart';

class ChatMessage {
  final String text;
  final String role;
  final DateTime timestamp;
  final String? imageUrl;

  ChatMessage({
    required this.text,
    required this.role,
    required this.timestamp,
    this.imageUrl,
  });

  // Factory constructor to create a ChatMessage from a Firestore document.
  factory ChatMessage.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {}; // Safe access
    return ChatMessage(
      text: data['text'] as String? ?? '',
      role: data['role'] as String? ?? 'user',
      timestamp: (data['timestamp'] as Timestamp? ?? Timestamp.now()).toDate(),
      imageUrl: data['imageUrl'] as String?,
    );
  }

  // Method to convert a ChatMessage to a map for Firestore.
  Map<String, dynamic> toFirestore() {
    return {
      'text': text,
      'role': role,
      'timestamp': FieldValue.serverTimestamp(),
      'imageUrl': imageUrl,
    };
  }
}
