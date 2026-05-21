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
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final convos = snapshot.data!;
          if (convos.isEmpty) return const Center(child: Text("No conversations yet"));

          return ListView.builder(
            itemCount: convos.length,
            itemBuilder: (context, index) {
              final convo = convos[index];
              final participants = List<String>.from(convo["participants"]);
              final otherUserId = participants.firstWhere((id) => id != currentUserId);
              final lastMessage = convo["lastMessage"] ?? "";

              return ListTile(
                leading: const Icon(Icons.chat),
                title: Text("Chat with $otherUserId"),
                subtitle: Text(lastMessage),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => MessagingPage(
                        conversationId: convo.id,
                        currentUserId: currentUserId,
                        otherUserId: otherUserId,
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
