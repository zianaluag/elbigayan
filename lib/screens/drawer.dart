import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../providers/food_item_provider.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'user_details_page.dart';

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
        children: [
          DrawerHeader(child: Text(widget.user!.email!)),
          ListTile(
            title: const Text('Expenses'),
            onTap: () => Navigator.popUntil(context, ModalRoute.withName('/')),
          ),
          ListTile(
            title: const Text('User Details'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => UserDetailsPage(user: widget.user),
                ),
              );
            },
          ),
          ListTile(
            title: const Text('Sign Out'),
            onTap: () {
              //this erase local memory first so the next user starts with a blank slate
              context.read<FoodItemProvider>().clearFoodItems();
              //terminates the Firebase Auth session
              context.read<UserAuthProvider>().signOut();
            },
          ),
        ],
      ),
    );
  }
}
