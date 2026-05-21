import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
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
      body: StreamBuilder(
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

              final publisherName = convo["publisherName"] ?? "";
              final interestedUserName = convo["interestedUserName"] ?? "";
              final itemTitle = convo["itemTitle"] ?? "";
              final lastMessage = convo["lastMessage"] ?? "";

              final participants = List<String>.from(convo["participants"]);
              final otherUserName = (currentUserId == convo["publisherId"])
                  ? interestedUserName
                  : publisherName;

              return ListTile(
                leading: const Icon(Icons.chat),
                title: Text("$otherUserName • $itemTitle"),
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
