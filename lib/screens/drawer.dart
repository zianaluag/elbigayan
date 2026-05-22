import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/food_item_provider.dart';
import 'user_details_page.dart';
import 'inbox_page.dart';

class DrawerWidget extends StatefulWidget {
  final User? user;
  const DrawerWidget({super.key, required this.user});

  @override
  State<DrawerWidget> createState() => _DrawerWidgetState();
}

class _DrawerWidgetState extends State<DrawerWidget> {
  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(color: Color(0xFF2C2C2C)),
            accountName: Text(
              widget.user!.displayName ?? "User",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            accountEmail: Text(widget.user!.email ?? ""),
            currentAccountPicture: const CircleAvatar(
              backgroundColor: Color(0xFF8B3A3A),
              child: Icon(Icons.person, color: Colors.white, size: 40),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dynamic_feed, color: Color(0xFF8B3A3A)),
            title: const Text('Feed', style: TextStyle(fontWeight: FontWeight.bold)),
            onTap: () => Navigator.popUntil(context, ModalRoute.withName('/')),
          ),
          ListTile(
            leading: const Icon(Icons.settings, color: Color(0xFF8B3A3A)),
            title: const Text('User Details', style: TextStyle(fontWeight: FontWeight.bold)),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => UserDetailsPage(user: widget.user)),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.chat, color: Color(0xFF8B3A3A)),
            title: const Text('Chats', style: TextStyle(fontWeight: FontWeight.bold)),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => InboxPage(currentUserId: widget.user!.uid),
                ),
              );
            },
          ),

          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Sign Out'),
            onTap: () async {
              context.read<FoodItemProvider>().clearFoodItems();
              await FirebaseAuth.instance.signOut();
              if (context.mounted) {
                Navigator.popUntil(context, ModalRoute.withName('/'));
              }
            },
          ),
        ],
      ),
    );
  }
}
