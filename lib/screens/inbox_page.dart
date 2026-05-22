import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../providers/message_provider.dart';
import 'messaging_page.dart';

class InboxPage extends StatelessWidget {
  final String currentUserId;
  const InboxPage({super.key, required this.currentUserId});

  @override
  Widget build(BuildContext context) {
    final provider = context.read<MessageProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text("Messages")),
      body: StreamBuilder<List<QueryDocumentSnapshot>>(
        stream: provider.getUserConversations(currentUserId),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final convos = snapshot.data!;
          if (convos.isEmpty) {
            return const Center(child: Text("No conversations yet"));
          }

          return ListView.builder(
            itemCount: convos.length,
            itemBuilder: (context, index) {
              final convo = convos[index];
              final data = convo.data() as Map<String, dynamic>;

              final publisherName = data["publisherName"] ?? "";
              final interestedUserName = data["interestedUserName"] ?? "";
              final itemTitle = data["itemTitle"] ?? "";
              final lastMessage = data["lastMessage"] ?? "";

              final participants = (data["participants"] != null)
                  ? List<String>.from(data["participants"])
                  : [];

              final otherUserName = (currentUserId == data["publisherId"])
                  ? interestedUserName
                  : publisherName;

              final displayName = otherUserName.isNotEmpty
                  ? "$otherUserName ($itemTitle)"
                  : "Chat";

              return ListTile(
                leading: const Icon(Icons.chat),
                title: Text(displayName),
                subtitle: Text(
                  lastMessage.isNotEmpty ? lastMessage : "No messages yet",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => MessagingPage(
                        conversationId: convo.id,
                        currentUserId: currentUserId,
                        otherUserId: participants.firstWhere(
                          (id) => id != currentUserId,
                          orElse: () => "",
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
