import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:chat_ui_v2/models/chat_message.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get currentUser => FirebaseAuth.instance.currentUser;

  // Get chat history for a specific persona, now with safe parsing.
  Stream<List<ChatMessage>> getChatHistory(String persona) {
    final user = currentUser;
    if (user == null) {
      return Stream.value([]); // Return empty stream if no user is logged in
    }
    return _firestore
        .collection('chats')
        .doc(user.uid)
        .collection(persona)
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => ChatMessage.fromFirestore(doc)).toList();
    });
  }

  // Save a new message to the history, now using the safe toFirestore method.
  Future<void> saveMessage(ChatMessage message, String persona) async {
    final user = currentUser;
    if (user == null) return;

    await _firestore
        .collection('chats')
        .doc(user.uid)
        .collection(persona)
        .add(message.toFirestore());
  }
}
