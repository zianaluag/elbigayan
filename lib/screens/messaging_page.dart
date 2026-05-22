import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../providers/message_provider.dart';
import '../models/message_model.dart';

class MessagingPage extends StatefulWidget {
  final String conversationId;
  final String currentUserId;
  final String otherUserId;

  const MessagingPage({
    super.key,
    required this.conversationId,
    required this.currentUserId,
    required this.otherUserId,
  });

  @override
  State<MessagingPage> createState() => _MessagingPageState();
}

class _MessagingPageState extends State<MessagingPage> {
  final TextEditingController _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final provider = context.read<MessageProvider>();

    return Scaffold(
      appBar: AppBar(
        title: StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance
              .collection("messages")
              .doc(widget.conversationId)
              .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const Text("Loading...");
            final data = snapshot.data!.data() as Map<String, dynamic>?;

            final itemTitle = data?["itemTitle"] ?? "";
            final publisherName = data?["publisherName"] ?? "";
            final interestedUserName = data?["interestedUserName"] ?? "";
            final participants = (data?["participants"] != null)
                ? List<String>.from(data?["participants"])
                : [widget.currentUserId, widget.otherUserId];

            final otherUserName = (widget.currentUserId == participants.first)
                ? interestedUserName
                : publisherName;

            final displayName = otherUserName.isNotEmpty
                ? "$otherUserName • $itemTitle"
                : "Chat";

            return Text(displayName);
          },
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<Message>>(
              stream: provider.getMessagesStream(widget.conversationId),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final messages = snapshot.data!;
                return ListView.builder(
                  reverse: true, 
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final msg = messages[index];
                    final isMe = msg.senderId == widget.currentUserId;
                    return Align(
                      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isMe ? Colors.red[200] : Colors.grey[300],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(msg.text),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  decoration: const InputDecoration(hintText: "Type a message"),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.send),
                onPressed: () async {
                  if (_controller.text.trim().isEmpty) return;
                  final msg = Message(
                    senderId: widget.currentUserId,
                    receiverId: widget.otherUserId,
                    text: _controller.text.trim(),
                    timestamp: DateTime.now(),
                  );
                  await provider.sendMessage(widget.conversationId, msg);
                  _controller.clear();
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
