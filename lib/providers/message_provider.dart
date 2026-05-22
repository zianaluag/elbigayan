import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/message_model.dart';
import 'dart:async';

class MessageProvider with ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;


  List<Message> _messages = [];
  StreamSubscription? _subscription;

  List<Message> get messages => _messages;

  Future<void> sendMessage(String conversationId, Message msg) async {
    try {
      await _db
          .collection("messages")
          .doc(conversationId)
          .collection("chats")
          .add(msg.toJson());
      await _db.collection("messages").doc(conversationId).set({
        "lastMessage": msg.text,
        "lastTimestamp": msg.timestamp,
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint("Error sending message: $e");
      }
  }


  Stream<List<Message>> getMessagesStream(String conversationId) {
    return _db
        .collection("messages")
        .doc(conversationId)
        .collection("chats")
        .orderBy("timestamp", descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Message.fromJson(doc.data(), doc.id);
      }).toList();
    });
  }

  String getConversationId(String uid1, String uid2) {
    final sorted = [uid1, uid2]..sort();
    return "${sorted[0]}_${sorted[1]}";
  }

  Stream<List<QueryDocumentSnapshot>> getUserConversations(String uid) {
    return _db.collection("messages")
        .where("participants", arrayContains: uid)
        .snapshots()
        .map((snapshot) => snapshot.docs);
  }

  void startListening(String conversationId) {
    _subscription?.cancel();
    _subscription = getMessagesStream(conversationId).listen((msgs) {
      _messages = msgs;
      notifyListeners();
    });
  }

  Future<void> assignUserToItem({
    required String itemId,
    required String publisherId,
    required String interestedUserId,
    required String publisherName,
    required String interestedUserName,
    required String itemTitle,
  }) async {
    final convoId = _db.collection("messages").doc().id;
    await _db.collection("messages").doc(convoId).set({
      "participants": [publisherId, interestedUserId],
      "publisherId": publisherId,
      "lastMessage": "",
      "lastTimestamp": DateTime.now(),
      "itemId": itemId,
      "itemTitle": itemTitle,
      "publisherName": publisherName,
      "interestedUserName": interestedUserName,
    });
  }


  void stopListening() {
    _subscription?.cancel();
    _subscription = null;
    notifyListeners();
  }
}
