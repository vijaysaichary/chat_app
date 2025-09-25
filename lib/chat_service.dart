import 'package:cloud_firestore/cloud_firestore.dart';
import 'message_model.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String _chatId(String uid1, String uid2) {
    // Ensure unique chatId
    return uid1.hashCode <= uid2.hashCode ? '$uid1\_$uid2' : '$uid2\_$uid1';
  }

  Stream<List<MessageModel>> getMessages(String currentUid, String peerUid) {
    final chatId = _chatId(currentUid, peerUid);
    return _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => MessageModel.fromMap(doc.data())).toList());
  }

  Future<void> sendMessage(MessageModel message) async {
    final chatId = _chatId(message.senderId, message.receiverId);
    await _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .add(message.toMap());
  }
}
